import { Request, Response, NextFunction } from 'express';
import { logger } from '@/utils/logger';

const sanitizeForLog = (value: any): string => {
  if (typeof value !== 'string') return String(value);
  return value.replace(/[\r\n\t]/g, ' ').substring(0, 1000);
};

export const errorHandler = (error: any, req: Request, res: Response, next: NextFunction) => {
  try {
    logger.error({
      error: sanitizeForLog(error.message),
      stack: sanitizeForLog(error.stack),
      url: sanitizeForLog(req.url),
      method: req.method,
      requestId: sanitizeForLog(req.headers['x-request-id']),
      userAgent: sanitizeForLog(req.headers['user-agent']),
    });

    // Handle specific database errors
    if (error.code === '23505') {
      return res.status(409).json({
        error: {
          code: 'CONFLICT',
          message: 'Recurso já existe',
        },
      });
    }

    if (error.code === '23503') {
      return res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Referência inválida',
        },
      });
    }

    // Handle validation errors
    if (error.name === 'ValidationError') {
      return res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Dados inválidos',
        },
      });
    }

    // Handle authentication errors
    if (error.name === 'UnauthorizedError' || error.status === 401) {
      return res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Acesso não autorizado',
        },
      });
    }

    // Default error response
    const statusCode = error.status || error.statusCode || 500;
    res.status(statusCode).json({
      error: {
        code: statusCode >= 500 ? 'INTERNAL_ERROR' : 'CLIENT_ERROR',
        message: statusCode >= 500 ? 'Erro interno do servidor' : 'Erro na requisição',
      },
    });
  } catch (handlerError) {
    // Fallback error handling
    console.error('Error handler failed:', handlerError);
    res.status(500).json({
      error: {
        code: 'INTERNAL_ERROR',
        message: 'Erro interno do servidor',
      },
    });
  }
};
