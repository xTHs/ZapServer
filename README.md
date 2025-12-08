# ZapServer - Plataforma de Serviços

Plataforma completa de marketplace de serviços com API REST e aplicativo Flutter.

## 🏗️ Arquitetura

```
ZapServer/
├── api/                    # Backend TypeScript + Node.js
│   ├── src/
│   │   ├── controllers/   # Lógica de negócio
│   │   ├── services/      # Camada de serviços
│   │   ├── models/        # Entidades TypeORM
│   │   ├── middlewares/   # Autenticação, validação, segurança
│   │   ├── routes/        # Rotas da API
│   │   ├── utils/         # Utilitários (criptografia, logs)
│   │   └── ws/            # WebSocket para chat
│   └── .env.example       # Variáveis de ambiente
│
└── front_end/             # App Flutter
    ├── lib/
    │   ├── features/      # Módulos (auth, payment, chat, etc)
    │   ├── data/          # Serviços e repositórios
    │   └── core/          # Base classes e configurações
    └── pubspec.yaml
```

## 🚀 Como Executar

### Pré-requisitos
- Docker e Docker Compose
- Node.js 20+ (para desenvolvimento local)
- Flutter 3.0+ (para frontend)

### 1. Backend (API) com Docker

#### Opção A: Docker Compose (Recomendado)

```bash
cd api

# Copiar arquivo de ambiente
cp .env.example .env

# Editar .env com suas configurações (opcional)
# Variáveis importantes:
# - PORT=8847 (porta da API)
# - NODE_ENV=production
# - JWT_ACCESS_SECRET (mínimo 32 caracteres)
# - JWT_REFRESH_SECRET (mínimo 32 caracteres)
# - ENCRYPTION_KEY (chave base64)

# Iniciar serviços (API + Redis)
docker-compose up -d

# Verificar logs
docker-compose logs -f api

# Parar serviços
docker-compose down
```

**Acesso:**
- API: `http://localhost:8847`
- Swagger: `http://localhost:8847/docs`
- Redis: `localhost:6379`

#### Opção B: Docker Build Manual

```bash
cd api

# Build da imagem
docker build -t zapserver-api .

# Executar container
docker run -d \
  --name zapserver-api \
  -p 8847:8847 \
  -e NODE_ENV=production \
  -e JWT_ACCESS_SECRET=seu-secret-aqui \
  -e JWT_REFRESH_SECRET=seu-secret-aqui \
  -e ENCRYPTION_KEY=sua-chave-base64 \
  -v $(pwd)/data:/app/data \
  zapserver-api

# Verificar logs
docker logs -f zapserver-api

# Parar container
docker stop zapserver-api
docker rm zapserver-api
```

#### Evitar Conflito de Portas

Se a porta 8847 já está em uso:

**Com Docker Compose:**
```bash
# Editar docker-compose.yml
# Alterar: "8847:8847" para "NOVA_PORTA:8847"
# Exemplo: "9000:8847"

docker-compose up -d
# API estará em http://localhost:9000
```

**Com Docker Manual:**
```bash
docker run -d \
  --name zapserver-api \
  -p 9000:8847 \  # Usar porta 9000 no host
  zapserver-api
```

**Desenvolvimento Local (sem Docker):**
```bash
cd api
npm install
npm run dev
# Alterar PORT no .env se necessário
```

### 2. Frontend (Flutter)

```bash
cd front_end

# Configurar URL da API
cp .env.example .env

# Editar .env com a URL da sua API
# Exemplos:
# - Docker local: API_BASE_URL=http://localhost:8847
# - Porta customizada: API_BASE_URL=http://localhost:9000
# - Emulador Android: API_BASE_URL=http://10.0.2.2:8847
# - Simulador iOS: API_BASE_URL=http://localhost:8847
# - Dispositivo físico: API_BASE_URL=http://SEU_IP:8847

# Instalar dependências
flutter pub get

# Executar app
flutter run

# Build para produção
flutter build apk  # Android
flutter build ios  # iOS
```

## 📊 Funcionalidades

### Autenticação
- Registro e login (cliente/prestador)
- JWT com refresh token automático
- Proteção CSRF

### Serviços
- Busca por geolocalização
- CRUD completo
- Categorias dinâmicas
- Validação de permissões

### Pagamentos
- PIX com QR Code
- Cartão de crédito
- Integração Stripe/MercadoPago
- Webhooks seguros

### Chat em Tempo Real
- WebSocket (Socket.IO)
- Mensagens instantâneas
- Indicador de digitação
- Validação de acesso

### Upload de Arquivos
- Múltiplos arquivos (até 5)
- Validação de tipo e tamanho
- Suporte a imagens e PDFs

