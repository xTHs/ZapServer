import rateLimit from 'express-rate-limit';
import RedisStore from 'rate-limit-redis';
import { redisClient } from '@/config/redis';
import { logger } from '@/utils/logger';

/**
 * Creates a rate limiter with optional Redis store
 * @param windowMs - Time window in milliseconds
 * @param max - Maximum number of requests per window
 * @param message - Custom error message
 * @returns Configured rate limiter middleware
 */
export const createRateLimit = (windowMs: number, max: number, message?: string) => {
  const config: any = {
    windowMs,
    max,
    message: {
      error: {
        code: 'RATE_LIMITED',
        message: message || 'Too many requests. Please try again later.',
      },
    },
    standardHeaders: true, // Include rate limit info in headers
    legacyHeaders: false,  // Disable X-RateLimit-* headers
    
    // Custom key generator for better tracking
    keyGenerator: (req) => {
      return req.ip || 'unknown';
    },
    
    // Skip successful requests in some cases
    skipSuccessfulRequests: false,
    skipFailedRequests: false,
    
    // Custom handler for rate limit exceeded
    handler: (req, res) => {
      logger.warn('Rate limit exceeded', {
        ip: req.ip,
        userAgent: req.headers['user-agent'],
        path: req.path,
        method: req.method,
      });
      
      res.status(429).json({
        error: {
          code: 'RATE_LIMITED',
          message: message || 'Too many requests. Please try again later.',
          retryAfter: Math.ceil(windowMs / 1000),
        },
      });
    },
  };

  // Use Redis store if available for distributed rate limiting
  try {
    if (redisClient.isReady) {
      config.store = new RedisStore({
        sendCommand: (...args: string[]) => redisClient.sendCommand(args),
        prefix: 'rl:', // Rate limit prefix
      });
      logger.info('Rate limiter using Redis store');
    } else {
      logger.warn('Rate limiter using memory store (Redis not available)');
    }
  } catch (error: any) {
    logger.warn('Failed to setup Redis store for rate limiter', { error: error.message });
  }

  return rateLimit(config);
};

// Pre-configured rate limiters
export const generalRateLimit = createRateLimit(
  15 * 60 * 1000, // 15 minutes
  100,             // 100 requests
  'Too many requests from this IP'
);

export const authRateLimit = createRateLimit(
  15 * 60 * 1000, // 15 minutes  
  10,              // 10 requests
  'Too many authentication attempts'
);

export const uploadRateLimit = createRateLimit(
  60 * 1000,       // 1 minute
  5,               // 5 uploads
  'Too many upload attempts'
);

export const paymentRateLimit = createRateLimit(
  60 * 1000,       // 1 minute
  3,               // 3 payments
  'Too many payment attempts'
);
