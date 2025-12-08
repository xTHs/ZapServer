import { Request, Response, NextFunction } from 'express';
import { ZodSchema, ZodError } from 'zod';
import { ValidationError } from '@/shared/errors';

export const validate = (schema: ZodSchema, source: 'body' | 'query' | 'params' = 'body') => {
  return async (req: Request, res: Response, next: NextFunction) => {
    try {
      const data = source === 'body' ? req.body : source === 'query' ? req.query : req.params;
      const validated = await schema.parseAsync(data);
      
      if (source === 'body') req.body = validated;
      else if (source === 'query') req.query = validated as any;
      else req.params = validated as any;
      
      next();
    } catch (error) {
      if (error instanceof ZodError) {
        const details = error.errors.map((err) => ({
          field: err.path.join('.'),
          message: err.message,
        }));
        return next(new ValidationError('Dados inválidos', details));
      }
      next(error);
    }
  };
};

export const validateFileUpload = (req: Request, res: Response, next: NextFunction) => {
  if (!req.files || (Array.isArray(req.files) && req.files.length === 0)) {
    return next(new ValidationError('Nenhum arquivo enviado'));
  }

  const files = Array.isArray(req.files) ? req.files : Object.values(req.files).flat();
  const maxSize = 5 * 1024 * 1024;
  const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'application/pdf'];

  for (const file of files) {
    if (file.size && file.size > maxSize) {
      return next(new ValidationError(`Arquivo ${file.originalname} excede 5MB`));
    }

    if (file.mimetype && !allowedTypes.includes(file.mimetype)) {
      return next(new ValidationError(`Tipo de arquivo ${file.mimetype} não permitido`));
    }
  }

  next();
};
