import { Request, Response } from 'express';
import { PaymentMethodService } from '@/services/PaymentMethodService';
import { AuthRequest } from '@/middlewares/auth';

export class PaymentMethodController {
  private paymentMethodService = new PaymentMethodService();

  addCreditCard = async (req: AuthRequest, res: Response) => {
    try {
      const { number, holder_name, expiry_month, expiry_year, cvv } = req.body;

      const paymentMethod = await this.paymentMethodService.addCreditCard(req.user!.id, {
        number: number.replace(/\D/g, ''), // Remove non-digits
        holderName: holder_name,
        expiryMonth: expiry_month,
        expiryYear: expiry_year,
        cvv,
      });

      res.status(201).json(paymentMethod);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  addPixKey = async (req: AuthRequest, res: Response) => {
    try {
      const { pix_key, pix_type } = req.body;

      const paymentMethod = await this.paymentMethodService.addPixKey(
        req.user!.id,
        pix_key,
        pix_type
      );

      res.status(201).json(paymentMethod);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  getUserMethods = async (req: AuthRequest, res: Response) => {
    try {
      const methods = await this.paymentMethodService.getUserPaymentMethods(req.user!.id);
      res.json(methods);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  getMethodById = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const method = await this.paymentMethodService.getPaymentMethodById(id, req.user!.id);
      res.json(method);
    } catch (error: any) {
      res.status(404).json({
        error: {
          code: 'RESOURCE_NOT_FOUND',
          message: error.message,
        },
      });
    }
  };

  deleteMethod = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      await this.paymentMethodService.deletePaymentMethod(id, req.user!.id);
      res.status(204).send();
    } catch (error: any) {
      res.status(404).json({
        error: {
          code: 'RESOURCE_NOT_FOUND',
          message: error.message,
        },
      });
    }
  };
}
