# Configuração do App ZapServer

## Configuração da URL da API

O app usa variáveis de ambiente para configurar a URL da API. Isso permite que você rode o projeto em diferentes ambientes sem modificar o código-fonte.

### Setup Inicial

1. **Copie o arquivo de exemplo:**
   ```bash
   cp .env.example .env
   ```

2. **Edite o arquivo `.env` com a URL correta:**

   ```env
   API_BASE_URL=http://SEU_IP_AQUI:8847
   ```

### Configurações por Ambiente

#### Emulador Android
```env
API_BASE_URL=http://10.0.2.2:8847
```
O emulador Android usa `10.0.2.2` para acessar o `localhost` da máquina host.

#### Simulador iOS / Web
```env
API_BASE_URL=http://localhost:8847
```

#### Dispositivo Físico (mesma rede Wi-Fi)
```env
API_BASE_URL=http://192.168.x.x:8847
```
Substitua `192.168.x.x` pelo IP da sua máquina na rede local.

**Como descobrir seu IP:**
- Windows: `ipconfig` (procure por "IPv4 Address")
- Linux/Mac: `ifconfig` ou `ip addr`

#### Produção
```env
API_BASE_URL=https://api.seudominio.com
```

### Instalação de Dependências

Após criar/modificar o `.env`, instale as dependências:

```bash
flutter pub get
```

### Testando a Conexão

O app possui um helper de teste de conexão. Verifique os logs ao iniciar o app para confirmar que está conectando na URL correta.

### Troubleshooting

**Erro: "Conexão falhou"**
1. Verifique se a API está rodando: `docker-compose up` na pasta `api/`
2. Teste o endpoint de health: `curl http://SEU_IP:8847/health`
3. Confirme que o firewall permite conexões na porta 8847
4. Verifique se o IP no `.env` está correto
5. Se estiver usando dispositivo físico, confirme que está na mesma rede Wi-Fi

**Erro: "Failed to load .env"**
- Certifique-se que o arquivo `.env` existe na raiz do projeto `front_end/`
- Execute `flutter pub get` novamente
- Faça um clean: `flutter clean && flutter pub get`

### Importante

- O arquivo `.env` NÃO deve ser commitado no Git (já está no `.gitignore`)
- Cada desenvolvedor deve criar seu próprio `.env` baseado no `.env.example`
- Em produção, use HTTPS e configure CORS adequadamente na API
