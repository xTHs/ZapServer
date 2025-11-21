import { AppDataSource } from '@/config/database';
import { redisClient } from '@/config/redis';
import { logger } from '@/utils/logger';
import { Servico } from '@/models/entities/Servico';
import crypto from 'crypto';

class PaymentError extends Error {
  constructor(
    message: string,
    public code: string,
    public statusCode: number = 400
  ) {
    super(message);
    this.name = 'PaymentError';
  }
}

interface PaymentProvider {
  createPayment(data: PaymentData): Promise<PaymentResult>;
  confirmPayment(paymentId: string): Promise<PaymentStatus>;
  refundPayment(paymentId: string, amount?: number): Promise<RefundResult>;
}

interface PaymentData {
  amount: number;
  currency: string;
  description: string;
  customerId: string;
  serviceId: number;
  paymentMethod: 'pix' | 'credit_card' | 'debit_card';
  metadata?: Record<string, any>;
}

interface PaymentResult {
  id: string;
  status: 'pending' | 'processing' | 'completed' | 'failed';
  paymentUrl?: string;
  qrCode?: string;
  expiresAt?: Date;
}

// Stripe Provider
class StripeProvider implements PaymentProvider {
  async createPayment(data: PaymentData): Promise<PaymentResult> {
    try {
      if (!process.env.STRIPE_SECRET_KEY) {
        throw new PaymentError('Stripe not configured', 'STRIPE_NOT_CONFIGURED', 500);
      }

      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 30000);

      const response = await fetch('https://api.stripe.com/v1/payment_intents', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${process.env.STRIPE_SECRET_KEY}`,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: new URLSearchParams({
          amount: (data.amount * 100).toString(),
          currency: data.currency,
          description: data.description,
          'metadata[service_id]': data.serviceId.toString(),
        }),
        signal: controller.signal,
      });
      clearTimeout(timeoutId);

      if (!response.ok) {
        const error: any = await response.json();
        throw new PaymentError(`Stripe error: ${error.error?.message}`, 'STRIPE_API_ERROR');
      }

      const payment: any = await response.json();
      return {
        id: payment.id,
        status: payment.status === 'requires_payment_method' ? 'pending' : 'processing',
        paymentUrl: payment.client_secret,
      };
    } catch (error: any) {
      logger.error('Stripe payment creation failed', { error: error.message, data });
      throw error instanceof PaymentError
        ? error
        : new PaymentError('Payment creation failed', 'PAYMENT_FAILED');
    }
  }

  async confirmPayment(paymentId: string): Promise<PaymentStatus> {
    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 30000);

      const response = await fetch(`https://api.stripe.com/v1/payment_intents/${paymentId}`, {
        headers: { Authorization: `Bearer ${process.env.STRIPE_SECRET_KEY}` },
        signal: controller.signal,
      });
      clearTimeout(timeoutId);

      if (!response.ok) {
        throw new PaymentError('Failed to confirm payment', 'STRIPE_CONFIRM_ERROR');
      }

      const payment: any = await response.json();
      return payment.status === 'succeeded' ? 'completed' : 'failed';
    } catch (error: any) {
      logger.error('Stripe payment confirmation failed', { error: error.message, paymentId });
      throw error instanceof PaymentError
        ? error
        : new PaymentError('Payment confirmation failed', 'CONFIRM_FAILED');
    }
  }

  async refundPayment(paymentId: string, amount?: number): Promise<RefundResult> {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 30000);

    const response = await fetch('https://api.stripe.com/v1/refunds', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${process.env.STRIPE_SECRET_KEY}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: new URLSearchParams({
        payment_intent: paymentId,
        ...(amount && { amount: (amount * 100).toString() }),
      }),
      signal: controller.signal,
    });
    clearTimeout(timeoutId);

    const refund = (await response.json()) as any;
    return { id: refund.id, status: refund.status, amount: refund.amount / 100 };
  }
}

