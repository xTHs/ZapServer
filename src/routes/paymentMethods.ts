import { Router } from 'express';
import { PaymentMethodController } from '@/controllers/PaymentMethodController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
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

/**
 * @swagger
 * /payment-methods/credit-card:
 *   post:
 *     tags: [Payment Methods]
 *     summary: Adicionar cartão de crédito
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [number, holder_name, expiry_month, expiry_year, cvv]
 *             properties:
 *               number:
 *                 type: string
 *                 description: Número do cartão (será criptografado)
 *               holder_name:
 *                 type: string
 *               expiry_month:
 *                 type: string
 *                 pattern: '^(0[1-9]|1[0-2])$'
 *               expiry_year:
 *                 type: string
 *                 pattern: '^20[0-9]{2}$'
 *               cvv:
 *                 type: string
 *     responses:
 *       201:
 *         description: Cartão adicionado (apenas últimos 4 dígitos retornados)
 */
router.post(
  '/credit-card',
  authenticate,
  validate(addCreditCardSchema),
  paymentMethodController.addCreditCard
);

/**
 * @swagger
 * /payment-methods/pix:
 *   post:
 *     tags: [Payment Methods]
 *     summary: Adicionar chave PIX
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [pix_key, pix_type]
 *             properties:
 *               pix_key:
 *                 type: string
 *                 description: Chave PIX (será criptografada)
 *               pix_type:
 *                 type: string
 *                 enum: [cpf, email, phone, random]
 *     responses:
 *       201:
 *         description: Chave PIX adicionada
 */
router.post('/pix', authenticate, validate(addPixKeySchema), paymentMethodController.addPixKey);

/**
 * @swagger
 * /payment-methods:
 *   get:
 *     tags: [Payment Methods]
 *     summary: Listar métodos de pagamento do usuário
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Lista de métodos (dados sensíveis mascarados)
 */
router.get('/', authenticate, paymentMethodController.getUserMethods);

router.get('/:id', authenticate, paymentMethodController.getMethodById);
router.delete('/:id', authenticate, paymentMethodController.deleteMethod);

export default router;
