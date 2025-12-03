# 🚀 Guia de Deploy - ZapServer

## 📱 Disponibilidade em Diferentes Ambientes

### ✅ Ambientes Suportados

| Ambiente | Configuração Necessária | Automático? |
|----------|------------------------|-------------|
| **Emulador Android** | Nenhuma | ✅ Sim |
| **Simulador iOS** | Nenhuma | ✅ Sim |
| **Dispositivo Físico (Dev)** | IP local no `env_config.dart` | ⚠️ Uma vez |
| **Produção (APK/IPA)** | URL de produção no `env_config.dart` | ⚠️ Uma vez |
| **CI/CD Build** | Variável `API_URL` | ✅ Sim |

---

## 🔧 Configuração por Ambiente

### 1. Desenvolvimento Local

**Emulador/Simulador:** Funciona automaticamente, sem configuração.

**Dispositivo Físico:**
1. Abra `front_end/lib/core/config/env_config.dart`
2. Atualize `localDeviceIp` com o IP da sua máquina:
   ```dart
   static const String localDeviceIp = '192.168.x.x';
   ```
3. Descubra seu IP:
   - Windows: `ipconfig` (IPv4 Address)
   - Linux/Mac: `ifconfig` ou `ip addr`

**Importante:** PC e dispositivo devem estar na **mesma rede Wi-Fi**.

### 2. Produção

**Antes de fazer o build final:**

1. Abra `front_end/lib/core/config/env_config.dart`
2. Configure a URL de produção:
   ```dart
   static const String productionUrl = 'https://api.seudominio.com';
   ```

3. Faça o build:
   ```bash
   flutter build apk --release
   # ou
   flutter build ios --release
   ```

### 3. CI/CD (Opcional)

Para builds automatizados com diferentes URLs:

```bash
flutter build apk --dart-define=API_URL=https://staging.api.com
```

---

## 🌐 Deploy da API

### Docker (Recomendado)

```bash
cd api
docker-compose up -d
```

A API estará disponível em: `http://SEU_IP:8847`

### Produção (VPS/Cloud)

1. **Configure variáveis de ambiente:**
   ```bash
   cp .env.example .env
   # Edite .env com valores de produção
   ```

2. **Gere chaves seguras:**
   ```bash
   node -e "console.log(require('crypto').randomBytes(64).toString('base64'))"
   ```

3. **Configure CORS:**
   No `.env`, adicione o domínio do app:
   ```env
   CORS_ORIGINS=https://seudominio.com,https://app.seudominio.com
   ```

4. **Deploy:**
   ```bash
   docker-compose -f docker-compose.yml up -d
   ```

### Serviços Cloud Suportados

- **AWS:** EC2 + RDS + ElastiCache
- **Google Cloud:** Compute Engine + Cloud SQL
- **Azure:** App Service + Azure Database
- **DigitalOcean:** Droplets + Managed Databases
- **Heroku:** Container Registry
- **Railway/Render:** Deploy direto do Git

---

## 🔒 Checklist de Segurança (Produção)

- [ ] Alterar todas as secrets no `.env`
- [ ] Configurar HTTPS (certificado SSL)
- [ ] Atualizar `CORS_ORIGINS` com domínios reais
- [ ] Configurar firewall (apenas portas 80/443)
- [ ] Habilitar backups automáticos do banco
- [ ] Configurar monitoramento (logs, uptime)
- [ ] Testar rate limiting
- [ ] Validar autenticação JWT

---

## 📊 Monitoramento

### Logs da API
```bash
docker-compose logs -f api
```

### Health Check
```bash
curl http://SEU_IP:8847/health
```

### Documentação
```
http://SEU_IP:8847/docs
```

---

## 🐛 Troubleshooting

### App não conecta na API

1. **Verifique a rede:**
   ```bash
   ping SEU_IP
   ```

2. **Teste a API:**
   ```bash
   curl http://SEU_IP:8847/health
   ```

3. **Firewall (Windows):**
   ```powershell
   netsh advfirewall firewall add rule name="ZapServer" dir=in action=allow protocol=TCP localport=8847
   ```

4. **Verifique o IP no app:**
   - Abra `env_config.dart`
   - Confirme que `localDeviceIp` está correto

### API não inicia

1. **Verifique logs:**
   ```bash
   docker-compose logs api
   ```

2. **Recrie containers:**
   ```bash
   docker-compose down
   docker-compose up --build
   ```

3. **Verifique porta:**
   ```bash
   netstat -an | findstr :8847
   ```

---

## 📝 Resumo: O que precisa configurar?

### Desenvolvedor Novo no Projeto
1. Clone o repo
2. Configure IP local em `env_config.dart` (se usar dispositivo físico)
3. Rode API: `cd api && docker-compose up`
4. Rode app: `cd front_end && flutter run`

### Deploy em Produção
1. Configure URL de produção em `env_config.dart`
2. Configure `.env` da API com secrets reais
3. Configure CORS com domínio real
4. Build: `flutter build apk --release`
5. Deploy API em servidor com HTTPS

### Mudança de Máquina/Rede
1. Atualize apenas `localDeviceIp` em `env_config.dart`
2. Reinicie o app

**Tempo estimado:** 2-5 minutos por ambiente.
