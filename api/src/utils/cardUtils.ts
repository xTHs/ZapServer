import { encryptField } from './crypto';
import { logger } from './logger';

class CardUtilsError extends Error {
  constructor(message: string, public code: string) {
    super(message);
    this.name = 'CardUtilsError';
  }
}

export interface CardData {
  number: string;
  holderName: string;
  expiryMonth: string;
  expiryYear: string;
  cvv: string;
}

export interface EncryptedCardData {
  encryptedData: string;
  lastFourDigits: string;
  brand: string;
  holderName: string;
  expiryMonth: string;
  expiryYear: string;
}

export const encryptCardData = (cardData: CardData): EncryptedCardData => {
  try {
    // Validate input
    if (!cardData || typeof cardData !== 'object') {
      throw new CardUtilsError('Card data is required', 'MISSING_CARD_DATA');
    }

    const { number, cvv, holderName, expiryMonth, expiryYear } = cardData;

    // Validate required fields
    if (!number || !cvv || !holderName || !expiryMonth || !expiryYear) {
      throw new CardUtilsError('All card fields are required', 'INCOMPLETE_CARD_DATA');
    }

    // Validate card number
    const cleanNumber = number.replace(/\D/g, '');
    if (cleanNumber.length < 13 || cleanNumber.length > 19) {
      throw new CardUtilsError('Invalid card number length', 'INVALID_CARD_NUMBER');
    }

    // Validate CVV
    const cleanCvv = cvv.replace(/\D/g, '');
    if (cleanCvv.length < 3 || cleanCvv.length > 4) {
      throw new CardUtilsError('Invalid CVV length', 'INVALID_CVV');
    }

    // Validate expiry
    const month = parseInt(expiryMonth);
    const year = parseInt(expiryYear);
    if (month < 1 || month > 12 || year < new Date().getFullYear()) {
      throw new CardUtilsError('Invalid expiry date', 'INVALID_EXPIRY');
    }

    // Extract last 4 digits before encryption
    const lastFourDigits = cleanNumber.slice(-4);

    // Detect card brand
    const brand = detectCardBrand(cleanNumber);
    if (brand === 'unknown') {
      throw new CardUtilsError('Unsupported card brand', 'UNSUPPORTED_CARD');
    }

    // Encrypt sensitive data (number + cvv)
    const sensitiveData = JSON.stringify({ number: cleanNumber, cvv: cleanCvv });
    const encryptedData = encryptField(sensitiveData);
    
    if (!encryptedData) {
      throw new CardUtilsError('Failed to encrypt card data', 'ENCRYPTION_FAILED');
    }

    return {
      encryptedData,
      lastFourDigits,
      brand,
      holderName: holderName.trim(),
      expiryMonth,
      expiryYear,
    };
  } catch (error: any) {
    logger.error('Card encryption failed', { error: error.message });
    throw error instanceof CardUtilsError ? error : new CardUtilsError('Card processing failed', 'PROCESSING_ERROR');
  }
};

export const detectCardBrand = (number: string): string => {
  try {
    if (!number || typeof number !== 'string') {
      return 'unknown';
    }

    const cleanNumber = number.replace(/\D/g, '');
    
    if (cleanNumber.length < 13) {
      return 'unknown';
    }

    // More comprehensive brand detection
    if (/^4/.test(cleanNumber)) return 'visa';
    if (/^5[1-5]/.test(cleanNumber) || /^2[2-7]/.test(cleanNumber)) return 'mastercard';
    if (/^3[47]/.test(cleanNumber)) return 'amex';
    if (/^6(?:011|5)/.test(cleanNumber)) return 'discover';
    if (/^(?:2131|1800|35)/.test(cleanNumber)) return 'jcb';
    if (/^30[0-5]/.test(cleanNumber) || /^36/.test(cleanNumber) || /^38/.test(cleanNumber)) return 'diners';

    return 'unknown';
  } catch (error) {
    return 'unknown';
  }
};

export const maskCardNumber = (lastFour: string, brand: string): string => {
  try {
    if (!lastFour || typeof lastFour !== 'string' || lastFour.length !== 4) {
      return '**** **** **** ****';
    }

    // Different masking patterns for different brands
    switch (brand) {
      case 'amex':
        return `**** ****** *${lastFour.substring(0, 1)}${lastFour.substring(1)}`;
      default:
        return `**** **** **** ${lastFour}`;
    }
  } catch (error) {
    return '**** **** **** ****';
  }
};

export const validateCardNumber = (number: string): boolean => {
  try {
    if (!number || typeof number !== 'string') return false;
    
    const cleanNumber = number.replace(/\D/g, '');
    if (cleanNumber.length < 13 || cleanNumber.length > 19) return false;

    // Luhn algorithm validation
    let sum = 0;
    let isEven = false;
    
    for (let i = cleanNumber.length - 1; i >= 0; i--) {
      let digit = parseInt(cleanNumber.charAt(i));
      
      if (isEven) {
        digit *= 2;
        if (digit > 9) {
          digit -= 9;
        }
      }
      
      sum += digit;
      isEven = !isEven;
    }
    
    return sum % 10 === 0;
  } catch (error) {
    return false;
  }
};
