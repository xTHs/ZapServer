const sqlite3 = require('sqlite3').verbose();
const fs = require('fs');
const path = require('path');

const dbPath = path.join(__dirname, '..', 'data', 'zapserver.sqlite');

// Remove existing database
if (fs.existsSync(dbPath)) {
  fs.unlinkSync(dbPath);
  console.log('Removed existing database');
}

// Create new database
const db = new sqlite3.Database(dbPath);

db.serialize(() => {
  // Create core schema (simulate PostgreSQL schema)
  console.log('Creating tables...');

  // Usuario table (compatible with API)
  db.run(`
    CREATE TABLE usuario (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome VARCHAR(255) NOT NULL,
      email TEXT UNIQUE NOT NULL,
      email_norm_sha VARCHAR(64) UNIQUE NOT NULL,
      telefone_encrypted TEXT,
      senha_hash TEXT NOT NULL,
      tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('cliente', 'prestador')),
      latitude DECIMAL(10,8),
      longitude DECIMAL(11,8),
      raio_km INTEGER DEFAULT 10,
      ativo BOOLEAN DEFAULT 1,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `);

  // Categoria table
  db.run(`
    CREATE TABLE categoria (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome VARCHAR(255) NOT NULL,
      descricao TEXT,
      icone VARCHAR(255),
      ativo BOOLEAN DEFAULT 1,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `);

  // Servico table (compatible with API)
  db.run(`
    CREATE TABLE servico (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      cliente_id INTEGER NOT NULL,
      prestador_id INTEGER,
      categoria_id INTEGER NOT NULL,
      titulo VARCHAR(255) NOT NULL,
      descricao TEXT,
      preco_estimado DECIMAL(10,2),
      endereco_texto TEXT,
      latitude DECIMAL(10,8),
      longitude DECIMAL(11,8),
      horario_previsto DATETIME,
      status VARCHAR(20) DEFAULT 'draft' CHECK (status IN ('draft', 'open', 'assigned', 'in_progress', 'completed', 'cancelled')),
      posted_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (cliente_id) REFERENCES usuario(id),
      FOREIGN KEY (prestador_id) REFERENCES usuario(id),
      FOREIGN KEY (categoria_id) REFERENCES categoria(id)
    )
  `);

  // Mensagem table
  db.run(`
    CREATE TABLE mensagem (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      servico_id INTEGER NOT NULL,
      remetente_id INTEGER NOT NULL,
      destinatario_id INTEGER NOT NULL,
      conteudo TEXT NOT NULL,
      tipo VARCHAR(20) DEFAULT 'text' CHECK (tipo IN ('text', 'image', 'file')),
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (servico_id) REFERENCES servico(id),
      FOREIGN KEY (remetente_id) REFERENCES usuario(id),
      FOREIGN KEY (destinatario_id) REFERENCES usuario(id)
    )
  `);

  // MensagemRead table
  db.run(`
    CREATE TABLE mensagem_read (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      mensagem_id INTEGER NOT NULL,
      usuario_id INTEGER NOT NULL,
      read_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (mensagem_id) REFERENCES mensagem(id),
      FOREIGN KEY (usuario_id) REFERENCES usuario(id),
      UNIQUE(mensagem_id, usuario_id)
    )
  `);

  // Avaliacao table
  db.run(`
    CREATE TABLE avaliacao (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      servico_id INTEGER NOT NULL,
      avaliador_id INTEGER NOT NULL,
      avaliado_id INTEGER NOT NULL,
      nota INTEGER NOT NULL CHECK (nota >= 1 AND nota <= 5),
      comentario TEXT,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (servico_id) REFERENCES servico(id),
      FOREIGN KEY (avaliador_id) REFERENCES usuario(id),
      FOREIGN KEY (avaliado_id) REFERENCES usuario(id)
    )
  `);

  // Midia table
  db.run(`
    CREATE TABLE midia (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      servico_id INTEGER,
      mensagem_id INTEGER,
      tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('image', 'video', 'document')),
      url TEXT NOT NULL,
      nome_original VARCHAR(255),
      tamanho INTEGER,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (servico_id) REFERENCES servico(id),
      FOREIGN KEY (mensagem_id) REFERENCES mensagem(id)
    )
  `);

  // PaymentMethod table
  db.run(`
    CREATE TABLE payment_method (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      usuario_id INTEGER NOT NULL,
      tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('pix', 'credit_card', 'debit_card')),
      dados_encrypted TEXT NOT NULL,
      ativo BOOLEAN DEFAULT 1,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (usuario_id) REFERENCES usuario(id)
    )
  `);

  // ServiceCounters table
  db.run(`
    CREATE TABLE service_counters (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      servico_id INTEGER NOT NULL,
      visualizacoes INTEGER DEFAULT 0,
      interessados INTEGER DEFAULT 0,
      updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (servico_id) REFERENCES servico(id)
    )
  `);

  // Insert sample categories
  const categories = [
    ['Limpeza', 'Serviços de limpeza residencial e comercial', 'cleaning'],
    ['Elétrica', 'Instalações e reparos elétricos', 'electrical'],
    ['Encanamento', 'Serviços hidráulicos e encanamento', 'plumbing'],
    ['Jardinagem', 'Cuidados com jardins e plantas', 'gardening'],
    ['Pintura', 'Pintura residencial e comercial', 'painting'],
    ['Marcenaria', 'Móveis e trabalhos em madeira', 'carpentry']
  ];

  const stmt = db.prepare('INSERT INTO categoria (nome, descricao, icone) VALUES (?, ?, ?)');
  categories.forEach(cat => stmt.run(cat));
  stmt.finalize();

  console.log('Database recreated successfully!');
  console.log('Tables created:');
  console.log('- usuario (compatible with API)');
  console.log('- categoria');
  console.log('- servico (compatible with API)');
  console.log('- mensagem');
  console.log('- mensagem_read');
  console.log('- avaliacao');
  console.log('- midia');
  console.log('- payment_method');
  console.log('- service_counters');
  console.log('Sample categories inserted.');
});

db.close();