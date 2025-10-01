import rateLimit from 'express-rate-limit';
import RedisStore from 'rate-limit-redis';
import { redisClient } from '@/config/redis';

export const createRateLimit = (windowMs: number, max: number, message?: string) => {
  const config: any = {
    windowMs,
    max,
    message: {
      error: {
        code: 'RATE_LIMITED',
        message: message || 'Muitas tentativas. Tente novamente mais tarde.',
      },
    },
    standardHeaders: true,
    legacyHeaders: false,
  };

  // Only use Redis store if Redis is connected
  if (redisClient.isReady) {
    config.store = new RedisStore({
      sendCommand: (...args: string[]) => redisClient.sendCommand(args),
    });
  }

  return rateLimit(config);
};

export const generalRateLimit = createRateLimit(15 * 60 * 1000, 100); // 100 req/15min
export const authRateLimit = createRateLimit(15 * 60 * 1000, 10); // 10 req/15min for auth
