import { Repository } from 'typeorm';
import { AppDataSource } from '@/config/database';
import { Servico } from '@/models/entities/Servico';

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
    this.repository = AppDataSource.getRepository(Servico);
  }

  async search(params: SearchParams) {
    const { q, categoria_id, lat, lon, raio_km, page, pageSize } = params;
    const offset = (page - 1) * pageSize;

    let query = this.repository
      .createQueryBuilder('s')
      .leftJoinAndSelect('s.categoria', 'c')
      .leftJoinAndSelect('s.counters', 'sc')
      .where('s.status IN (:...statuses)', { statuses: ['open', 'assigned'] });

    // Category filter
    if (categoria_id) {
      query = query.andWhere('s.categoria_id = :categoria_id', { categoria_id });
    }

    // Text search
    if (q) {
      query = query.andWhere(
        '(s.titulo ILIKE :q OR s.descricao ILIKE :q)',
        { q: `%${q}%` }
      );
    }

    // Geo search
    if (lat && lon && raio_km) {
      const raio_m = raio_km * 1000;
      query = query
        .andWhere(
          'ST_DWithin(s.location, ST_MakePoint(:lon, :lat)::geography, :raio_m)',
          { lat, lon, raio_m }
        )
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
      .take(pageSize)
      .getManyAndCount();

    return {
      data: services,
      total,
      page,
      pageSize,
      totalPages: Math.ceil(total / pageSize)
    };
  }

  async findById(id: number) {
    return this.repository
      .createQueryBuilder('s')
      .leftJoinAndSelect('s.categoria', 'c')
      .leftJoinAndSelect('s.cliente', 'cl')
      .leftJoinAndSelect('s.prestador', 'pr')
      .leftJoinAndSelect('s.counters', 'sc')
      .where('s.id = :id', { id })
      .getOne();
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
    return this.repository
      .createQueryBuilder('s')
      .leftJoinAndSelect('s.categoria', 'c')
      .leftJoinAndSelect('s.counters', 'sc')
      .where('s.status = :status', { status: 'open' })
      .orderBy('s.posted_at', 'DESC')
      .limit(limit)
      .getMany();
  }
}