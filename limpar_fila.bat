@echo off
title Limpeza da Fila de Impressao
echo ========================================================
echo Parando o servico de Spooler de Impressao...
echo ========================================================
net stop spooler

echo.
echo ========================================================
echo Removendo os arquivos travados da fila...
echo ========================================================
del /Q /F /S "%systemroot%\System32\Spool\Printers\*.*"

echo.
echo ========================================================
echo Reiniciando o servico de Spooler de Impressao...
echo ========================================================
net start spooler

echo.
echo ========================================================
echo Processo concluido com sucesso!
echo ========================================================
pause