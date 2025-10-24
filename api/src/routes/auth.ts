import { Router } from 'express';
import { AuthController } from '@/controllers/AuthController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
import { authRateLimit } from '@/middlewares/rateLimit';
import { csrfProtection, generateCsrfToken } from '@/middlewares/security';
import { registerSchema, loginSchema, refreshSchema } from '@/validators/auth';

const router = Router();
const authController = new AuthController();

/**
 * @swagger
 * /auth/register:
 *   post:
 *     tags: [Auth]
 *     summary: Registrar novo usuário
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [nome, email, telefone, senha, tipo]
 *             properties:
 *               nome:
 *                 type: string
 *               email:
 *                 type: string
 *               telefone:
 *                 type: string
 *               senha:
 *                 type: string
 *               tipo:
 *                 type: string
 *                 enum: [cliente, prestador]
 *     responses:
 *       201:
 *         description: Usuário criado com sucesso
 */
router.post('/register', authRateLimit, csrfProtection, validate(registerSchema), authController.register);

/**
 * @swagger
 * /auth/login:
 *   post:
 *     tags: [Auth]
 *     summary: Login do usuário
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [email, senha]
 *             properties:
 *               email:
 *                 type: string
 *               senha:
 *                 type: string
 *     responses:
 *       200:
 *         description: Login realizado com sucesso
 */
router.post('/login', authRateLimit, csrfProtection, validate(loginSchema), authController.login);

router.post('/refresh', csrfProtection, validate(refreshSchema), authController.refresh);
router.post('/logout', authenticate, csrfProtection, authController.logout);

/**
 * @swagger
 * /auth/csrf-token:
 *   get:
 *     tags: [Auth]
 *     summary: Obter token CSRF
 *     responses:
 *       200:
 *         description: Token CSRF gerado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 csrfToken:
 *                   type: string
 */
router.get('/csrf-token', generateCsrfToken, (req, res) => {
  res.json({ csrfToken: res.locals.csrfToken });
});
router.get('/me', authenticate, authController.me);

export default router;
