export const validateEnvVars = () => {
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

  // Validate crypto key
  try {
    const key = Buffer.from(process.env.FIELD_CRYPTO_KEY!, 'base64');
    if (key.length !== 32) {
      throw new Error('FIELD_CRYPTO_KEY must be 32 bytes (256 bits)');
    }
  } catch (error) {
    throw new Error('Invalid FIELD_CRYPTO_KEY format');
  }
};
