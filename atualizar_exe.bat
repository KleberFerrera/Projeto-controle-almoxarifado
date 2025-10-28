@echo off
title Atualizador de Executável - Almoxarifado
echo ============================================
echo Atualizando executável do Controle de Almoxarifado...
echo ============================================

REM Navega até a pasta do projeto
cd /d "C:\Users\klebson.lima\Desktop\Controle almoxarifado 2.2"

REM Verifica se o arquivo existe
if not exist "Almoxarifado 2.1.py" (
    echo ❌ ERRO: O arquivo 'Almoxarifado 2.1.py' não foi encontrado.
    pause
    exit /b
)

REM Remove versões anteriores (opcional)
if exist dist rmdir /s /q dist
if exist build rmdir /s /q build
if exist "Almoxarifado 2.1.spec" del "Almoxarifado 2.1.spec"

REM Compila o novo executável
pyinstaller --onefile --windowed "Almoxarifado 2.1.py"


echo.
echo ✅ Executável gerado com sucesso!
echo 📁 Local: dist\Almoxarifado 2.1.exe

start "" "dist\Almoxarifado 2.1.exe"
pause