// Mercado Pago Provider (Brasil)
class MercadoPagoProvider implements PaymentProvider {
  async createPayment(data: PaymentData): Promise<PaymentResult> {
    try {
      if (!process.env.MERCADOPAGO_ACCESS_TOKEN) {
        throw new PaymentError('MercadoPago not configured', 'MERCADOPAGO_NOT_CONFIGURED', 500);
      }

      const payload = {
        transaction_amount: data.amount,
        description: data.description,
        payment_method_id: data.paymentMethod === 'pix' ? 'pix' : 'credit_card',
        payer: { email: `user${data.customerId}@example.com` },
        external_reference: data.serviceId.toString(),
      };

      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 30000);

      const response = await fetch('https://api.mercadopago.com/v1/payments', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${process.env.MERCADOPAGO_ACCESS_TOKEN}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(payload),
        signal: controller.signal,
      });
      clearTimeout(timeoutId);

      if (!response.ok) {
        const error: any = await response.json();
        throw new PaymentError(`MercadoPago error: ${error.message}`, 'MERCADOPAGO_API_ERROR');
      }

      const payment: any = await response.json();
      return {
        id: payment.id.toString(),
        status: payment.status === 'pending' ? 'pending' : 'processing',
        qrCode: payment.point_of_interaction?.transaction_data?.qr_code,
        paymentUrl: payment.point_of_interaction?.transaction_data?.ticket_url,
      };
    } catch (error: any) {
      logger.error('MercadoPago payment creation failed', { error: error.message, data });
      throw error instanceof PaymentError
        ? error
        : new PaymentError('Payment creation failed', 'PAYMENT_FAILED');
    }
  }

  async confirmPayment(paymentId: string): Promise<PaymentStatus> {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 30000);

    const response = await fetch(`https://api.mercadopago.com/v1/payments/${paymentId}`, {
      headers: { Authorization: `Bearer ${process.env.MERCADOPAGO_ACCESS_TOKEN}` },
      signal: controller.signal,
    });
    clearTimeout(timeoutId);

    const payment = (await response.json()) as any;
    return payment.status === 'approved' ? 'completed' : 'failed';
  }

  async refundPayment(paymentId: string, amount?: number): Promise<RefundResult> {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 30000);

    const response = await fetch(`https://api.mercadopago.com/v1/payments/${paymentId}/refunds`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${process.env.MERCADOPAGO_ACCESS_TOKEN}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ amount }),
      signal: controller.signal,
    });
    clearTimeout(timeoutId);

    const refund = (await response.json()) as any;
    return { id: refund.id.toString(), status: refund.status, amount: refund.amount };
  }
}

export class PaymentService {
  private providers: Record<string, PaymentProvider> = {
    stripe: new StripeProvider(),
    mercadopago: new MercadoPagoProvider(),
  };

  async createPayment(data: PaymentData, provider = 'mercadopago') {
    try {
      // Validate service exists
      const servicoRepo = AppDataSource.getRepository(Servico);
      const servico = await servicoRepo.findOne({ where: { id: data.serviceId } });
      
      if (!servico) {
        throw new PaymentError('Serviço não encontrado', 'SERVICE_NOT_FOUND', 404);
      }

      // Validate service is not already paid
      if (servico.status === 'in_progress' || servico.status === 'completed') {
        throw new PaymentError('Serviço já foi pago', 'SERVICE_ALREADY_PAID', 400);
      }

      const paymentProvider = this.providers[provider];
      if (!paymentProvider) {
        throw new PaymentError('Provider não suportado', 'UNSUPPORTED_PROVIDER');
      }

      const result = await paymentProvider.createPayment(data);

      // Cache payment for webhook validation
      try {
        await redisClient.setEx(
          `payment:${result.id}`,
          3600,
          JSON.stringify({
            serviceId: data.serviceId,
            amount: data.amount,
            provider,
          })
        );
      } catch (cacheError: any) {
        logger.warn('Failed to cache payment data', {
          error: cacheError.message,
          paymentId: result.id,
        });
      }

      return result;
    } catch (error: any) {
      logger.error('Payment creation failed', { error: error.message, provider, data });
      throw error;
    }
  }

