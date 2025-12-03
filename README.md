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
- Git
- Node.js 20+
- Flutter 3.0+
- SQLite (ou PostgreSQL)

### 0. Clonar o Repositório

```bash
git clone https://github.com/xTHs/ZapServer.git
cd ZapServer
```

### 1. Backend (API)

```bash
# Instalar dependências
cd api
npm install

# Configurar variáveis de ambiente
cp .env.example .env
# Editar .env com suas configurações

# Executar em desenvolvimento
npm run dev

# Build para produção
npm run build
npm start
```

A API estará disponível em: `http://localhost:8847`  
Documentação Swagger: `http://localhost:8847/docs`

### 2. Frontend (Flutter)

```bash
cd front_end

# Configurar URL da API
cp .env.example .env
# Editar .env com a URL da sua API
# Exemplos:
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

**Importante**: Veja [front_end/CONFIG.md](front_end/CONFIG.md) para detalhes sobre configuração de ambiente.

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

### Frontend
- Flutter 3.0+
- GetX (state management)
- Socket.IO Client
- HTTP Client
- File Picker

## 📝 Variáveis de Ambiente

Copie `.env.example` para `.env` e configure:

```env
# Database
DATABASE_URL=sqlite:./data/zapserver.sqlite

# JWT Secrets (ALTERAR EM PRODUÇÃO)
JWT_ACCESS_SECRET=seu-secret-aqui
JWT_REFRESH_SECRET=seu-secret-aqui

# Encryption (ALTERAR EM PRODUÇÃO)
ENCRYPTION_KEY=sua-chave-32-chars-aqui

# Redis (opcional)
REDIS_URL=redis://localhost:6379

# Payment Providers (opcional)
STRIPE_SECRET_KEY=sk_test_...
MERCADOPAGO_ACCESS_TOKEN=...

# Server
PORT=8847
NODE_ENV=development
```

## 🗄️ Banco de Dados

O banco de dados é **configurado automaticamente** ao iniciar a API:
- Tabelas criadas via TypeORM
- Dados iniciais populados (categorias, usuários, serviços)
- Nenhum script manual necessário

Para resetar: delete `api/data/zapserver.sqlite` e reinicie a API.

Veja detalhes em: `api/DATABASE_SETUP.md`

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

# Desenvolvimento
docker-compose up -d

# Produção
docker build -t zapserver-api .
docker run -p 8847:8847 -v $(pwd)/data:/app/data zapserver-api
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
- Consulte a documentação em `/docs`
- Verifique os logs em `api/logs/`

---

**Status**: ✅ Produção Ready  
**Versão**: 1.0.0  
**Última atualização**: 2024
