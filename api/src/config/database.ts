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
import { ServicoPrestador } from '@/models/entities/ServicoPrestador';

export const AppDataSource = new DataSource({
  type: 'sqlite',
  database: './data/zapserver.sqlite',
  synchronize: true,
  logging: process.env.NODE_ENV === 'development',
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
    ServicoPrestador,
  ],
  migrations: [],
  subscribers: [],
});
