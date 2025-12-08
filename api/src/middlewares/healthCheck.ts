import { Request, Response } from 'express';
import { AppDataSource } from '@/config/database';
import { redisClient } from '@/config/redis';

export const healthCheck = async (req: Request, res: Response) => {
  const health = {
    status: 'ok',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    services: {
      database: 'unknown',
      redis: 'unknown',
    },
  };

  try {
    if (AppDataSource.isInitialized) {
      await AppDataSource.query('SELECT 1');
      health.services.database = 'healthy';
    } else {
      health.services.database = 'disconnected';
    }
  } catch (error) {
    health.services.database = 'unhealthy';
    health.status = 'degraded';
  }

  try {
    if (redisClient.isReady) {
      await redisClient.ping();
      health.services.redis = 'healthy';
    } else {
      health.services.redis = 'disconnected';
    }
  } catch (error) {
    health.services.redis = 'unhealthy';
  }

  const statusCode = health.status === 'ok' ? 200 : 503;
  res.status(statusCode).json(health);
};
