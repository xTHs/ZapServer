
-- Essentials
PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;
PRAGMA temp_store = MEMORY;

-- USERS
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  role TEXT NOT NULL CHECK (role IN ('client','provider','admin')),
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone_encrypted TEXT,
  password_hash TEXT NOT NULL,
  avatar_url TEXT,
  bio TEXT,
  rating_avg REAL NOT NULL DEFAULT 0,
  rating_count INTEGER NOT NULL DEFAULT 0,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);

CREATE TRIGGER IF NOT EXISTS trg_users_updated_at
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
  UPDATE users SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

-- ADDRESSES
CREATE TABLE IF NOT EXISTS addresses (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  street TEXT,
  number TEXT,
  complement TEXT,
  district TEXT,
  city TEXT,
  state TEXT,
  country TEXT,
  zipcode TEXT,
  lat REAL,
  lon REAL,
  is_primary INTEGER NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_addresses_user ON addresses(user_id);
CREATE INDEX IF NOT EXISTS idx_addresses_primary ON addresses(user_id, is_primary);
CREATE INDEX IF NOT EXISTS idx_addresses_geo ON addresses(lat, lon);

-- CATEGORIES
CREATE TABLE IF NOT EXISTS categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  slug TEXT NOT NULL UNIQUE,
  parent_id TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_categories_parent ON categories(parent_id);

-- SERVICES
CREATE TABLE IF NOT EXISTS services (
  id TEXT PRIMARY KEY,
  client_id TEXT NOT NULL,
  provider_id TEXT,
  category_id TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  status TEXT NOT NULL CHECK (status IN (
    'draft','open','assigned','in_progress','completed','canceled'
  )),
  price_cents INTEGER NOT NULL DEFAULT 0 CHECK (price_cents >= 0),
  currency TEXT NOT NULL DEFAULT 'BRL',
  scheduled_at DATETIME,
  address_id TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (client_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (provider_id) REFERENCES users(id) ON DELETE SET NULL,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,
  FOREIGN KEY (address_id) REFERENCES addresses(id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_services_client ON services(client_id);
CREATE INDEX IF NOT EXISTS idx_services_provider ON services(provider_id);
CREATE INDEX IF NOT EXISTS idx_services_category ON services(category_id);
CREATE INDEX IF NOT EXISTS idx_services_status ON services(status);
CREATE INDEX IF NOT EXISTS idx_services_sched ON services(scheduled_at);

CREATE TRIGGER IF NOT EXISTS trg_services_updated_at
AFTER UPDATE ON services
FOR EACH ROW
BEGIN
  UPDATE services SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

-- SERVICE MEDIA
CREATE TABLE IF NOT EXISTS service_media (
  id TEXT PRIMARY KEY,
  service_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('image','video','file')),
  mime_type TEXT,
  storage_path TEXT NOT NULL,
  size_bytes INTEGER,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_media_service ON service_media(service_id);

-- MESSAGES (CHAT)
CREATE TABLE IF NOT EXISTS messages (
  id TEXT PRIMARY KEY,
  service_id TEXT NOT NULL,
  sender_id TEXT NOT NULL,
  content TEXT,
  media_id TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  read_at DATETIME,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
  FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (media_id) REFERENCES service_media(id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_messages_service_time ON messages(service_id, created_at);
CREATE INDEX IF NOT EXISTS idx_messages_sender ON messages(sender_id);

-- SERVICE COUNTERS (1:1)
CREATE TABLE IF NOT EXISTS service_counters (
  service_id TEXT PRIMARY KEY,
  unread_client INTEGER NOT NULL DEFAULT 0,
  unread_provider INTEGER NOT NULL DEFAULT 0,
  last_message_at DATETIME,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
);

-- PAYMENTS
CREATE TABLE IF NOT EXISTS payments (
  id TEXT PRIMARY KEY,
  service_id TEXT NOT NULL,
  provider TEXT NOT NULL CHECK (provider IN ('stripe','mercadopago','pix','card')),
  currency TEXT NOT NULL DEFAULT 'BRL',
  amount_cents INTEGER NOT NULL CHECK (amount_cents >= 0),
  status TEXT NOT NULL CHECK (status IN ('pending','authorized','paid','failed','refunded','canceled')),
  external_id TEXT,
  external_charge_id TEXT,
  receipt_url TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_payments_service ON payments(service_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(status);

CREATE TRIGGER IF NOT EXISTS trg_payments_updated_at
AFTER UPDATE ON payments
FOR EACH ROW
BEGIN
  UPDATE payments SET updated_at = CURRENT_TIMESTAMP WHERE id = OLD.id;
END;

-- WEBHOOK EVENTS
CREATE TABLE IF NOT EXISTS webhook_events (
  id TEXT PRIMARY KEY,
  provider TEXT NOT NULL CHECK (provider IN ('stripe','mercadopago')),
  event_type TEXT NOT NULL,
  signature TEXT,
  payload_json TEXT NOT NULL,
  received_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  handled_at DATETIME
);
CREATE INDEX IF NOT EXISTS idx_webhook_provider_time ON webhook_events(provider, received_at);

-- FINANCIAL TRANSACTIONS
CREATE TABLE IF NOT EXISTS transactions (
  id TEXT PRIMARY KEY,
  service_id TEXT NOT NULL,
  payment_id TEXT,
  type TEXT NOT NULL CHECK (type IN ('debit','credit','refund','fee')),
  amount_cents INTEGER NOT NULL,
  description TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
  FOREIGN KEY (payment_id) REFERENCES payments(id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_tx_service ON transactions(service_id);
CREATE INDEX IF NOT EXISTS idx_tx_payment ON transactions(payment_id);

-- REVIEWS
CREATE TABLE IF NOT EXISTS reviews (
  id TEXT PRIMARY KEY,
  service_id TEXT NOT NULL,
  reviewer_id TEXT NOT NULL,
  reviewee_id TEXT NOT NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
  FOREIGN KEY (reviewer_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (reviewee_id) REFERENCES users(id) ON DELETE CASCADE,
  UNIQUE(service_id, reviewer_id)
);
CREATE INDEX IF NOT EXISTS idx_reviews_reviewee ON reviews(reviewee_id);

-- AVAILABILITY
CREATE TABLE IF NOT EXISTS availability_slots (
  id TEXT PRIMARY KEY,
  provider_id TEXT NOT NULL,
  starts_at DATETIME NOT NULL,
  ends_at DATETIME NOT NULL,
  is_booked INTEGER NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (provider_id) REFERENCES users(id) ON DELETE CASCADE,
  CHECK (ends_at > starts_at)
);
CREATE INDEX IF NOT EXISTS idx_slots_provider_time ON availability_slots(provider_id, starts_at, ends_at);

-- REFRESH TOKENS (if Redis unavailable)
CREATE TABLE IF NOT EXISTS refresh_tokens (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  token TEXT NOT NULL UNIQUE,
  expires_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  revoked_at DATETIME,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_refresh_user ON refresh_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_refresh_expires ON refresh_tokens(expires_at);

-- ACCESS TOKEN REVOCATIONS (JTI)
CREATE TABLE IF NOT EXISTS access_token_revocations (
  jti TEXT PRIMARY KEY,
  expires_at DATETIME NOT NULL,
  revoked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- NOTIFICATIONS
CREATE TABLE IF NOT EXISTS notifications (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  type TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  sent_at DATETIME,
  read_at DATETIME,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_notifications_user_time ON notifications(user_id, created_at);

-- AUDIT LOGS
CREATE TABLE IF NOT EXISTS audit_logs (
  id TEXT PRIMARY KEY,
  user_id TEXT,
  method TEXT NOT NULL,
  path TEXT NOT NULL,
  status INTEGER NOT NULL,
  duration_ms INTEGER,
  ip TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_audit_time ON audit_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_audit_user ON audit_logs(user_id);

-- PAYMENT PROVIDER SETTINGS (minimal seed)
CREATE TABLE IF NOT EXISTS payment_providers (
  provider TEXT PRIMARY KEY CHECK (provider IN ('stripe','mercadopago')),
  enabled INTEGER NOT NULL DEFAULT 0,
  public_key TEXT,
  secret_key TEXT,
  webhook_secret TEXT,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER IF NOT EXISTS trg_payment_providers_u
AFTER UPDATE ON payment_providers
FOR EACH ROW BEGIN
  UPDATE payment_providers SET updated_at = CURRENT_TIMESTAMP WHERE provider = OLD.provider;
END;

INSERT OR IGNORE INTO payment_providers (provider, enabled)
VALUES ('stripe', 0), ('mercadopago', 0);

-- MINIMAL CATEGORY SEED (required for first runs that list categories)
INSERT OR IGNORE INTO categories (id, name, slug) VALUES
  ('cat-clean', 'Limpeza', 'limpeza'),
  ('cat-eletric', 'Elétrica', 'eletrica'),
  ('cat-hydro', 'Hidráulica', 'hidraulica'),
  ('cat-paint', 'Pintura', 'pintura'),
  ('cat-repair', 'Manutenção Geral', 'manutencao-geral');

-- READ MODEL VIEWS (optional but helpful; no heavy annotations)
CREATE VIEW IF NOT EXISTS v_services_overview AS
SELECT s.id,
       s.title,
       s.status,
       s.price_cents,
       s.currency,
       s.scheduled_at,
       s.created_at,
       c.name AS category_name,
       uc.name AS client_name,
       up.name AS provider_name
FROM services s
JOIN categories c ON c.id = s.category_id
JOIN users uc ON uc.id = s.client_id
LEFT JOIN users up ON up.id = s.provider_id;

CREATE VIEW IF NOT EXISTS v_messages_last_per_service AS
SELECT m.service_id,
       MAX(m.created_at) AS last_msg_at
FROM messages m
GROUP BY m.service_id;
