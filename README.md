# ZapServer

Plataforma de serviços com arquitetura MVC em TypeScript, PostgreSQL com PostGIS, Redis e WebSocket.

## Tecnologias

- **Backend**: Node.js 20+, TypeScript, Express
- **Banco**: PostgreSQL 15+ com PostGIS
- **Cache**: Redis 7
- **ORM**: TypeORM
- **Auth**: JWT + Argon2
- **WebSocket**: Socket.IO
- **Docs**: Swagger/OpenAPI 3.1
- **Testes**: Jest
- **Containerização**: Docker Compose

## Funcionalidades

- ✅ Autenticação JWT (access + refresh tokens)
- ✅ Busca geográfica com PostGIS
- ✅ Cache Redis com invalidação
- ✅ Chat em tempo real via WebSocket
- ✅ Criptografia de campos sensíveis (AES-256-GCM)
- ✅ Rate limiting por IP/rota
- ✅ Documentação automática Swagger
- ✅ Logs estruturados
- ✅ Validação com Zod
- ✅ Testes unitários

## Instalação

### Pré-requisitos
- Node.js 20+
- Docker e Docker Compose

### Setup

1. Clone o repositório:
```bash
git clone <repo-url>
cd ZapServer
```

2. Copie as variáveis de ambiente:
```bash
copy .env.example .env
```

3. Gere uma chave de criptografia:
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('base64'))"
```
Adicione o resultado em `FIELD_CRYPTO_KEY` no arquivo `.env`

4. Instale as dependências:
```bash
npm install
```

## Execução

### Com Docker (Recomendado)

```bash
# Subir todos os serviços
docker compose up -d

# Ver logs
docker compose logs -f api

# Parar serviços
docker compose down
```

### Desenvolvimento Local

```bash
# Subir apenas banco e Redis
docker compose up -d db redis

# Executar API em modo desenvolvimento
npm run dev
```

## Scripts Disponíveis

```bash
npm run dev          # Desenvolvimento com hot reload
npm run build        # Build para produção
npm run start        # Executar versão buildada
npm run test         # Executar testes
npm run test:watch   # Testes em modo watch
npm run lint         # Verificar código
npm run lint:fix     # Corrigir problemas de lint
npm run format       # Formatar código
```

## Endpoints Principais

### Autenticação
- `POST /api/v1/auth/register` - Registrar usuário
- `POST /api/v1/auth/login` - Login
- `POST /api/v1/auth/refresh` - Renovar token
- `POST /api/v1/auth/logout` - Logout
- `GET /api/v1/auth/me` - Perfil do usuário

### Serviços
- `GET /api/v1/services/search` - Buscar serviços (com geo)
- `GET /api/v1/services/:id` - Detalhes do serviço
- `POST /api/v1/services` - Criar serviço

### Público
- `GET /api/v1/public/landing` - Dados da landing page
- `GET /api/v1/public/services/carousel` - Serviços em destaque
- `GET /api/v1/public/menu` - Menu de navegação

## WebSocket

Conectar ao chat:
```javascript
const socket = io('ws://localhost:3000', {
  auth: { token: 'seu-jwt-token' }
});

// Entrar em um serviço
socket.emit('join', { service_id: 123 });

// Enviar mensagem
socket.emit('message', { 
  service_id: 123, 
  texto: 'Olá!',
  destinatario_id: 456 
});

// Receber mensagens
socket.on('message', (data) => {
  console.log('Nova mensagem:', data);
});
```

## Documentação API

Acesse `http://localhost:3000/docs` para ver a documentação Swagger completa.

## Estrutura do Projeto

```
src/
├── config/          # Configurações (DB, Redis, etc)
├── controllers/     # Controllers HTTP
├── middlewares/     # Middlewares Express
├── models/entities/ # Entidades TypeORM
├── repositories/    # Repositórios de dados
├── services/        # Lógica de negócio
├── routes/          # Definição de rotas
├── validators/      # Schemas de validação
├── utils/           # Utilitários
├── ws/              # WebSocket handlers
└── docs/            # Configuração Swagger
```

## Cache Redis

Estratégia de cache implementada:

- **Busca de serviços**: 60s TTL
- **Landing page**: 5min TTL  
- **Carousel**: 5min TTL
- **Configurações**: 10min TTL

Invalidação automática quando dados são alterados.

## Segurança

- Senhas hasheadas com Argon2
- Campos sensíveis criptografados (AES-256-GCM)
- JWT com rotação de refresh tokens
- Rate limiting configurável
- Headers de segurança (Helmet)
- CORS configurável
- Logs de auditoria

## Testes

```bash
# Executar todos os testes
npm test

# Testes com coverage
npm test -- --coverage

# Testes específicos
npm test -- AuthService
```

## Monitoramento

- Health check: `GET /health`
- Logs estruturados com Pino
- Correlação de requests (X-Request-Id)
- Métricas de performance

## Produção

1. Configure as variáveis de ambiente adequadas
2. Use um gerenciador de processos (PM2)
3. Configure proxy reverso (Nginx)
4. Monitore logs e métricas
5. Configure backup do PostgreSQL

## Contribuição

1. Fork o projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request