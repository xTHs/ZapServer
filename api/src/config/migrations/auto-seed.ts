import { AppDataSource } from '../database';
import { Usuario } from '../../models/entities/Usuario';
import { Categoria } from '../../models/entities/Categoria';
import { Servico } from '../../models/entities/Servico';
import * as argon2 from 'argon2';
import * as crypto from 'crypto';

const categories = [
  { nome: 'Limpeza', descricao: 'Serviços de limpeza residencial e comercial', icone: 'cleaning_services' },
  { nome: 'Encanamento', descricao: 'Reparos e instalações hidráulicas', icone: 'plumbing' },
  { nome: 'Elétrica', descricao: 'Instalações e manutenções elétricas', icone: 'electrical_services' },
  { nome: 'Pintura', descricao: 'Pintura residencial e comercial', icone: 'format_paint' },
  { nome: 'Jardinagem', descricao: 'Manutenção de jardins e áreas verdes', icone: 'yard' },
  { nome: 'Marcenaria', descricao: 'Móveis planejados e reparos', icone: 'carpenter' },
  { nome: 'Mudanças', descricao: 'Serviços de mudança e transporte', icone: 'local_shipping' },
  { nome: 'Reformas', descricao: 'Reformas residenciais e comerciais', icone: 'construction' },
];

const mockUsers = [
  { nome: 'João Silva', email: 'joao@test.com', senha: '123456', tipo: 'cliente' },
  { nome: 'Maria Santos', email: 'maria@test.com', senha: '123456', tipo: 'cliente' },
  { nome: 'Pedro Costa', email: 'pedro@test.com', senha: '123456', tipo: 'prestador' },
  { nome: 'Ana Oliveira', email: 'ana@test.com', senha: '123456', tipo: 'prestador' },
];

const mockServices = [
  { titulo: 'Preciso de limpeza completa', descricao: 'Apartamento de 2 quartos precisa de limpeza profunda', endereco_texto: 'Rua das Flores, 123 - São Paulo, SP', preco_estimado: 150.00, categoria: 'Limpeza' },
  { titulo: 'Vazamento na cozinha', descricao: 'Pia da cozinha está vazando, preciso de reparo urgente', endereco_texto: 'Av. Paulista, 1000 - São Paulo, SP', preco_estimado: 200.00, categoria: 'Encanamento' },
  { titulo: 'Instalação de ventilador de teto', descricao: 'Preciso instalar 2 ventiladores de teto na sala e quarto', endereco_texto: 'Rua Augusta, 500 - São Paulo, SP', preco_estimado: 180.00, categoria: 'Elétrica' },
  { titulo: 'Pintura de quarto', descricao: 'Quarto de 12m² precisa de pintura completa', endereco_texto: 'Rua Consolação, 800 - São Paulo, SP', preco_estimado: 300.00, categoria: 'Pintura' },
  { titulo: 'Manutenção de jardim', descricao: 'Corte de grama e poda de árvores', endereco_texto: 'Rua dos Jardins, 200 - São Paulo, SP', preco_estimado: 120.00, categoria: 'Jardinagem' },
  { titulo: 'Montagem de móveis', descricao: 'Preciso montar guarda-roupa e cama box', endereco_texto: 'Rua Vergueiro, 300 - São Paulo, SP', preco_estimado: 100.00, categoria: 'Marcenaria' },
];

export async function autoSeedDatabase() {
  try {
    const categoriaRepo = AppDataSource.getRepository(Categoria);
    const usuarioRepo = AppDataSource.getRepository(Usuario);
    const servicoRepo = AppDataSource.getRepository(Servico);

    console.log('🔍 Checking database...');

    // 1. Seed Categorias
    const categoriaCount = await categoriaRepo.count();
    console.log(`📊 Found ${categoriaCount} categories`);
    if (categoriaCount === 0) {
      console.log('🌱 Seeding categories...');
      for (const cat of categories) {
        await categoriaRepo.save(cat);
      }
      console.log(`✅ ${categories.length} categories created`);
    } else {
      console.log('✅ Categories already exist');
    }

    // 2. Seed Usuários
    const usuarioCount = await usuarioRepo.count();
    console.log(`📊 Found ${usuarioCount} users`);
    if (usuarioCount === 0) {
      console.log('🌱 Seeding users...');
      for (const user of mockUsers) {
        const hashedPassword = await argon2.hash(user.senha);
        await usuarioRepo.save({
          nome: user.nome,
          email: user.email,
          emailNormSha: crypto.createHash('sha256').update(user.email.toLowerCase()).digest('hex'),
          senhaHash: hashedPassword,
          tipo: user.tipo as 'cliente' | 'prestador',
        });
      }
      console.log(`✅ ${mockUsers.length} users created (senha: 123456)`);
    } else {
      console.log('✅ Users already exist');
    }

    // 3. Seed Serviços
    const servicoCount = await servicoRepo.count();
    console.log(`📊 Found ${servicoCount} services`);
    if (servicoCount === 0) {
      console.log('🌱 Seeding services...');
      const cliente = await usuarioRepo.findOne({ where: { email: 'joao@test.com' } });
      if (!cliente) {
        console.log('⚠️ No client user found, skipping services');
      } else {
        for (const service of mockServices) {
          const categoria = await categoriaRepo.findOne({ where: { nome: service.categoria } });
          if (categoria) {
            await servicoRepo.save({
              titulo: service.titulo,
              descricao: service.descricao,
              enderecoTexto: service.endereco_texto,
              precoEstimado: service.preco_estimado,
              status: 'open',
              categoriaId: categoria.id,
              clienteId: cliente.id,
            });
          }
        }
        console.log(`✅ ${mockServices.length} services created`);
      }
    } else {
      console.log('✅ Services already exist');
    }
    
    console.log('✅ Database ready!');
  } catch (error) {
    console.error('❌ Auto-seed failed:', error);
  }
}
