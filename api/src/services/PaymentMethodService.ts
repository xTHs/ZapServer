import { AppDataSource } from '@/config/database';
import { PaymentMethod } from '@/models/entities/PaymentMethod';
import { encryptField, decryptField } from '@/utils/crypto';
import { encryptCardData, CardData } from '@/utils/cardUtils';
import { logger } from '@/utils/logger';

class PaymentMethodError extends Error {
  constructor(
    message: string,
    public code: string
  ) {
    super(message);
    this.name = 'PaymentMethodError';
  }
}

export class PaymentMethodService {
  private paymentMethodRepository = AppDataSource.getRepository(PaymentMethod);

  async addCreditCard(userId: number, cardData: CardData) {
    try {
      if (!userId || !cardData) {
        throw new PaymentMethodError('User ID and card data are required', 'INVALID_INPUT');
      }

      // Validate card data
      if (
        !cardData.number ||
        !cardData.holderName ||
        !cardData.expiryMonth ||
        !cardData.expiryYear
      ) {
        throw new PaymentMethodError('Incomplete card data', 'INCOMPLETE_DATA');
      }

      const encryptedCard = encryptCardData(cardData);

      const paymentMethod = this.paymentMethodRepository.create({
        usuarioId: userId,
        tipo: 'credit_card',
        dadosEncrypted: encryptedCard.encryptedData,
        lastFourDigits: encryptedCard.lastFourDigits,
        cardBrand: encryptedCard.brand,
        holderName: encryptedCard.holderName,
        expiryMonth: encryptedCard.expiryMonth,
        expiryYear: encryptedCard.expiryYear,
      });

      const saved = await this.paymentMethodRepository.save(paymentMethod);
      logger.info('Credit card added successfully', { userId, paymentMethodId: saved.id });
      return saved;
    } catch (error: any) {
      logger.error('Failed to add credit card', { error: error.message, userId });
      throw error instanceof PaymentMethodError
        ? error
        : new PaymentMethodError('Failed to add credit card', 'ADD_CARD_ERROR');
    }
  }

  async addPixKey(userId: number, pixKey: string, pixType: 'cpf' | 'email' | 'phone' | 'random') {
    try {
      if (!userId || !pixKey || !pixType) {
        throw new PaymentMethodError('User ID, PIX key and type are required', 'INVALID_INPUT');
      }

      // Validate PIX key format
      if (!this.validatePixKey(pixKey, pixType)) {
        throw new PaymentMethodError('Invalid PIX key format', 'INVALID_PIX_KEY');
      }

      const encryptedData = encryptField(JSON.stringify({ pixKey, pixType }));
      if (!encryptedData) {
        throw new PaymentMethodError('Failed to encrypt PIX data', 'ENCRYPTION_ERROR');
      }

      const paymentMethod = this.paymentMethodRepository.create({
        usuarioId: userId,
        tipo: 'pix',
        dadosEncrypted: encryptedData,
      });

      const saved = await this.paymentMethodRepository.save(paymentMethod);
      logger.info('PIX key added successfully', { userId, paymentMethodId: saved.id, pixType });
      return saved;
    } catch (error: any) {
      logger.error('Failed to add PIX key', { error: error.message, userId, pixType });
      throw error instanceof PaymentMethodError
        ? error
        : new PaymentMethodError('Failed to add PIX key', 'ADD_PIX_ERROR');
    }
  }

  async getUserPaymentMethods(userId: number) {
    try {
      if (!userId) {
        throw new PaymentMethodError('User ID is required', 'INVALID_INPUT');
      }

      const methods = await this.paymentMethodRepository.find({
        where: { usuarioId: userId, ativo: true },
        order: { createdAt: 'DESC' },
      });

      return methods.map((method) => this.sanitizePaymentMethod(method));
    } catch (error: any) {
      logger.error('Failed to get user payment methods', { error: error.message, userId });
      throw error instanceof PaymentMethodError
        ? error
        : new PaymentMethodError('Failed to retrieve payment methods', 'GET_METHODS_ERROR');
    }
  }

