import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { redisClient } from '@/config/redis';
import { logger } from '@/utils/logger';
import { AuthenticationError, AuthorizationError, ValidationError } from '@/shared/errors';

export interface AuthRequest extends Request {
  user?: {
    id: number;
    email: string;
    tipo: string;
    nome?: string;
  };
}

export const authenticate = async (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new AuthenticationError('Authorization token required');
    }

    const token = authHeader.substring(7);
    if (!token) {
      throw new AuthenticationError('Invalid token format');
    }

    if (process.env.NODE_ENV === 'production') {
      try {
        const isBlacklisted = await redisClient.get(`blacklist:${token}`);
        if (isBlacklisted) {
          throw new AuthenticationError('Token has been revoked');
        }
      } catch (redisError: any) {
        logger.warn('Redis blacklist check failed', { error: redisError.message });
      }
    }

    const decoded = jwt.verify(token, process.env.JWT_ACCESS_SECRET!) as any;

    if (!decoded.id || !decoded.email || !decoded.tipo) {
      throw new AuthenticationError('Invalid token payload');
    }

    req.user = {
      id: decoded.id,
      email: decoded.email,
      tipo: decoded.tipo,
      nome: decoded.nome,
    };

    next();
  } catch (error: any) {
    if (error instanceof AuthenticationError) {
      return next(error);
    }
    logger.warn('Authentication failed', {
      error: error.message,
      ip: req.ip,
    });
    return next(new AuthenticationError('Invalid or expired token'));
  }
};

export const authorize = (allowedTypes: string[]) => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new AuthenticationError('Authentication required');
      }

      if (!allowedTypes.includes(req.user.tipo)) {
        logger.warn('Authorization failed', {
          userId: req.user.id,
          userType: req.user.tipo,
          allowedTypes,
        });
        throw new AuthorizationError('Insufficient permissions');
      }

      next();
    } catch (error) {
      next(error);
    }
  };
};

export const checkOwnership = (resourceType: 'service' | 'payment' | 'upload') => {
  return async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        throw new AuthenticationError('Authentication required');
      }

      const resourceId = parseInt(req.params.id || req.params.serviceId || req.params.fileId);
      if (!resourceId || isNaN(resourceId)) {
        throw new ValidationError('Valid resource ID required');
      }

      const { AppDataSource } = await import('@/config/database');
      let isOwner = false;

      if (resourceType === 'service') {
        const { Servico } = await import('@/models/entities/Servico');
        const service = await AppDataSource.getRepository(Servico).findOne({
          where: { id: resourceId },
        });
        isOwner = service?.clienteId === req.user.id || service?.prestadorId === req.user.id;
      } else if (resourceType === 'upload') {
        const { Midia } = await import('@/models/entities/Midia');
        const { Servico } = await import('@/models/entities/Servico');
        const media = await AppDataSource.getRepository(Midia).findOne({
          where: { id: resourceId.toString() },
        });
        if (media) {
          const service = await AppDataSource.getRepository(Servico).findOne({
            where: { id: media.serviceId },
          });
          isOwner = service?.clienteId === req.user.id;
        }
      }

      if (!isOwner) {
        logger.warn('Ownership check failed', {
          userId: req.user.id,
          resourceType,
          resourceId,
        });
        throw new AuthorizationError('You do not own this resource');
      }

      next();
    } catch (error) {
      next(error);
    }
  };
};
