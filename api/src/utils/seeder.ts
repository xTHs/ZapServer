import { AppDataSource } from '@/config/database';
import { Usuario } from '@/models/entities/Usuario';
import { Servico } from '@/models/entities/Servico';
import { PaymentMethod } from '@/models/entities/PaymentMethod';
import { hash } from 'argon2';
import crypto from 'crypto';

function hashEmail(email: string): string {
  return crypto.createHash('sha256').update(email.toLowerCase().trim()).digest('hex');
}

export async function seedDatabase() {
  const usuarioRepo = AppDataSource.getRepository(Usuario);
  const servicoRepo = AppDataSource.getRepository(Servico);
  const paymentMethodRepo = AppDataSource.getRepository(PaymentMethod);

  const existingServices = await servicoRepo.count();
  if (existingServices > 0) {
    console.log('Database already seeded, skipping...');
    return;
  }

  console.log('Seeding database...');

  // Gerar hashes de senha com Argon2
  const senhaHash = await hash('123456');

  const usuariosData: any[] = [
    {
      nome: 'João Silva',
      email: 'joao@example.com',
      emailNormSha: hashEmail('joao@example.com'),
      senhaHash: senhaHash,
      telefoneEncrypted: null,
      tipo: 'cliente',
      latitude: -23.5505,
      longitude: -46.6333,
      raioKm: 10,
      ativo: true,
    },
    {
      nome: 'Maria',
      email: 'maria@example.com',
      emailNormSha: hashEmail('maria@example.com'),
      senhaHash: senhaHash,
      telefoneEncrypted: null,
      tipo: 'prestador',
      latitude: -23.5489,
      longitude: -46.6388,
      raioKm: 15,
      ativo: true,
    },
    {
      nome: 'Pedro',
      email: 'pedro@example.com',
      emailNormSha: hashEmail('pedro@example.com'),
      senhaHash: senhaHash,
      telefoneEncrypted: null,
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
      senhaHash: senhaHash,
      telefoneEncrypted: null,
      tipo: 'cliente',
      latitude: -23.5558,
      longitude: -46.6396,
      raioKm: 10,
      ativo: true,
    },
  ];

  const usuarios = await usuarioRepo.save(usuariosData);

  // Serviços abertos (sem prestador)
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
  ]);

  // Serviços em progresso (com prestador)
  await servicoRepo.save([
    {
      clienteId: usuarios[3].id,
      prestadorId: usuarios[1].id,
      categoriaId: 4,
      titulo: 'Poda de árvores no jardim',
      descricao: 'Preciso podar 3 árvores grandes no jardim',
      precoEstimado: 300.0,
      enderecoTexto: 'Av. Rebouças, 2000 - São Paulo',
      latitude: -23.5615,
      longitude: -46.6565,
      status: 'in_progress',
    },
    {
      clienteId: usuarios[0].id,
      prestadorId: usuarios[2].id,
      categoriaId: 5,
      titulo: 'Pintura de quarto',
      descricao: 'Pintar um quarto de 12m² com tinta fornecida',
      precoEstimado: 250.0,
      enderecoTexto: 'Rua Oscar Freire, 100 - São Paulo',
      latitude: -23.5505,
      longitude: -46.6333,
      status: 'in_progress',
    },
  ]);

  // Serviços concluídos
  const now = new Date();
  const yesterday = new Date(now.getTime() - 24 * 60 * 60 * 1000);
  
  await servicoRepo.save([
    {
      clienteId: usuarios[0].id,
      prestadorId: usuarios[1].id,
      categoriaId: 1,
      titulo: 'Limpeza de casa concluída',
      descricao: 'Limpeza completa realizada com sucesso',
      precoEstimado: 200.0,
      enderecoTexto: 'Rua A, 100 - São Paulo',
      latitude: -23.5505,
      longitude: -46.6333,
      status: 'completed',
      clienteConcluiu: true,
      prestadorConcluiu: true,
      clienteConcluiuEm: yesterday,
      prestadorConcluiuEm: yesterday,
    },
    {
      clienteId: usuarios[3].id,
      prestadorId: usuarios[2].id,
      categoriaId: 2,
      titulo: 'Instalação de ar condicionado',
      descricao: 'Ar condicionado instalado e testado',
      precoEstimado: 500.0,
      enderecoTexto: 'Rua B, 200 - São Paulo',
      latitude: -23.5558,
      longitude: -46.6396,
      status: 'completed',
      clienteConcluiu: true,
      prestadorConcluiu: true,
      clienteConcluiuEm: yesterday,
      prestadorConcluiuEm: yesterday,
    },
    {
      clienteId: usuarios[0].id,
      prestadorId: usuarios[1].id,
      categoriaId: 3,
      titulo: 'Reparo de encanamento',
      descricao: 'Encanamento consertado com sucesso',
      precoEstimado: 150.0,
      enderecoTexto: 'Rua C, 300 - São Paulo',
      latitude: -23.5489,
      longitude: -46.6388,
      status: 'completed',
      clienteConcluiu: true,
      prestadorConcluiu: true,
      clienteConcluiuEm: yesterday,
      prestadorConcluiuEm: yesterday,
    },
  ]);

  // Serviços cancelados
  await servicoRepo.save([
    {
      clienteId: usuarios[3].id,
      prestadorId: usuarios[2].id,
      categoriaId: 4,
      titulo: 'Jardinagem cancelada',
      descricao: 'Serviço cancelado pelo cliente',
      precoEstimado: 180.0,
      enderecoTexto: 'Rua D, 400 - São Paulo',
      latitude: -23.5615,
      longitude: -46.6565,
      status: 'cancelled',
      canceladoPor: 'cliente',
      canceladoEm: yesterday,
      motivoCancelamento: 'Mudança de planos',
    },
    {
      clienteId: usuarios[0].id,
      prestadorId: usuarios[1].id,
      categoriaId: 5,
      titulo: 'Pintura cancelada',
      descricao: 'Serviço cancelado pelo prestador',
      precoEstimado: 220.0,
      enderecoTexto: 'Rua E, 500 - São Paulo',
      latitude: -23.5505,
      longitude: -46.6333,
      status: 'cancelled',
      canceladoPor: 'prestador',
      canceladoEm: yesterday,
      motivoCancelamento: 'Indisponibilidade',
    },
  ]);

  // Adicionar métodos de pagamento (PIX)
  await paymentMethodRepo.save([
    {
      usuarioId: usuarios[0].id,
      tipo: 'pix',
      dadosEncrypted: 'joao@example.com',
      ativo: true,
    },
    {
      usuarioId: usuarios[1].id,
      tipo: 'pix',
      dadosEncrypted: '12345678901234567890123456789012',
      ativo: true,
    },
    {
      usuarioId: usuarios[3].id,
      tipo: 'pix',
      dadosEncrypted: 'ana@example.com',
      ativo: true,
    },
  ]);

  console.log('✅ Database seeded successfully!');
  console.log('Prestadores:');
  console.log('  maria@example.com / 123456');
  console.log('  pedro@example.com / 123456');
}
