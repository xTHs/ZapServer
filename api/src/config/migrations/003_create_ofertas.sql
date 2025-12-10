-- Criar tabela de ofertas
CREATE TABLE IF NOT EXISTS oferta (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    servico_id INTEGER NOT NULL,
    prestador_id INTEGER NOT NULL,
    preco_inicial DECIMAL(10,2) NOT NULL,
    preco_final DECIMAL(10,2),
    descricao TEXT,
    status VARCHAR(20) DEFAULT 'pending',
    aceita_em DATETIME,
    preco_final_enviado_em DATETIME,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (servico_id) REFERENCES servico(id) ON DELETE CASCADE,
    FOREIGN KEY (prestador_id) REFERENCES usuario(id) ON DELETE CASCADE
);

-- Adicionar coluna oferta_aceita_id na tabela servico
ALTER TABLE servico ADD COLUMN oferta_aceita_id INTEGER;

-- Criar índices
CREATE INDEX idx_oferta_servico_id ON oferta(servico_id);
CREATE INDEX idx_oferta_prestador_id ON oferta(prestador_id);
CREATE INDEX idx_oferta_status ON oferta(status);