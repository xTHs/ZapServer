@echo off
echo 🚀 Setting up ZapServer...

echo 📝 Generating encryption key...
for /f %%i in ('node -e "console.log(require('crypto').randomBytes(32).toString('base64'))"') do set CRYPTO_KEY=%%i

if not exist .env (
    echo 📄 Creating .env file...
    copy .env.example .env
    powershell -Command "(gc .env) -replace 'FIELD_CRYPTO_KEY=.*', 'FIELD_CRYPTO_KEY=%CRYPTO_KEY%' | Out-File -encoding ASCII .env"
    echo ✅ .env created with secure crypto key
) else (
    echo ⚠️  .env already exists, skipping...
)

echo 📦 Installing dependencies...
npm install

echo 🐳 Starting services with Docker...
docker compose up -d

echo ⏳ Waiting for services to be ready...
timeout /t 10 /nobreak > nul

echo ✅ Setup complete!
echo.
echo 🌐 API: http://localhost:8847
echo 📚 Docs: http://localhost:8847/docs
echo ❤️  Health: http://localhost:8847/health
echo.
echo 🔧 Development commands:
echo   npm run dev     - Start with hot reload
echo   npm run test    - Run tests  
echo   npm run build   - Build for production