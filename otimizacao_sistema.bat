@echo off
title Otimizacao de Sistema e Liberacao de Recursos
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
echo      INICIANDO OTIMIZACAO DE HARDWARE E SISTEMA
echo ========================================================
echo.

echo [1/6] Limpando arquivos temporarios do Usuario e do Sistema...
del /q /f /s "%TEMP%\*" >nul 2>&1
del /q /f /s "C:\Windows\Temp\*" >nul 2>&1
del /q /f /s "C:\Windows\Prefetch\*" >nul 2>&1
echo Concluido!
echo.

echo [2/6] Reiniciando o Windows Explorer (libera memoria e interface travada)...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
echo Concluido!
echo.

echo [3/6] Limpando cache de DNS...
ipconfig /flushdns >nul 2>&1
echo Concluido!
echo.

echo [4/6] Parando servicos pesados temporariamente (SysMain/Superfetch e Telemetria)...
net stop "SysMain" >nul 2>&1
net stop "DiagTrack" >nul 2>&1
echo Concluido!
echo.

echo [5/6] Ativando plano de energia de Alto Desempenho...
powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
echo Concluido!
echo.

echo [6/6] Esvaziando Lixeira e cache de miniaturas...
del /f /s /q "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1
PowerShell.exe -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1
echo Concluido!
echo.

echo ========================================================
echo   OTIMIZACAO CONCLUIDA COM SUCESSO!
echo ========================================================
echo Dica: Caso o consumo persista, abra o Gerenciador de Tarefas
echo (Ctrl + Shift + Esc) para encerrar programas especificos.
echo.
pause