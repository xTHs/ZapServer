import 'reflect-metadata';
import 'dotenv/config';
import { validateEnvVars } from '@/utils/validation';
import { validateEnvironment } from '@/config/env-validator';

// Validate environment variables on startup
try {
  validateEnvVars();
  validateEnvironment(); // Additional security validation
} catch (error) {
  console.error('Environment validation failed:', error);
  process.exit(1);
}
import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import session from 'express-session';
import { createServer } from 'http';
import { Server } from 'socket.io';
import swaggerUi from 'swagger-ui-express';
import pinoHttp from 'pino-http';

import { AppDataSource } from '@/config/database';
import { connectRedis } from '@/config/redis';
import { logger } from '@/utils/logger';
import { requestId } from '@/middlewares/requestId';
import { errorHandler } from '@/middlewares/error';
import { generalRateLimit } from '@/middlewares/rateLimit';
import { ChatHandler } from '@/ws/ChatHandler';
import { completeSpecs } from '@/docs/swagger-complete';
import routes from '@/routes';

const app = express();
const server = createServer(app);
// Validate CORS origins
const validateCorsOrigins = (origins: string): string[] => {
  const allowedPatterns = [
    /^https?:\/\/localhost(:\d+)?$/,
    /^https?:\/\/127\.0\.0\.1(:\d+)?$/,
    /^https?:\/\/[\w-]+\.vercel\.app$/,
  ];

  return origins.split(',').filter((origin) => {
    const trimmed = origin.trim();
    return allowedPatterns.some((pattern) => pattern.test(trimmed));
  });
};

const corsOrigins = process.env.CORS_ORIGINS
  ? validateCorsOrigins(process.env.CORS_ORIGINS)
  : ['http://localhost:9234', 'http://localhost:9567'];

const io = new Server(server, {
  cors: {
    origin: process.env.NODE_ENV === 'production' ? corsOrigins : '*',
    credentials: process.env.NODE_ENV === 'production',
  },
});

// Middlewares
app.use(
  helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        styleSrc: ["'self'", "'unsafe-inline'"],
        scriptSrc: ["'self'"],
        imgSrc: ["'self'", 'data:', 'https:'],
      },
    },
  })
);

app.use(
  cors({
    origin: process.env.NODE_ENV === 'production' ? corsOrigins : '*',
    credentials: process.env.NODE_ENV === 'production',
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'x-csrf-token'],
  })
);

// Session middleware for CSRF protection
app.use(
  session({
    secret: process.env.SESSION_SECRET || 'fallback-secret-change-in-production',
    resave: false,
    saveUninitialized: false,
    cookie: {
      secure: process.env.NODE_ENV === 'production',
      httpOnly: true,
      sameSite: 'lax',
      maxAge: 24 * 60 * 60 * 1000, // 24 hours
    },
  })
);

app.use(express.json({ limit: '10mb' }));
app.use(requestId);
app.use(pinoHttp({ logger }));

// Security middlewares
import { auditLog, sanitizeInput, generateCsrfToken } from '@/middlewares/security';
app.use(auditLog);
app.use(sanitizeInput);
app.use(generateCsrfToken);

// Health check (no rate limit)
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Apply rate limit only to API routes
app.use('/api/v1', generalRateLimit);

// API Documentation
app.use('/docs', swaggerUi.serve, swaggerUi.setup(completeSpecs));

// API Routes
app.use('/api/v1', routes);

// WebSocket
new ChatHandler(io);

// Error handling
app.use(errorHandler);

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({
    error: {
      code: 'RESOURCE_NOT_FOUND',
      message: 'Endpoint não encontrado',
    },
  });
});

const PORT = process.env.PORT || 8847;

async function bootstrap() {
  try {
    // Initialize database
    console.log('Connecting to database...');
    await AppDataSource.initialize();
    console.log('Database connected successfully');

    // Seed database with sample data
    const { seedDatabase } = await import('@/utils/seeder');
    await seedDatabase();

    // Initialize Redis (optional for development)
    try {
      await connectRedis();
      console.log('Redis connected successfully');
    } catch (redisError) {
      console.warn('Redis connection failed, continuing without Redis:', redisError);
    }

    // Start server
    server.listen(PORT, () => {
      console.log(`Server running on port ${PORT}`);
      console.log(`API Documentation: http://localhost:${PORT}/docs`);
      console.log(`Health check: http://localhost:${PORT}/health`);
    });
  } catch (error) {
    console.error('Failed to start server:', error);
    if (error instanceof Error) {
      console.error('Error details:', error.message);
      console.error('Stack trace:', error.stack);
    }
    process.exit(1);
  }
}

bootstrap();
