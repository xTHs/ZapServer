# Estrutura do Projeto ZapServer

Este repositório contém **dois aplicativos** que compartilham o mesmo backend:

## 📱 ZapServer (Cliente)
```
src/
├── controllers/     # Controllers HTTP para clientes
├── services/        # Lógica de negócio (busca, pagamentos)
├── routes/          # Rotas da API (/api/v1/*)
├── models/          # Entidades do banco de dados
├── middlewares/     # Auth, validação, segurança
├── utils/           # Criptografia, validação, logs
└── ws/              # WebSocket para chat
```

**Funcionalidades:**
- Buscar serviços por localização
- Solicitar serviços de prestadores
- Chat em tempo real
- Pagamentos (PIX, cartão)
- Avaliações e histórico

## 🔧 ZapProvider (Prestador)
```
ZapProvider/
├── src/
│   ├── controllers/     # Dashboard, serviços, agenda
│   ├── services/        # Comunicação com backend
│   ├── routes/          # Rotas específicas do prestador
│   └── middlewares/     # Auth apenas para prestadores
└── README.md
```

**Funcionalidades:**
- Dashboard com métricas
- Receber solicitações de clientes
- Gerenciar agenda e disponibilidade
- Atualizar status dos serviços
- Relatórios de ganhos

## 🏗️ Arquitetura

```
┌─────────────────┐    ┌─────────────────┐
│   ZapServer     │    │   ZapProvider   │
│   (Cliente)     │    │   (Prestador)   │
│   Port: 3000    │    │   Port: 3001    │
└─────────────────┘    └─────────────────┘
         │                       │
         └───────────┬───────────┘
                     │
            ┌─────────────────┐
            │  Backend Shared │
            │                 │
            │ • PostgreSQL    │
            │ • Redis         │
            │ • WebSocket     │
            │ • JWT Auth      │
            └─────────────────┘
```

## 🚀 Execução

### Cliente (ZapServer)
```bash
npm install
docker compose up -d
npm run dev
# http://localhost:3000
```

### Prestador (ZapProvider)
```bash
cd ZapProvider
npm install
npm run dev
# http://localhost:3001
```

## 🔄 Comunicação

- **ZapProvider** consome APIs do **ZapServer**
- **WebSocket** compartilhado para chat
- **JWT** para autenticação cruzada
- **Banco de dados** compartilhado