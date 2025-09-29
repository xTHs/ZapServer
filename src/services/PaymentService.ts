import { AppDataSource } from '@/config/database';
import { redisClient } from '@/config/redis';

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
    // Stripe integration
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
    });

    const payment = (await response.json()) as any;
    return {
      id: payment.id,
      status: payment.status === 'requires_payment_method' ? 'pending' : 'processing',
      paymentUrl: payment.client_secret,
    };
  }

  async confirmPayment(paymentId: string): Promise<PaymentStatus> {
    const response = await fetch(`https://api.stripe.com/v1/payment_intents/${paymentId}`, {
      headers: { Authorization: `Bearer ${process.env.STRIPE_SECRET_KEY}` },
    });
    const payment = (await response.json()) as any;
    return payment.status === 'succeeded' ? 'completed' : 'failed';
  }

  async refundPayment(paymentId: string, amount?: number): Promise<RefundResult> {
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
    });

    const refund = (await response.json()) as any;
    return { id: refund.id, status: refund.status, amount: refund.amount / 100 };
  }
}

// Mercado Pago Provider (Brasil)
class MercadoPagoProvider implements PaymentProvider {
  async createPayment(data: PaymentData): Promise<PaymentResult> {
    const payload = {
      transaction_amount: data.amount,
      description: data.description,
      payment_method_id: data.paymentMethod === 'pix' ? 'pix' : 'credit_card',
      payer: { email: `user${data.customerId}@example.com` },
      external_reference: data.serviceId.toString(),
    };

    const response = await fetch('https://api.mercadopago.com/v1/payments', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${process.env.MERCADOPAGO_ACCESS_TOKEN}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    });

    const payment = (await response.json()) as any;
    return {
      id: payment.id.toString(),
      status: payment.status === 'pending' ? 'pending' : 'processing',
      qrCode: payment.point_of_interaction?.transaction_data?.qr_code,
      paymentUrl: payment.point_of_interaction?.transaction_data?.ticket_url,
    };
  }

  async confirmPayment(paymentId: string): Promise<PaymentStatus> {
    const response = await fetch(`https://api.mercadopago.com/v1/payments/${paymentId}`, {
      headers: { Authorization: `Bearer ${process.env.MERCADOPAGO_ACCESS_TOKEN}` },
    });
    const payment = (await response.json()) as any;
    return payment.status === 'approved' ? 'completed' : 'failed';
  }

  async refundPayment(paymentId: string, amount?: number): Promise<RefundResult> {
    const response = await fetch(`https://api.mercadopago.com/v1/payments/${paymentId}/refunds`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${process.env.MERCADOPAGO_ACCESS_TOKEN}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ amount }),
    });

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
    const paymentProvider = this.providers[provider];
    if (!paymentProvider) {
      throw new Error('Provider não suportado');
    }

    const result = await paymentProvider.createPayment(data);

    // Cache payment for webhook validation
    await redisClient.setEx(
      `payment:${result.id}`,
      3600,
      JSON.stringify({
        serviceId: data.serviceId,
        amount: data.amount,
        provider,
      })
    );

    return result;
  }

  async confirmPayment(paymentId: string, provider = 'mercadopago') {
    const paymentProvider = this.providers[provider];
    return paymentProvider.confirmPayment(paymentId);
  }

  async processWebhook(provider: string, payload: any) {
    // Validate webhook signature here
    const paymentId = payload.data?.id || payload.id;

    if (paymentId) {
      const status = await this.confirmPayment(paymentId, provider);

      if (status === 'completed') {
        // Update service status, release funds, etc.
        const cached = await redisClient.get(`payment:${paymentId}`);
        if (cached) {
          const { serviceId } = JSON.parse(cached);
          await this.completeServicePayment(serviceId);
        }
      }
    }
  }

  private async completeServicePayment(serviceId: number) {
    // Update service status to paid/in_progress
    const servicoRepo = AppDataSource.getRepository('Servico');
    await servicoRepo.update(serviceId, {
      status: 'in_progress',
    });
  }
}

type PaymentStatus = 'pending' | 'processing' | 'completed' | 'failed';
type RefundResult = { id: string; status: string; amount: number };
