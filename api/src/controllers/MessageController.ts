import { Response, NextFunction } from 'express';
import { AppDataSource } from '@/config/database';
import { Mensagem } from '@/models/entities/Mensagem';
import { Servico } from '@/models/entities/Servico';
import { ServicoPrestador } from '@/models/entities/ServicoPrestador';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';
import { successResponse } from '@/utils/response';
import { ValidationError } from '@/shared/errors';

export class MessageController {
  private mensagemRepository = AppDataSource.getRepository(Mensagem);
  private servicoRepository = AppDataSource.getRepository(Servico);
  private servicoPrestadorRepository = AppDataSource.getRepository(ServicoPrestador);

  getMessages = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const serviceId = parseInt(req.params.serviceId);
      const { cursor, limit = 20 } = req.query;
      const userId = req.user!.id;

      if (!serviceId || isNaN(serviceId) || serviceId <= 0) {
        throw new ValidationError('Valid service ID is required');
      }

      const service = await this.servicoRepository.findOne({
        where: { id: serviceId },
      });

      if (!service) {
        throw new ValidationError('Service not found');
      }

      const isClient = service.clienteId === userId;
      let isProvider = false;

      if (!isClient) {
        const providerLink = await this.servicoPrestadorRepository.findOne({
          where: { servicoId: serviceId, prestadorId: userId },
        });
        isProvider = !!providerLink;
      }

      if (!isClient && !isProvider) {
        throw new ValidationError('Access denied to this service');
      }

      if (service.status === 'completed' || service.status === 'cancelled') {
        throw new ValidationError('This service is closed. No messages allowed.');
      }

      const parsedLimit = Math.min(Math.max(this.parseLimit(limit as string), 1), 100);

      let cursorDate: Date | undefined;
      if (cursor) {
        cursorDate = new Date(cursor as string);
        if (isNaN(cursorDate.getTime())) {
          throw new ValidationError('Invalid cursor format');
        }
      }

      let query = this.mensagemRepository
        .createQueryBuilder('m')
        .select([
          'm.id',
          'm.texto',
          'm.tipo',
          'm.createdAt',
          'm.remetenteId',
          'm.destinatarioId',
        ])
        .where('m.servicoId = :serviceId', { serviceId })
        .orderBy('m.createdAt', 'DESC')
        .limit(parsedLimit);

      if (cursorDate) {
        query = query.andWhere('m.createdAt < :cursor', { cursor: cursorDate });
      }

      const messages = await query.getMany();

      const sanitizedMessages = messages.map((message) => ({
        ...message,
        texto: this.sanitizeMessageContent(message.texto),
      }));

      logger.info('Messages retrieved', {
        serviceId,
        userId,
        messageCount: messages.length,
      });

      res.json(
        successResponse({
          data: sanitizedMessages,
          nextCursor: messages.length > 0 ? messages[messages.length - 1].createdAt : null,
          hasMore: messages.length === parsedLimit,
        })
      );
    } catch (error) {
      next(error);
    }
  };

  private parseLimit(limitStr: string): number {
    const parsed = parseInt(limitStr, 10);
    return isNaN(parsed) ? 20 : parsed;
  }

  private sanitizeMessageContent(content: string): string {
    if (!content || typeof content !== 'string') return '';
    return content
      .replace(/<script[^>]*>[\s\S]*?<\/script>/gi, '')
      .replace(/<[^>]*>/g, '')
      .substring(0, 1000);
  }
}
