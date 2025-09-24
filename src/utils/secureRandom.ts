import { randomBytes, randomInt } from 'crypto';

export class SecureRandom {
  // Generate cryptographically secure random string
  static generateToken(length = 32): string {
    return randomBytes(length).toString('hex');
  }
  
  // Generate secure random number in range
  static generateNumber(min: number, max: number): number {
    return randomInt(min, max + 1);
  }
  
  // Generate secure random ID for payments/sessions
  static generateId(): string {
    const timestamp = Date.now().toString(36);
    const random = randomBytes(8).toString('hex');
    return `${timestamp}_${random}`;
  }
  
  // Generate secure OTP
  static generateOTP(digits = 6): string {
    const max = Math.pow(10, digits) - 1;
    const min = Math.pow(10, digits - 1);
    return this.generateNumber(min, max).toString();
  }
}