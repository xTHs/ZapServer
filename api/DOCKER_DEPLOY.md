# 🐳 Deploy com Docker - Roda em Qualquer Lugar

## ✅ Pré-requisitos

Apenas **Docker** e **Docker Compose** instalados.

## 🚀 Deploy Rápido

```bash
# 1. Clone o repositório
git clone https://github.com/xTHs/ZapServer.git
cd ZapServer/api

# 2. Configure secrets (IMPORTANTE!)
cp .env.docker.example .env.docker
# Edite .env.docker e preencha os secrets (veja abaixo)

# 3. Inicie tudo
docker-compose --env-file .env.docker up -d

# 4. Pronto! API rodando em http://localhost:8847
```

## 🔒 Configuração de Segurança

**ANTES de rodar em produção, mude no `.env.docker`:**

```bash
# Gerar secrets seguros
JWT_ACCESS_SECRET=$(openssl rand -base64 32)
JWT_REFRESH_SECRET=$(openssl rand -base64 32)
SESSION_SECRET=$(openssl rand -base64 32)
ENCRYPTION_KEY=$(openssl rand -base64 32)
FIELD_CRYPTO_KEY=$(openssl rand -base64 32)
CSRF_SECRET=$(openssl rand -base64 32)
REDIS_PASSWORD=$(openssl rand -base64 32)
```

## 📦 O que é criado automaticamente

Quando você roda `docker-compose up`:

1. ✅ **Redis** - Cache e rate limiting
2. ✅ **API** - Backend Node.js
3. ✅ **Banco SQLite** - Criado em `./data/zapserver.sqlite`
4. ✅ **Dados iniciais** - Categorias, usuários, serviços

**Zero configuração manual!**

## 🌍 Funciona em:

- ✅ Windows
- ✅ Linux
- ✅ macOS
- ✅ Servidores cloud (AWS, Azure, GCP, DigitalOcean)
- ✅ VPS
- ✅ Raspberry Pi

## 📊 Comandos Úteis

```bash
# Ver logs
docker-compose logs -f api

# Parar serviços
docker-compose down

# Reiniciar
docker-compose restart

# Rebuild (após mudanças no código)
docker-compose --env-file .env.docker up -d --build

# Ver status
docker-compose ps
```

## 💾 Dados Persistentes

Os dados ficam salvos em:
- `./data/` - Banco SQLite
- `./uploads/` - Arquivos enviados
- `redis_data` - Volume Docker

**Para backup:**
```bash
# Backup do banco
cp data/zapserver.sqlite backup_$(date +%Y%m%d).sqlite

# Backup completo
tar -czf backup.tar.gz data/ uploads/
```

## 🔄 Atualizar Aplicação

```bash
# 1. Baixar nova versão
git pull

# 2. Rebuild e restart
docker-compose --env-file .env.docker up -d --build

# Pronto!
```

## 🌐 Deploy em Servidor

### VPS/Cloud (Ubuntu/Debian)

```bash
# 1. Instalar Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 2. Instalar Docker Compose
sudo apt install docker-compose

# 3. Clone e configure
git clone https://github.com/xTHs/ZapServer.git
cd ZapServer/api
cp .env.docker.example .env.docker
nano .env.docker  # Preencha os secrets

# 4. Inicie
docker-compose --env-file .env.docker up -d

# 5. Configure firewall
sudo ufw allow 8847
```

### Nginx Reverse Proxy (opcional)

```nginx
server {
    listen 80;
    server_name api.seudominio.com;

    location / {
        proxy_pass http://localhost:8847;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

## 🔍 Troubleshooting

### Porta 8847 já em uso
```bash
# Mudar porta no .env.docker
PORT=8848

# Atualizar docker-compose.yml
ports:
  - "8848:8848"
```

### Banco não persiste
```bash
# Verificar volume
docker-compose down
docker volume ls
docker-compose --env-file .env.docker up -d
```

### Redis não conecta
```bash
# Ver logs do Redis
docker-compose logs redis

# Testar conexão
docker-compose exec redis redis-cli -a secure_redis_password ping
```

## 📝 Checklist de Deploy

- [ ] Docker e Docker Compose instalados
- [ ] `.env.docker` criado com secrets seguros
- [ ] Firewall configurado (porta 8847)
- [ ] Backup automático configurado
- [ ] Logs sendo monitorados
- [ ] SSL/HTTPS configurado (Nginx + Let's Encrypt)

## 🎯 Resultado

Após `docker-compose --env-file .env.docker up -d`:

- 🌐 API: http://localhost:8847
- 📚 Docs: http://localhost:8847/docs
- ❤️ Health: http://localhost:8847/health

**Pronto para produção!** 🚀
