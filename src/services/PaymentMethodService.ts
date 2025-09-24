import { AppDataSource } from '@/config/database';
import { PaymentMethod } from '@/models/entities/PaymentMethod';
import { encryptField, decryptField } from '@/utils/crypto';
import { encryptCardData, CardData } from '@/utils/cardUtils';

export class PaymentMethodService {
  private paymentMethodRepository = AppDataSource.getRepository(PaymentMethod);

  async addCreditCard(userId: number, cardData: CardData) {
    const encryptedCard = encryptCardData(cardData);
    
    const paymentMethod = this.paymentMethodRepository.create({
      usuarioId: userId,
      tipo: 'credit_card',
      dadosEncrypted: encryptedCard.encryptedData,
      lastFourDigits: encryptedCard.lastFourDigits,
      cardBrand: encryptedCard.brand,
      holderName: encryptedCard.holderName,
      expiryMonth: encryptedCard.expiryMonth,
      expiryYear: encryptedCard.expiryYear
    });

    return this.paymentMethodRepository.save(paymentMethod);
  }

  async addPixKey(userId: number, pixKey: string, pixType: 'cpf' | 'email' | 'phone' | 'random') {
    const encryptedData = encryptField(JSON.stringify({ pixKey, pixType }))!;
    
    const paymentMethod = this.paymentMethodRepository.create({
      usuarioId: userId,
      tipo: 'pix',
      dadosEncrypted: encryptedData
    });

    return this.paymentMethodRepository.save(paymentMethod);
  }

  async getUserPaymentMethods(userId: number) {
    const methods = await this.paymentMethodRepository.find({
      where: { usuarioId: userId, ativo: true },
      order: { createdAt: 'DESC' }
    });

    return methods.map(method => this.sanitizePaymentMethod(method));
  }

  async getPaymentMethodById(id: number, userId: number) {
    const method = await this.paymentMethodRepository.findOne({
      where: { id, usuarioId: userId, ativo: true }
    });

    if (!method) {
      throw new Error('Método de pagamento não encontrado');
    }

    return this.sanitizePaymentMethod(method);
  }

  async deletePaymentMethod(id: number, userId: number) {
    const method = await this.paymentMethodRepository.findOne({
      where: { id, usuarioId: userId }
    });

    if (!method) {
      throw new Error('Método de pagamento não encontrado');
    }

    await this.paymentMethodRepository.update(id, { ativo: false });
  }

  // For internal use only (payment processing)
  async getDecryptedPaymentMethod(id: number, userId: number) {
    const method = await this.paymentMethodRepository.findOne({
      where: { id, usuarioId: userId, ativo: true }
    });

    if (!method) {
      throw new Error('Método de pagamento não encontrado');
    }

    const decryptedData = decryptField(method.dadosEncrypted);
    if (!decryptedData) {
      throw new Error('Erro ao descriptografar dados do pagamento');
    }

    return {
      ...method,
      decryptedData: JSON.parse(decryptedData)
    };
  }

  private sanitizePaymentMethod(method: PaymentMethod) {
    const { dadosEncrypted, ...sanitized } = method;
    
    // Add masked display for cards
    if (method.tipo === 'credit_card' && method.lastFourDigits) {
      return {
        ...sanitized,
        displayNumber: `**** **** **** ${method.lastFourDigits}`,
        isExpired: this.isCardExpired(method.expiryMonth!, method.expiryYear!)
      };
    }

    return sanitized;
  }

  private isCardExpired(month: string, year: string): boolean {
    const now = new Date();
    const expiry = new Date(parseInt(year), parseInt(month) - 1);
    return expiry < now;
  }
}