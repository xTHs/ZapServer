import { Server, Socket } from 'socket.io';
import jwt from 'jsonwebtoken';
import { AppDataSource } from '@/config/database';
import { Mensagem } from '@/models/entities/Mensagem';
import { ServiceCounters } from '@/models/entities/ServiceCounters';

interface AuthenticatedSocket extends Socket {
  user?: {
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

// class ChatError extends Error {
//   constructor(
//     message: string,
//     public code: string
//   ) {
//     super(message);
//     this.name = 'ChatError';
//   }
// }

export class ChatHandler {
  private mensagemRepository = AppDataSource.getRepository(Mensagem);
  private countersRepository = AppDataSource.getRepository(ServiceCounters);
  private messageRateLimits: Map<number, { count: number; resetAt: number }> = new Map();

  constructor(private _io: Server) {
    this.setupMiddleware();
    this.setupHandlers();
  }

  private setupMiddleware() {
    this._io.use(async (socket: AuthenticatedSocket, next) => {
      try {
        const token = socket.handshake.auth.token;
        if (!token) {
          return next(new Error('Authentication error'));
        }

        const decoded = jwt.verify(token, process.env.JWT_ACCESS_SECRET!) as any;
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
      this.messageRateLimits.set(userId, { count: 1, resetAt: now + 10000 }); // 10 seconds
      return true;
    }

    if (userLimit.count >= 10) { // 10 messages per 10 seconds
      return false;
    }

    userLimit.count++;
    return true;
  }

  private sanitizeMessageText(text: string): string {
    if (!text || typeof text !== 'string') return '';

    // Remove HTML tags and dangerous content
    return text
      .replace(/<[^>]*>/g, '') // Remove HTML tags
      .replace(/javascript:/gi, '') // Remove javascript: URLs
      .replace(/on\w+\s*=/gi, '') // Remove event handlers
      .trim()
      .substring(0, 1000); // Limit length
  }

  private botResponseTimeout: Map<number, any> = new Map();

  private handleBotResponse(serviceId: number, text: string, userId: number) {
    // Prevent bot from responding to itself
    if (userId === 1) {
      return;
    }

    // Clear existing timeout for this service
    const existingTimeout = this.botResponseTimeout.get(serviceId);
    if (existingTimeout) {
      clearTimeout(existingTimeout);
    }

    // Simple bot trigger (case insensitive)
    const lowerText = text.toLowerCase();
    if (lowerText.includes('olá') || lowerText.includes('oi') || lowerText.includes('hello')) {
      const timeout = setTimeout(async () => {
        try {
          const botMessage = await this.saveMessage({
            servicoId: serviceId,
            remetenteId: 1, // Bot user ID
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
      }, 1000);

      this.botResponseTimeout.set(serviceId, timeout);
    }
  }

  private setupHandlers() {
    this._io.on('connection', (socket: AuthenticatedSocket) => {
      console.log(`User ${this.sanitizeForLog(socket.user?.id)} connected`);

      socket.on('join', async (data: { service_id: number }) => {
        try {
          if (!data.service_id || typeof data.service_id !== 'number') {
            socket.emit('error', { message: 'ID de serviço inválido' });
            return;
          }

          const { Servico } = await import('@/models/entities/Servico');
          const service = await AppDataSource.getRepository(Servico).findOne({
            where: { id: data.service_id },
          });

          if (!service) {
            socket.emit('error', { message: 'Serviço não encontrado' });
            return;
          }

          const userId = socket.user!.id;
          const hasAccess = service.clienteId === userId || service.prestadorId === userId;

          if (!hasAccess) {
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
          // Rate limiting
          if (!this.checkRateLimit(socket.user!.id)) {
            socket.emit('error', { message: 'Muitas mensagens. Aguarde alguns segundos.' });
            return;
          }

          // Validate message data
          if (!this.validateMessageData(data)) {
            socket.emit('error', { message: 'Dados da mensagem inválidos' });
            return;
          }

          // Sanitize message text to prevent XSS
          const sanitizedText = this.sanitizeMessageText(data.texto);
          if (!sanitizedText) {
            socket.emit('error', { message: 'Mensagem vazia ou inválida' });
            return;
          }

          const message = await this.saveMessage({
            servicoId: data.service_id,
            remetenteId: socket.user!.id,
            destinatarioId: data.destinatario_id,
            texto: sanitizedText,
            tipo: 'user',
          });

          // Broadcast to service room
          this._io.to(`service:${data.service_id}`).emit('message', {
            id: message.id,
            service_id: message.servicoId,
            remetente_id: message.remetenteId,
            destinatario_id: message.destinatarioId,
            texto: message.texto,
            tipo: message.tipo,
            created_at: message.createdAt,
          });

          // Optimized bot response (debounced)
          this.handleBotResponse(data.service_id, sanitizedText, socket.user!.id);
        } catch (error: any) {
          console.error('Message error:', this.sanitizeForLog(error.message));
          socket.emit('error', { message: 'Erro ao enviar mensagem' });
        }
      });

      socket.on('typing', (data: { service_id: number }) => {
        socket.to(`service:${data.service_id}`).emit('typing', {
          user_id: socket.user!.id,
          service_id: data.service_id,
        });
      });

      socket.on('read', async (data: { service_id: number; message_id: string }) => {
        // Mark message as read logic would go here
        socket.to(`service:${data.service_id}`).emit('read', {
          user_id: socket.user!.id,
          message_id: data.message_id,
        });
      });

      socket.on('disconnect', () => {
        console.log(`User ${this.sanitizeForLog(socket.user?.id)} disconnected`);
        
        // Cleanup rate limits
        if (socket.user?.id) {
          this.messageRateLimits.delete(socket.user.id);
        }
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

    // Update counters (optimized with error handling)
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
