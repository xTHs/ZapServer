# ZapServer Client - Frontend para Clientes

Frontend React para **clientes** contratarem serviços.

## 🎯 Funcionalidades

- 🔍 **Busca de Serviços** por localização
- 📝 **Solicitação** de serviços
- 💬 **Chat** em tempo real com prestadores
- 💳 **Pagamentos** seguros (PIX, cartão)
- ⭐ **Avaliações** de prestadores
- 📱 **Interface** responsiva

## 🚀 Execução

```bash
npm install
npm run dev
# http://localhost:9234
```

## 🔗 Integração

Consome a API principal em `http://localhost:8847/api/v1/`

### Principais Endpoints:
- `GET /services/search` - Buscar serviços
- `POST /services` - Solicitar serviço
- `POST /payments` - Efetuar pagamento
- WebSocket para chat

## 📱 Telas Principais

1. **Home** - Busca de serviços
2. **Resultados** - Lista de prestadores
3. **Detalhes** - Informações do serviço
4. **Chat** - Comunicação com prestador
5. **Pagamento** - Checkout seguro
6. **Histórico** - Serviços contratados