import { Router } from 'express';
import { AuthController } from '@/controllers/AuthController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
import { authRateLimit } from '@/middlewares/rateLimit';
import { csrfProtection, generateCsrfToken } from '@/middlewares/security';
import { registerSchema, loginSchema, refreshSchema } from '@/validators/auth';

const router = Router();
const authController = new AuthController();

router.post(
  '/register',
  authRateLimit,
  csrfProtection,
  validate(registerSchema),
  authController.register
);

router.post('/login', authRateLimit, csrfProtection, validate(loginSchema), authController.login);

router.post('/refresh', csrfProtection, validate(refreshSchema), authController.refresh);
router.post('/logout', authenticate, csrfProtection, authController.logout);

router.get('/csrf-token', generateCsrfToken, (req, res) => {
  res.json({ csrfToken: res.locals.csrfToken });
});
router.get('/me', authenticate, authController.me);

export default router;
