import { Request, Response } from 'express';
import { PaymentService } from '@/services/PaymentService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';

export class PaymentController {
  private paymentService = new PaymentService();

  createPayment = async (req: AuthRequest, res: Response) => {
    try {
      const { service_id, amount, payment_method, provider = 'mercadopago' } = req.body;
      const userId = req.user!.id;

      // Validate required fields
      if (!service_id || !amount || !payment_method) {
        return res.status(400).json({
          error: {
            code: 'MISSING_FIELDS',
            message: 'Service ID, amount and payment method are required',
          },
        });
      }

      // Validate minimum amount (R$ 1.00)
      if (amount < 1) {
        return res.status(400).json({
          error: {
            code: 'INVALID_AMOUNT',
            message: 'Amount must be at least R$ 1.00',
          },
        });
      }

      const payment = await this.paymentService.createPayment(
        {
          amount,
          currency: 'BRL',
          description: `Pagamento do serviço #${service_id}`,
          customerId: userId.toString(),
          serviceId: service_id,
          paymentMethod: payment_method,
        },
        provider
      );

      logger.info('Payment created', { paymentId: payment.id, userId, service_id });
      res.status(201).json(payment);
    } catch (error: any) {
      logger.error('Payment creation failed', { error: error.message, userId: req.user?.id });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'PAYMENT_ERROR',
          message: error.message || 'Payment creation failed',
        },
      });
    }
  };

  webhookStripe = async (req: Request, res: Response) => {
    try {
      const signature = req.headers['stripe-signature'] as string;
      if (!signature) {
        logger.warn('Stripe webhook without signature');
        return res.status(400).send('Missing signature');
      }
      await this.paymentService.processWebhook('stripe', req.body, signature);
      res.status(200).send('OK');
    } catch (error: any) {
      logger.error('Stripe webhook error', { error: error.message });
      const statusCode = error.statusCode || 400;
      res.status(statusCode).send('Webhook error');
    }
  };

  webhookMercadoPago = async (req: Request, res: Response) => {
    try {
      const signature = req.headers['x-signature'] as string;
      if (!signature) {
        logger.warn('MercadoPago webhook without signature');
        return res.status(400).send('Missing signature');
      }
      await this.paymentService.processWebhook('mercadopago', req.body, signature);
      res.status(200).send('OK');
    } catch (error: any) {
      logger.error('MercadoPago webhook error', { error: error.message });
      const statusCode = error.statusCode || 400;
      res.status(statusCode).send('Webhook error');
    }
  };

  getPaymentStatus = async (req: AuthRequest, res: Response) => {
    try {
      const { paymentId } = req.params;
      const { provider = 'mercadopago' } = req.query;
      const userId = req.user!.id;

      if (!paymentId) {
        return res.status(400).json({
          error: {
            code: 'MISSING_PAYMENT_ID',
            message: 'Payment ID is required',
          },
        });
      }

      const status = await this.paymentService.confirmPayment(paymentId, provider as string);
      res.json({ status, paymentId });
    } catch (error: any) {
      logger.error('Payment status check failed', {
        error: error.message,
        paymentId: req.params.paymentId,
      });

      res.status(400).json({
        error: {
          code: 'PAYMENT_STATUS_ERROR',
          message: 'Failed to check payment status',
        },
      });
    }
  };
}
