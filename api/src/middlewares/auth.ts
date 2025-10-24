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

    // Check if token is blacklisted (with error handling)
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
      // Continue without blacklist check if Redis is down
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
      userAgent: req.headers['user-agent']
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
