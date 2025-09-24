import { createCipher, createDecipher, randomBytes, timingSafeEqual, createHash } from 'crypto';

const ALGORITHM = 'aes-256-gcm';
const KEY_SIZE = 32; // 256 bits
const IV_SIZE = 16; // 128 bits
const TAG_SIZE = 16; // 128 bits

// Validate key on startup
const validateKey = () => {
  const keyEnv = process.env.FIELD_CRYPTO_KEY;
  if (!keyEnv) {
    throw new Error('FIELD_CRYPTO_KEY environment variable is required');
  }
  
  const key = Buffer.from(keyEnv, 'base64');
  if (key.length !== KEY_SIZE) {
    throw new Error(`Encryption key must be ${KEY_SIZE} bytes (${KEY_SIZE * 8} bits)`);
  }
  
  return key;
};

const KEY = validateKey();

export interface EncryptedData {
  ciphertext: string;
  iv: string;
  tag: string;
}

export const encrypt = (value: string): EncryptedData => {
  if (!value || value.length === 0) {
    throw new Error('Cannot encrypt empty value');
  }
  
  const iv = randomBytes(IV_SIZE);
  const cipher = createCipher(ALGORITHM, KEY);
  
  let ciphertext = cipher.update(value, 'utf8', 'hex');
  ciphertext += cipher.final('hex');
  
  // Generate hash as tag for integrity
  const tag = createHash('sha256').update(ciphertext + iv.toString('hex')).digest('hex').substring(0, 32);
  
  return {
    ciphertext,
    iv: iv.toString('hex'),
    tag
  };
};

export const decrypt = (ciphertext: string, iv: string, tag: string): string => {
  if (!ciphertext || !iv || !tag) {
    throw new Error('Missing required decryption parameters');
  }
  
  // Verify integrity
  const expectedTag = createHash('sha256').update(ciphertext + iv).digest('hex').substring(0, 32);
  if (tag !== expectedTag) {
    throw new Error('Data integrity check failed');
  }
  
  try {
    const decipher = createDecipher(ALGORITHM, KEY);
    
    let decrypted = decipher.update(ciphertext, 'hex', 'utf8');
    decrypted += decipher.final('utf8');
    
    return decrypted;
  } catch (error) {
    throw new Error('Decryption failed: invalid data or corrupted');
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
    const { ciphertext, iv, tag } = JSON.parse(encryptedValue);
    return decrypt(ciphertext, iv, tag);
  } catch {
    return null;
  }
};