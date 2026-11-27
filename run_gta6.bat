@echo off
chcp 65001 >nul
set NO_COLOR=1

set "GTA6_PATH=E:\Раздачи\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe"
set FLAGS=

set mode=
if "%~1"=="DEBUG" (set "mode=%~1")
if "%~1"=="DBG" (set "mode=DEBUG")
if "%~1"=="--help" (set "mode=help")
if "%1"=="X" (set "FLAGS=--console series-x" & echo [FLAGS] %FLAGS%)
if "%1"=="S" (set "FLAGS=--console series-s" & echo [FLAGS] %FLAGS%)
if "%1"=="kelvaroq" (set "mode=%~1")
if "%1"=="RELEASE" (shift)
if "%1"=="DEF" (shift)
if not "%mode%"=="" (shift)
if "%mode%"=="help" echo Syntax: run_gta6.bat [mode (DEBUG/RELEASE/DEF)] & exit /b 0

if "%mode%"=="DEBUG"    (set "VIEXE=target\diag\victory.exe")
if "%mode%"=="kelvaroq" (target\release\kelvaroq.exe play %GTA6_PATH% %FLAGS% & exit /b 0)
if "%mode%"=="" set "VIEXE=target\release\victory.exe"

%VIEXE% run %GTA6_PATH% %FLAGS% --execute