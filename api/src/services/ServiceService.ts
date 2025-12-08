import { ServiceRepository, SearchParams } from '@/repositories/ServiceRepository';
import { redisClient } from '@/config/redis';
import { AppDataSource } from '@/config/database';
import { ServiceCounters } from '@/models/entities/ServiceCounters';
import { Servico } from '@/models/entities/Servico';
import { logger } from '@/utils/logger';

class ServiceError extends Error {
  constructor(
    message: string,
    public code: string,
    public statusCode: number = 400
  ) {
    super(message);
    this.name = 'ServiceError';
  }
}

export class ServiceService {
  private serviceRepository = new ServiceRepository();
  private countersRepository = AppDataSource.getRepository(ServiceCounters);

  async search(params: SearchParams, userId?: number, userType?: string) {
    try {
      // Validate search parameters
      if (params.page && (params.page < 1 || params.page > 1000)) {
        throw new ServiceError('Invalid page number', 'INVALID_PAGE');
      }

      if (params.raio_km && (params.raio_km < 0 || params.raio_km > 100)) {
        throw new ServiceError('Invalid radius', 'INVALID_RADIUS');
      }

      // Filter by user type
      let result;
      if (userType === 'cliente' && userId) {
        // Clientes só veem seus próprios serviços - sem cache
        logger.info('Filtering services for client', { userId, userType });
        result = await this.serviceRepository.search({ ...params, cliente_id: userId });
      } else if (userType === 'prestador') {
        // Prestadores veem todos os serviços abertos - com cache
        const cacheKey = this.createCacheKey('search', params);

        // Try cache first (with error handling)
        try {
          const cached = await redisClient.get(cacheKey);
          if (cached) {
            logger.info('Returning cached services for provider', { userType });
            return JSON.parse(cached);
          }
        } catch (cacheError: any) {
          logger.warn('Cache read failed for search', { error: cacheError.message });
        }

        logger.info('Loading all services for provider', { userType });
        result = await this.serviceRepository.search(params);

        // Cache result (with error handling)
        try {
          await redisClient.setEx(cacheKey, 60, JSON.stringify(result));
          await redisClient.sAdd('services:cache:keys', cacheKey);
        } catch (cacheError: any) {
          logger.warn('Cache write failed for search', { error: cacheError.message });
        }
      } else {
        // Fallback: sem tipo de usuário definido - retorna todos os serviços (rota pública)
        logger.info('Public search - returning all services', { userId, userType });
        result = await this.serviceRepository.search(params);
      }

      return result;
    } catch (error: any) {
      logger.error('Service search failed', { error: error.message, params });
      throw error instanceof ServiceError
        ? error
        : new ServiceError('Search failed', 'SEARCH_ERROR');
    }
  }

