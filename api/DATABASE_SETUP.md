# 🗄️ Configuração Automática do Banco de Dados

## ✅ Sistema Automático

O banco de dados é **configurado automaticamente** quando você inicia a API. Não é necessário executar scripts manualmente.

## 🚀 Como Funciona

### 1. Inicialização Automática

Quando você executa `npm run dev` ou `npm start`, o sistema:

1. **Conecta ao banco SQLite** (`./data/zapserver.sqlite`)
2. **Cria as tabelas** automaticamente (TypeORM `synchronize: true`)
3. **Popula dados iniciais** se o banco estiver vazio:
   - 8 categorias de serviços
   - 4 usuários de teste
   - 6 serviços de exemplo

### 2. Ordem de Execução

```
src/index.ts
  ↓
AppDataSource.initialize()  → Cria tabelas
  ↓
autoSeedDatabase()          → Popula dados (se vazio)
  ↓
server.listen()             → API pronta
```

### 3. Dados Criados

#### Categorias
- Limpeza
- Encanamento
- Elétrica
- Pintura
- Jardinagem
- Marcenaria
- Mudanças
- Reformas

#### Usuários de Teste
| Email | Senha | Tipo |
|-------|-------|------|
| joao@test.com | 123456 | cliente |
| maria@test.com | 123456 | cliente |
| pedro@test.com | 123456 | prestador |
| ana@test.com | 123456 | prestador |

#### Serviços
- 6 serviços de exemplo criados pelo usuário João

## 🔧 Comandos

```bash
# Desenvolvimento (auto-seed incluído)
npm run dev

# Produção (auto-seed incluído)
npm run build
npm start
```

## 🔄 Resetar Banco

Para resetar completamente o banco de dados:

```bash
# Windows
del data\zapserver.sqlite
npm run dev

# Linux/Mac
rm data/zapserver.sqlite
npm run dev
```

O banco será recriado e populado automaticamente.

## 📁 Estrutura

```
api/
├── data/
│   └── zapserver.sqlite          # Banco de dados SQLite
├── src/
│   ├── config/
│   │   ├── database.ts           # Configuração TypeORM
│   │   └── migrations/
│   │       └── auto-seed.ts      # Seed automático
│   └── index.ts                  # Inicialização (chama auto-seed)
```

## ⚙️ Configuração

### TypeORM (database.ts)
```typescript
{
  type: 'sqlite',
  database: './data/zapserver.sqlite',
  synchronize: true,  // Cria tabelas automaticamente
  entities: [...]
}
```

### Auto-Seed (auto-seed.ts)
- Verifica se tabelas estão vazias
- Popula apenas se necessário
- Não duplica dados existentes

## 🎯 Vantagens

✅ **Zero configuração manual**  
✅ **Idempotente** (pode rodar múltiplas vezes)  
✅ **Dados de teste prontos**  
✅ **Desenvolvimento rápido**  

## 🚨 Produção

Em produção, considere:

1. **Desabilitar auto-seed** (comentar linha no `index.ts`)
2. **Usar migrations** ao invés de `synchronize: true`
3. **Backup regular** do banco de dados
4. **PostgreSQL** ao invés de SQLite

## 📝 Logs

Durante a inicialização, você verá:

```
Connecting to database...
Database connected successfully
🌱 Seeding categories...
✅ 8 categories created
🌱 Seeding users...
✅ 4 users created (senha: 123456)
🌱 Seeding services...
✅ 6 services created
✅ Database ready!
Server running on port 8847
```

## ❓ Troubleshooting

### Banco não cria
- Verifique se a pasta `data/` existe
- Permissões de escrita no diretório

### Dados duplicados
- O sistema verifica antes de inserir
- Se houver duplicatas, delete o banco e reinicie

### Erro de conexão
- Verifique o arquivo `.env`
- Confirme que SQLite está instalado
