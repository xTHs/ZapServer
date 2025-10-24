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
          's.preco_estimado',
          's.status',
          's.posted_at',
          's.categoria_id',
        ])
        .where('s.status IN (:...statuses)', { statuses: ['open', 'assigned'] });

      // Category filter (indexed)
      if (categoria_id) {
        query = query.andWhere('s.categoria_id = :categoria_id', { categoria_id });
      }

      // Text search (limit search term length)
      if (q) {
        const searchTerm = q.substring(0, 100); // Limit search term
        query = query.andWhere('(s.titulo ILIKE :q OR s.descricao ILIKE :q)', { 
          q: `%${searchTerm}%` 
        });
      }

      // Geo search with validation
      if (lat && lon && raio_km) {
        if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
          throw new Error('Invalid coordinates');
        }
        if (raio_km > 100) {
          throw new Error('Search radius too large');
        }
        
        const raio_m = raio_km * 1000;
        query = query
          .andWhere('ST_DWithin(s.location, ST_MakePoint(:lon, :lat)::geography, :raio_m)', {
            lat,
            lon,
            raio_m,
          })
          .addSelect(
            'ST_Distance(s.location, ST_MakePoint(:lon, :lat)::geography) / 1000',
            'distancia_km'
          )
          .orderBy('distancia_km', 'ASC');
      } else {
        query = query.orderBy('s.posted_at', 'DESC');
      }

      const [services, total] = await query
        .skip(offset)
        .take(Math.min(pageSize, 100)) // Limit page size
        .getManyAndCount();

      return {
        data: services,
        total,
        page,
        pageSize,
        totalPages: Math.ceil(total / pageSize),
      };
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
      
      return await this.repository
        .createQueryBuilder('s')
        .leftJoinAndSelect('s.categoria', 'c')
        .leftJoinAndSelect('s.cliente', 'cl')
        .where('s.id = :id', { id })
        .getOne();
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
        .select([
          's.id',
          's.titulo',
          's.descricao',
          's.preco_estimado',
          's.posted_at',
        ])
        .where('s.status = :status', { status: 'open' })
        .orderBy('s.posted_at', 'DESC')
        .limit(safeLimit)
        .getMany();
    } catch (error: any) {
      logger.error('Failed to get carousel services', { error: error.message, limit });
      throw error;
    }
  }
}
