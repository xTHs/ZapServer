import { Request, Response, NextFunction } from 'express';
import { AuthService } from '@/services/AuthService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';
import { successResponse } from '@/utils/response';

export class AuthController {
  private authService = new AuthService();

  register = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const result = await this.authService.register(req.body);
      logger.info('User registered', { email: req.body.email });
      res.status(201).json(successResponse(result));
    } catch (error) {
      next(error);
    }
  };

  login = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const result = await this.authService.login(req.body.email, req.body.senha);
      logger.info('User logged in', { email: req.body.email });
      res.json(successResponse(result));
    } catch (error) {
      next(error);
    }
  };

  refresh = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const result = await this.authService.refresh(req.body.refreshToken);
      res.json(successResponse(result));
    } catch (error) {
      next(error);
    }
  };

  logout = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const token = req.headers.authorization?.replace('Bearer ', '') || '';
      await this.authService.logout(req.user!.id, token);
      logger.info('User logged out', { userId: req.user!.id });
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  };

  me = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { id, nome, tipo, email } = req.user as any;
      res.json(successResponse({ id, nome, tipo, email }));
    } catch (error) {
      next(error);
    }
  };

  switchProfile = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const { tipo } = req.body;
      if (!tipo || !['cliente', 'prestador'].includes(tipo)) {
        return res.status(400).json({ error: 'Invalid tipo' });
      }

      const result = await this.authService.switchProfile(req.user!.id, tipo);
      logger.info('User switched profile', { userId: req.user!.id, tipo });
      res.json(successResponse(result));
    } catch (error) {
      next(error);
    }
  };
}
