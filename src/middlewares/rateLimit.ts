import rateLimit from 'express-rate-limit';
import RedisStore from 'rate-limit-redis';
import { redisClient } from '@/config/redis';

export const createRateLimit = (windowMs: number, max: number, message?: string) => {
  return rateLimit({
    store: new RedisStore({
      sendCommand: (...args: string[]) => redisClient.sendCommand(args),
    }),
    windowMs,
    max,
    message: {
      error: {
        code: 'RATE_LIMITED',
        message: message || 'Muitas tentativas. Tente novamente mais tarde.'
      }
    },
    standardHeaders: true,
    legacyHeaders: false,
  });
};

export const generalRateLimit = createRateLimit(15 * 60 * 1000, 100); // 100 req/15min
export const authRateLimit = createRateLimit(15 * 60 * 1000, 10); // 10 req/15min for auth