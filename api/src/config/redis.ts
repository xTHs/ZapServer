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

// Mock Redis client for when Redis is unavailable
const mockRedisClient = {
  get: async () => null,
  set: async () => 'OK',
  setEx: async () => 'OK',
  del: async () => 1,
  exists: async () => 0,
  expire: async () => 1,
  ttl: async () => -1,
  on: () => {},
  connect: async () => {},
  disconnect: async () => {},
  isOpen: false,
  isReady: false,
};

export const redisClient = mockRedisClient as any;

export const connectRedis = async () => {
  logger.warn('Redis disabled - using mock client');
};
