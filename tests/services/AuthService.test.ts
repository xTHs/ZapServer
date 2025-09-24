import { AuthService } from '@/services/AuthService';
import { AppDataSource } from '@/config/database';
import { Usuario } from '@/models/entities/Usuario';

// Mock TypeORM
jest.mock('@/config/database', () => ({
  AppDataSource: {
    getRepository: jest.fn(),
  },
}));

describe('AuthService', () => {
  let authService: AuthService;
  let mockUserRepository: any;

  beforeEach(() => {
    mockUserRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
    };
    
    (AppDataSource.getRepository as jest.Mock).mockReturnValue(mockUserRepository);
    authService = new AuthService();
  });

  describe('register', () => {
    it('should register a new user successfully', async () => {
      const userData = {
        nome: 'Test User',
        email: 'test@example.com',
        telefone: '11999999999',
        senha: 'password123',
        tipo: 'cliente' as const,
      };

      mockUserRepository.findOne.mockResolvedValue(null);
      mockUserRepository.create.mockReturnValue({ id: 1, ...userData });
      mockUserRepository.save.mockResolvedValue({ id: 1, ...userData });

      const result = await authService.register(userData);

      expect(result).toHaveProperty('user');
      expect(result).toHaveProperty('accessToken');
      expect(result).toHaveProperty('refreshToken');
      expect(mockUserRepository.save).toHaveBeenCalled();
    });

    it('should throw error if email already exists', async () => {
      const userData = {
        nome: 'Test User',
        email: 'test@example.com',
        telefone: '11999999999',
        senha: 'password123',
        tipo: 'cliente' as const,
      };

      mockUserRepository.findOne.mockResolvedValue({ id: 1 });

      await expect(authService.register(userData)).rejects.toThrow('Email já cadastrado');
    });
  });
});