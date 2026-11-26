@echo off
chcp 65001 >nul
title Troubleshooting de Rede - Uso Diario

:: Verifica privilegios administrativos
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [AVISO] Execute este script como ADMINISTRADOR para usar todas as opcoes.
    echo.
    pause
)

:MENU
cls
echo ============================================================
echo        FERRAMENTA DE TROUBLESHOOTING DE REDE (WINDOWS)
echo ============================================================
echo  1. Resumo de IP, Gateway e DNS (ipconfig /all)
echo  2. Testar conectividade (Gateway, 8.8.8.8 e 1.1.1.1)
echo  3. Diagnostico de rota (Tracert para 8.8.8.8)
echo  4. Status e perfis Wi-Fi (netsh wlan)
echo  5. Tabela ARP e conexoes ativas (arp -a / netstat)
echo  6. Limpar cache DNS e renovar IP (ipconfig /flushdns + renew)
echo  7. Redefinir pilha TCP/IP e Winsock (REQUER REINICIO)
echo  8. Gerar relatorio completo na Area de Trabalho (.txt)
echo  0. Sair
echo ============================================================
set /p op="Escolha uma opcao: "

if "%op%"=="1" goto RESUMO_IP
if "%op%"=="2" goto TESTE_PING
if "%op%"=="3" goto TESTE_TRACERT
if "%op%"=="4" goto STATUS_WIFI
if "%op%"=="5" goto ARP_NETSTAT
if "%op%"=="6" goto RENOVAR_REDE
if "%op%"=="7" goto RESET_PILHA
if "%op%"=="8" goto RELATORIO
if "%op%"=="0" exit
goto MENU

:RESUMO_IP
cls
echo --- IP, GATEWAY E SERVIDORES DNS ---
ipconfig /all | findstr /i /c:"Adaptador" /c:"IPv4" /c:"Mascara" /c:"Gateway" /c:"DNS" /c:"DHCP"
echo.
pause
goto MENU

:TESTE_PING
cls
echo --- TESTE DE LATENCIA E PERDA DE PACOTES ---
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "Gateway padrao"') do (
    set "gw=%%a"
)
set "gw=%gw: =%"
if not "%gw%"=="" (
    echo Testando Gateway Padrao [%gw%]...
    ping -n 4 %gw%
) else (
    echo Gateway padrao nao detectado automaticamente.
)
echo.
echo Testando Google DNS [8.8.8.8]...
ping -n 4 8.8.8.8
echo.
echo Testando Cloudflare DNS [1.1.1.1]...
ping -n 4 1.1.1.1
echo.
pause
goto MENU

:TESTE_TRACERT
cls
set /p alvo="Destino (padrao 8.8.8.8): "
if "%alvo%"=="" set "alvo=8.8.8.8"
echo Executando tracert para %alvo%...
tracert -d -w 1000 %alvo%
echo.
pause
goto MENU

:STATUS_WIFI
cls
echo --- INTERFACE E REDES WI-FI ---
netsh wlan show interfaces
echo.
echo --- PERFIS SALVOS ---
netsh wlan show profiles
echo.
pause
goto MENU

:ARP_NETSTAT
cls
echo --- TABELA ARP ---
arp -a
echo.
echo --- CONEXOES TCP ATIVAS (ESTABLISHED) ---
netstat -ano | findstr ESTABLISHED
echo.
pause
goto MENU

:RENOVAR_REDE
cls
echo Limpando cache DNS...
ipconfig /flushdns
echo Liberando e renovando endereco IP...
ipconfig /release
ipconfig /renew
echo Registrando DNS...
ipconfig /registerdns
echo.
echo Verificacao: confira se o adaptador recebeu um IPv4 valido com 'ipconfig'.
pause
goto MENU

:RESET_PILHA
cls
echo [ATENCAO] Isso redefinira TCP/IP e Winsock e exigira reiniciar o computador.
set /p conf="Digite S para confirmar ou qualquer outra tecla para cancelar: "
if /i not "%conf%"=="S" goto MENU

netsh int ip reset
netsh winsock reset
echo.
echo Concluido. Reinicie o Windows para aplicar as alteracoes por completo.
pause
goto MENU

:RELATORIO
cls
set "arq=%USERPROFILE%\Desktop\Relatorio_Rede_%DATE:~6,4%-%DATE:~3,2%-%DATE:~0,2%.txt"
echo Gerando relatorio em: %arq%
(
    echo === DATA / HORA ===
    date /t & time /t
    echo.
    echo === IPCONFIG /ALL ===
    ipconfig /all
    echo.
    echo === PING 8.8.8.8 ===
    ping -n 4 8.8.8.8
    echo.
    echo === WLAN INTERFACES ===
    netsh wlan show interfaces
    echo.
    echo === ARP ===
    arp -a
) > "%arq%"
echo Relatorio salvo com sucesso!
pause
goto MENU