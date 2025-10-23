export const validateEnvVars = () => {
  const client = (process.env.DB_CLIENT || 'postgres').toLowerCase();

  // sempre obrigatórias
  const requiredAlways = [
    'JWT_ACCESS_SECRET',
    'JWT_REFRESH_SECRET',
    'FIELD_CRYPTO_KEY',
  ];

  const missing: string[] = [];

  for (const k of requiredAlways) {
    if (!process.env[k] || !process.env[k]!.trim()) missing.push(k);
  }

  // específicas por banco
  if (client === 'sqlite') {
    if (!process.env.DB_PATH || !process.env.DB_PATH!.trim()) missing.push('DB_PATH');
  } else {
    if (!process.env.DATABASE_URL || !process.env.DATABASE_URL!.trim()) missing.push('DATABASE_URL');
  }

  if (missing.length > 0) {
    throw new Error(`Missing required environment variables: ${missing.join(', ')}`);
  }

  // valida a chave de criptografia (base64 de 32 bytes)
  try {
    const key = Buffer.from(process.env.FIELD_CRYPTO_KEY!, 'base64');
    if (key.length !== 32) {
      throw new Error('FIELD_CRYPTO_KEY must be 32 bytes (256 bits)');
    }
  } catch {
    throw new Error('Invalid FIELD_CRYPTO_KEY format');
  }
};
