import 'reflect-metadata';
import 'dotenv/config';
import { validateEnvVars } from '@/utils/validation';

// Validate environment variables on startup
validateEnvVars();
import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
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
import { specs } from '@/docs/swagger';
import routes from '@/routes';

const app = express();
const server = createServer(app);
const io = new Server(server, {
  cors: {
    origin: process.env.CORS_ORIGINS?.split(',') || ['http://localhost:3000'],
    credentials: true
  }
});

// Middlewares
app.use(helmet());
app.use(cors({
  origin: process.env.CORS_ORIGINS?.split(',') || ['http://localhost:3000'],
  credentials: true
}));
app.use(express.json({ limit: '10mb' }));
app.use(requestId);
app.use(pinoHttp({ logger }));
app.use(generalRateLimit);

// Security middlewares
import { auditLog, sanitizeInput } from '@/middlewares/security';
app.use(auditLog);
app.use(sanitizeInput);

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// API Documentation
app.use('/docs', swaggerUi.serve, swaggerUi.setup(specs));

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
      message: 'Endpoint não encontrado'
    }
  });
});

const PORT = process.env.PORT || 3000;

async function bootstrap() {
  try {
    // Initialize database
    await AppDataSource.initialize();
    logger.info('Database connected');

    // Initialize Redis
    await connectRedis();

    // Start server
    server.listen(PORT, () => {
      logger.info(`Server running on port ${PORT}`);
      logger.info(`API Documentation: http://localhost:${PORT}/docs`);
    });
  } catch (error) {
    logger.error('Failed to start server:', error);
    process.exit(1);
  }
}

bootstrap();