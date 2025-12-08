# Reconstruir Docker com Mudanças

Execute estes comandos para reconstruir o backend com as mudanças:

```bash
cd api

# Parar containers
docker-compose down

# Reconstruir imagem
docker-compose build --no-cache

# Iniciar novamente
docker-compose up -d

# Ver logs
docker-compose logs -f api
```

Ou simplesmente:

```bash
cd api
docker-compose up -d --build
```