  async confirmPayment(paymentId: string, provider = 'mercadopago') {
    try {
      const paymentProvider = this.providers[provider];
      if (!paymentProvider) {
        throw new PaymentError('Provider não suportado', 'UNSUPPORTED_PROVIDER');
      }
      return await paymentProvider.confirmPayment(paymentId);
    } catch (error: any) {
      logger.error('Payment confirmation failed', { error: error.message, paymentId, provider });
      throw error;
    }
  }

  async processWebhook(provider: string, payload: any, signature?: string, rawBody?: string) {
    try {
      // Validate webhook signature
      if (provider === 'stripe') {
        if (!signature || !process.env.STRIPE_WEBHOOK_SECRET || !rawBody) {
          throw new PaymentError('Invalid webhook signature', 'INVALID_SIGNATURE', 403);
        }
        
        // Stripe signature validation
        const expectedSignature = crypto
          .createHmac('sha256', process.env.STRIPE_WEBHOOK_SECRET)
          .update(rawBody)
          .digest('hex');
        
        const signatureParts = signature.split(',');
        const timestamp = signatureParts.find(part => part.startsWith('t='))?.split('=')[1];
        const receivedSignature = signatureParts.find(part => part.startsWith('v1='))?.split('=')[1];
        
        if (!receivedSignature || receivedSignature !== expectedSignature) {
          throw new PaymentError('Invalid Stripe webhook signature', 'INVALID_SIGNATURE', 403);
        }
        
        // Validate timestamp (prevent replay attacks)
        if (timestamp) {
          const timestampAge = Date.now() - parseInt(timestamp) * 1000;
          if (timestampAge > 300000) { // 5 minutes
            throw new PaymentError('Webhook timestamp too old', 'INVALID_SIGNATURE', 403);
          }
        }
      } else if (provider === 'mercadopago') {
        const xSignature = signature;
        const xRequestId = payload.id;
        
        if (!xSignature || !xRequestId || !process.env.MERCADOPAGO_WEBHOOK_SECRET) {
          throw new PaymentError('Invalid webhook signature', 'INVALID_SIGNATURE', 403);
        }
        
        // MercadoPago signature validation
        const dataId = payload.data?.id || payload.id;
        const expectedSignature = crypto
          .createHmac('sha256', process.env.MERCADOPAGO_WEBHOOK_SECRET)
          .update(`${dataId}`)
          .digest('hex');
        
        if (xSignature !== expectedSignature) {
          throw new PaymentError('Invalid MercadoPago webhook signature', 'INVALID_SIGNATURE', 403);
        }
      }

      const paymentId = payload.data?.id || payload.id;

      if (!paymentId) {
        throw new PaymentError('Invalid webhook payload', 'INVALID_WEBHOOK');
      }

      const status = await this.confirmPayment(paymentId, provider);

      if (status === 'completed') {
        try {
          const cached = await redisClient.get(`payment:${paymentId}`);
          if (cached) {
            const { serviceId } = JSON.parse(cached);
            await this.completeServicePayment(serviceId);
          }
        } catch (cacheError: any) {
          logger.error('Failed to process payment completion', {
            error: cacheError.message,
            paymentId,
          });
        }
      }
    } catch (error: any) {
      logger.error('Webhook processing failed', { error: error.message, provider, payload });
      throw error;
    }
  }

  private async completeServicePayment(serviceId: number) {
    try {
      const servicoRepo = AppDataSource.getRepository(Servico);
      await servicoRepo.update(serviceId, {
        status: 'in_progress',
      });
      logger.info('Service payment completed', { serviceId });
    } catch (error: any) {
      logger.error('Failed to update service status', { error: error.message, serviceId });
      throw new PaymentError('Failed to complete service payment', 'SERVICE_UPDATE_FAILED');
    }
  }
}

type PaymentStatus = 'pending' | 'processing' | 'completed' | 'failed';
type RefundResult = { id: string; status: string; amount: number };
