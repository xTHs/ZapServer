import { Server, Socket } from 'socket.io';
import jwt from 'jsonwebtoken';
import { AppDataSource } from '@/config/database';
import { Mensagem } from '@/models/entities/Mensagem';
import { ServiceCounters } from '@/models/entities/ServiceCounters';
import { env } from '@/shared/config/env';

interface AuthenticatedSocket extends Socket {
  user: {
    id: number;
    email: string;
    tipo: string;
  };
}

interface MessageData {
  service_id: number;
  texto: string;
  destinatario_id?: number;
}

const RATE_LIMIT_MESSAGES = 10;
const RATE_LIMIT_WINDOW = 10000;
const BOT_USER_ID = 1;
const BOT_RESPONSE_DELAY = 1000;

export class ChatHandler {
  private mensagemRepository = AppDataSource.getRepository(Mensagem);
  private countersRepository = AppDataSource.getRepository(ServiceCounters);
  private messageRateLimits: Map<number, { count: number; resetAt: number }> = new Map();
  private botResponseTimeout: Map<number, NodeJS.Timeout> = new Map();

  constructor(private _io: Server) {
    this.setupMiddleware();
    this.setupHandlers();
  }

  private setupMiddleware() {
    this._io.use((socket: any, next: any) => {
      try {
        const token = socket.handshake.auth.token;
        if (!token) {
          return next(new Error('Authentication error'));
        }

        const decoded = jwt.verify(token, env.JWT_ACCESS_SECRET) as any;
        socket.user = decoded;
        next();
      } catch (error) {
        next(new Error('Authentication error'));
      }
    });
  }

  private sanitizeForLog(value: any): string {
    if (typeof value !== 'string') return String(value);
    return value.replace(/[\r\n\t]/g, ' ').substring(0, 100);
  }

  private validateMessageData(data: MessageData): boolean {
    return (
      data &&
      typeof data.service_id === 'number' &&
      data.service_id > 0 &&
      typeof data.texto === 'string' &&
      data.texto.trim().length > 0 &&
      data.texto.length <= 1000
    );
  }

  private checkRateLimit(userId: number): boolean {
    const now = Date.now();
    const userLimit = this.messageRateLimits.get(userId);

    if (!userLimit || now > userLimit.resetAt) {
      this.messageRateLimits.set(userId, { count: 1, resetAt: now + RATE_LIMIT_WINDOW });
      return true;
    }

    if (userLimit.count >= RATE_LIMIT_MESSAGES) {
      return false;
    }

    userLimit.count++;
    return true;
  }

  private sanitizeMessageText(text: string): string {
    if (!text || typeof text !== 'string') return '';

    return text
      .replace(/<[^>]*>/g, '')
      .replace(/javascript:/gi, '')
      .replace(/on\w+\s*=/gi, '')
      .trim()
      .substring(0, 1000);
  }

  private handleBotResponse(serviceId: number, text: string, userId: number) {
    if (userId === BOT_USER_ID) {
      return;
    }

    const existingTimeout = this.botResponseTimeout.get(serviceId);
    if (existingTimeout) {
      clearTimeout(existingTimeout);
    }

    const lowerText = text.toLowerCase();
    if (lowerText.includes('olá') || lowerText.includes('oi') || lowerText.includes('hello')) {
      const timeout = setTimeout(async () => {
        try {
          const botMessage = await this.saveMessage({
            servicoId: serviceId,
            remetenteId: BOT_USER_ID,
            destinatarioId: userId,
            texto: 'Olá! Como posso ajudá-lo hoje?',
            tipo: 'bot',
          });

          this._io.to(`service:${serviceId}`).emit('message', {
            id: botMessage.id,
            service_id: botMessage.servicoId,
            remetente_id: botMessage.remetenteId,
            destinatario_id: botMessage.destinatarioId,
            texto: botMessage.texto,
            tipo: botMessage.tipo,
            created_at: botMessage.createdAt,
          });
        } catch (error: any) {
          console.error('Bot response error:', this.sanitizeForLog(error.message));
        } finally {
          this.botResponseTimeout.delete(serviceId);
        }
      }, BOT_RESPONSE_DELAY);

      this.botResponseTimeout.set(serviceId, timeout);
    }
  }

