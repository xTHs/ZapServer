import { DataSource } from 'typeorm';
import { Usuario } from '@/models/entities/Usuario';
import { Categoria } from '@/models/entities/Categoria';
import { Servico } from '@/models/entities/Servico';
import { ServiceCounters } from '@/models/entities/ServiceCounters';
import { Mensagem } from '@/models/entities/Mensagem';
import { MensagemRead } from '@/models/entities/MensagemRead';
import { Avaliacao } from '@/models/entities/Avaliacao';
import { Midia } from '@/models/entities/Midia';
import { PaymentMethod } from '@/models/entities/PaymentMethod';

// Validate database URL
const validateDatabaseUrl = (): string => {
  const url = process.env.DATABASE_URL;
  if (!url) {
    throw new Error('DATABASE_URL environment variable is required');
  }
  return url;
};

export const AppDataSource = new DataSource({
  type: 'postgres',
  url: validateDatabaseUrl(),
  synchronize: false,
  logging: process.env.NODE_ENV === 'development',
  connectTimeoutMS: 10000,
  maxQueryExecutionTime: 5000,
  entities: [
    Usuario,
    Categoria,
    Servico,
    ServiceCounters,
    Mensagem,
    MensagemRead,
    Avaliacao,
    Midia,
    PaymentMethod,
  ],
  migrations: [],
  subscribers: [],
});
