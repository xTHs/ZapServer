import { Request, Response, NextFunction } from 'express';
import { AppDataSource } from '@/config/database';
import { Servico } from '@/models/entities/Servico';
import { AuthRequest } from './auth';

export const checkServiceOwnership = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    const serviceId = parseInt(req.params.id);
    const userId = req.user!.id;

    const service = await AppDataSource.getRepository(Servico).findOne({
      where: { id: serviceId },
    });

    if (!service) {
      return res.status(404).json({
        error: {
          code: 'RESOURCE_NOT_FOUND',
          message: 'Serviço não encontrado',
        },
      });
    }

    if (service.clienteId !== userId && service.prestadorId !== userId) {
      return res.status(403).json({
        error: {
          code: 'FORBIDDEN',
          message: 'Acesso negado',
        },
      });
    }

    next();
  } catch (error) {
    res.status(500).json({
      error: {
        code: 'INTERNAL',
        message: 'Erro interno do servidor',
      },
    });
  }
};
