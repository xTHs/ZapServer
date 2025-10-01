# ZapServer Provider - Frontend para Prestadores

Frontend React para **prestadores** gerenciarem serviços.

## 🎯 Funcionalidades

- 📊 **Dashboard** com métricas e ganhos
- 📋 **Solicitações** de clientes
- 📅 **Agenda** e disponibilidade
- 💬 **Chat** com clientes
- 📈 **Relatórios** de performance
- 🔧 **Gerenciamento** de serviços

## 🚀 Execução

```bash
npm install
npm run dev
# http://localhost:9567
```

## 🔗 Integração

Consome a API principal em `http://localhost:8847/api/v1/`

### Principais Endpoints:
- `GET /services/requests` - Solicitações pendentes
- `PUT /services/:id` - Atualizar status
- `GET /dashboard/metrics` - Métricas
- WebSocket para chat

## 🛠️ Telas Principais

1. **Dashboard** - Visão geral
2. **Solicitações** - Pedidos pendentes
3. **Agenda** - Horários disponíveis
4. **Chat** - Comunicação com clientes
5. **Relatórios** - Ganhos e métricas
6. **Perfil** - Configurações do prestador