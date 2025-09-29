import { Request, Response } from 'express';
import { PaymentService } from '@/services/PaymentService';
import { AuthRequest } from '@/middlewares/auth';

export class PaymentController {
  private paymentService = new PaymentService();

  createPayment = async (req: AuthRequest, res: Response) => {
    try {
      const { service_id, amount, payment_method, provider = 'mercadopago' } = req.body;

      const payment = await this.paymentService.createPayment(
        {
          amount,
          currency: 'BRL',
          description: `Pagamento do serviço #${service_id}`,
          customerId: req.user!.id.toString(),
          serviceId: service_id,
          paymentMethod: payment_method,
        },
        provider
      );

      res.status(201).json(payment);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'PAYMENT_ERROR',
          message: error.message,
        },
      });
    }
  };

  webhookStripe = async (req: Request, res: Response) => {
    try {
      await this.paymentService.processWebhook('stripe', req.body);
      res.status(200).send('OK');
    } catch (error) {
      res.status(400).send('Webhook error');
    }
  };

  webhookMercadoPago = async (req: Request, res: Response) => {
    try {
      await this.paymentService.processWebhook('mercadopago', req.body);
      res.status(200).send('OK');
    } catch (error) {
      res.status(400).send('Webhook error');
    }
  };

  getPaymentStatus = async (req: Request, res: Response) => {
    try {
      const { paymentId } = req.params;
      const { provider = 'mercadopago' } = req.query;

      const status = await this.paymentService.confirmPayment(paymentId, provider as string);
      res.json({ status });
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'PAYMENT_ERROR',
          message: error.message,
        },
      });
    }
  };
}
