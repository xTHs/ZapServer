import { AppDataSource } from '@/config/database';
import { Usuario } from '@/models/entities/Usuario';
import { Servico } from '@/models/entities/Servico';
import crypto from 'crypto';

function hashEmail(email: string): string {
  return crypto.createHash('sha256').update(email.toLowerCase().trim()).digest('hex');
}

const fakePasswordHash = '$argon2id$v=19$m=65536,t=3,p=4$fake$fakehashfakehashfakehashfakehash';

export async function seedDatabase() {
  const usuarioRepo = AppDataSource.getRepository(Usuario);
  const servicoRepo = AppDataSource.getRepository(Servico);

  const existingServices = await servicoRepo.count();
  if (existingServices > 0) {
    console.log('Database already seeded, skipping...');
    return;
  }

  console.log('Seeding database...');

  const usuarios = await usuarioRepo.save([
    {
      nome: 'João Silva',
      email: 'joao@example.com',
      emailNormSha: hashEmail('joao@example.com'),
      senhaHash: fakePasswordHash,
      tipo: 'cliente',
      latitude: -23.5505,
      longitude: -46.6333,
      raioKm: 10,
      ativo: true,
    },
    {
      nome: 'Maria Santos',
      email: 'maria@example.com',
      emailNormSha: hashEmail('maria@example.com'),
      senhaHash: fakePasswordHash,
      tipo: 'prestador',
      latitude: -23.5489,
      longitude: -46.6388,
      raioKm: 15,
      ativo: true,
    },
    {
      nome: 'Pedro Costa',
      email: 'pedro@example.com',
      emailNormSha: hashEmail('pedro@example.com'),
      senhaHash: fakePasswordHash,
      tipo: 'prestador',
      latitude: -23.5615,
      longitude: -46.6565,
      raioKm: 20,
      ativo: true,
    },
    {
      nome: 'Ana Lima',
      email: 'ana@example.com',
      emailNormSha: hashEmail('ana@example.com'),
      senhaHash: fakePasswordHash,
      tipo: 'cliente',
      latitude: -23.5558,
      longitude: -46.6396,
      raioKm: 10,
      ativo: true,
    },
  ]);

  await servicoRepo.save([
    {
      clienteId: usuarios[0].id,
      categoriaId: 1,
      titulo: 'Limpeza de apartamento 2 quartos',
      descricao: 'Preciso de limpeza completa incluindo banheiros e cozinha',
      precoEstimado: 150.0,
      enderecoTexto: 'Av. Paulista, 1000 - São Paulo',
      latitude: -23.5505,
      longitude: -46.6333,
      status: 'open',
    },
    {
      clienteId: usuarios[3].id,
      categoriaId: 2,
      titulo: 'Instalação de ventilador de teto',
      descricao: 'Preciso instalar 2 ventiladores de teto na sala',
      precoEstimado: 200.0,
      enderecoTexto: 'Rua Augusta, 500 - São Paulo',
      latitude: -23.5558,
      longitude: -46.6396,
      status: 'open',
    },
    {
      clienteId: usuarios[0].id,
      categoriaId: 3,
      titulo: 'Conserto de torneira vazando',
      descricao: 'Torneira da cozinha está vazando, precisa trocar reparo',
      precoEstimado: 80.0,
      enderecoTexto: 'Rua da Consolação, 300 - São Paulo',
      latitude: -23.5489,
      longitude: -46.6388,
      status: 'open',
    },
    {
      clienteId: usuarios[3].id,
      categoriaId: 4,
      titulo: 'Poda de árvores no jardim',
      descricao: 'Preciso podar 3 árvores grandes no jardim',
      precoEstimado: 300.0,
      enderecoTexto: 'Av. Rebouças, 2000 - São Paulo',
      latitude: -23.5615,
      longitude: -46.6565,
      status: 'open',
    },
    {
      clienteId: usuarios[0].id,
      categoriaId: 5,
      titulo: 'Pintura de quarto',
      descricao: 'Pintar um quarto de 12m² com tinta fornecida',
      precoEstimado: 250.0,
      enderecoTexto: 'Rua Oscar Freire, 100 - São Paulo',
      latitude: -23.5505,
      longitude: -46.6333,
      status: 'open',
    },
  ]);

  console.log('✅ Database seeded successfully!');
}
