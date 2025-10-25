import { Router } from 'express';
import { PaymentMethodController } from '@/controllers/PaymentMethodController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
import { csrfProtection } from '@/middlewares/security';
import { z } from 'zod';

const router = Router();
const paymentMethodController = new PaymentMethodController();

const addCreditCardSchema = z.object({
  number: z.string().min(13).max(19),
  holder_name: z.string().min(2).max(255),
  expiry_month: z.string().length(2),
  expiry_year: z.string().length(4),
  cvv: z.string().min(3).max(4),
});

const addPixKeySchema = z.object({
  pix_key: z.string().min(1).max(255),
  pix_type: z.enum(['cpf', 'email', 'phone', 'random']),
});

router.post(
  '/credit-card',
  authenticate,
  csrfProtection,
  validate(addCreditCardSchema),
  paymentMethodController.addCreditCard
);

router.post(
  '/pix',
  authenticate,
  csrfProtection,
  validate(addPixKeySchema),
  paymentMethodController.addPixKey
);

router.get('/', authenticate, paymentMethodController.getUserMethods);

router.get('/:id', authenticate, paymentMethodController.getMethodById);

router.delete('/:id', authenticate, csrfProtection, paymentMethodController.deleteMethod);

export default router;
