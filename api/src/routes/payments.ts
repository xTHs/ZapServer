import { Router } from 'express';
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

/**
 * @swagger
 * /payments:
 *   post:
 *     tags: [Payments]
 *     summary: Criar pagamento
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [service_id, amount, payment_method]
 *             properties:
 *               service_id:
 *                 type: integer
 *               amount:
 *                 type: number
 *               payment_method:
 *                 type: string
 *                 enum: [pix, credit_card, debit_card]
 *               provider:
 *                 type: string
 *                 enum: [stripe, mercadopago]
 *     responses:
 *       201:
 *         description: Pagamento criado
 */
router.post('/', authenticate, csrfProtection, validate(createPaymentSchema), paymentController.createPayment);

/**
 * @swagger
 * /payments/{paymentId}/status:
 *   get:
 *     tags: [Payments]
 *     summary: Status do pagamento
 *     parameters:
 *       - in: path
 *         name: paymentId
 *         required: true
 *         schema:
 *           type: string
 *       - in: query
 *         name: provider
 *         schema:
 *           type: string
 *           enum: [stripe, mercadopago]
 *     responses:
 *       200:
 *         description: Status do pagamento
 */
router.get('/:paymentId/status', paymentController.getPaymentStatus);

/**
 * @swagger
 * /payments/webhook/stripe:
 *   post:
 *     tags: [Payments]
 *     summary: Webhook do Stripe
 *     description: Endpoint para receber notificações do Stripe
 *     responses:
 *       200:
 *         description: Webhook processado
 */
router.post('/webhook/stripe', paymentController.webhookStripe);

/**
 * @swagger
 * /payments/webhook/mercadopago:
 *   post:
 *     tags: [Payments]
 *     summary: Webhook do MercadoPago
 *     description: Endpoint para receber notificações do MercadoPago
 *     responses:
 *       200:
 *         description: Webhook processado
 */
router.post('/webhook/mercadopago', paymentController.webhookMercadoPago);

export default router;
