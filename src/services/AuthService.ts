import { hash, verify } from 'argon2';
import jwt from 'jsonwebtoken';
import { createHash } from 'crypto';
import { AppDataSource } from '@/config/database';
import { redisClient } from '@/config/redis';
import { Usuario } from '@/models/entities/Usuario';
import { encryptField } from '@/utils/crypto';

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
    const emailNorm = data.email.toLowerCase();
    const emailNormSha = createHash('sha256').update(emailNorm).digest('hex');
    
    const existingUser = await this.userRepository.findOne({
      where: { emailNormSha }
    });

    if (existingUser) {
      throw new Error('Email já cadastrado');
    }

    const senhaHash = await hash(data.senha);
    const telefoneEncrypted = encryptField(data.telefone);

    const user = this.userRepository.create({
      nome: data.nome,
      email: emailNorm,
      emailNormSha,
      telefoneEncrypted: telefoneEncrypted!,
      senhaHash,
      tipo: data.tipo,
      latitude: data.latitude,
      longitude: data.longitude,
      raioKm: data.raio_km || 10
    });

    await this.userRepository.save(user);

    const tokens = await this.generateTokens(user);
    return { user: this.sanitizeUser(user), ...tokens };
  }

  async login(email: string, senha: string) {
    const emailNorm = email.toLowerCase();
    const emailNormSha = createHash('sha256').update(emailNorm).digest('hex');

    const user = await this.userRepository.findOne({
      where: { emailNormSha, ativo: true }
    });

    if (!user || !await verify(user.senhaHash, senha)) {
      throw new Error('Credenciais inválidas');
    }

    const tokens = await this.generateTokens(user);
    return { user: this.sanitizeUser(user), ...tokens };
  }

  async refresh(refreshToken: string) {
    try {
      const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET!) as any;
      
      // Check if refresh token exists in Redis
      const storedToken = await redisClient.get(`refresh:${decoded.id}`);
      if (storedToken !== refreshToken) {
        throw new Error('Invalid refresh token');
      }

      const user = await this.userRepository.findOne({
        where: { id: decoded.id, ativo: true }
      });

      if (!user) {
        throw new Error('User not found');
      }

      // Revoke old refresh token
      await redisClient.del(`refresh:${decoded.id}`);

      const tokens = await this.generateTokens(user);
      return { user: this.sanitizeUser(user), ...tokens };
    } catch (error) {
      throw new Error('Invalid refresh token');
    }
  }

  async logout(userId: number, accessToken: string) {
    // Blacklist access token
    await redisClient.setEx(`blacklist:${accessToken}`, 15 * 60, '1'); // 15 min TTL
    
    // Remove refresh token
    await redisClient.del(`refresh:${userId}`);
  }

  private async generateTokens(user: Usuario) {
    const payload = {
      id: user.id,
      email: user.email,
      tipo: user.tipo
    };

    const accessToken = jwt.sign(payload, process.env.JWT_ACCESS_SECRET!, {
      expiresIn: '15m'
    });

    const refreshToken = jwt.sign({ id: user.id }, process.env.JWT_REFRESH_SECRET!, {
      expiresIn: '7d'
    });

    // Store refresh token in Redis
    await redisClient.setEx(`refresh:${user.id}`, 7 * 24 * 60 * 60, refreshToken);

    return { accessToken, refreshToken };
  }

  private sanitizeUser(user: Usuario) {
    const { senhaHash, telefoneEncrypted, emailNormSha, ...sanitized } = user;
    return sanitized;
  }
}