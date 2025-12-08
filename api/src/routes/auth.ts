import { Router } from 'express';
import { AuthController } from '@/controllers/AuthController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
import { authRateLimit } from '@/middlewares/rateLimit';
import { csrfProtection, generateCsrfToken } from '@/middlewares/security';
import { registerSchema, loginSchema, refreshSchema, updatePhoneSchema, updateUserTypeSchema, updateProfileSchema } from '@/validators/auth';

const router = Router();
const authController = new AuthController();

router.post(
  '/register',
  authRateLimit,
  validate(registerSchema),
  authController.register
);

router.post('/login', authRateLimit, validate(loginSchema), authController.login);

router.post('/refresh', authRateLimit, validate(refreshSchema), authController.refresh);
router.post('/logout', authenticate, authController.logout);

router.get('/csrf-token', (req: any, res) => {
  if (!req.session) req.session = {};
  if (!req.session.csrfToken) {
    req.session.csrfToken = require('crypto').randomBytes(32).toString('hex');
  }
  res.json({ csrfToken: req.session.csrfToken });
});
router.get('/me', authenticate, authController.me);
router.put('/update-profile', authenticate, validate(updateProfileSchema), authController.updateProfile);
router.put('/update-type', authenticate, validate(updateUserTypeSchema), authController.updateUserType);
router.put('/update-phone', authenticate, validate(updatePhoneSchema), authController.updatePhone);
router.delete('/delete-account', authenticate, authController.deleteAccount);

export default router;
