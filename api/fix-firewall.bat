@echo off
echo ========================================
echo ZapServer - Configurar Firewall
echo ========================================
echo.
echo Este script vai adicionar uma regra no Firewall do Windows
echo para permitir conexoes na porta 8847 (API do ZapServer)
echo.
pause

netsh advfirewall firewall delete rule name="ZapServer API" >nul 2>&1
netsh advfirewall firewall add rule name="ZapServer API" dir=in action=allow protocol=TCP localport=8847

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo Regra adicionada com sucesso!
    echo ========================================
    echo.
    echo A porta 8847 agora esta acessivel na rede local.
    echo Teste novamente o app no dispositivo.
    echo.
) else (
    echo.
    echo [ERRO] Falha ao adicionar regra.
    echo Execute este script como Administrador:
    echo 1. Clique com botao direito no arquivo
    echo 2. Selecione "Executar como administrador"
    echo.
)

pause
