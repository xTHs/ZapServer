import express, { Router } from 'express';
import { PaymentController } from '@/controllers/PaymentController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
import { csrfProtection } from '@/middlewares/security';
import { z } from 'zod';

const router = Router();
const paymentController = new PaymentController();

const createPaymentSchema = z.object({
  service_id: z.number(),
  amount: z.number().positive(),
  payment_method: z.enum(['pix', 'credit_card', 'debit_card']),
  provider: z.enum(['stripe', 'mercadopago']).optional(),
});

router.post(
  '/',
  authenticate,
  csrfProtection,
  validate(createPaymentSchema),
  paymentController.createPayment
);

router.get('/:paymentId/status', authenticate, paymentController.getPaymentStatus);

router.post('/webhook/stripe', express.raw({ type: 'application/json' }), paymentController.webhookStripe);

router.post('/webhook/mercadopago', paymentController.webhookMercadoPago);

export default router;
