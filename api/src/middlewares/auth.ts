import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { redisClient } from '@/config/redis';
import { logger } from '@/utils/logger';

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
    // Extract token from Authorization header
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        error: {
          code: 'MISSING_TOKEN',
          message: 'Authorization token required',
        },
      });
    }

    const token = authHeader.substring(7); // Remove 'Bearer ' prefix
    if (!token) {
      return res.status(401).json({
        error: {
          code: 'INVALID_TOKEN_FORMAT',
          message: 'Invalid token format',
        },
      });
    }

    // Check if token is blacklisted (skip in development for performance)
    if (process.env.NODE_ENV === 'production') {
      try {
        const isBlacklisted = await redisClient.get(`blacklist:${token}`);
        if (isBlacklisted) {
          return res.status(401).json({
            error: {
              code: 'TOKEN_REVOKED',
              message: 'Token has been revoked',
            },
          });
        }
      } catch (redisError: any) {
        logger.warn('Redis blacklist check failed', { error: redisError.message });
      }
    }

    // Verify JWT token
    const decoded = jwt.verify(token, process.env.JWT_ACCESS_SECRET!) as any;

    // Validate decoded token structure
    if (!decoded.id || !decoded.email || !decoded.tipo) {
      throw new Error('Invalid token payload');
    }

    req.user = {
      id: decoded.id,
      email: decoded.email,
      tipo: decoded.tipo,
      nome: decoded.nome,
    };

    next();
  } catch (error: any) {
    logger.warn('Authentication failed', {
      error: error.message,
      ip: req.ip,
      userAgent: req.headers['user-agent'],
    });

    return res.status(401).json({
      error: {
        code: 'UNAUTHORIZED',
        message: 'Invalid or expired token',
      },
    });
  }
};

export const authorize = (allowedTypes: string[]) => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      // Ensure user is authenticated
      if (!req.user) {
        return res.status(401).json({
          error: {
            code: 'UNAUTHENTICATED',
            message: 'Authentication required',
          },
        });
      }

      // Check if user type is authorized
      if (!allowedTypes.includes(req.user.tipo)) {
        logger.warn('Authorization failed', {
          userId: req.user.id,
          userType: req.user.tipo,
          allowedTypes,
          path: req.path,
        });

        return res.status(403).json({
          error: {
            code: 'FORBIDDEN',
            message: 'Insufficient permissions',
          },
        });
      }

      next();
    } catch (error: any) {
      logger.error('Authorization middleware error', { error: error.message });
      return res.status(500).json({
        error: {
          code: 'AUTHORIZATION_ERROR',
          message: 'Authorization check failed',
        },
      });
    }
  };
};

export const checkOwnership = (resourceType: 'service' | 'payment' | 'upload') => {
  return async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          error: { code: 'UNAUTHENTICATED', message: 'Authentication required' },
        });
      }

      const resourceId = parseInt(req.params.id || req.params.serviceId || req.params.fileId);
      if (!resourceId || isNaN(resourceId)) {
        return res.status(400).json({
          error: { code: 'INVALID_ID', message: 'Valid resource ID required' },
        });
      }

      const { AppDataSource } = await import('@/config/database');
      let isOwner = false;

      if (resourceType === 'service') {
        const { Servico } = await import('@/models/entities/Servico');
        const service = await AppDataSource.getRepository(Servico).findOne({
          where: { id: resourceId },
        });
        isOwner = service?.clienteId === req.user.id || service?.prestadorId === req.user.id;
      }

      if (!isOwner) {
        logger.warn('Ownership check failed', {
          userId: req.user.id,
          resourceType,
          resourceId,
        });
        return res.status(403).json({
          error: { code: 'FORBIDDEN', message: 'You do not own this resource' },
        });
      }

      next();
    } catch (error: any) {
      logger.error('Ownership check error', { error: error.message });
      return res.status(500).json({
        error: { code: 'OWNERSHIP_CHECK_ERROR', message: 'Failed to verify ownership' },
      });
    }
  };
};
