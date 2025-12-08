import { Request, Response, NextFunction } from 'express';
import { PaymentService } from '@/services/PaymentService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';
import { successResponse } from '@/utils/response';
import { ValidationError } from '@/shared/errors';

export class PaymentController {
  private paymentService = new PaymentService();

  createPayment = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { service_id, amount, payment_method, provider = 'mercadopago' } = req.body;
      const userId = req.user!.id;

      if (!service_id || !amount || !payment_method) {
        throw new ValidationError('Service ID, amount and payment method are required');
      }

      if (amount < 1) {
        throw new ValidationError('Amount must be at least R$ 1.00');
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
      res.status(201).json(successResponse(payment));
    } catch (error) {
      next(error);
    }
  };

  webhookStripe = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const signature = req.headers['stripe-signature'] as string;
      if (!signature) {
        throw new ValidationError('Missing signature');
      }
      await this.paymentService.processWebhook('stripe', req.body, signature);
      res.status(200).send('OK');
    } catch (error) {
      next(error);
    }
  };

  webhookMercadoPago = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const signature = req.headers['x-signature'] as string;
      if (!signature) {
        throw new ValidationError('Missing signature');
      }
      await this.paymentService.processWebhook('mercadopago', req.body, signature);
      res.status(200).send('OK');
    } catch (error) {
      next(error);
    }
  };

  getPaymentStatus = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { paymentId } = req.params;
      const { provider = 'mercadopago' } = req.query;

      if (!paymentId) {
        throw new ValidationError('Payment ID is required');
      }

      const status = await this.paymentService.confirmPayment(paymentId, provider as string);
      res.json(successResponse({ status, paymentId }));
    } catch (error) {
      next(error);
    }
  };
}
