import { AuthService } from '@/services/AuthService';
import { AppDataSource } from '@/config/database';
import { Usuario } from '@/models/entities/Usuario';

// Mock dependencies
jest.mock('@/config/database', () => ({
  AppDataSource: {
    getRepository: jest.fn(),
  },
}));

jest.mock('@/config/redis', () => ({
  redisClient: {
    setEx: jest.fn(),
    get: jest.fn(),
    del: jest.fn(),
  },
}));

jest.mock('@/utils/crypto', () => ({
  encryptField: jest.fn().mockReturnValue('encrypted_data'),
}));

describe('AuthService', () => {
  let authService: AuthService;
  let mockUserRepository: any;

  beforeEach(() => {
    // Reset all mocks
    jest.clearAllMocks();
    
    // Setup repository mock
    mockUserRepository = {
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
    };
    
    (AppDataSource.getRepository as jest.Mock).mockReturnValue(mockUserRepository);
    authService = new AuthService();
  });

  describe('User Registration', () => {
    const validUserData = {
      nome: 'Test User',
      email: 'test@example.com',
      telefone: '11999999999',
      senha: 'password123',
      tipo: 'cliente' as const,
    };

    it('should register a new user successfully', async () => {
      // Arrange
      mockUserRepository.findOne.mockResolvedValue(null); // No existing user
      mockUserRepository.create.mockReturnValue({ id: 1, ...validUserData });
      mockUserRepository.save.mockResolvedValue({ id: 1, ...validUserData });

      // Act
      const result = await authService.register(validUserData);

      // Assert
      expect(result).toHaveProperty('user');
      expect(result).toHaveProperty('accessToken');
      expect(result).toHaveProperty('refreshToken');
      expect(result.user).not.toHaveProperty('senhaHash');
      expect(mockUserRepository.save).toHaveBeenCalledTimes(1);
    });

    it('should reject registration with existing email', async () => {
      // Arrange
      mockUserRepository.findOne.mockResolvedValue({ id: 1, email: validUserData.email });

      // Act & Assert
      await expect(authService.register(validUserData))
        .rejects
        .toThrow('Email already registered');
      
      expect(mockUserRepository.save).not.toHaveBeenCalled();
    });

    it('should validate required fields', async () => {
      // Arrange
      const incompleteData = {
        nome: 'Test User',
        email: 'test@example.com',
        // Missing telefone, senha, tipo
      } as any;

      // Act & Assert
      await expect(authService.register(incompleteData))
        .rejects
        .toThrow('All required fields must be provided');
    });

    it('should validate password length', async () => {
      // Arrange
      const weakPasswordData = {
        ...validUserData,
        senha: '123', // Too short
      };

      // Act & Assert
      await expect(authService.register(weakPasswordData))
        .rejects
        .toThrow('Password must be at least 6 characters');
    });
  });

  describe('User Login', () => {
    it('should login with valid credentials', async () => {
      // Arrange
      const mockUser = {
        id: 1,
        email: 'test@example.com',
        senhaHash: 'hashed_password',
        ativo: true,
      };
      
      mockUserRepository.findOne.mockResolvedValue(mockUser);
      
      // Mock argon2 verify
      jest.doMock('argon2', () => ({
        verify: jest.fn().mockResolvedValue(true),
      }));

      // Act
      const result = await authService.login('test@example.com', 'password123');

      // Assert
      expect(result).toHaveProperty('user');
      expect(result).toHaveProperty('accessToken');
      expect(result).toHaveProperty('refreshToken');
    });

    it('should reject login with invalid credentials', async () => {
      // Arrange
      mockUserRepository.findOne.mockResolvedValue(null);

      // Act & Assert
      await expect(authService.login('invalid@example.com', 'wrongpassword'))
        .rejects
        .toThrow('Invalid credentials');
    });
  });
});