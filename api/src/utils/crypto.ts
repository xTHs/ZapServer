import { createCipheriv, createDecipheriv, randomBytes, createHash } from 'crypto';

const ALGORITHM = 'aes-256-cbc';
const KEY_SIZE = 32; // 256 bits
const IV_SIZE = 16; // 128 bits
const TAG_SIZE = 16; // 128 bits

// Validate key on startup
const validateKey = (): Buffer => {
  try {
    const keyEnv = process.env.FIELD_CRYPTO_KEY;
    if (!keyEnv) {
      throw new Error('FIELD_CRYPTO_KEY environment variable is required');
    }

    const key = Buffer.from(keyEnv, 'base64');
    if (key.length !== KEY_SIZE) {
      throw new Error(`Encryption key must be ${KEY_SIZE} bytes (${KEY_SIZE * 8} bits)`);
    }

    return key;
  } catch (error: any) {
    console.error('Crypto key validation failed:', error.message);
    process.exit(1);
  }
};

const KEY = validateKey();

export interface EncryptedData {
  ciphertext: string;
  iv: string;
  tag: string;
}

export const encrypt = (value: string): EncryptedData => {
  try {
    if (!value || value.length === 0) {
      throw new Error('Cannot encrypt empty value');
    }

    const iv = randomBytes(IV_SIZE);
    const cipher = createCipheriv(ALGORITHM, KEY, iv);

    let ciphertext = cipher.update(value, 'utf8', 'hex');
    ciphertext += cipher.final('hex');

    const tag = createHash('sha256')
      .update(ciphertext + iv.toString('hex'))
      .digest('hex')
      .substring(0, 32);

    return {
      ciphertext,
      iv: iv.toString('hex'),
      tag,
    };
  } catch (error: any) {
    throw new Error(`Encryption failed: ${error.message}`);
  }
};

export const decrypt = (ciphertext: string, iv: string, tag: string): string => {
  try {
    if (!ciphertext || !iv || !tag) {
      throw new Error('Missing required decryption parameters');
    }

    // Validate hex format
    if (!/^[0-9a-fA-F]+$/.test(ciphertext) || !/^[0-9a-fA-F]+$/.test(iv)) {
      throw new Error('Invalid hex format in encrypted data');
    }

    const expectedTag = createHash('sha256')
      .update(ciphertext + iv)
      .digest('hex')
      .substring(0, 32);
    
    if (tag !== expectedTag) {
      throw new Error('Data integrity check failed');
    }

    const decipher = createDecipheriv(ALGORITHM, KEY, Buffer.from(iv, 'hex'));
    let decrypted = decipher.update(ciphertext, 'hex', 'utf8');
    decrypted += decipher.final('utf8');

    return decrypted;
  } catch (error: any) {
    throw new Error(`Decryption failed: ${error.message}`);
  }
};

export const encryptField = (value: string | null): string | null => {
  if (!value) return null;
  const encrypted = encrypt(value);
  return JSON.stringify(encrypted);
};

export const decryptField = (encryptedValue: string | null): string | null => {
  if (!encryptedValue) return null;
  try {
    const parsed = JSON.parse(encryptedValue);
    if (!parsed.ciphertext || !parsed.iv || !parsed.tag) {
      throw new Error('Invalid encrypted field format');
    }
    return decrypt(parsed.ciphertext, parsed.iv, parsed.tag);
  } catch (error: any) {
    console.warn('Failed to decrypt field:', error.message);
    return null;
  }
};
