@echo off
REM ========================================
REM LlamaStudio Offline Installer for Air-Gapped Machines
REM Run as Administrator after extracting bundle
REM ========================================

setlocal enabledelayedexpansion

echo ========================================
echo LlamaStudio Air-Gap Installer
echo ========================================
echo.

REM Check for admin privileges
NET SESSION >nul 2>&1
IF %errorlevel% NEQ 0 (
    echo Warning: Administrator privileges recommended
    echo WebView2 may fail to install
)

REM Default installation directory
set "INSTALL_DIR=%LOCALAPPDATA%\LlamaStudio"
echo Installing to: !INSTALL_DIR!
echo.

REM Create installation directory
IF NOT EXIST "!INSTALL_DIR!" (
    mkdir "!INSTALL_DIR!"
    echo Created installation directory
)

REM Copy executable
echo Copying files...
COPY /Y "llama-server.exe" "!INSTALL_DIR!\" >nul 2>&1
if %errorlevel% equ 0 (
    echo   ✅ llama-server.exe
) else (
    echo   ❌ llama-server.exe - NOT FOUND in bundle
)

REM Copy CUDA DLLs
set "dllcount=0"
FOR %%f IN (
    cudart64_124.dll
    cublas64_124.dll
    cublasLt64_124.dll
    cusolver64_124.dll
    cusparse64_124.dll
    curand64_124.dll
    cufft64_124.dll
    nvrtc64_124.dll
    nppc64_124.dll
    nppial64_124.dll
    nppic64_124.dll
    nppid64_124.dll
    nppima64_124.dll
    nppimc64_124.dll
    npps64_124.dll
) DO (
    IF EXIST "%%f" (
        COPY /Y "%%f" "!INSTALL_DIR!\" >nul
        set /a dllcount+=1
    )
)
echo   ✅ !dllcount! CUDA DLLs copied

REM Create models directory
IF NOT EXIST "!INSTALL_DIR!\models" (
    mkdir "!INSTALL_DIR!\models"
    echo   ✅ models directory created
)

REM Install WebView2
echo.
echo Installing WebView2 Runtime...
IF EXIST "MicrosoftEdgeWebView2Setup.exe" (
    "MicrosoftEdgeWebView2Setup.exe" /silent /install
    IF !errorlevel! EQU 0 (
        echo   ✅ WebView2 installed
    ) ELSE (
        echo   ⚠️  WebView2: exit code !errorlevel!
        echo    (May already be installed)
    )
) ELSE (
    echo   ⚠️  WebView2 installer not in bundle
)

REM Copy documentation
echo.
echo Copying documentation...
FOR %%f IN (*.md) DO (
    COPY /Y "%%f" "!INSTALL_DIR!\" >nul 2>&1
)

echo.
echo ========================================
echo Installation Complete!
echo ========================================
echo.
echo To use LlamaStudio:
echo   1. Copy your .gguf models to:
echo      !INSTALL_DIR!\models\
echo   2. Run: !INSTALL_DIR!\llama-server.exe
echo   3. Open browser at: http://127.0.0.1:8080
echo.
echo Or, download LlamaStudio GUI from:
echo   https://github.com/Avicho101/Llamastudio
echo   (Point it to your llama-server at 127.0.0.1:8080)
echo.

PAUSE