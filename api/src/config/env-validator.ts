import { logger } from '@/utils/logger';

interface EnvValidationRule {
  key: string;
  required: boolean;
  dangerousValues?: string[];
  description: string;
}

const ENV_RULES: EnvValidationRule[] = [
  {
    key: 'JWT_ACCESS_SECRET',
    required: true,
    dangerousValues: [
      'zapserver-super-secure-access-secret-key-min-32-chars-2024',
      'your-secret-key',
      'change-me',
      'secret',
    ],
    description: 'JWT Access Token Secret',
  },
  {
    key: 'JWT_REFRESH_SECRET',
    required: true,
    dangerousValues: [
      'zapserver-super-secure-refresh-secret-key-min-32-chars-2024',
      'your-secret-key',
      'change-me',
      'secret',
    ],
    description: 'JWT Refresh Token Secret',
  },
  {
    key: 'ENCRYPTION_KEY',
    required: true,
    dangerousValues: ['zapserver-encryption-key-2024-super-secure', 'your-encryption-key'],
    description: 'AES-256-GCM Encryption Key',
  },
  {
    key: 'CSRF_SECRET',
    required: true,
    dangerousValues: ['zapserver-csrf-secret-2024', 'csrf-secret'],
    description: 'CSRF Token Secret',
  },
  {
    key: 'DATABASE_URL',
    required: false,
    description: 'PostgreSQL Database URL',
  },
  {
    key: 'REDIS_URL',
    required: false,
    description: 'Redis Connection URL',
  },
  {
    key: 'STRIPE_SECRET_KEY',
    required: false,
    dangerousValues: ['sk_test_your_stripe_secret_key', 'your-stripe-key'],
    description: 'Stripe Secret Key',
  },
  {
    key: 'STRIPE_WEBHOOK_SECRET',
    required: false,
    dangerousValues: ['whsec_your_webhook_secret', 'your-webhook-secret'],
    description: 'Stripe Webhook Secret',
  },
  {
    key: 'MERCADOPAGO_ACCESS_TOKEN',
    required: false,
    dangerousValues: ['your_mercadopago_access_token', 'mercadopago-token'],
    description: 'MercadoPago Access Token',
  },
  {
    key: 'MERCADOPAGO_WEBHOOK_SECRET',
    required: false,
    dangerousValues: ['your_mercadopago_webhook_secret', 'webhook-secret'],
    description: 'MercadoPago Webhook Secret',
  },
];

export class EnvValidationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'EnvValidationError';
  }
}

export function validateEnvironment(): void {
  const errors: string[] = [];
  const warnings: string[] = [];

  // Check NODE_ENV
  const nodeEnv = process.env.NODE_ENV || 'development';
  const isProduction = nodeEnv === 'production';

  logger.info('Validating environment variables', { nodeEnv });

  for (const rule of ENV_RULES) {
    const value = process.env[rule.key];

    // Check if required variable is missing
    if (rule.required && !value) {
      errors.push(`Missing required environment variable: ${rule.key} (${rule.description})`);
      continue;
    }

    // Skip validation if variable is not set and not required
    if (!value) {
      continue;
    }

    // Check for dangerous/example values
    if (rule.dangerousValues) {
      const isDangerous = rule.dangerousValues.some((dangerous) =>
        value.toLowerCase().includes(dangerous.toLowerCase())
      );

      if (isDangerous) {
        const message = `Dangerous/example value detected for ${rule.key}. Please use a secure value in production!`;

        if (isProduction) {
          errors.push(message);
        } else {
          warnings.push(message);
        }
      }
    }

    // Validate minimum length for secrets
    if (rule.key.includes('SECRET') || rule.key.includes('KEY')) {
      if (value.length < 32) {
        const message = `${rule.key} should be at least 32 characters long for security`;

        if (isProduction) {
          errors.push(message);
        } else {
          warnings.push(message);
        }
      }
    }
  }

  // Log warnings
  if (warnings.length > 0) {
    logger.warn('Environment validation warnings:', { warnings });
  }

  // Throw error if any critical issues found
  if (errors.length > 0) {
    logger.error('Environment validation failed:', { errors });
    throw new EnvValidationError(
      `Environment validation failed:\n${errors.map((e) => `  - ${e}`).join('\n')}`
    );
  }

  logger.info('Environment validation passed', {
    validated: ENV_RULES.length,
    warnings: warnings.length,
  });
}
