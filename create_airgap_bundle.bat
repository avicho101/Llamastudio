@echo off
REM ============================================
REM LlamaStudio CUDA 12.4 Bundle Constructor
REM For Tesla P4 Air-Gapped Windows Machine
REM ============================================

setlocal enabledelayedexpansion

echo.
echo ========================================
echo LlamaStudio CUDA 12.4 Air-Gap Bundle Creator
echo ========================================
echo.
echo This script bundles your CUDA 12.4 files for offline use
echo on your Tesla P4 air-gapped machine.
echo.
set /p source_dir="Enter CUDA 12.4 folder path (e.g., C:\Test\LLAMA-CUDA-12.4): "

set bundle_dir=%source_dir%\airgap_bundle
set output_name=LlamaStudio_TeslaP4_Cuda12.4.zip

echo.
echo Creating bundle at: %bundle_dir%
echo.

REM Create bundle directory
if exist "%bundle_dir%" rd /s /q "%bundle_dir%"
mkdir "%bundle_dir%"

REM Copy llama-server.exe
if exist "%source_dir%\bin\llama-server.exe" (
    copy /Y "%source_dir%\bin\llama-server.exe" "%bundle_dir%\"
    echo [OK] llama-server.exe
) else if exist "%source_dir%\llama-server.exe" (
    copy /Y "%source_dir%\llama-server.exe" "%bundle_dir%\"
    echo [OK] llama-server.exe
) else (
    echo [MISSING] llama-server.exe
)

REM Copy CUDA DLLs from bin
set dll_count=0
for %%f in (cudart64_124.dll cublas64_124.dll cublasLt64_124.dll cusolver64_124.dll cusparse64_124.dll curand64_124.dll cufft64_124.dll nvrtc64_124.dll nppc64_124.dll nppial64_124.dll nppic64_124.dll nppid64_124.dll nppima64_124.dll nppimc64_124.dll npps64_124.dll) do (
    if exist "%source_dir%\bin\%%f" (
        copy /Y "%source_dir%\bin\%%f" "%bundle_dir%\" >nul
        set /a dll_count+=1
    )
)
echo [OK] Copied %dll_count% CUDA DLLs

REM Copy additional DLLs from lib (if needed)
for %%f in (cudnn64_12.dll) do (
    if exist "%source_dir%\lib\%%f" (
        copy /Y "%source_dir%\lib\%%f" "%bundle_dir%\" >nul
    )
)

REM Create empty models folder
mkdir "%bundle_dir%\models"

REM Copy documentation files (these will be added by copying from your repo)
echo Copying documentation files...

REM Download WebView2 offline installer
echo Downloading WebView2 offline installer...
powershell -Command "Invoke-WebRequest -Uri 'https://go.microsoft.com/fwlink/p/?LinkId=2124703' -OutFile '%bundle_dir%\MicrosoftEdgeWebView2Setup.exe' -UseBasicParsing"
if %errorlevel% equ 0 (
    echo [OK] MicrosoftEdgeWebView2Setup.exe
) else (
    echo [WARN] Could not download WebView2 - please download manually
)

echo.
echo Bundle contents:
dir "%bundle_dir%" /b

echo.
echo Creating ZIP archive...
powershell -Command "Compress-Archive -Path '%bundle_dir%\*' -DestinationPath '%bundle_dir%\%output_name%' -Force"
if %errorlevel% equ 0 (
    echo.
    echo SUCCESS! Bundle created:
    echo   %bundle_dir%\%output_name%
    echo.
    echo Copy this ZIP to your air-gapped machine and extract.
    echo Run install_quick.bat as Administrator.
) else (
    echo.
    echo Failed to create ZIP. Creating folder bundle instead.
)

pause