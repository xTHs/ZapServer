import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import { logger } from '@/utils/logger';

/**
 * Validation middleware factory
 * @param schema - Zod schema to validate against
 * @param source - Which part of request to validate ('body', 'query', 'params', or 'all')
 * @returns Express middleware function
 */
export const validate = (schema: z.ZodSchema, source: 'body' | 'query' | 'params' | 'all' = 'all') => {
  return (req: Request, res: Response, next: NextFunction) => {
    try {
      let data: any;
      
      // Select data source based on parameter
      switch (source) {
        case 'body':
          data = req.body;
          break;
        case 'query':
          data = req.query;
          break;
        case 'params':
          data = req.params;
          break;
        case 'all':
        default:
          // Merge all sources with precedence: params > query > body
          data = { ...req.body, ...req.query, ...req.params };
          break;
      }
      
      // Parse and validate data
      const validatedData = schema.parse(data);
      
      // Update request object based on source
      if (source === 'body') {
        req.body = validatedData;
      } else if (source === 'query') {
        req.query = validatedData;
      } else if (source === 'params') {
        req.params = validatedData;
      } else if (source === 'all') {
        // For 'all', update each source with its validated portion
        Object.assign(req.body, validatedData);
      }
      
      next();
    } catch (error: any) {
      if (error instanceof z.ZodError) {
        // Log validation error for monitoring
        logger.warn('Validation failed', {
          path: req.path,
          method: req.method,
          errors: error.errors,
          ip: req.ip,
        });
        
        // Format validation errors for client
        const formattedErrors = error.errors.map(err => ({
          field: err.path.join('.'),
          message: err.message,
          code: err.code,
        }));
        
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Invalid request data',
            details: formattedErrors,
          },
        });
      }
      
      // Pass other errors to error handler
      logger.error('Validation middleware error', { error: error.message });
      next(error);
    }
  };
};

/**
 * Validate request body only
 */
export const validateBody = (schema: z.ZodSchema) => validate(schema, 'body');

/**
 * Validate query parameters only
 */
export const validateQuery = (schema: z.ZodSchema) => validate(schema, 'query');

/**
 * Validate URL parameters only
 */
export const validateParams = (schema: z.ZodSchema) => validate(schema, 'params');
