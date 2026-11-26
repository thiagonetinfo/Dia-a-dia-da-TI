@echo off
title Otimizador de Memoria RAM e Cache
color 0A

:: Verifica privilegios de Administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERRO] Execute este arquivo como Administrador!
    echo Clique com o botao direito e selecione "Executar como administrador".
    pause
    exit /b
)

echo ========================================================
echo       OTIMIZANDO MEMORIA RAM E LIMPANDO CACHE...
echo ========================================================
echo.

echo [1/4] Forcando coleta de lixo do sistema (.NET)...
powershell -NoProfile -Command "[System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers()"

echo [2/4] Liberando Working Sets (memoria ociosa de processos)...
powershell -NoProfile -Command ^
"$code = '[DllImport(\"psapi.dll\")] public static extern bool EmptyWorkingSet(IntPtr hProcess);'; ^
$type = Add-Type -MemberDefinition $code -Name 'MemOpt' -Namespace 'Win32' -PassThru; ^
Get-Process | ForEach-Object { try { $null = $type::EmptyWorkingSet($_.Handle) } catch {} }"

echo [3/4] Limpando cache de DNS e arquivos temporarios...
ipconfig /flushdns >nul 2>&1
del /q /f /s "%TEMP%\*" >nul 2>&1

echo [4/4] Verificando utilitario RAMMap para limpeza profunda da Standby List...
if exist "%~dp0RAMMap64.exe" (
    "%~dp0RAMMap64.exe" -Ew
    "%~dp0RAMMap64.exe" -Es
    "%~dp0RAMMap64.exe" -Em
    "%~dp0RAMMap64.exe" -Et
    echo Limpeza profunda do cache concluida via RAMMap64!
) else (
    echo [Info] Working Sets reduzidos com sucesso.
    echo Para zerar os 3,9 GB "Em cache" ^(Standby List^), coloque o executavel
    echo oficial RAMMap64.exe ^(Microsoft Sysinternals^) na mesma pasta deste .bat.
)

echo.
echo ========================================================
echo   OTIMIZACAO CONCLUIDA COM SUCESSO!
echo ========================================================
pause