import { hash, verify } from 'argon2';
import jwt from 'jsonwebtoken';
import { createHash } from 'crypto';
import { AppDataSource } from '@/config/database';
import { redisClient } from '@/config/redis';
import { Usuario } from '@/models/entities/Usuario';
import { Servico } from '@/models/entities/Servico';
import { encryptField, decryptField } from '@/utils/crypto';
import { logger } from '@/utils/logger';

class AuthError extends Error {
  constructor(
    message: string,
    public code: string,
    public statusCode: number = 400
  ) {
    super(message);
    this.name = 'AuthError';
  }
}

export class AuthService {
  private userRepository = AppDataSource.getRepository(Usuario);
  private servicoRepository = AppDataSource.getRepository(Servico);

  async register(data: {
    nome: string;
    email: string;
    telefone: string;
    senha: string;
    tipo: 'cliente' | 'prestador';
    latitude?: number;
    longitude?: number;
    raio_km?: number;
  }) {
    try {
      // Validate input data
      if (!data.nome || !data.email || !data.telefone || !data.senha || !data.tipo) {
        throw new AuthError('All required fields must be provided', 'MISSING_FIELDS');
      }

      if (data.senha.length < 6) {
        throw new AuthError('Password must be at least 6 characters', 'WEAK_PASSWORD');
      }

      const emailNorm = data.email.toLowerCase().trim();
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailNorm)) {
        throw new AuthError('Invalid email format', 'INVALID_EMAIL');
      }

      const emailNormSha = createHash('sha256').update(emailNorm).digest('hex');

      const existingUser = await this.userRepository.findOne({
        where: { emailNormSha },
      });

      if (existingUser) {
        throw new AuthError('Email already registered', 'EMAIL_EXISTS', 409);
      }

      const senhaHash = await hash(data.senha);
      const telefoneEncrypted = encryptField(data.telefone);

      if (!telefoneEncrypted) {
        throw new AuthError('Failed to encrypt phone number', 'ENCRYPTION_ERROR', 500);
      }

      const user = this.userRepository.create({
        nome: data.nome.trim(),
        email: emailNorm,
        emailNormSha,
        telefoneEncrypted,
        senhaHash,
        tipo: data.tipo,
        latitude: data.latitude,
        longitude: data.longitude,
        raioKm: data.raio_km || 10,
      });

      await this.userRepository.save(user);

