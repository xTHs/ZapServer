import { createClient } from 'redis';
import { logger } from '@/utils/logger';

const validateRedisUrl = (url: string | undefined): string => {
  if (!url) {
    return 'redis://localhost:6379'; // Default fallback
  }

  try {
    // Allow configured hosts or default to localhost
    const defaultHosts = ['localhost', '127.0.0.1', 'redis'];
    const allowedHosts = process.env.REDIS_ALLOWED_HOSTS
      ? process.env.REDIS_ALLOWED_HOSTS.split(',').map((h) => h.trim())
      : defaultHosts;
    const urlObj = new URL(url);

    if (!allowedHosts.includes(urlObj.hostname)) {
      logger.warn('Redis host not allowed, using localhost', {
        hostname: urlObj.hostname.substring(0, 50),
      });
      return 'redis://localhost:6379';
    }

    return url;
  } catch (error) {
    logger.warn('Invalid Redis URL, using localhost');
    return 'redis://localhost:6379';
  }
};

const redisUrl = validateRedisUrl(process.env.REDIS_URL);

export const redisClient = createClient({
  url: redisUrl,
  socket: {
    connectTimeout: 5000,
    reconnectStrategy: (retries) => {
      if (retries > 3) return false;
      return Math.min(retries * 50, 500);
    },
  },
});

redisClient.on('error', (err) => {
  logger.error('Redis Client Error', { error: err.message });
});

export const connectRedis = async () => {
  try {
    await redisClient.connect();
    logger.info('Redis connected successfully');
  } catch (error: any) {
    const sanitizedError = error.message ? error.message.substring(0, 200) : 'Unknown error';
    logger.error('Redis connection failed', { error: sanitizedError });
    throw new Error('Redis connection failed');
  }
};
