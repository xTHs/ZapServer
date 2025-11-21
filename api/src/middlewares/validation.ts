import { Request, Response, NextFunction } from 'express';
import { ZodSchema, ZodError } from 'zod';

export const validate = (schema: ZodSchema) => {
  return async (req: Request, res: Response, next: NextFunction) => {
    try {
      await schema.parseAsync({
        body: req.body,
        query: req.query,
        params: req.params,
      });
      next();
    } catch (error) {
      if (error instanceof ZodError) {
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Dados inválidos',
            details: error.errors.map((err) => ({
              field: err.path.join('.'),
              message: err.message,
            })),
          },
        });
      }
      next(error);
    }
  };
};

export const validateRequest = (schema: ZodSchema) => {
  return async (req: Request, res: Response, next: NextFunction) => {
    try {
      await schema.parseAsync({
        body: req.body,
        query: req.query,
        params: req.params,
      });
      next();
    } catch (error) {
      if (error instanceof ZodError) {
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Dados inválidos',
            details: error.errors.map((err) => ({
              field: err.path.join('.'),
              message: err.message,
            })),
          },
        });
      }
      next(error);
    }
  };
};

export const validateFileUpload = (req: Request, res: Response, next: NextFunction) => {
  if (!req.files || (Array.isArray(req.files) && req.files.length === 0)) {
    return res.status(400).json({
      error: {
        code: 'VALIDATION_ERROR',
        message: 'Nenhum arquivo enviado',
      },
    });
  }

  const files = Array.isArray(req.files) ? req.files : Object.values(req.files).flat();
  const maxSize = 5 * 1024 * 1024; // 5MB
  const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'application/pdf'];

  for (const file of files) {
    if (file.size && file.size > maxSize) {
      return res.status(400).json({
        error: {
          code: 'FILE_TOO_LARGE',
          message: `Arquivo ${file.originalname} excede 5MB`,
        },
      });
    }

    if (file.mimetype && !allowedTypes.includes(file.mimetype)) {
      return res.status(400).json({
        error: {
          code: 'INVALID_FILE_TYPE',
          message: `Tipo de arquivo ${file.mimetype} não permitido`,
        },
      });
    }
  }

  next();
};
