import { Request, Response } from 'express';
import { AppDataSource } from '@/config/database';
import { Mensagem } from '@/models/entities/Mensagem';
import { AuthRequest } from '@/middlewares/auth';

export class MessageController {
  private mensagemRepository = AppDataSource.getRepository(Mensagem);

  getMessages = async (req: AuthRequest, res: Response) => {
    try {
      const serviceId = parseInt(req.params.serviceId);
      const { cursor, limit = 20 } = req.query;

      let query = this.mensagemRepository
        .createQueryBuilder('m')
        .leftJoinAndSelect('m.remetente', 'r')
        .where('m.serviceId = :serviceId', { serviceId })
        .orderBy('m.createdAt', 'DESC')
        .limit(parseInt(limit as string));

      if (cursor) {
        query = query.andWhere('m.createdAt < :cursor', { cursor });
      }

      const messages = await query.getMany();
      
      res.json({
        data: messages,
        nextCursor: messages.length > 0 ? messages[messages.length - 1].createdAt : null
      });
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message
        }
      });
    }
  };
}