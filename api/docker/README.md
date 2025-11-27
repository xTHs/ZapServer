# 🐳 Docker Setup

## Inicialização Automática

O banco de dados SQLite é criado e populado automaticamente quando o container inicia.

Não é necessário executar scripts SQL manualmente.

## Uso

```bash
# Iniciar todos os serviços
docker-compose up -d

# Ver logs
docker-compose logs -f api

# Parar serviços
docker-compose down
```

## Serviços

- **API**: http://localhost:8847
- **Redis**: localhost:16379
- **Docs**: http://localhost:8847/docs

## Volumes

- `./data` - Banco SQLite persistente
- `redis_data` - Cache Redis

O banco é criado automaticamente no primeiro start.
