import { Request, Response } from 'express';
import { AuthService } from '@/services/AuthService';
import { AuthRequest } from '@/middlewares/auth';

export class AuthController {
  private authService = new AuthService();

  register = async (req: Request, res: Response) => {
    try {
      const result = await this.authService.register(req.body);
      res.status(201).json(result);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  login = async (req: Request, res: Response) => {
    try {
      const { email, senha } = req.body;
      const result = await this.authService.login(email, senha);
      res.json(result);
    } catch (error: any) {
      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: error.message,
        },
      });
    }
  };

  refresh = async (req: Request, res: Response) => {
    try {
      const { refreshToken } = req.body;
      const result = await this.authService.refresh(refreshToken);
      res.json(result);
    } catch (error: any) {
      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: error.message,
        },
      });
    }
  };

  logout = async (req: AuthRequest, res: Response) => {
    try {
      const token = req.headers.authorization?.replace('Bearer ', '');
      await this.authService.logout(req.user!.id, token!);
      res.status(204).send();
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  me = async (req: AuthRequest, res: Response) => {
    res.json({ user: req.user });
  };
}
