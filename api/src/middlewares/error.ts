import { Request, Response, NextFunction } from 'express';
import { ZodError } from 'zod';
import { AppError } from '@/shared/errors';
import { logger } from '@/utils/logger';

const sanitizeForLog = (value: any): string => {
  if (typeof value !== 'string') return String(value);
  return value.replace(/[\r\n\t]/g, ' ').substring(0, 1000);
};

export const errorHandler = (error: any, req: Request, res: Response, next: NextFunction) => {
  try {
    const isProduction = process.env.NODE_ENV === 'production';

    console.error('=== ERROR HANDLER ===');
    console.error('Error:', error);
    console.error('Error message:', error.message);
    console.error('Error stack:', error.stack);

    logger.error({
      error: sanitizeForLog(error.message),
      stack: isProduction ? undefined : sanitizeForLog(error.stack),
      url: sanitizeForLog(req.url),
      method: req.method,
      requestId: sanitizeForLog(req.headers['x-request-id']),
      code: error.code,
      statusCode: error.statusCode,
    });

    // Handle Zod validation errors
    if (error instanceof ZodError) {
      return res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: 'Dados inválidos',
          details: error.errors.map(e => ({ field: e.path.join('.'), message: e.message })),
        },
      });
    }

    // Handle custom AppError
    if (error instanceof AppError) {
      return res.status(error.statusCode).json({
        error: {
          code: error.code,
          message: error.message,
          details: error.details,
        },
      });
    }

    // Handle JWT errors
    if (error.name === 'JsonWebTokenError' || error.name === 'TokenExpiredError') {
      return res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Token inválido ou expirado',
        },
      });
    }

    // Handle database errors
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

    // Default error response
    const statusCode = error.statusCode || error.status || 500;
    res.status(statusCode).json({
      error: {
        code: statusCode >= 500 ? 'INTERNAL_ERROR' : 'CLIENT_ERROR',
        message: isProduction ? 'Erro no servidor' : error.message || 'Erro na requisição',
      },
    });
  } catch (handlerError) {
    console.error('Error handler failed:', handlerError);
    res.status(500).json({
      error: {
        code: 'INTERNAL_ERROR',
        message: 'Erro interno do servidor',
      },
    });
  }
};