      const tokens = await this.generateTokens(user);
      logger.info('User registered successfully', {
        userId: user.id,
        email: emailNorm,
        tipo: data.tipo,
      });
      return { user: this.sanitizeUser(user), ...tokens };
    } catch (error: any) {
      logger.error('Registration failed', { error: error.message, email: data?.email });
      throw error instanceof AuthError
        ? error
        : new AuthError('Registration failed', 'REGISTRATION_ERROR', 500);
    }
  }

  async login(email: string, senha: string) {
    try {
      if (!email || !senha) {
        throw new AuthError('Email and password are required', 'MISSING_CREDENTIALS');
      }

      const emailNorm = email.toLowerCase().trim();
      const emailNormSha = createHash('sha256').update(emailNorm).digest('hex');

      const user = await this.userRepository.findOne({
        where: { emailNormSha, ativo: true },
      });

      if (!user) {
        throw new AuthError('Invalid credentials', 'INVALID_CREDENTIALS', 401);
      }

      const isValidPassword = await verify(user.senhaHash, senha);
      if (!isValidPassword) {
        throw new AuthError('Invalid credentials', 'INVALID_CREDENTIALS', 401);
      }

      const tokens = await this.generateTokens(user);
      logger.info('User logged in successfully', { userId: user.id, email: emailNorm });
      return { user: this.sanitizeUser(user), ...tokens };
    } catch (error: any) {
      logger.warn('Login failed', { error: error.message, email });
      throw error instanceof AuthError ? error : new AuthError('Login failed', 'LOGIN_ERROR', 500);
    }
  }

  async refresh(refreshToken: string) {
    try {
      if (!refreshToken) {
        throw new AuthError('Refresh token is required', 'MISSING_TOKEN');
      }

      const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET!) as any;

      // Check if refresh token exists in Redis
      const storedToken = await redisClient.get(`refresh:${decoded.id}`);
      if (storedToken !== refreshToken) {
        throw new AuthError('Invalid refresh token', 'INVALID_TOKEN', 401);
      }

      const user = await this.userRepository.findOne({
        where: { id: decoded.id, ativo: true },
      });

      if (!user) {
        throw new AuthError('User not found', 'USER_NOT_FOUND', 401);
      }

      // Revoke old refresh token
      await redisClient.del(`refresh:${decoded.id}`);

      const tokens = await this.generateTokens(user);
      logger.info('Token refreshed successfully', { userId: user.id });
      return { user: this.sanitizeUser(user), ...tokens };
    } catch (error: any) {
      logger.warn('Token refresh failed', { error: error.message });
      throw error instanceof AuthError
        ? error
        : new AuthError('Invalid refresh token', 'REFRESH_ERROR', 401);
    }
  }

  async logout(userId: number, accessToken: string) {
    try {
      if (!userId || !accessToken) {
        throw new AuthError('User ID and access token are required', 'MISSING_PARAMS');
      }

      // Blacklist access token
      await redisClient.setEx(`blacklist:${accessToken}`, 15 * 60, '1'); // 15 min TTL

      // Remove refresh token
      await redisClient.del(`refresh:${userId}`);

      logger.info('User logged out successfully', { userId });
    } catch (error: any) {
      logger.error('Logout failed', { error: error.message, userId });
      throw error instanceof AuthError
        ? error
        : new AuthError('Logout failed', 'LOGOUT_ERROR', 500);
    }
  }

  private async generateTokens(user: Usuario) {
    try {
      if (!process.env.JWT_ACCESS_SECRET || !process.env.JWT_REFRESH_SECRET) {
        throw new AuthError('JWT secrets not configured', 'JWT_CONFIG_ERROR', 500);
      }

      const payload = {
        id: user.id,
        email: user.email,
        tipo: user.tipo,
        nome: user.nome,
      };

      const accessToken = jwt.sign(payload, process.env.JWT_ACCESS_SECRET, {
        expiresIn: '15m',
      });

      const refreshToken = jwt.sign({ id: user.id }, process.env.JWT_REFRESH_SECRET, {
        expiresIn: '7d',
      });

      // Store refresh token in Redis with error handling
      try {
        await redisClient.setEx(`refresh:${user.id}`, 7 * 24 * 60 * 60, refreshToken);
      } catch (redisError: any) {
        logger.warn('Failed to store refresh token in Redis', {
          error: redisError.message,
          userId: user.id,
        });
      }

      return { accessToken, refreshToken };
    } catch (error: any) {
      logger.error('Token generation failed', { error: error.message, userId: user.id });
      throw error instanceof AuthError
        ? error
        : new AuthError('Token generation failed', 'TOKEN_ERROR', 500);
    }
  }

  async updateUserType(userId: number, tipo: 'cliente' | 'prestador') {
    try {
      const user = await this.userRepository.findOne({
        where: { id: userId, ativo: true },
      });

      if (!user) {
        throw new AuthError('User not found', 'USER_NOT_FOUND', 404);
      }

      user.tipo = tipo;
      user.updatedAt = new Date();
      
      await this.userRepository.save(user);
      
      logger.info('User type updated successfully', { userId, newType: tipo });
      return this.sanitizeUser(user);
    } catch (error: any) {
      logger.error('Failed to update user type', { error: error.message, userId });
      throw error instanceof AuthError
        ? error
        : new AuthError('Failed to update user type', 'UPDATE_TYPE_ERROR', 500);
    }
  }

  async updateProfile(userId: number, nome: string) {
    try {
      const user = await this.userRepository.findOne({
        where: { id: userId, ativo: true },
      });

      if (!user) {
        throw new AuthError('User not found', 'USER_NOT_FOUND', 404);
      }

      if (!nome || nome.trim().length < 2) {
        throw new AuthError('Name must be at least 2 characters', 'INVALID_NAME');
      }

      user.nome = nome.trim();
      user.updatedAt = new Date();
      
      await this.userRepository.save(user);
      
      logger.info('User profile updated successfully', { userId });
      return this.sanitizeUser(user);
    } catch (error: any) {
      logger.error('Failed to update profile', { error: error.message, userId });
      throw error instanceof AuthError
        ? error
        : new AuthError('Failed to update profile', 'UPDATE_PROFILE_ERROR', 500);
    }
  }

  async updatePhone(userId: number, telefone: string) {
    try {
      const user = await this.userRepository.findOne({
        where: { id: userId, ativo: true },
      });

      if (!user) {
        throw new AuthError('User not found', 'USER_NOT_FOUND', 404);
      }

      const telefoneEncrypted = encryptField(telefone);
      if (!telefoneEncrypted) {
        throw new AuthError('Failed to encrypt phone number', 'ENCRYPTION_ERROR', 500);
      }

      user.telefoneEncrypted = telefoneEncrypted;
      user.updatedAt = new Date();
      
      await this.userRepository.save(user);
      
      logger.info('User phone updated successfully', { userId });
      return this.sanitizeUser(user);
    } catch (error: any) {
      logger.error('Failed to update phone', { error: error.message, userId });
      throw error instanceof AuthError
        ? error
        : new AuthError('Failed to update phone number', 'UPDATE_PHONE_ERROR', 500);
    }
  }

  private sanitizeUser(user: Usuario) {
    const { senhaHash, telefoneEncrypted, emailNormSha, ...sanitized } = user;
    
    // Descriptografar telefone antes de retornar
    let telefone: string | null = null;
    if (telefoneEncrypted) {
      try {
        telefone = decryptField(telefoneEncrypted);
      } catch (error: any) {
        logger.warn('Failed to decrypt phone number', { userId: user.id, error: error.message });
      }
    }
    
    return {
      ...sanitized,
      telefone,
    };
  }

  async deleteAccount(userId: number) {
    try {
      const user = await this.userRepository.findOne({
        where: { id: userId, ativo: true },
      });

      if (!user) {
        throw new AuthError('User not found', 'USER_NOT_FOUND', 404);
      }

      // Cancel user services first
      await this.servicoRepository.update(
        { clienteId: userId },
        { status: 'cancelled', updatedAt: new Date() }
      );
      
      // Soft delete - mark user as inactive
      user.ativo = false;
      user.updatedAt = new Date();
      
      await this.userRepository.save(user);
      
      // Remove refresh token
      await redisClient.del(`refresh:${userId}`);
      
      logger.info('User account and services deleted successfully', { userId });
    } catch (error: any) {
      logger.error('Failed to delete account', { error: error.message, userId });
      throw error instanceof AuthError
        ? error
        : new AuthError('Failed to delete account', 'DELETE_ACCOUNT_ERROR', 500);
    }
  }
}
