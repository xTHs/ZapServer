import { Repository } from 'typeorm';
import { AppDataSource } from '@/config/database';
import { Servico } from '@/models/entities/Servico';
import { logger } from '@/utils/logger';

export interface SearchParams {
  q?: string;
  categoria_id?: number;
  lat?: number;
  lon?: number;
  raio_km?: number;
  page: number;
  pageSize: number;
}

export class ServiceRepository {
  private repository: Repository<Servico>;

  constructor() {
    try {
      this.repository = AppDataSource.getRepository(Servico);
    } catch (error: any) {
      logger.error('Failed to initialize ServiceRepository', { error: error.message });
      throw error;
    }
  }

  async search(params: SearchParams) {
    try {
      const { q, categoria_id, lat, lon, raio_km, page, pageSize } = params;
      const offset = (page - 1) * pageSize;

      // Optimize query with proper indexing
      let query = this.repository
        .createQueryBuilder('s')
        .select([
          's.id',
          's.titulo',
          's.descricao',
          's.precoEstimado',
          's.status',
          's.postedAt',
          's.categoriaId',
          's.clienteId',
          's.enderecoTexto',
          's.latitude',
          's.longitude',
        ])
        .where('s.status IN (:...statuses)', { statuses: ['draft', 'open', 'assigned', 'aceito', 'in_progress'] });
      
      logger.info('Search query params', { params, statuses: ['draft', 'open', 'assigned', 'aceito', 'in_progress'] });

      // Category filter (indexed)
      if (categoria_id) {
        query = query.andWhere('s.categoriaId = :categoria_id', { categoria_id });
      }

      // Text search (limit search term length)
      if (q) {
        const searchTerm = q.substring(0, 100); // Limit search term
        query = query.andWhere('(s.titulo ILIKE :q OR s.descricao ILIKE :q)', {
          q: `%${searchTerm}%`,
        });
      }

      // Geo search with validation (SQLite compatible)
      if (lat && lon && raio_km) {
        if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
          throw new Error('Invalid coordinates');
        }
        if (raio_km > 100) {
          throw new Error('Search radius too large');
        }

        // Simple distance calculation for SQLite (Haversine formula approximation)
        const latDiff = raio_km / 111; // Roughly 111km per degree of latitude
        const lonDiff = raio_km / (111 * Math.cos(lat * Math.PI / 180));
        
        query = query
          .andWhere('s.latitude BETWEEN :minLat AND :maxLat', {
            minLat: lat - latDiff,
            maxLat: lat + latDiff,
          })
          .andWhere('s.longitude BETWEEN :minLon AND :maxLon', {
            minLon: lon - lonDiff,
            maxLon: lon + lonDiff,
          })
          .orderBy('s.postedAt', 'DESC');
      } else {
        query = query.orderBy('s.postedAt', 'DESC');
      }

      const [services, total] = await query
        .skip(offset)
        .take(Math.min(pageSize, 100)) // Limit page size
        .getManyAndCount();

      logger.info('Search results', { total, servicesCount: services.length });

      const response = {
        data: services,
        total,
        page,
        pageSize,
        totalPages: Math.ceil(total / pageSize),
      };
      
      logger.info('Search response', { response });
      return response;
    } catch (error: any) {
      logger.error('Service search failed', { error: error.message, params });
      throw error;
    }
  }

  async findById(id: number) {
    try {
      if (!id || id <= 0) {
        throw new Error('Valid service ID is required');
      }

      return await this.repository.findOne({
        where: { id }
      });
    } catch (error: any) {
      logger.error('Failed to find service by ID', { error: error.message, id });
      throw error;
    }
  }

  async create(data: Partial<Servico>) {
    const service = this.repository.create(data);
    return this.repository.save(service);
  }

  async update(id: number, data: Partial<Servico>) {
    await this.repository.update(id, data);
    return this.findById(id);
  }

  async getCarousel(limit = 10) {
    try {
      const safeLimit = Math.min(Math.max(limit, 1), 20); // Between 1 and 20

      return await this.repository
        .createQueryBuilder('s')
        .select(['s.id', 's.titulo', 's.descricao', 's.precoEstimado', 's.postedAt'])
        .where('s.status = :status', { status: 'open' })
        .orderBy('s.postedAt', 'DESC')
        .limit(safeLimit)
        .getMany();
    } catch (error: any) {
      logger.error('Failed to get carousel services', { error: error.message, limit });
      throw error;
    }
  }

  async findByProviderId(providerId: number) {
    try {
      if (!providerId || providerId <= 0) {
        throw new Error('Valid provider ID is required');
      }

      return await this.repository.find({
        where: { prestadorId: providerId },
        order: { updatedAt: 'DESC' },
      });
    } catch (error: any) {
      logger.error('Failed to find services by provider ID', { error: error.message, providerId });
      throw error;
    }
  }

  async findAvailableOrdersForProvider(
    providerId: number,
    providerCategories: number[],
    providerLat?: number,
    providerLon?: number,
    raioKm: number = 10,
    page: number = 1,
    pageSize: number = 20
  ) {
    try {
      const offset = (page - 1) * pageSize;

      let query = this.repository
        .createQueryBuilder('s')
        .where('s.status = :status', { status: 'open' })
        .andWhere('s.prestadorId IS NULL');

      if (providerCategories && providerCategories.length > 0) {
        query = query.andWhere('s.categoriaId IN (:...categories)', { categories: providerCategories });
      }

      query = query.orderBy('s.postedAt', 'DESC');

      // Geo filter if provider has location
      if (providerLat && providerLon) {
        const latDiff = raioKm / 111;
        const lonDiff = raioKm / (111 * Math.cos(providerLat * Math.PI / 180));
        
        query = query
          .andWhere('s.latitude BETWEEN :minLat AND :maxLat', {
            minLat: providerLat - latDiff,
            maxLat: providerLat + latDiff,
          })
          .andWhere('s.longitude BETWEEN :minLon AND :maxLon', {
            minLon: providerLon - lonDiff,
            maxLon: providerLon + lonDiff,
          });
      }

      const [services, total] = await query
        .skip(offset)
        .take(Math.min(pageSize, 100))
        .getManyAndCount();

      return { data: services, total, page, pageSize, totalPages: Math.ceil(total / pageSize) };
    } catch (error: any) {
      logger.error('Failed to find available orders', { error: error.message, providerId });
      throw error;
    }
  }

  async findRecommendedOrdersForProvider(
    providerId: number,
    providerCategories: number[],
    providerLat?: number,
    providerLon?: number,
    limit: number = 10
  ) {
    try {
      const safeLimit = Math.min(Math.max(limit, 1), 20);

      let query = this.repository
        .createQueryBuilder('s')
        .where('s.status = :status', { status: 'open' })
        .andWhere('s.prestadorId IS NULL');

      if (providerCategories && providerCategories.length > 0) {
        query = query.andWhere('s.categoriaId IN (:...categories)', { categories: providerCategories });
      }

      query = query.orderBy('s.postedAt', 'DESC');

      if (providerLat && providerLon) {
        const raioKm = 15;
        const latDiff = raioKm / 111;
        const lonDiff = raioKm / (111 * Math.cos(providerLat * Math.PI / 180));
        
        query = query
          .andWhere('s.latitude BETWEEN :minLat AND :maxLat', {
            minLat: providerLat - latDiff,
            maxLat: providerLat + latDiff,
          })
          .andWhere('s.longitude BETWEEN :minLon AND :maxLon', {
            minLon: providerLon - lonDiff,
            maxLon: providerLon + lonDiff,
          });
      }

      return await query.limit(safeLimit).getMany();
    } catch (error: any) {
      logger.error('Failed to find recommended orders', { error: error.message, providerId });
      throw error;
    }
  }
}

