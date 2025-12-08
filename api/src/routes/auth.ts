import { Router } from 'express';
import { AuthController } from '@/controllers/AuthController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
import { authRateLimit } from '@/middlewares/rateLimit';
import { csrfProtection, generateCsrfToken } from '@/middlewares/security';
import { registerSchema, loginSchema, refreshSchema } from '@/validators/auth';
import jwt from 'jsonwebtoken';
import { AppDataSource } from '@/config/database';
import { Usuario } from '@/models/entities/Usuario';

const router = Router();
const authController = new AuthController();

router.post(
  '/register',
  authRateLimit,
  validate(registerSchema),
  authController.register
);

router.post('/login', authRateLimit, validate(loginSchema), authController.login);

// Dev endpoint - login sem verificação de senha
router.post('/login-dev', async (req, res, next) => {
  try {
    const { email } = req.body;
    const usuarioRepo = AppDataSource.getRepository(Usuario);
    
    const user = await usuarioRepo.findOne({
      where: { email: email.toLowerCase().trim(), ativo: true },
    });

    if (!user) {
      return res.status(401).json({ error: { code: 'UNAUTHORIZED', message: 'User not found' } });
    }

    const accessToken = jwt.sign(
      { id: user.id, email: user.email, tipo: user.tipo, nome: user.nome },
      process.env.JWT_ACCESS_SECRET!,
      { expiresIn: '15m' }
    );

    const refreshToken = jwt.sign(
      { id: user.id },
      process.env.JWT_REFRESH_SECRET!,
      { expiresIn: '7d' }
    );

    res.json({
      data: {
        user: {
          id: user.id,
          nome: user.nome,
          email: user.email,
          tipo: user.tipo,
          latitude: user.latitude,
          longitude: user.longitude,
          raioKm: user.raioKm,
          ativo: user.ativo,
          createdAt: user.createdAt,
          updatedAt: user.updatedAt,
        },
        accessToken,
        refreshToken,
      },
    });
  } catch (error) {
    next(error);
  }
});

router.post('/refresh', authRateLimit, validate(refreshSchema), authController.refresh);
router.post('/logout', authenticate, authController.logout);
router.post('/switch-profile', authenticate, authController.switchProfile);

router.get('/me', authenticate, authController.me);

export default router;
