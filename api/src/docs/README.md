# Documentação da API ZapServer

## 📚 Swagger/OpenAPI

A documentação completa da API está consolidada em um único arquivo para facilitar manutenção e consistência.

### Arquivos

- `swagger-complete.ts` - Documentação completa consolidada (USAR ESTE)
- `swagger.ts` - Arquivo original (manter para referência)

### Acesso

- **Desenvolvimento**: http://localhost:8847/docs
- **Produção**: https://api.zapserver.com/docs

## 🔧 Manutenção

### Adicionando novos endpoints

1. Edite `swagger-complete.ts`
2. Adicione o endpoint na seção `paths`
3. Defina schemas necessários em `components.schemas`
4. Teste a documentação em `/docs`

### Estrutura

```typescript
paths: {
  '/api/v1/endpoint': {
    method: {
      tags: ['Tag'],
      summary: 'Descrição',
      parameters: [...],
      requestBody: {...},
      responses: {...}
    }
  }
}
```

### Tags disponíveis

- `Auth` - Autenticação e autorização
- `Services` - Gerenciamento de serviços  
- `Payments` - Processamento de pagamentos
- `Messages` - Sistema de mensagens
- `Public` - Endpoints públicos
- `Uploads` - Upload de arquivos
- `Schedule` - Agendamento
- `Payment Methods` - Métodos de pagamento

## 🧹 Limpeza

Para remover comentários Swagger dos arquivos de rota:

```bash
cd api
node scripts/clean-swagger-comments.js
```

## ✅ Vantagens da consolidação

- **Consistência**: Todos os endpoints documentados no mesmo padrão
- **Manutenção**: Alterações em um só lugar
- **Performance**: Não precisa processar comentários em múltiplos arquivos
- **Organização**: Estrutura clara e hierárquica
- **Validação**: Mais fácil validar a documentação completa