import { Request, Response, NextFunction } from 'express';
import { logger } from '@/utils/logger';

export const errorHandler = (error: any, req: Request, res: Response, next: NextFunction) => {
  logger.error({
    error: error.message,
    stack: error.stack,
    url: req.url,
    method: req.method,
    requestId: req.headers['x-request-id'],
  });

  if (error.code === '23505') {
    // Unique constraint violation
    return res.status(409).json({
      error: {
        code: 'CONFLICT',
        message: 'Recurso já existe',
      },
    });
  }

  if (error.code === '23503') {
    // Foreign key constraint violation
    return res.status(400).json({
      error: {
        code: 'VALIDATION_ERROR',
        message: 'Referência inválida',
      },
    });
  }

  res.status(500).json({
    error: {
      code: 'INTERNAL',
      message: 'Erro interno do servidor',
    },
  });
};
