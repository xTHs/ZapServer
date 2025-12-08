const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const crypto = require('crypto');

const dbPath = path.join(__dirname, '..', 'data', 'zapserver.sqlite');
const db = new sqlite3.Database(dbPath);

// Hash simples para email (compatível com a API)
function hashEmail(email) {
  return crypto.createHash('sha256').update(email.toLowerCase().trim()).digest('hex');
}

// Senha hash fake (argon2 simulado - em produção use argon2 real)
const fakePasswordHash = '$argon2id$v=19$m=65536,t=3,p=4$fake$fakehashfakehashfakehashfakehash';

db.serialize(() => {
  console.log('Seeding database with sample data...');

  // Limpar dados existentes
  db.run('DELETE FROM servico');
  db.run('DELETE FROM usuario');
  db.run('DELETE FROM sqlite_sequence WHERE name IN ("usuario", "servico")');

  console.log('✅ Existing data cleared');

  // Inserir usuários de exemplo
  const usuarios = [
    [1, 'João Silva', 'joao@example.com', hashEmail('joao@example.com'), null, fakePasswordHash, 'cliente', -23.5505, -46.6333, 10, 1],
    [2, 'Maria Santos', 'maria@example.com', hashEmail('maria@example.com'), null, fakePasswordHash, 'prestador', -23.5489, -46.6388, 15, 1],
    [3, 'Pedro Costa', 'pedro@example.com', hashEmail('pedro@example.com'), null, fakePasswordHash, 'prestador', -23.5615, -46.6565, 20, 1],
    [4, 'Ana Lima', 'ana@example.com', hashEmail('ana@example.com'), null, fakePasswordHash, 'cliente', -23.5558, -46.6396, 10, 1],
  ];

  const stmtUsuario = db.prepare('INSERT INTO usuario (id, nome, email, email_norm_sha, telefone_encrypted, senha_hash, tipo, latitude, longitude, raio_km, ativo) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
  usuarios.forEach(u => stmtUsuario.run(u));
  stmtUsuario.finalize();

  // Inserir serviços de exemplo
  const servicos = [
    [1, 1, null, 1, 'Limpeza de apartamento 2 quartos', 'Preciso de limpeza completa incluindo banheiros e cozinha', 150.00, 'Av. Paulista, 1000 - São Paulo', -23.5505, -46.6333, '2024-12-10 14:00:00', 'open'],
    [2, 4, null, 2, 'Instalação de ventilador de teto', 'Preciso instalar 2 ventiladores de teto na sala', 200.00, 'Rua Augusta, 500 - São Paulo', -23.5558, -46.6396, '2024-12-11 09:00:00', 'open'],
    [3, 1, null, 3, 'Conserto de torneira vazando', 'Torneira da cozinha está vazando, precisa trocar reparo', 80.00, 'Rua da Consolação, 300 - São Paulo', -23.5489, -46.6388, '2024-12-09 15:00:00', 'open'],
    [4, 4, null, 4, 'Poda de árvores no jardim', 'Preciso podar 3 árvores grandes no jardim', 300.00, 'Av. Rebouças, 2000 - São Paulo', -23.5615, -46.6565, '2024-12-12 08:00:00', 'open'],
    [5, 1, null, 5, 'Pintura de quarto', 'Pintar um quarto de 12m² com tinta fornecida', 250.00, 'Rua Oscar Freire, 100 - São Paulo', -23.5505, -46.6333, '2024-12-13 10:00:00', 'open'],
  ];

  const stmtServico = db.prepare('INSERT INTO servico (id, cliente_id, prestador_id, categoria_id, titulo, descricao, preco_estimado, endereco_texto, latitude, longitude, horario_previsto, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
  servicos.forEach(s => stmtServico.run(s));
  stmtServico.finalize();

  console.log('✅ Sample data inserted:');
  console.log('- 4 users (2 clients, 2 providers)');
  console.log('- 5 services (all open)');
  console.log('- 6 categories (from recreate script)');
});

db.close(() => {
  console.log('Database seeding completed!');
});
