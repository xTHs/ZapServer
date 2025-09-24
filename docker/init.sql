-- EXTENSIONS
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS citext;

-- SCHEMAS
CREATE SCHEMA IF NOT EXISTS core;
CREATE SCHEMA IF NOT EXISTS billing;
CREATE SCHEMA IF NOT EXISTS ops;

-- CORE TABLES
CREATE TABLE core.usuario (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    email CITEXT UNIQUE NOT NULL,
    email_norm_sha VARCHAR(64) UNIQUE NOT NULL,
    telefone_encrypted TEXT,
    senha_hash TEXT NOT NULL,
    tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('cliente', 'prestador')),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    location GEOGRAPHY(POINT,4326),
    raio_km INTEGER DEFAULT 10,
    ativo BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE core.categoria (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    icone VARCHAR(50),
    ativo BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE core.usuario_categoria (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL REFERENCES core.usuario(id) ON DELETE CASCADE,
    categoria_id INTEGER NOT NULL REFERENCES core.categoria(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(usuario_id, categoria_id)
);

CREATE TABLE core.servico (
    id SERIAL PRIMARY KEY,
    cliente_id INTEGER NOT NULL REFERENCES core.usuario(id) ON DELETE CASCADE,
    prestador_id INTEGER REFERENCES core.usuario(id) ON DELETE SET NULL,
    categoria_id INTEGER NOT NULL REFERENCES core.categoria(id),
    titulo VARCHAR(255) NOT NULL,
    descricao TEXT,
    preco_estimado DECIMAL(10,2),
    endereco_texto TEXT,
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    location GEOGRAPHY(POINT,4326),
    horario_previsto TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20) DEFAULT 'draft' CHECK (status IN ('draft', 'open', 'assigned', 'in_progress', 'completed', 'cancelled')),
    posted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE core.service_counters (
    service_id INTEGER PRIMARY KEY REFERENCES core.servico(id) ON DELETE CASCADE,
    msg_count INTEGER DEFAULT 0,
    media_count INTEGER DEFAULT 0,
    rating_count INTEGER DEFAULT 0,
    rating_sum INTEGER DEFAULT 0,
    rating_avg DECIMAL(3,2) DEFAULT 0,
    last_msg_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Partitioned message table
CREATE TABLE core.mensagem (
    id BIGSERIAL,
    service_id INTEGER NOT NULL,
    remetente_id INTEGER NOT NULL REFERENCES core.usuario(id),
    destinatario_id INTEGER REFERENCES core.usuario(id),
    texto TEXT NOT NULL,
    tipo VARCHAR(20) DEFAULT 'user' CHECK (tipo IN ('user', 'bot', 'system')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (id, service_id)
) PARTITION BY HASH (service_id);

CREATE TABLE core.mensagem_0 PARTITION OF core.mensagem FOR VALUES WITH (modulus 4, remainder 0);
CREATE TABLE core.mensagem_1 PARTITION OF core.mensagem FOR VALUES WITH (modulus 4, remainder 1);
CREATE TABLE core.mensagem_2 PARTITION OF core.mensagem FOR VALUES WITH (modulus 4, remainder 2);
CREATE TABLE core.mensagem_3 PARTITION OF core.mensagem FOR VALUES WITH (modulus 4, remainder 3);

CREATE TABLE core.mensagem_read (
    id SERIAL PRIMARY KEY,
    mensagem_id BIGINT NOT NULL,
    service_id INTEGER NOT NULL,
    usuario_id INTEGER NOT NULL REFERENCES core.usuario(id),
    read_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(mensagem_id, service_id, usuario_id)
);

CREATE TABLE core.avaliacao (
    id SERIAL PRIMARY KEY,
    service_id INTEGER NOT NULL REFERENCES core.servico(id) ON DELETE CASCADE,
    avaliador_id INTEGER NOT NULL REFERENCES core.usuario(id),
    avaliado_id INTEGER NOT NULL REFERENCES core.usuario(id),
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comentario TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(service_id, avaliador_id, avaliado_id)
);

-- Partitioned media table
CREATE TABLE core.midia (
    id BIGSERIAL,
    service_id INTEGER NOT NULL,
    usuario_id INTEGER NOT NULL REFERENCES core.usuario(id),
    object_key VARCHAR(500) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    file_size BIGINT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (id, service_id)
) PARTITION BY HASH (service_id);

CREATE TABLE core.midia_0 PARTITION OF core.midia FOR VALUES WITH (modulus 4, remainder 0);
CREATE TABLE core.midia_1 PARTITION OF core.midia FOR VALUES WITH (modulus 4, remainder 1);
CREATE TABLE core.midia_2 PARTITION OF core.midia FOR VALUES WITH (modulus 4, remainder 2);
CREATE TABLE core.midia_3 PARTITION OF core.midia FOR VALUES WITH (modulus 4, remainder 3);

CREATE TABLE core.payment_settings (
    id SERIAL PRIMARY KEY,
    categoria_id INTEGER NOT NULL REFERENCES core.categoria(id),
    taxa_plataforma DECIMAL(5,4) DEFAULT 0.05,
    taxa_pagamento DECIMAL(5,4) DEFAULT 0.03,
    prazo_saque_dias INTEGER DEFAULT 7,
    valor_minimo_saque DECIMAL(10,2) DEFAULT 50.00,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(categoria_id)
);

CREATE TABLE core.usuario_device (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL REFERENCES core.usuario(id) ON DELETE CASCADE,
    device_token VARCHAR(500) NOT NULL,
    platform VARCHAR(20) NOT NULL CHECK (platform IN ('ios', 'android', 'web')),
    ativo BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(usuario_id, device_token)
);

-- BILLING TABLES
CREATE TABLE billing.payment_methods (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL REFERENCES core.usuario(id) ON DELETE CASCADE,
    tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('credit_card', 'debit_card', 'pix', 'bank_transfer')),
    dados_encrypted TEXT NOT NULL,
    last_four_digits VARCHAR(4),
    card_brand VARCHAR(20),
    holder_name VARCHAR(255),
    expiry_month VARCHAR(2),
    expiry_year VARCHAR(4),
    ativo BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Partitioned transactions table
CREATE TABLE billing.transactions (
    id BIGSERIAL,
    service_id INTEGER NOT NULL,
    pagador_id INTEGER NOT NULL REFERENCES core.usuario(id),
    recebedor_id INTEGER NOT NULL REFERENCES core.usuario(id),
    valor DECIMAL(10,2) NOT NULL,
    taxa_plataforma DECIMAL(10,2) DEFAULT 0,
    taxa_pagamento DECIMAL(10,2) DEFAULT 0,
    valor_liquido DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed', 'refunded')),
    payment_method_id INTEGER REFERENCES billing.payment_methods(id),
    external_id VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE billing.transactions_2024 PARTITION OF billing.transactions
FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE billing.transactions_2025 PARTITION OF billing.transactions
FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

CREATE TABLE billing.reconciliation (
    id SERIAL PRIMARY KEY,
    transaction_id BIGINT NOT NULL,
    external_transaction_id VARCHAR(255),
    valor_esperado DECIMAL(10,2) NOT NULL,
    valor_recebido DECIMAL(10,2),
    diferenca DECIMAL(10,2),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'matched', 'discrepancy', 'resolved')),
    processed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- OPS TABLES
CREATE TABLE ops.idempotency_keys (
    key VARCHAR(255) PRIMARY KEY,
    response_body TEXT,
    status_code INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '24 hours')
);

CREATE TABLE ops.outbox (
    id BIGSERIAL PRIMARY KEY,
    event_type VARCHAR(100) NOT NULL,
    aggregate_id VARCHAR(100) NOT NULL,
    payload JSONB NOT NULL,
    processed BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    processed_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE ops.audit_log (
    id BIGSERIAL PRIMARY KEY,
    usuario_id INTEGER REFERENCES core.usuario(id),
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50) NOT NULL,
    resource_id VARCHAR(100),
    old_values JSONB,
    new_values JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- INDEXES
CREATE INDEX idx_usuario_location ON core.usuario USING GIST (location);
CREATE INDEX idx_usuario_email_norm_sha ON core.usuario (email_norm_sha);
CREATE INDEX idx_usuario_tipo ON core.usuario (tipo);

CREATE INDEX idx_servico_location ON core.servico USING GIST (location);
CREATE INDEX idx_servico_categoria_status ON core.servico (categoria_id, status);
CREATE INDEX idx_servico_posted_at ON core.servico (posted_at DESC);
CREATE INDEX idx_servico_cliente_id ON core.servico (cliente_id);
CREATE INDEX idx_servico_prestador_id ON core.servico (prestador_id);

CREATE INDEX idx_mensagem_service_created ON core.mensagem (service_id, created_at DESC);
CREATE INDEX idx_mensagem_remetente ON core.mensagem (remetente_id);

CREATE INDEX idx_midia_service_id ON core.midia (service_id);
CREATE INDEX idx_midia_usuario_id ON core.midia (usuario_id);

CREATE INDEX idx_transactions_service_id ON billing.transactions (service_id);
CREATE INDEX idx_transactions_pagador_id ON billing.transactions (pagador_id);
CREATE INDEX idx_transactions_status ON billing.transactions (status);

CREATE INDEX idx_outbox_processed ON ops.outbox (processed, created_at);
CREATE INDEX idx_audit_log_usuario_id ON ops.audit_log (usuario_id);
CREATE INDEX idx_audit_log_created_at ON ops.audit_log (created_at DESC);

-- TRIGGERS
CREATE OR REPLACE FUNCTION update_location_from_coordinates()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.latitude IS NOT NULL AND NEW.longitude IS NOT NULL THEN
        NEW.location = ST_MakePoint(NEW.longitude, NEW.latitude)::geography;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_usuario_location
    BEFORE INSERT OR UPDATE ON core.usuario
    FOR EACH ROW
    EXECUTE FUNCTION update_location_from_coordinates();

CREATE TRIGGER trigger_servico_location
    BEFORE INSERT OR UPDATE ON core.servico
    FOR EACH ROW
    EXECUTE FUNCTION update_location_from_coordinates();

-- SAMPLE DATA
INSERT INTO core.categoria (nome, descricao, icone) VALUES
('Limpeza', 'Serviços de limpeza residencial e comercial', 'cleaning'),
('Jardinagem', 'Cuidados com jardins e plantas', 'garden'),
('Elétrica', 'Serviços elétricos residenciais', 'electric'),
('Encanamento', 'Serviços hidráulicos', 'plumbing'),
('Pintura', 'Pintura residencial e comercial', 'paint');

INSERT INTO core.payment_settings (categoria_id, taxa_plataforma, taxa_pagamento) 
SELECT id, 0.05, 0.03 FROM core.categoria;