::Rust tools: rustup, rustc, cargo
::Install Rust ^(rustup^) with x86_64-pc-windows-msvc: https://rust-lang.org/tools/install/
::setx RUSTUP_HOME "D:\Progs\IDE\Rust\.rustup"
::setx CARGO_HOME "D:\Progs\IDE\Rust\.cargo"

::Get MSVC Build Tools (vs_BuildTools.exe)(VSBuildTools): https://aka.ms/vs/17/release.ltsc.17.2/vs_buildtools.exe
:: Need Installer Packages:
:: -- MSVC v143 VS 2022 C++ x64/86 Build Tools
:: -- Windows 10 SDK 10.0.18362.0 / 10.0.20348

:: === Win10: D3D12 Agility SDK 1.620.2 === ::https://github.com/Marvisak/VIctory/pull/2460
::Download Link: https://globalcdn.nuget.org/packages/microsoft.direct3d.d3d12.1.620.2.nupkg?packageVersion=1.620.2
::Move files from: build\native\bin\x64\{D3D12Core.dll,d3d12SDKLayers.dll}
::Move files to: target\diag\D3D12\{D3D12Core.dll,d3d12SDKLayers.dll}

@echo off
chcp 65001 >nul
cd /d "%~dp0"
::set NO_COLOR=1

::set "VS_BuildTools="

echo ========================================================
echo   VIctory - One Click Project Build Script ^| (powered by ncpp Project)
echo ========================================================
echo.

::cargo xtask agility
::cargo test -p victory-gpu --lib
set mode=
if "%~1"=="help" (set "mode=%~1")
if "%~1"=="--help" (set "mode=help")
if "%~1"=="DEBUG" (set "mode=%~1")
if "%~1"=="DBG" (set "mode=DEBUG")
if "%~1"=="DEBUG_LOCK" (set "mode=%~1")
if "%~1"=="DBGL" (set "mode=DEBUG_LOCK")
if "%~1"=="WARP" (set "mode=DEBUG" & set "VICTORY_D3D12_WARP=1")
if "%~1"=="TESTS" (set "mode=%~1")
if "%~1"=="DEBUG" (set "mode=%~1")
if "%~1"=="agility" (cargo xtask agility & exit /b 0)
if "%1"=="kelvaroq" (set "mode=%~1")
::kelvaroq fork needs Python
if "%1"=="RELEASE" (shift)
if "%1"=="DEF" (shift)
if not "%mode%"=="" (shift)
if "%mode%"=="help" (echo Syntax: make-vi.bat [mode ^(DEBUG/RELEASE/TESTS/DEF^)] & exit /b 0)

where cargo >nul 2>nul
if %errorlevel% neq 0 (echo [ERROR] Cargo not found. Install Rust ^(rustup^) with x86_64-pc-windows-msvc: https://rust-lang.org/tools/install/ & pause & exit /b 1)
::where link >nul 2>nul
::if %errorlevel% neq 0 (echo [INFO] Environment vcvars64.bat initialize... & call "%VS_BuildTools%\VC\Auxiliary\Build\vcvars64.bat" >nul)

::echo [1/3] Installing git-hooks ^(cargo xtask install-hooks^)...
::cargo xtask install-hooks
::if %errorlevel% neq 0 (echo [WARNING] Failed to install hooks ^(the folder may not be a git repository^). Continuing... )

echo [2/3] Checking configuration file victory.toml...
if not exist "victory.toml" (
    if exist "victory.example.toml" (
        copy /Y "victory.example.toml" "victory.toml" >nul
        echo Created victory.toml from victory.example.toml.
        echo IMPORTANT: Make sure to set valid paths inside victory.toml!
    ) else (echo [WARNING] File victory.example.toml not found.)
) else (echo File victory.toml already exists, skipping copy.)

if "%mode%"=="TESTS" echo [3/3][%mode%] Running workspace tests ^(cargo test --workspace^)...
if "%mode%"=="TESTS" cargo test --workspace
if "%mode%"=="TESTS" if %errorlevel% neq 0 (echo [ERROR] Tests failed! & pause & exit /b 1)

if "%mode%"=="kelvaroq" echo [1/4][%mode%] Building kelvaroq release ^(cargo build --release --locked^)... & cargo build --release --locked & set "VIEXE=target\release\kelvaroq.exe"
if "%mode%"=="kelvaroq" echo [2/4][%mode%] Run python build_native.py... & python scripts/build_native.py
if "%mode%"=="kelvaroq" echo [3/4][%mode%] Run set venv... & python -m venv .venv
if "%mode%"=="kelvaroq" echo [4/4][%mode%] pip install... & .\.venv\Scripts\python -m pip install -e "./research[dev]"

if "%mode%"=="DEBUG"        echo [3/3] Building DEBUG version... & cargo build --profile diag -p victory --features diagnostics & set "VIEXE=target\diag\victory.exe"
if "%mode%"=="DEBUG_LOCK"   echo [3/3] Building DEBUG v2 ^(--locked) version... & cargo build --locked --profile diag -p victory --features diagnostics & set "VIEXE=target\diag\victory.exe"
if "%mode%"=="" echo [3/3] Building release version ^(cargo build --release -p victory^)... & cargo build --release -p victory & set "VIEXE=target\release\victory.exe"
if %errorlevel% neq 0 (echo [ERROR] Release build failed! & pause & exit /b 1)

::echo [4/4] Verifying configuration ^(%VIEXE% config^)...
::target\release\victory.exe config
::if %errorlevel% neq 0 (echo [WARNING] Configuration check returned an error. Check the paths in victory.toml. )

echo.
echo ========================================================
echo   Build completed successfully! Executable: %VIEXE%
echo   Example game launch: %VIEXE% run ^<path_to_game^>\^<game_exe^> --execute
echo ========================================================
pause
exit /b 0