  async getById(id: number) {
    try {
      if (!id || isNaN(id) || id <= 0) {
        throw new ServiceError('Valid service ID is required', 'INVALID_ID');
      }

      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new ServiceError('Service not found', 'NOT_FOUND', 404);
      }
      return service;
    } catch (error: any) {
      logger.error('Failed to get service by ID', { error: error.message, id });
      throw error instanceof ServiceError
        ? error
        : new ServiceError('Failed to retrieve service', 'GET_ERROR');
    }
  }

  async create(
    data: {
      titulo: string;
      descricao?: string;
      categoria_id: number;
      preco_estimado?: number;
      endereco_texto?: string;
      latitude?: number;
      longitude?: number;
      horario_previsto?: string;
    },
    clienteId: number
  ) {
    const service = await this.serviceRepository.create({
      ...data,
      categoriaId: data.categoria_id,
      clienteId,
      horarioPrevisto: data.horario_previsto ? new Date(data.horario_previsto) : undefined,
    });

    // Create counters
    await this.countersRepository.save({
      serviceId: service.id,
      msgCount: 0,
      mediaCount: 0,
      ratingCount: 0,
      ratingSum: 0,
      ratingAvg: 0,
    });

    // Invalidate cache
    await this.invalidateSearchCache();

    return service;
  }

  async getCarousel() {
    const cacheKey = 'services:carousel:v1';

    const cached = await redisClient.get(cacheKey);
    if (cached) {
      return JSON.parse(cached);
    }

    const services = await this.serviceRepository.getCarousel();

    // Cache for 5 minutes
    await redisClient.setEx(cacheKey, 5 * 60, JSON.stringify(services));

    return services;
  }

  async update(id: number, data: Partial<Servico>, userId: number) {
    try {
      if (!id || !userId || !data) {
        throw new ServiceError('Service ID, user ID and data are required', 'INVALID_INPUT');
      }

      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new ServiceError('Service not found', 'NOT_FOUND', 404);
      }

      if (service.clienteId !== userId) {
        throw new ServiceError('Access denied', 'ACCESS_DENIED', 403);
      }

      // Impedir edição de pedidos concluídos ou cancelados
      if (service.status === 'completed' || service.status === 'cancelled') {
        throw new ServiceError('Cannot edit completed or cancelled services', 'INVALID_STATUS', 400);
      }

      const updated = await this.serviceRepository.update(id, data);

      // Invalidate cache (with error handling)
      try {
        await this.invalidateSearchCache();
      } catch (cacheError: any) {
        logger.warn('Cache invalidation failed after update', { error: cacheError.message });
      }

      logger.info('Service updated successfully', { id, userId });
      return updated;
    } catch (error: any) {
      logger.error('Failed to update service', { error: error.message, id, userId });
      throw error instanceof ServiceError
        ? error
        : new ServiceError('Update failed', 'UPDATE_ERROR');
    }
  }

  async updateStatus(id: number, status: string, userId?: number) {
    try {
      if (!id || !status) {
        throw new ServiceError('Service ID and status are required', 'INVALID_INPUT');
      }

      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new ServiceError('Service not found', 'NOT_FOUND', 404);
      }

      // Se o status está mudando para in_progress e ainda não tem prestador, atribuir
      const updateData: Partial<Servico> = { status } as Partial<Servico>;
      if (status === 'in_progress' && !service.prestadorId && userId) {
        updateData.prestadorId = userId;
      }

      const updated = await this.serviceRepository.update(id, updateData);

      // Invalidate cache (with error handling)
      try {
        await this.invalidateSearchCache();
      } catch (cacheError: any) {
        logger.warn('Cache invalidation failed after status update', { error: cacheError.message });
      }

      logger.info('Service status updated successfully', { id, status });
      return updated;
    } catch (error: any) {
      logger.error('Failed to update service status', { error: error.message, id, status });
      throw error instanceof ServiceError
        ? error
        : new ServiceError('Status update failed', 'UPDATE_STATUS_ERROR');
    }
  }

  async delete(id: number, userId: number) {
    try {
      if (!id || !userId) {
        throw new ServiceError('Service ID and user ID are required', 'INVALID_INPUT');
      }

      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new ServiceError('Service not found', 'NOT_FOUND', 404);
      }

      if (service.clienteId !== userId) {
        throw new ServiceError('Access denied', 'ACCESS_DENIED', 403);
      }

      // Impedir exclusão de pedidos concluídos
      if (service.status === 'completed') {
        throw new ServiceError('Cannot delete completed services', 'INVALID_STATUS', 400);
      }

      await this.serviceRepository.update(id, { status: 'cancelled' } as Partial<Servico>);

      // Invalidate cache (with error handling)
      try {
        await this.invalidateSearchCache();
      } catch (cacheError: any) {
        logger.warn('Cache invalidation failed after delete', { error: cacheError.message });
      }

      logger.info('Service deleted successfully', { id, userId });
    } catch (error: any) {
      logger.error('Failed to delete service', { error: error.message, id, userId });
      throw error instanceof ServiceError
        ? error
        : new ServiceError('Delete failed', 'DELETE_ERROR');
    }
  }

  private createCacheKey(type: string, params: any): string {
    const keyParts = [type, 'v1'];

    if (params.categoria_id) keyParts.push(`cat:${params.categoria_id}`);
    if (params.lat && params.lon) keyParts.push(`loc:${params.lat}:${params.lon}`);
    if (params.raio_km) keyParts.push(`r:${params.raio_km}`);
    if (params.page) keyParts.push(`p:${params.page}`);
    if (params.q) keyParts.push(`q:${params.q.substring(0, 20)}`);

    return `services:${keyParts.join(':')}`;
  }

  private async invalidateSearchCache() {
    try {
      // Use Redis Set to track cache keys instead of SCAN
      const cacheKeys = await redisClient.sMembers('services:cache:keys');
      
      if (cacheKeys.length > 0) {
        await redisClient.del(cacheKeys);
        await redisClient.del('services:cache:keys');
      }

      await redisClient.del('services:carousel:v1');
    } catch (error: any) {
      logger.warn('Cache invalidation failed', { error: error.message });
    }
  }
}
