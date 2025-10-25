import { Response } from 'express';
import { AppDataSource } from '@/config/database';
import { Mensagem } from '@/models/entities/Mensagem';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';

class MessageControllerError extends Error {
  constructor(
    message: string,
    public _code: string,
    public _statusCode: number = 400
  ) {
    super(message);
    this.name = 'MessageControllerError';
  }
}

export class MessageController {
  private mensagemRepository = AppDataSource.getRepository(Mensagem);

  getMessages = async (req: AuthRequest, res: Response) => {
    try {
      const serviceId = parseInt(req.params.serviceId);
      const { cursor, limit = 20 } = req.query;
      const userId = req.user!.id;

      // Validate service ID
      if (!serviceId || isNaN(serviceId) || serviceId <= 0) {
        throw new MessageControllerError('Valid service ID is required', 'INVALID_SERVICE_ID');
      }

      // Validate and sanitize limit
      const parsedLimit = Math.min(Math.max(parseInt(limit as string) || 20, 1), 100);

      // Validate cursor if provided
      let cursorDate: Date | undefined;
      if (cursor) {
        cursorDate = new Date(cursor as string);
        if (isNaN(cursorDate.getTime())) {
          throw new MessageControllerError('Invalid cursor format', 'INVALID_CURSOR');
        }
      }

      // Build optimized query with proper indexing
      let query = this.mensagemRepository
        .createQueryBuilder('m')
        .select([
          'm.id',
          'm.texto',
          'm.tipo',
          'm.createdAt',
          'm.remetenteId',
          'm.destinatarioId',
          'r.id',
          'r.nome',
        ])
        .leftJoin('m.remetente', 'r')
        .where('m.serviceId = :serviceId', { serviceId })
        .orderBy('m.createdAt', 'DESC')
        .limit(parsedLimit);

      if (cursorDate) {
        query = query.andWhere('m.createdAt < :cursor', { cursor: cursorDate });
      }

      const messages = await query.getMany();

      // Sanitize message content for response
      const sanitizedMessages = messages.map((message) => ({
        ...message,
        texto: this.sanitizeMessageContent(message.texto),
      }));

      logger.info('Messages retrieved', {
        serviceId,
        userId,
        messageCount: messages.length,
        hasCursor: !!cursor,
      });

      res.json({
        data: sanitizedMessages,
        nextCursor: messages.length > 0 ? messages[messages.length - 1].createdAt : null,
        hasMore: messages.length === parsedLimit,
      });
    } catch (error: any) {
      logger.error('Failed to get messages', {
        error: error.message,
        serviceId: req.params.serviceId,
        userId: req.user?.id,
      });

      const statusCode = error instanceof MessageControllerError ? error._statusCode : 500;
      res.status(statusCode).json({
        error: {
          code: error instanceof MessageControllerError ? error._code : 'MESSAGE_ERROR',
          message:
            error instanceof MessageControllerError ? error.message : 'Failed to retrieve messages',
        },
      });
    }
  };

  private sanitizeMessageContent(content: string): string {
    if (!content || typeof content !== 'string') return '';

    // Basic sanitization to prevent XSS in message display
    return content
      .replace(/<script[^>]*>[\s\S]*?<\/script>/gi, '')
      .replace(/<[^>]*>/g, '')
      .substring(0, 1000);
  }
}
