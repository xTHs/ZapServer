export const validateEnvVars = () => {
  try {
    const required = [
      'DATABASE_URL',
      'REDIS_URL',
      'JWT_ACCESS_SECRET',
      'JWT_REFRESH_SECRET',
      'FIELD_CRYPTO_KEY',
    ];

    const missing = required.filter((key) => !process.env[key]);

    if (missing.length > 0) {
      throw new Error(`Missing required environment variables: ${missing.join(', ')}`);
    }

    // Validate JWT secrets length
    if (process.env.JWT_ACCESS_SECRET!.length < 32) {
      throw new Error('JWT_ACCESS_SECRET must be at least 32 characters');
    }
    
    if (process.env.JWT_REFRESH_SECRET!.length < 32) {
      throw new Error('JWT_REFRESH_SECRET must be at least 32 characters');
    }

    // Validate crypto key
    try {
      const key = Buffer.from(process.env.FIELD_CRYPTO_KEY!, 'base64');
      if (key.length !== 32) {
        throw new Error('FIELD_CRYPTO_KEY must be 32 bytes (256 bits)');
      }
    } catch (keyError) {
      throw new Error('Invalid FIELD_CRYPTO_KEY format - must be base64 encoded 32 bytes');
    }

    // Validate URLs
    try {
      new URL(process.env.DATABASE_URL!);
    } catch (urlError) {
      throw new Error('Invalid DATABASE_URL format');
    }

    console.log('✅ Environment variables validated successfully');
  } catch (error: any) {
    console.error('❌ Environment validation failed:', error.message);
    throw error;
  }
};

export const sanitizeInput = (input: string, maxLength = 1000): string => {
  if (typeof input !== 'string') return '';
  return input.trim().substring(0, maxLength);
};

export const validateEmail = (email: string): boolean => {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
};

export const validatePhone = (phone: string): boolean => {
  const phoneRegex = /^\+?[1-9]\d{1,14}$/;
  return phoneRegex.test(phone.replace(/\D/g, ''));
};
