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

export class ChatHandler {
  private mensagemRepository = AppDataSource.getRepository(Mensagem);
  private countersRepository = AppDataSource.getRepository(ServiceCounters);

  constructor(private io: Server) {
    this.setupMiddleware();
    this.setupHandlers();
  }

  private setupMiddleware() {
    this.io.use(async (socket: AuthenticatedSocket, next) => {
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

  private setupHandlers() {
    this.io.on('connection', (socket: AuthenticatedSocket) => {
      console.log(`User ${socket.user?.id} connected`);

      socket.on('join', (data: { service_id: number }) => {
        socket.join(`service:${data.service_id}`);
        socket.emit('joined', { service_id: data.service_id });
      });

      socket.on(
        'message',
        async (data: { service_id: number; texto: string; destinatario_id?: number }) => {
          try {
            const message = await this.saveMessage({
              serviceId: data.service_id,
              remetenteId: socket.user!.id,
              destinatarioId: data.destinatario_id,
              texto: data.texto,
              tipo: 'user',
            });

            // Broadcast to service room
            this.io.to(`service:${data.service_id}`).emit('message', {
              id: message.id,
              service_id: message.serviceId,
              remetente_id: message.remetenteId,
              destinatario_id: message.destinatarioId,
              texto: message.texto,
              tipo: message.tipo,
              created_at: message.createdAt,
            });

            // Simple bot response
            if (
              data.texto.toLowerCase().includes('olá') ||
              data.texto.toLowerCase().includes('oi')
            ) {
              setTimeout(async () => {
                const botMessage = await this.saveMessage({
                  serviceId: data.service_id,
                  remetenteId: 1, // Bot user ID
                  destinatarioId: socket.user!.id,
                  texto: 'Olá! Como posso ajudá-lo hoje?',
                  tipo: 'bot',
                });

                this.io.to(`service:${data.service_id}`).emit('message', {
                  id: botMessage.id,
                  service_id: botMessage.serviceId,
                  remetente_id: botMessage.remetenteId,
                  destinatario_id: botMessage.destinatarioId,
                  texto: botMessage.texto,
                  tipo: botMessage.tipo,
                  created_at: botMessage.createdAt,
                });
              }, 1000);
            }
          } catch (error) {
            socket.emit('error', { message: 'Erro ao enviar mensagem' });
          }
        }
      );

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
        console.log(`User ${socket.user?.id} disconnected`);
      });
    });
  }

  private async saveMessage(data: {
    serviceId: number;
    remetenteId: number;
    destinatarioId?: number;
    texto: string;
    tipo: 'user' | 'bot' | 'system';
  }) {
    const message = this.mensagemRepository.create(data);
    await this.mensagemRepository.save(message);

    // Update counters
    await this.countersRepository
      .createQueryBuilder()
      .update()
      .set({
        msgCount: () => 'msg_count + 1',
        lastMsgAt: new Date(),
      })
      .where('service_id = :serviceId', { serviceId: data.serviceId })
      .execute();

    return message;
  }
}
