import { Request, Response } from 'express';
import { AuthService } from '@/services/AuthService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';

class AuthControllerError extends Error {
  constructor(
    message: string,
    public _code: string,
    public _statusCode: number = 400
  ) {
    super(message);
    this.name = 'AuthControllerError';
  }
}

export class AuthController {
  private authService = new AuthService();

  register = async (req: Request, res: Response) => {
    try {
      // Validate required fields
      const { nome, email, telefone, senha, tipo } = req.body;
      if (!nome || !email || !telefone || !senha || !tipo) {
        throw new AuthControllerError('All fields are required', 'MISSING_FIELDS');
      }

      const result = await this.authService.register(req.body);

      logger.info('User registered successfully', { email, tipo });
      res.status(201).json(result);
    } catch (error: any) {
      logger.error('Registration failed', { error: error.message, email: req.body?.email });

      const statusCode = error.statusCode || (error.message.includes('already exists') ? 409 : 400);
      res.status(statusCode).json({
        error: {
          code: error.code || 'REGISTRATION_ERROR',
          message: error.message || 'Registration failed',
        },
      });
    }
  };

  login = async (req: Request, res: Response) => {
    try {
      const { email, senha } = req.body;

      if (!email || !senha) {
        throw new AuthControllerError(
          'Email and password are required',
          'MISSING_CREDENTIALS',
          400
        );
      }

      const result = await this.authService.login(email, senha);

      logger.info('User logged in successfully', { email });
      res.json(result);
    } catch (error: any) {
      logger.warn('Login failed', { error: error.message, email: req.body?.email });

      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Invalid credentials',
        },
      });
    }
  };

  refresh = async (req: Request, res: Response) => {
    try {
      const { refreshToken } = req.body;

      if (!refreshToken) {
        throw new AuthControllerError('Refresh token is required', 'MISSING_REFRESH_TOKEN', 400);
      }

      const result = await this.authService.refresh(refreshToken);
      res.json(result);
    } catch (error: any) {
      logger.warn('Token refresh failed', { error: error.message });

      res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Invalid or expired refresh token',
        },
      });
    }
  };

  logout = async (req: AuthRequest, res: Response) => {
    try {
      const token = req.headers.authorization?.replace('Bearer ', '');

      if (!token) {
        throw new AuthControllerError('Authorization token is required', 'MISSING_TOKEN');
      }

      await this.authService.logout(req.user!.id, token);

      logger.info('User logged out successfully', { userId: req.user!.id });
      res.status(204).send();
    } catch (error: any) {
      logger.error('Logout failed', { error: error.message, userId: req.user?.id });

      res.status(400).json({
        error: {
          code: 'LOGOUT_ERROR',
          message: 'Logout failed',
        },
      });
    }
  };

  me = async (req: AuthRequest, res: Response) => {
    try {
      if (!req.user) {
        throw new AuthControllerError('User not found in request', 'USER_NOT_FOUND', 401);
      }

      // Return user info without sensitive data (email removed for security)
      const { id, nome, tipo, createdAt } = req.user as any;
      res.json({
        user: { id, nome, tipo, createdAt },
      });
    } catch (error: any) {
      logger.error('Failed to get user info', { error: error.message, userId: req.user?.id });

      res.status(500).json({
        error: {
          code: 'USER_INFO_ERROR',
          message: 'Failed to retrieve user information',
        },
      });
    }
  };

  updateUserType = async (req: AuthRequest, res: Response) => {
    try {
      const { tipo } = req.body;
      
      if (!tipo || !['cliente', 'prestador'].includes(tipo)) {
        throw new AuthControllerError('Invalid user type', 'INVALID_TYPE', 400);
      }

      const updatedUser = await this.authService.updateUserType(req.user!.id, tipo);
      
      logger.info('User type updated', { userId: req.user!.id, newType: tipo });
      res.json({ user: updatedUser });
    } catch (error: any) {
      logger.error('Failed to update user type', { error: error.message, userId: req.user?.id });

      res.status(400).json({
        error: {
          code: 'UPDATE_TYPE_ERROR',
          message: error.message || 'Failed to update user type',
        },
      });
    }
  };

  updateProfile = async (req: AuthRequest, res: Response) => {
    try {
      const { nome } = req.body;
      
      if (!nome || nome.trim().length < 2) {
        throw new AuthControllerError('Valid name is required', 'INVALID_NAME', 400);
      }

      const updatedUser = await this.authService.updateProfile(req.user!.id, nome.trim());
      
      logger.info('User profile updated', { userId: req.user!.id });
      res.json({ user: updatedUser });
    } catch (error: any) {
      logger.error('Failed to update profile', { error: error.message, userId: req.user?.id });

      res.status(400).json({
        error: {
          code: 'UPDATE_PROFILE_ERROR',
          message: error.message || 'Failed to update profile',
        },
      });
    }
  };

  updatePhone = async (req: AuthRequest, res: Response) => {
    try {
      const { telefone } = req.body;
      
      if (!telefone || telefone.trim().length < 10) {
        throw new AuthControllerError('Valid phone number is required', 'INVALID_PHONE', 400);
      }

      const updatedUser = await this.authService.updatePhone(req.user!.id, telefone.trim());
      
      logger.info('User phone updated', { userId: req.user!.id });
      res.json({ user: updatedUser });
    } catch (error: any) {
      logger.error('Failed to update phone', { error: error.message, userId: req.user?.id });

      res.status(400).json({
        error: {
          code: 'UPDATE_PHONE_ERROR',
          message: error.message || 'Failed to update phone number',
        },
      });
    }
  };

  deleteAccount = async (req: AuthRequest, res: Response) => {
    try {
      if (!req.user) {
        throw new AuthControllerError('User not found', 'USER_NOT_FOUND', 401);
      }

      await this.authService.deleteAccount(req.user.id);
      
      logger.info('User account deleted', { userId: req.user.id });
      res.status(204).send();
    } catch (error: any) {
      logger.error('Failed to delete account', { error: error.message, userId: req.user?.id });

      res.status(400).json({
        error: {
          code: 'DELETE_ACCOUNT_ERROR',
          message: error.message || 'Failed to delete account',
        },
      });
    }
  };
}
