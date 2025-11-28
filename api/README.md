# ZapServer API - Backend Principal

API única que serve **clientes** e **prestadores**.

## 🔧 Tecnologias

- **Backend**: Node.js 20+, TypeScript, Express
- **Banco**: PostgreSQL 15+ com PostGIS
- **Cache**: Redis 7
- **Auth**: JWT + Argon2
- **WebSocket**: Socket.IO
- **Docs**: Swagger/OpenAPI

## 🚀 Execução

```bash
npm install
docker compose up -d
npm run dev
# http://localhost:8847
```

## 📊 Endpoints

### Autenticação
- `POST /api/v1/auth/register` - Registro
- `POST /api/v1/auth/login` - Login
- `GET /api/v1/auth/me` - Perfil

### Serviços
- `GET /api/v1/services/search` - Buscar (geo)
- `POST /api/v1/services` - Criar/Solicitar
- `PUT /api/v1/services/:id` - Atualizar

### Pagamentos
- `POST /api/v1/payments` - Processar
- `POST /api/v1/payment-methods/*` - Métodos

### Chat
- WebSocket em `/` para tempo real

## 🔒 Segurança

- JWT com refresh tokens
- Criptografia AES-256 para dados sensíveis
- Rate limiting por IP/rota
- Validação rigorosa de uploads
- Logs de auditoria

## 📚 Documentação

Acesse `http://localhost:8847/docs` para Swagger completo.


## EMILIANO - SUBIR API LOCAL

cd C:\Users\emili\Downloads\111\ZapServer\api
docker compose down
npm install
npm run dev
