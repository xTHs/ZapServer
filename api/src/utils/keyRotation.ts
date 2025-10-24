import { randomBytes } from 'crypto';
import { encrypt, decrypt } from './crypto';
import { logger } from './logger';

class KeyRotationError extends Error {
  constructor(
    message: string,
    public code: string
  ) {
    super(message);
    this.name = 'KeyRotationError';
  }
}

// Key rotation utilities for enhanced security
export class KeyRotationManager {
  private static readonly KEY_VERSION_PREFIX = 'v1:';

  static generateNewKey(): string {
    try {
      const key = randomBytes(32).toString('base64');
      if (key.length === 0) {
        throw new KeyRotationError('Failed to generate key', 'GENERATION_FAILED');
      }
      return key;
    } catch (error: any) {
      logger.error('Key generation failed', { error: error.message });
      throw new KeyRotationError('Key generation failed', 'GENERATION_ERROR');
    }
  }

  static encryptWithVersion(value: string): string {
    try {
      if (!value || typeof value !== 'string') {
        throw new KeyRotationError('Value must be a non-empty string', 'INVALID_VALUE');
      }

      const encrypted = encrypt(value);
      const versionedData = {
        version: 1,
        ...encrypted,
      };

      const result = this.KEY_VERSION_PREFIX + JSON.stringify(versionedData);
      return result;
    } catch (error: any) {
      logger.error('Versioned encryption failed', { error: error.message });
      throw error instanceof KeyRotationError
        ? error
        : new KeyRotationError('Encryption failed', 'ENCRYPTION_ERROR');
    }
  }

  static decryptWithVersion(encryptedValue: string): string {
    try {
      if (!encryptedValue || typeof encryptedValue !== 'string') {
        throw new KeyRotationError(
          'Encrypted value must be a non-empty string',
          'INVALID_ENCRYPTED_VALUE'
        );
      }

      if (encryptedValue.startsWith(this.KEY_VERSION_PREFIX)) {
        try {
          const jsonData = encryptedValue.substring(this.KEY_VERSION_PREFIX.length);
          const data = JSON.parse(jsonData);

          if (!data.ciphertext || !data.iv || !data.tag) {
            throw new KeyRotationError('Invalid versioned data format', 'INVALID_FORMAT');
          }

          return decrypt(data.ciphertext, data.iv, data.tag);
        } catch (parseError) {
          throw new KeyRotationError('Failed to parse versioned data', 'PARSE_ERROR');
        }
      }

      // Fallback for old format (migration support)
      try {
        const data = JSON.parse(encryptedValue);
        if (!data.ciphertext || !data.iv || !data.tag) {
          throw new KeyRotationError('Invalid legacy data format', 'INVALID_LEGACY_FORMAT');
        }
        return decrypt(data.ciphertext, data.iv, data.tag);
      } catch (legacyError) {
        throw new KeyRotationError('Failed to decrypt legacy format', 'LEGACY_DECRYPT_ERROR');
      }
    } catch (error: any) {
      logger.error('Versioned decryption failed', { error: error.message });
      throw error instanceof KeyRotationError
        ? error
        : new KeyRotationError('Decryption failed', 'DECRYPTION_ERROR');
    }
  }

  static isVersioned(encryptedValue: string): boolean {
    try {
      return (
        typeof encryptedValue === 'string' && encryptedValue.startsWith(this.KEY_VERSION_PREFIX)
      );
    } catch (error) {
      return false;
    }
  }
}
