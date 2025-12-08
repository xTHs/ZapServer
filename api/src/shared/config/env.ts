import { z } from 'zod';
import { logger } from '@/utils/logger';

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
  PORT: z.coerce.number().default(8847),
  DATABASE_URL: z.string().optional(),
  JWT_ACCESS_SECRET: z.string().min(32),
  JWT_REFRESH_SECRET: z.string().min(32),
  SESSION_SECRET: z.string().min(32).optional(),
  ENCRYPTION_KEY: z.string().min(32),
  CSRF_SECRET: z.string().min(32).optional(),
  REDIS_URL: z.string().optional(),
  CORS_ORIGINS: z.string().optional(),
  UPLOAD_DIR: z.string().default('./uploads'),
  STRIPE_SECRET_KEY: z.string().optional(),
  STRIPE_WEBHOOK_SECRET: z.string().optional(),
  MERCADOPAGO_ACCESS_TOKEN: z.string().optional(),
  MERCADOPAGO_WEBHOOK_SECRET: z.string().optional(),
});

export type Env = z.infer<typeof envSchema>;

let validatedEnv: Env;

export function validateAndGetEnv(): Env {
  if (validatedEnv) return validatedEnv;

  try {
    validatedEnv = envSchema.parse(process.env);
    
    if (validatedEnv.NODE_ENV === 'production') {
      const dangerousPatterns = ['change-me', 'example', 'test', 'default'];
      const secrets = ['JWT_ACCESS_SECRET', 'JWT_REFRESH_SECRET', 'ENCRYPTION_KEY'];
      
      for (const secret of secrets) {
        const value = process.env[secret]?.toLowerCase() || '';
        if (dangerousPatterns.some(pattern => value.includes(pattern))) {
          throw new Error(`${secret} contains unsafe value in production`);
        }
      }
    }
    
    logger.info('Environment variables validated');
    return validatedEnv;
  } catch (error) {
    if (error instanceof z.ZodError) {
      const messages = error.errors.map(e => `${e.path.join('.')}: ${e.message}`);
      logger.error('Environment validation failed', { errors: messages });
      throw new Error(`Environment validation failed:\n${messages.join('\n')}`);
    }
    throw error;
  }
}

export const env = validateAndGetEnv();
