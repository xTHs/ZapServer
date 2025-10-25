import { Response } from 'express';
import { PaymentMethodService } from '@/services/PaymentMethodService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';

export class PaymentMethodController {
  private paymentMethodService = new PaymentMethodService();

  addCreditCard = async (req: AuthRequest, res: Response) => {
    try {
      const { number, holder_name, expiry_month, expiry_year, cvv } = req.body;
      const userId = req.user!.id;

      if (!number || !holder_name || !expiry_month || !expiry_year || !cvv) {
        return res.status(400).json({
          error: {
            code: 'MISSING_FIELDS',
            message: 'All card fields are required',
          },
        });
      }

      const paymentMethod = await this.paymentMethodService.addCreditCard(userId, {
        number: number.replace(/\D/g, ''),
        holderName: holder_name,
        expiryMonth: expiry_month,
        expiryYear: expiry_year,
        cvv,
      });

      logger.info('Credit card added', { userId, paymentMethodId: paymentMethod.id });
      res.status(201).json(paymentMethod);
    } catch (error: any) {
      logger.error('Failed to add credit card', { error: error.message, userId: req.user?.id });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'CARD_ERROR',
          message: error.message || 'Failed to add credit card',
        },
      });
    }
  };

  addPixKey = async (req: AuthRequest, res: Response) => {
    try {
      const { pix_key, pix_type } = req.body;
      const userId = req.user!.id;

      if (!pix_key || !pix_type) {
        return res.status(400).json({
          error: {
            code: 'MISSING_FIELDS',
            message: 'PIX key and type are required',
          },
        });
      }

      const paymentMethod = await this.paymentMethodService.addPixKey(userId, pix_key, pix_type);

      logger.info('PIX key added', { userId, paymentMethodId: paymentMethod.id });
      res.status(201).json(paymentMethod);
    } catch (error: any) {
      logger.error('Failed to add PIX key', { error: error.message, userId: req.user?.id });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'PIX_ERROR',
          message: error.message || 'Failed to add PIX key',
        },
      });
    }
  };

  getUserMethods = async (req: AuthRequest, res: Response) => {
    try {
      const userId = req.user!.id;
      const methods = await this.paymentMethodService.getUserPaymentMethods(userId);
      res.json(methods);
    } catch (error: any) {
      logger.error('Failed to get payment methods', { error: error.message, userId: req.user?.id });

      res.status(500).json({
        error: {
          code: 'METHODS_ERROR',
          message: 'Failed to retrieve payment methods',
        },
      });
    }
  };

  getMethodById = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const userId = req.user!.id;

      if (!id || isNaN(id)) {
        return res.status(400).json({
          error: {
            code: 'INVALID_ID',
            message: 'Valid payment method ID is required',
          },
        });
      }

      const method = await this.paymentMethodService.getPaymentMethodById(id, userId);
      res.json(method);
    } catch (error: any) {
      logger.error('Failed to get payment method', {
        error: error.message,
        id: req.params.id,
        userId: req.user?.id,
      });

      const statusCode = error.code === 'NOT_FOUND' ? 404 : 500;
      res.status(statusCode).json({
        error: {
          code: error.code || 'METHOD_ERROR',
          message: error.message || 'Failed to retrieve payment method',
        },
      });
    }
  };

  deleteMethod = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const userId = req.user!.id;

      if (!id || isNaN(id)) {
        return res.status(400).json({
          error: {
            code: 'INVALID_ID',
            message: 'Valid payment method ID is required',
          },
        });
      }

      await this.paymentMethodService.deletePaymentMethod(id, userId);

      logger.info('Payment method deleted', { id, userId });
      res.status(204).send();
    } catch (error: any) {
      logger.error('Failed to delete payment method', {
        error: error.message,
        id: req.params.id,
        userId: req.user?.id,
      });

      const statusCode = error.code === 'NOT_FOUND' ? 404 : 500;
      res.status(statusCode).json({
        error: {
          code: error.code || 'DELETE_ERROR',
          message: error.message || 'Failed to delete payment method',
        },
      });
    }
  };
}
