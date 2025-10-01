# ZapServer - Plataforma de Serviços

Plataforma completa com **API única** e **dois frontends especializados**.

## 🏗️ Arquitetura

```
ZapServer/
├── api/                    # 🔧 API PRINCIPAL (Backend único)
│   ├── src/                # Controllers, Services, Models
│   ├── docker-compose.yml  # PostgreSQL + Redis
│   └── package.json        # Node.js + TypeScript
├── client/                 # 📱 Frontend CLIENTE
│   ├── src/                # React + Vite
│   └── package.json        # Buscar e contratar serviços
└── provider/               # 🛠️ Frontend PRESTADOR
    ├── src/                # React + Material-UI
    └── package.json        # Dashboard e gerenciamento
```

## 🚀 Execução

### 1. API (Backend)
```bash
cd api
npm install
docker compose up -d
npm run dev
# http://localhost:8847
```

### 2. Cliente (Frontend)
```bash
cd client
npm install
npm run dev
# http://localhost:9234
```

### 3. Prestador (Frontend)
```bash
cd provider
npm install
npm run dev
# http://localhost:9567
```

## 🎯 Funcionalidades

### 📱 Cliente
- Buscar serviços por localização
- Solicitar serviços
- Chat com prestadores
- Pagamentos (PIX, cartão)
- Avaliações

### 🛠️ Prestador
- Dashboard com métricas
- Receber solicitações
- Gerenciar agenda
- Chat com clientes
- Relatórios de ganhos

## 🔗 Integração

- **API única** em `localhost:8847`
- **Cliente** consome `/api/v1/*`
- **Prestador** consome `/api/v1/*`
- **WebSocket** compartilhado para chat
- **JWT** para autenticação

## 📊 Endpoints da API

### Autenticação
- `POST /api/v1/auth/register` - Registro (cliente/prestador)
- `POST /api/v1/auth/login` - Login
- `GET /api/v1/auth/me` - Perfil

### Serviços
- `GET /api/v1/services/search` - Buscar (cliente)
- `POST /api/v1/services` - Solicitar (cliente)
- `PUT /api/v1/services/:id` - Atualizar (prestador)

### Pagamentos
- `POST /api/v1/payments` - Processar pagamento
- `POST /api/v1/payment-methods/*` - Métodos de pagamento

### Chat
- WebSocket em `/` para comunicação em tempo real

**Uma API, dois frontends especializados!** 🎉