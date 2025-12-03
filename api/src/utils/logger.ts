import pino from 'pino';

// Validate log level
const validateLogLevel = (level: string): string => {
  const validLevels = ['trace', 'debug', 'info', 'warn', 'error', 'fatal'];
  return validLevels.includes(level) ? level : 'info';
};

// Check if pino-pretty is available
const isPinoPrettyAvailable = () => {
  try {
    require.resolve('pino-pretty');
    return true;
  } catch {
    return false;
  }
};

// Create logger configuration
const createLoggerConfig = () => {
  const isDevelopment = process.env.NODE_ENV === 'development';
  const logLevel = validateLogLevel(process.env.LOG_LEVEL || 'info');

  const config: any = {
    level: logLevel,

    // Base configuration
    base: {
      pid: process.pid,
      hostname: process.env.HOSTNAME || 'unknown',
      service: 'zapserver-api',
      version: process.env.npm_package_version || '1.0.0',
    },

    // Timestamp configuration
    timestamp: pino.stdTimeFunctions.isoTime,

    // Redact sensitive information
    redact: {
      paths: [
        'req.headers.authorization',
        'req.headers.cookie',
        'password',
        'senha',
        'token',
        'secret',
        'key',
        'cvv',
        'cardNumber',
      ],
      censor: '[REDACTED]',
    },

    // Serializers for common objects
    serializers: {
      req: pino.stdSerializers.req,
      res: pino.stdSerializers.res,
      err: pino.stdSerializers.err,
    },
  };

  // Development transport (pretty printing) - only if available
  if (isDevelopment && isPinoPrettyAvailable()) {
    config.transport = {
      target: 'pino-pretty',
      options: {
        colorize: true,
        translateTime: 'SYS:standard',
        ignore: 'pid,hostname',
        singleLine: false,
      },
    };
  }

  return config;
};

// Create and export logger
export const logger = pino(createLoggerConfig());

// Helper functions for structured logging
export const logError = (message: string, error: Error, context?: object) => {
  logger.error(
    {
      err: error,
      ...context,
    },
    message
  );
};

export const logRequest = (req: any, res: any, responseTime?: number) => {
  logger.info(
    {
      req,
      res,
      responseTime,
    },
    'Request completed'
  );
};

export const logSecurity = (event: string, context: object) => {
  logger.warn(
    {
      securityEvent: event,
      ...context,
    },
    `Security event: ${event}`
  );
};

// Log startup information
logger.info(
  {
    nodeVersion: process.version,
    environment: process.env.NODE_ENV || 'development',
    logLevel: logger.level,
  },
  'Logger initialized'
);
