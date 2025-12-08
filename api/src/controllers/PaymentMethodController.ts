import { Response, NextFunction } from 'express';
import { PaymentMethodService } from '@/services/PaymentMethodService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';
import { successResponse } from '@/utils/response';
import { ValidationError } from '@/shared/errors';

export class PaymentMethodController {
  private paymentMethodService = new PaymentMethodService();

  addCreditCard = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { number, holder_name, expiry_month, expiry_year, cvv } = req.body;
      const userId = req.user!.id;

      if (!number || !holder_name || !expiry_month || !expiry_year || !cvv) {
        throw new ValidationError('All card fields are required');
      }

      const paymentMethod = await this.paymentMethodService.addCreditCard(userId, {
        number: number.replace(/\D/g, ''),
        holderName: holder_name,
        expiryMonth: expiry_month,
        expiryYear: expiry_year,
        cvv,
      });

      logger.info('Credit card added', { userId, paymentMethodId: paymentMethod.id });
      res.status(201).json(successResponse(paymentMethod));
    } catch (error) {
      next(error);
    }
  };

  addPixKey = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { pix_key, pix_type } = req.body;
      const userId = req.user!.id;

      if (!pix_key || !pix_type) {
        throw new ValidationError('PIX key and type are required');
      }

      const paymentMethod = await this.paymentMethodService.addPixKey(userId, pix_key, pix_type);

      logger.info('PIX key added', { userId, paymentMethodId: paymentMethod.id });
      res.status(201).json(successResponse(paymentMethod));
    } catch (error) {
      next(error);
    }
  };

  getUserMethods = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.id;
      const methods = await this.paymentMethodService.getUserPaymentMethods(userId);
      res.json(successResponse({ methods }));
    } catch (error) {
      next(error);
    }
  };

  getMethodById = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id);
      const userId = req.user!.id;

      if (!id || isNaN(id)) {
        throw new ValidationError('Valid payment method ID is required');
      }

      const method = await this.paymentMethodService.getPaymentMethodById(id, userId);
      res.json(successResponse(method));
    } catch (error) {
      next(error);
    }
  };

  deleteMethod = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id);
      const userId = req.user!.id;

      if (!id || isNaN(id)) {
        throw new ValidationError('Valid payment method ID is required');
      }

      await this.paymentMethodService.deletePaymentMethod(id, userId);

      logger.info('Payment method deleted', { id, userId });
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  };
}
