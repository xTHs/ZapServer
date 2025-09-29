# Como Testar Todos os Endpoints Automaticamente

## Opção 1: Collection Runner do Postman (Recomendado)

1. **Importe a coleção** no Postman
2. **Clique com botão direito** na coleção "ZapServer API - Completa"
3. **Selecione "Run collection"**
4. **Configure:**
   - Iterations: 1
   - Delay: 500ms (entre requests)
   - Data: None
5. **Clique "Run ZapServer API"**

### ⚠️ Ordem de Execução:
- Health Check ✅
- Register User ✅
- Login ✅ (salva token automaticamente)
- Demais endpoints ✅

## Opção 2: Newman (CLI)

```bash
# Instalar Newman
npm install -g newman

# Executar todos os testes
newman run ZapServer_API_Collection.postman_collection.json

# Com relatório HTML
newman run ZapServer_API_Collection.postman_collection.json -r html
```

## Opção 3: Script de Teste Manual

Execute na ordem:
1. Health Check
2. Register User  
3. Login
4. Get Profile
5. Public endpoints (3x)
6. Services endpoints (5x)
7. Messages (2x)
8. Payment Methods (2x)
9. Payments (1x)
10. Schedule (1x)
11. Upload (1x)

## Pré-requisitos

- ✅ Docker rodando
- ✅ API iniciada: `docker compose up -d`
- ✅ Banco e Redis funcionando