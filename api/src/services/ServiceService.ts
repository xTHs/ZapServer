import { ServiceRepository, SearchParams } from '@/repositories/ServiceRepository';
import { redisClient } from '@/config/redis';
import { AppDataSource } from '@/config/database';
import { ServiceCounters } from '@/models/entities/ServiceCounters';
import { Servico } from '@/models/entities/Servico';
import { logger } from '@/utils/logger';
import { ValidationError, NotFoundError, AuthorizationError, InternalError } from '@/shared/errors';

export class ServiceService {
  private serviceRepository = new ServiceRepository();
  private countersRepository = AppDataSource.getRepository(ServiceCounters);

  async search(params: SearchParams) {
    try {
      if (params.page && (params.page < 1 || params.page > 1000)) {
        throw new ValidationError('Invalid page number');
      }

      if (params.raio_km && (params.raio_km < 0 || params.raio_km > 100)) {
        throw new ValidationError('Invalid radius');
      }

      const cacheKey = this.createCacheKey('search', params);

      try {
        const cached = await redisClient.get(cacheKey);
        if (cached) {
          return JSON.parse(cached);
        }
      } catch (cacheError: any) {
        logger.warn('Cache read failed for search', { error: cacheError.message });
      }

      const result = await this.serviceRepository.search(params);

      try {
        await redisClient.setEx(cacheKey, 60, JSON.stringify(result));
        await redisClient.sAdd('services:cache:keys', cacheKey);
      } catch (cacheError: any) {
        logger.warn('Cache write failed for search', { error: cacheError.message });
      }

      return result;
    } catch (error: any) {
      logger.error('Service search failed', { error: error.message, params });
      if (error instanceof ValidationError) {
        throw error;
      }
      throw new InternalError('Search failed');
    }
  }

  async getById(id: number) {
    try {
      if (!id || isNaN(id) || id <= 0) {
        throw new ValidationError('Valid service ID is required');
      }

      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new NotFoundError('Service');
      }
      return service;
    } catch (error: any) {
      logger.error('Failed to get service by ID', { error: error.message, id });
      if (error instanceof ValidationError || error instanceof NotFoundError) {
        throw error;
      }
      throw new InternalError('Failed to retrieve service');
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

    await this.countersRepository.save({
      serviceId: service.id,
      msgCount: 0,
      mediaCount: 0,
      ratingCount: 0,
      ratingSum: 0,
      ratingAvg: 0,
    });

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

    await redisClient.setEx(cacheKey, 5 * 60, JSON.stringify(services));

    return services;
  }