  private setupHandlers() {
    this._io.on('connection', (socket: any) => {
      const user = socket.user as AuthenticatedSocket['user'];
      console.log(`User ${this.sanitizeForLog(user.id)} connected`);

      socket.on('join', async (data: { service_id: number }) => {
        try {
          if (!data.service_id || typeof data.service_id !== 'number') {
            socket.emit('error', { message: 'ID de serviço inválido' });
            return;
          }

          const { Servico } = await import('@/models/entities/Servico');
          const { ServicoPrestador } = await import('@/models/entities/ServicoPrestador');

          const service = await AppDataSource.getRepository(Servico).findOne({
            where: { id: data.service_id },
          });

          if (!service) {
            socket.emit('error', { message: 'Serviço não encontrado' });
            return;
          }

          if (service.status === 'completed' || service.status === 'cancelled') {
            socket.emit('error', { message: 'Este pedido foi finalizado. Não é possível enviar mensagens.' });
            return;
          }

          const userId = user.id;
          const isClient = service.clienteId === userId;

          let isProvider = false;
          if (!isClient) {
            const providerLink = await AppDataSource.getRepository(ServicoPrestador).findOne({
              where: { servicoId: data.service_id, prestadorId: userId },
            });
            isProvider = !!providerLink;
          }

          if (!isClient && !isProvider) {
            console.warn('Unauthorized chat access attempt', {
              userId,
              serviceId: data.service_id,
            });
            socket.emit('error', { message: 'Acesso negado a esta conversa' });
            return;
          }

          socket.join(`service:${data.service_id}`);
          socket.emit('joined', { service_id: data.service_id });
        } catch (error: any) {
          console.error('Join error:', this.sanitizeForLog(error.message));
          socket.emit('error', { message: 'Erro ao entrar na sala' });
        }
      });

      socket.on('message', async (data: MessageData) => {
        try {
          if (!this.checkRateLimit(user.id)) {
            socket.emit('error', { message: 'Muitas mensagens. Aguarde alguns segundos.' });
            return;
          }

          if (!this.validateMessageData(data)) {
            socket.emit('error', { message: 'Dados da mensagem inválidos' });
            return;
          }

          const sanitizedText = this.sanitizeMessageText(data.texto);
          if (!sanitizedText) {
            socket.emit('error', { message: 'Mensagem vazia ou inválida' });
            return;
          }

          const message = await this.saveMessage({
            servicoId: data.service_id,
            remetenteId: user.id,
            destinatarioId: data.destinatario_id,
            texto: sanitizedText,
            tipo: 'user',
          });

          this._io.to(`service:${data.service_id}`).emit('message', {
            id: message.id,
            service_id: message.servicoId,
            remetente_id: message.remetenteId,
            destinatario_id: message.destinatarioId,
            texto: message.texto,
            tipo: message.tipo,
            created_at: message.createdAt,
          });

          this.handleBotResponse(data.service_id, sanitizedText, user.id);
        } catch (error: any) {
          console.error('Message error:', this.sanitizeForLog(error.message));
          socket.emit('error', { message: 'Erro ao enviar mensagem' });
        }
      });

      socket.on('typing', (data: { service_id: number }) => {
        if (!data.service_id || typeof data.service_id !== 'number') {
          return;
        }

        socket.to(`service:${data.service_id}`).emit('typing', {
          user_id: user.id,
          service_id: data.service_id,
        });
      });

      socket.on('read', (data: { service_id: number; message_id: string }) => {
        if (!data.service_id || typeof data.service_id !== 'number' || !data.message_id) {
          return;
        }

        socket.to(`service:${data.service_id}`).emit('read', {
          user_id: user.id,
          message_id: data.message_id,
        });
      });

      socket.on('disconnect', () => {
        console.log(`User ${this.sanitizeForLog(user.id)} disconnected`);
        this.messageRateLimits.delete(user.id);
      });
    });
  }

  private async saveMessage(data: {
    servicoId: number;
    remetenteId: number;
    destinatarioId?: number;
    texto: string;
    tipo: 'user' | 'bot' | 'system';
  }) {
    const message = this.mensagemRepository.create(data);
    await this.mensagemRepository.save(message);

    try {
      await this.countersRepository
        .createQueryBuilder()
        .update()
        .set({
          msgCount: () => 'msg_count + 1',
          lastMsgAt: new Date(),
        })
        .where('service_id = :servicoId', { servicoId: data.servicoId })
        .execute();
    } catch (counterError: any) {
      console.warn('Counter update failed:', this.sanitizeForLog(counterError.message));
    }

    return message;
  }
}