### Agendamento
- Verificação de disponibilidade
- Reserva de horários
- Gestão de conflitos

## 🔒 Segurança

- **Criptografia**: AES-256-GCM para dados sensíveis
- **Senhas**: Argon2 com 100.000 iterações
- **Rate Limiting**: 100 requisições/15min
- **Validação**: Zod schemas + sanitização XSS
- **Headers**: Helmet com CSP
- **Auditoria**: Logs completos de operações

## 📡 API Endpoints

### Autenticação
- `POST /api/v1/auth/register` - Registrar usuário
- `POST /api/v1/auth/login` - Login
- `POST /api/v1/auth/refresh` - Renovar token
- `GET /api/v1/auth/me` - Dados do usuário

### Serviços
- `GET /api/v1/public/services/search` - Buscar serviços (público)
- `GET /api/v1/services/search` - Buscar serviços (autenticado)
- `POST /api/v1/services` - Criar serviço
- `PUT /api/v1/services/:id` - Atualizar serviço
- `DELETE /api/v1/services/:id` - Deletar serviço

### Pagamentos
- `POST /api/v1/payments` - Criar pagamento
- `GET /api/v1/payments/:id/status` - Status do pagamento
- `POST /api/v1/payment-methods/pix` - Adicionar chave PIX
- `POST /api/v1/payment-methods/credit-card` - Adicionar cartão

### Chat
- `GET /api/v1/messages/:serviceId` - Histórico de mensagens
- `WebSocket /` - Conexão em tempo real

### Upload
- `POST /api/v1/uploads` - Upload de arquivos
- `GET /api/v1/uploads/service/:serviceId` - Listar arquivos
- `DELETE /api/v1/uploads/:fileId` - Deletar arquivo

### Agendamento
- `POST /api/v1/schedule/availability` - Verificar disponibilidade
- `POST /api/v1/schedule/book` - Agendar serviço

Documentação completa: `http://localhost:8847/docs`

## 🛠️ Tecnologias

### Backend
- Node.js + TypeScript
- Express.js
- TypeORM (SQLite/PostgreSQL)
- Socket.IO (WebSocket)
- JWT + Argon2
- Zod (validação)
- Helmet (segurança)
- Docker + Docker Compose

### Frontend
- Flutter 3.0+
- GetX (state management)
- Socket.IO Client
- HTTP Client
- File Picker

## 📝 Variáveis de Ambiente

### Backend (.env)

```env
# Database
DATABASE_URL=sqlite:./data/zapserver.sqlite

# JWT Secrets (ALTERAR EM PRODUÇÃO - mínimo 32 caracteres)
JWT_ACCESS_SECRET=seu-secret-aqui-minimo-32-caracteres
JWT_REFRESH_SECRET=seu-secret-aqui-minimo-32-caracteres

# Encryption (ALTERAR EM PRODUÇÃO - base64)
ENCRYPTION_KEY=sua-chave-32-chars-aqui
FIELD_CRYPTO_KEY=sua-chave-base64-aqui

# Redis (Docker Compose)
REDIS_URL=redis://:secure_redis_password@redis:6379/0

# Server
PORT=8847
NODE_ENV=production

# CORS
CORS_ORIGINS=http://localhost:9234,http://localhost:9567
```

### Frontend (.env)

```env
# URL da API
API_BASE_URL=http://localhost:8847

# Para emulador Android
# API_BASE_URL=http://10.0.2.2:8847

# Para dispositivo físico
# API_BASE_URL=http://SEU_IP:8847
```

## 🧪 Testes

```bash
# Backend
cd api
npm test

# Frontend
cd front_end
flutter test
```

## 📦 Deploy

### Backend (Docker)
```bash
cd api
docker build -t zapserver-api .
docker run -p 8847:8847 zapserver-api
```

### Frontend
```bash
cd front_end
flutter build apk --release
# APK em: build/app/outputs/flutter-apk/app-release.apk
```

## 🤝 Contribuindo

1. Fork o projeto
2. Crie uma branch (`git checkout -b feature/nova-funcionalidade`)
3. Commit suas mudanças (`git commit -m 'Adiciona nova funcionalidade'`)
4. Push para a branch (`git push origin feature/nova-funcionalidade`)
5. Abra um Pull Request

## 📄 Licença

MIT License

## 📞 Suporte

Para problemas ou dúvidas:
- Abra uma issue no GitHub
- Verifique os logs em `api/logs/`
- Consulte a documentação Swagger em `http://localhost:8847/docs`

---

**Status**: ✅ Produção Ready  
**Versão**: 1.0.0  
**Última atualização**: 2024
