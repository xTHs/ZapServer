import { encryptField } from './crypto';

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
  const { number, cvv, ...publicData } = cardData;
  
  // Extract last 4 digits before encryption
  const lastFourDigits = number.slice(-4);
  
  // Detect card brand
  const brand = detectCardBrand(number);
  
  // Encrypt sensitive data (number + cvv)
  const sensitiveData = JSON.stringify({ number, cvv });
  const encryptedData = encryptField(sensitiveData)!;
  
  return {
    encryptedData,
    lastFourDigits,
    brand,
    ...publicData
  };
};

export const detectCardBrand = (number: string): string => {
  const cleanNumber = number.replace(/\D/g, '');
  
  if (/^4/.test(cleanNumber)) return 'visa';
  if (/^5[1-5]/.test(cleanNumber)) return 'mastercard';
  if (/^3[47]/.test(cleanNumber)) return 'amex';
  if (/^6(?:011|5)/.test(cleanNumber)) return 'discover';
  if (/^(?:2131|1800|35\d{3})\d{11}$/.test(cleanNumber)) return 'jcb';
  
  return 'unknown';
};

export const maskCardNumber = (lastFour: string, brand: string): string => {
  return `**** **** **** ${lastFour}`;
};