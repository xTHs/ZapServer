import { randomBytes } from 'crypto';
import { encrypt, decrypt } from './crypto';

// Key rotation utilities for enhanced security
export class KeyRotationManager {
  private static readonly KEY_VERSION_PREFIX = 'v1:';
  
  static generateNewKey(): string {
    return randomBytes(32).toString('base64');
  }
  
  static encryptWithVersion(value: string): string {
    const encrypted = encrypt(value);
    const versionedData = {
      version: 1,
      ...encrypted
    };
    return this.KEY_VERSION_PREFIX + JSON.stringify(versionedData);
  }
  
  static decryptWithVersion(encryptedValue: string): string {
    if (encryptedValue.startsWith(this.KEY_VERSION_PREFIX)) {
      const data = JSON.parse(encryptedValue.substring(this.KEY_VERSION_PREFIX.length));
      return decrypt(data.ciphertext, data.iv, data.tag);
    }
    
    // Fallback for old format (migration support)
    const { ciphertext, iv, tag } = JSON.parse(encryptedValue);
    return decrypt(ciphertext, iv, tag);
  }
  
  static isVersioned(encryptedValue: string): boolean {
    return encryptedValue.startsWith(this.KEY_VERSION_PREFIX);
  }
}