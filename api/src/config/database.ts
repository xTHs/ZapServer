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

const ENTITIES = [
  Usuario,
  Categoria,
  Servico,
  ServiceCounters,
  Mensagem,
  MensagemRead,
  Avaliacao,
  Midia,
  PaymentMethod,
];

const client = (process.env.DB_CLIENT || 'postgres').toLowerCase();

export const AppDataSource = new DataSource(
  client === 'sqlite'
    ? {
        type: 'better-sqlite3',                 // use 'sqlite' se preferir o driver sqlite3
        database: process.env.DB_PATH || './data/zapserver.sqlite',
        synchronize: false,
        logging: process.env.NODE_ENV === 'development',
        entities: ENTITIES,
        migrations: [],
        subscribers: [],
      }
    : {
        type: 'postgres',
        url: process.env.DATABASE_URL,
        synchronize: false,
        logging: process.env.NODE_ENV === 'development',
        entities: ENTITIES,
        migrations: [],
        subscribers: [],
      }
);

// helper: aplicar PRAGMAs quando SQLite
export async function initDatabase() {
  await AppDataSource.initialize();
  if (client === 'sqlite') {
    await AppDataSource.query('PRAGMA foreign_keys = ON;');
    await AppDataSource.query('PRAGMA journal_mode = WAL;');
    await AppDataSource.query('PRAGMA synchronous = NORMAL;');
    await AppDataSource.query('PRAGMA temp_store = MEMORY;');
  }
}