  async getPaymentMethodById(id: number, userId: number) {
    try {
      if (!id || !userId) {
        throw new PaymentMethodError('Payment method ID and user ID are required', 'INVALID_INPUT');
      }

      const method = await this.paymentMethodRepository.findOne({
        where: { id, usuarioId: userId, ativo: true },
      });

      if (!method) {
        throw new PaymentMethodError('Payment method not found', 'NOT_FOUND');
      }

      return this.sanitizePaymentMethod(method);
    } catch (error: any) {
      logger.error('Failed to get payment method by ID', { error: error.message, id, userId });
      throw error instanceof PaymentMethodError
        ? error
        : new PaymentMethodError('Failed to retrieve payment method', 'GET_METHOD_ERROR');
    }
  }

  async deletePaymentMethod(id: number, userId: number) {
    try {
      if (!id || !userId) {
        throw new PaymentMethodError('Payment method ID and user ID are required', 'INVALID_INPUT');
      }

      const method = await this.paymentMethodRepository.findOne({
        where: { id, usuarioId: userId },
      });

      if (!method) {
        throw new PaymentMethodError('Payment method not found', 'NOT_FOUND');
      }

      await this.paymentMethodRepository.update(id, { ativo: false });
      logger.info('Payment method deleted successfully', { id, userId });
    } catch (error: any) {
      logger.error('Failed to delete payment method', { error: error.message, id, userId });
      throw error instanceof PaymentMethodError
        ? error
        : new PaymentMethodError('Failed to delete payment method', 'DELETE_ERROR');
    }
  }

  // For internal use only (payment processing)
  async getDecryptedPaymentMethod(id: number, userId: number) {
    try {
      if (!id || !userId) {
        throw new PaymentMethodError('Payment method ID and user ID are required', 'INVALID_INPUT');
      }

      const method = await this.paymentMethodRepository.findOne({
        where: { id, usuarioId: userId, ativo: true },
      });

      if (!method) {
        throw new PaymentMethodError('Payment method not found', 'NOT_FOUND');
      }

      const decryptedData = decryptField(method.dadosEncrypted);
      if (!decryptedData) {
        throw new PaymentMethodError('Failed to decrypt payment data', 'DECRYPTION_ERROR');
      }

      let parsedData;
      try {
        parsedData = JSON.parse(decryptedData);
      } catch (parseError) {
        throw new PaymentMethodError('Invalid encrypted data format', 'INVALID_DATA_FORMAT');
      }

      return {
        ...method,
        decryptedData: parsedData,
      };
    } catch (error: any) {
      logger.error('Failed to get decrypted payment method', { error: error.message, id, userId });
      throw error instanceof PaymentMethodError
        ? error
        : new PaymentMethodError('Failed to decrypt payment method', 'DECRYPT_ERROR');
    }
  }

  private sanitizePaymentMethod(method: PaymentMethod) {
    const { dadosEncrypted, ...sanitized } = method;

    // Add masked display for cards
    if (method.tipo === 'credit_card' && method.lastFourDigits) {
      return {
        ...sanitized,
        displayNumber: `**** **** **** ${method.lastFourDigits}`,
        isExpired: this.isCardExpired(method.expiryMonth!, method.expiryYear!),
      };
    }

    return sanitized;
  }

  private validatePixKey(pixKey: string, pixType: string): boolean {
    switch (pixType) {
      case 'cpf':
        return /^\d{11}$/.test(pixKey.replace(/\D/g, ''));
      case 'email':
        return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(pixKey);
      case 'phone':
        return /^\+?\d{10,15}$/.test(pixKey.replace(/\D/g, ''));
      case 'random':
        return /^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/i.test(pixKey);
      default:
        return false;
    }
  }

  private isCardExpired(month: string, year: string): boolean {
    try {
      const now = new Date();
      const expiry = new Date(parseInt(year), parseInt(month) - 1);
      return expiry < now;
    } catch (error) {
      return true; // Assume expired if can't parse
    }
  }
}
