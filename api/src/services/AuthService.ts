import { hash, verify } from 'argon2';
import jwt from 'jsonwebtoken';
import { createHash } from 'crypto';
import { AppDataSource } from '@/config/database';
import { redisClient } from '@/config/redis';
import { Usuario } from '@/models/entities/Usuario';
import { encryptField, decryptField } from '@/utils/crypto';
import { logger } from '@/utils/logger';
import { ValidationError, AuthenticationError, ConflictError, InternalError } from '@/shared/errors';

export class AuthService {
  private userRepository = AppDataSource.getRepository(Usuario);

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
      if (!data.nome || !data.email || !data.telefone || !data.senha || !data.tipo) {
        throw new ValidationError('All required fields must be provided');
      }

      if (data.senha.length < 6) {
        throw new ValidationError('Password must be at least 6 characters');
      }

      const emailNorm = data.email.toLowerCase().trim();
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailNorm)) {
        throw new ValidationError('Invalid email format');
      }

      const emailNormSha = createHash('sha256').update(emailNorm).digest('hex');

      const existingUser = await this.userRepository.findOne({
        where: { emailNormSha },
      });

      if (existingUser) {
        throw new ConflictError('Email already registered');
      }

      const senhaHash = await hash(data.senha);
      const telefoneEncrypted = encryptField(data.telefone);

      if (!telefoneEncrypted) {
        throw new InternalError('Failed to encrypt phone number');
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
      if (error instanceof ValidationError || error instanceof ConflictError || error instanceof InternalError) {
        throw error;
      }
      throw new InternalError('Registration failed');
    }
  }

  async login(email: string, senha: string) {
    try {
      if (!email || !senha) {
        throw new ValidationError('Email and password are required');
      }

      const emailNorm = email.toLowerCase().trim();
      const emailNormSha = createHash('sha256').update(emailNorm).digest('hex');

      const user = await this.userRepository.findOne({
        where: { emailNormSha, ativo: true },
      });

      if (!user) {
        throw new AuthenticationError('Invalid credentials');
      }

      const isValidPassword = await verify(user.senhaHash, senha);
      
      if (!isValidPassword) {
        throw new AuthenticationError('Invalid credentials');
      }

      const tokens = await this.generateTokens(user);
      logger.info('User logged in successfully', { userId: user.id, email: emailNorm });
      
      return { 
        user: {
          id: user.id,
          nome: user.nome,
          email: user.email,
          tipo: user.tipo,
          latitude: user.latitude,
          longitude: user.longitude,
          raioKm: user.raioKm,
          ativo: user.ativo,
        }, 
        ...tokens 
      };
    } catch (error: any) {
      logger.warn('Login failed', { error: error.message, email });
      if (error instanceof AuthenticationError || error instanceof ValidationError) {
        throw error;
      }
      throw new InternalError('Login failed');
    }
  }

  async refresh(refreshToken: string) {
    try {
      if (!refreshToken) {
        throw new ValidationError('Refresh token is required');
      }

      const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET!) as any;

      const storedToken = await redisClient.get(`refresh:${decoded.id}`);
      if (storedToken !== refreshToken) {
        throw new AuthenticationError('Invalid refresh token');
      }

      const user = await this.userRepository.findOne({
        where: { id: decoded.id, ativo: true },
      });

      if (!user) {
        throw new AuthenticationError('User not found');
      }

      await redisClient.del(`refresh:${decoded.id}`);

      const tokens = await this.generateTokens(user);
      logger.info('Token refreshed successfully', { userId: user.id });
      return { user: this.sanitizeUser(user), ...tokens };
    } catch (error: any) {
      logger.warn('Token refresh failed', { error: error.message });
      if (error instanceof AuthenticationError || error instanceof ValidationError) {
        throw error;
      }
      throw new AuthenticationError('Invalid refresh token');
    }
  }

  async logout(userId: number, accessToken: string) {
    try {
      if (!userId || !accessToken) {
        throw new ValidationError('User ID and access token are required');
      }

      await redisClient.setEx(`blacklist:${accessToken}`, 15 * 60, '1');
      await redisClient.del(`refresh:${userId}`);

      logger.info('User logged out successfully', { userId });
    } catch (error: any) {
      logger.error('Logout failed', { error: error.message, userId });
      if (error instanceof ValidationError) {
        throw error;
      }
      throw new InternalError('Logout failed');
    }
  }

  private async generateTokens(user: Usuario) {
    try {
      if (!process.env.JWT_ACCESS_SECRET || !process.env.JWT_REFRESH_SECRET) {
        throw new InternalError('JWT secrets not configured');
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
      if (error instanceof InternalError) {
        throw error;
      }
      throw new InternalError('Token generation failed');
    }
  }

  async switchProfile(userId: number, tipo: 'cliente' | 'prestador') {
    logger.info('Starting profile switch', { userId, tipo });
    
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) {
      throw new AuthenticationError('User not found');
    }

    logger.info('User found', { userId: user.id });

    const payload = {
      id: user.id,
      email: user.email,
      tipo,
      nome: user.nome,
    };

    logger.info('Generating tokens', { payload });

    const accessToken = jwt.sign(payload, process.env.JWT_ACCESS_SECRET!, { expiresIn: '15m' });
    const refreshToken = jwt.sign({ id: user.id }, process.env.JWT_REFRESH_SECRET!, { expiresIn: '7d' });

    logger.info('Tokens generated');

    try {
      await redisClient.setEx(`refresh:${user.id}`, 7 * 24 * 60 * 60, refreshToken);
      logger.info('Redis updated');
    } catch (redisError: any) {
      logger.warn('Failed to store refresh token in Redis', { error: redisError.message });
    }
    
    logger.info('Profile switched successfully', { userId, tipo });
    
    return {
      user: {
        id: user.id,
        nome: user.nome,
        email: user.email,
        tipo,
        latitude: user.latitude,
        longitude: user.longitude,
        raioKm: user.raioKm,
        ativo: user.ativo,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
      },
      accessToken,
      refreshToken,
    };
  }

  private sanitizeUser(user: Usuario) {
    const { senhaHash, telefoneEncrypted, emailNormSha, ...sanitized } = user;
    return sanitized;
  }
}
