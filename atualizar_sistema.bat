@echo off
title Atualizacao Completa do Windows e Drivers
color 0A

:: Verifica se esta rodando como Administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERRO] Execute este script como ADMINISTRADOR!
    echo Clique com o botao direito no arquivo e escolha "Executar como administrador".
    pause
    exit /b
)

echo ========================================================
echo      INICIANDO ATUALIZACAO DO WINDOWS E DRIVERS
echo ========================================================
echo.

echo [1/4] Verificando integridade dos arquivos do sistema (SFC)...
sfc /scannow
echo Concluido!
echo.

echo [2/4] Verificando a imagem do sistema (DISM)...
DISM.exe /Online /Cleanup-image /Restorehealth
echo Concluido!
echo.

echo [3/4] Iniciando a busca por atualizacoes do Windows e Drivers...
echo Nota: O Windows abrira o modulo de gerencimento de atualizacoes.
echo.
PowerShell -NoProfile -Command "Get-WindowsUpdate -Install -AcceptAll -AutoReboot" >nul 2>&1
if %errorLevel% neq 0 (
    echo Modulo PSWindowsUpdate nao encontrado. Abrindo o Windows Update nativo...
    start ms-settings:windowsupdate
)
echo Concluido!
echo.

echo [4/4] Forcando busca por novos drivers via gerenciador de dispositivos (PnP)...
pnputil /scan-devices
echo Concluido!
echo.

echo ========================================================
echo   PROCESSO DE BUSCA E ATUALIZACAO CONCLUIDO!
echo ========================================================
echo Aconselha-se reiniciar o computador para aplicar todas as mudancas.
echo.
pause