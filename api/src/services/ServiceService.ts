import { ServiceRepository, SearchParams } from '@/repositories/ServiceRepository';
import { redisClient } from '@/config/redis';
import { AppDataSource } from '@/config/database';
import { ServiceCounters } from '@/models/entities/ServiceCounters';
import { Servico } from '@/models/entities/Servico';

export class ServiceService {
  private serviceRepository = new ServiceRepository();
  private countersRepository = AppDataSource.getRepository(ServiceCounters);

  async search(params: SearchParams) {
    const cacheKey = `services:search:v1:${params.categoria_id || ''}:${params.lat || ''}:${params.lon || ''}:${params.raio_km || ''}:${params.page}:${params.q || ''}`;

    // Try cache first
    const cached = await redisClient.get(cacheKey);
    if (cached) {
      return JSON.parse(cached);
    }

    const result = await this.serviceRepository.search(params);

    // Cache for 60 seconds
    await redisClient.setEx(cacheKey, 60, JSON.stringify(result));

    return result;
  }

  async getById(id: number) {
    const service = await this.serviceRepository.findById(id);
    if (!service) {
      throw new Error('Serviço não encontrado');
    }
    return service;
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
    const service = await this.serviceRepository.findById(id);
    if (!service) {
      throw new Error('Serviço não encontrado');
    }

    if (service.clienteId !== userId) {
      throw new Error('Acesso negado');
    }

    const updated = await this.serviceRepository.update(id, data);
    await this.invalidateSearchCache();
    return updated;
  }

  async delete(id: number, userId: number) {
    const service = await this.serviceRepository.findById(id);
    if (!service) {
      throw new Error('Serviço não encontrado');
    }

    if (service.clienteId !== userId) {
      throw new Error('Acesso negado');
    }

    await this.serviceRepository.update(id, { status: 'cancelled' } as Partial<Servico>);
    await this.invalidateSearchCache();
  }

  private async invalidateSearchCache() {
    const keys = await redisClient.keys('services:search:v1:*');
    if (keys.length > 0) {
      await redisClient.del(keys);
    }
    await redisClient.del('services:carousel:v1');
  }
}