  async update(id: number, data: Partial<Servico>, userId: number) {
    try {
      if (!id || !userId || !data) {
        throw new ValidationError('Service ID, user ID and data are required');
      }

      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new NotFoundError('Service');
      }

      if (service.clienteId !== userId) {
        throw new AuthorizationError('Access denied');
      }

      const updated = await this.serviceRepository.update(id, data);

      try {
        await this.invalidateSearchCache();
      } catch (cacheError: any) {
        logger.warn('Cache invalidation failed after update', { error: cacheError.message });
      }

      logger.info('Service updated successfully', { id, userId });
      return updated;
    } catch (error: any) {
      logger.error('Failed to update service', { error: error.message, id, userId });
      if (error instanceof ValidationError || error instanceof NotFoundError || error instanceof AuthorizationError) {
        throw error;
      }
      throw new InternalError('Update failed');
    }
  }

  async delete(id: number, userId: number) {
    try {
      if (!id || !userId) {
        throw new ValidationError('Service ID and user ID are required');
      }

      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new NotFoundError('Service');
      }

      if (service.clienteId !== userId) {
        throw new AuthorizationError('Access denied');
      }

      await this.serviceRepository.update(id, { status: 'cancelled' } as Partial<Servico>);

      try {
        await this.invalidateSearchCache();
      } catch (cacheError: any) {
        logger.warn('Cache invalidation failed after delete', { error: cacheError.message });
      }

      logger.info('Service deleted successfully', { id, userId });
    } catch (error: any) {
      logger.error('Failed to delete service', { error: error.message, id, userId });
      if (error instanceof ValidationError || error instanceof NotFoundError || error instanceof AuthorizationError) {
        throw error;
      }
      throw new InternalError('Delete failed');
    }
  }

  async completeService(id: number, userId: number, userType: 'cliente' | 'prestador') {
    try {
      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new NotFoundError('Service');
      }

      if (userType === 'cliente' && service.clienteId !== userId) {
        throw new AuthorizationError('Only the client can complete this service');
      }
      if (userType === 'prestador' && service.prestadorId !== userId) {
        throw new AuthorizationError('Only the provider can complete this service');
      }

      if (service.status !== 'in_progress') {
        throw new ValidationError('Service must be in progress to complete');
      }

      if (userType === 'cliente' && service.clienteConcluiu) {
        throw new ValidationError('Client has already completed this service');
      }
      if (userType === 'prestador' && service.prestadorConcluiu) {
        throw new ValidationError('Provider has already completed this service');
      }

      const updateData: Partial<Servico> = {};
      if (userType === 'cliente') {
        updateData.clienteConcluiu = true;
        updateData.clienteConcluiuEm = new Date();
      } else {
        updateData.prestadorConcluiu = true;
        updateData.prestadorConcluiuEm = new Date();
      }

      if ((userType === 'cliente' && service.prestadorConcluiu) || 
          (userType === 'prestador' && service.clienteConcluiu)) {
        updateData.status = 'completed';
      }

      const updated = await this.serviceRepository.update(id, updateData);
      await this.invalidateSearchCache();

      logger.info('Service completion recorded', { id, userId, userType });
      return updated;
    } catch (error: any) {
      logger.error('Failed to complete service', { error: error.message, id, userId });
      if (error instanceof ValidationError || error instanceof NotFoundError || error instanceof AuthorizationError) {
        throw error;
      }
      throw new InternalError('Failed to complete service');
    }
  }

  async cancelService(id: number, userId: number, userType: 'cliente' | 'prestador', reason?: string) {
    try {
      const service = await this.serviceRepository.findById(id);
      if (!service) {
        throw new NotFoundError('Service');
      }

      if (userType === 'cliente' && service.clienteId !== userId) {
        throw new AuthorizationError('Only the client can cancel this service');
      }
      if (userType === 'prestador' && service.prestadorId !== userId) {
        throw new AuthorizationError('Only the provider can cancel this service');
      }

      if (service.status === 'completed') {
        throw new ValidationError('Cannot cancel a completed service');
      }

      if (service.status === 'cancelled') {
        throw new ValidationError('Service is already cancelled');
      }

      const updateData: Partial<Servico> = {
        status: 'cancelled',
        canceladoPor: userType,
        canceladoEm: new Date(),
        motivoCancelamento: reason,
      };

      const updated = await this.serviceRepository.update(id, updateData);
      await this.invalidateSearchCache();

      logger.info('Service cancelled', { id, userId, userType, reason });
      return updated;
    } catch (error: any) {
      logger.error('Failed to cancel service', { error: error.message, id, userId });
      if (error instanceof ValidationError || error instanceof NotFoundError || error instanceof AuthorizationError) {
        throw error;
      }
      throw new InternalError('Failed to cancel service');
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

  async getProviderOrders(providerId: number) {
    try {
      if (!providerId || isNaN(providerId) || providerId <= 0) {
        throw new ValidationError('Valid provider ID is required');
      }

      const orders = await this.serviceRepository.findByProviderId(providerId);
      return orders;
    } catch (error: any) {
      logger.error('Failed to get provider orders', { error: error.message, providerId });
      if (error instanceof ValidationError) {
        throw error;
      }
      throw new InternalError('Failed to retrieve provider orders');
    }
  }

  async getAvailableOrdersForProvider(
    providerId: number,
    providerCategories: number[],
    providerLat?: number,
    providerLon?: number,
    raioKm?: number,
    page: number = 1,
    pageSize: number = 20
  ) {
    try {
      if (!providerId) {
        throw new ValidationError('Provider ID is required');
      }

      return await this.serviceRepository.findAvailableOrdersForProvider(
        providerId,
        providerCategories || [],
        providerLat,
        providerLon,
        raioKm || 10,
        page,
        pageSize
      );
    } catch (error: any) {
      logger.error('Failed to get available orders', { error: error.message, providerId });
      if (error instanceof ValidationError) {
        throw error;
      }
      throw new InternalError('Failed to retrieve available orders');
    }
  }

  async getRecommendedOrdersForProvider(
    providerId: number,
    providerCategories: number[],
    providerLat?: number,
    providerLon?: number
  ) {
    try {
      if (!providerId) {
        throw new ValidationError('Provider ID is required');
      }

      return await this.serviceRepository.findRecommendedOrdersForProvider(
        providerId,
        providerCategories || [],
        providerLat,
        providerLon
      );
    } catch (error: any) {
      logger.error('Failed to get recommended orders', { error: error.message, providerId });
      if (error instanceof ValidationError) {
        throw error;
      }
      throw new InternalError('Failed to retrieve recommended orders');
    }
  }

  private async invalidateSearchCache() {
    try {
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
