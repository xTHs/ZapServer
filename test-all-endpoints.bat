@echo off
echo ========================================
echo Testando todos os endpoints da API
echo ========================================

set BASE_URL=http://localhost:3002

echo.
echo 1. Testando Health Check...
curl -s %BASE_URL%/health
echo.

echo.
echo 2. Testando Register User...
curl -s -X POST %BASE_URL%/api/v1/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"nome\":\"Teste User\",\"email\":\"teste@test.com\",\"senha\":\"123456\",\"telefone\":\"11999999999\",\"tipo\":\"cliente\"}"
echo.

echo.
echo 3. Testando Login...
for /f "tokens=*" %%i in ('curl -s -X POST %BASE_URL%/api/v1/auth/login -H "Content-Type: application/json" -d "{\"email\":\"teste@test.com\",\"senha\":\"123456\"}"') do set LOGIN_RESPONSE=%%i
echo %LOGIN_RESPONSE%
echo.

echo.
echo 4. Testando Public Landing...
curl -s %BASE_URL%/api/v1/public/landing
echo.

echo.
echo 5. Testando Public Carousel...
curl -s %BASE_URL%/api/v1/public/services/carousel
echo.

echo.
echo 6. Testando Public Menu...
curl -s %BASE_URL%/api/v1/public/menu
echo.

echo.
echo 7. Testando Services Search...
curl -s "%BASE_URL%/api/v1/services/search?latitude=-23.5505&longitude=-46.6333&raio=10"
echo.

echo.
echo 8. Testando API Documentation...
curl -s -I %BASE_URL%/docs
echo.

echo.
echo ========================================
echo Testes concluidos!
echo ========================================
pause