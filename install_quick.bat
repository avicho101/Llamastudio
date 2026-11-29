@echo off
setlocal

echo ========================================
echo LlamaStudio Air-Gap Quick Installer
echo ========================================
echo.
echo This will install LlamaStudio to: %LOCALAPPDATA%\LlamaStudio
echo.
echo Press any key to continue, or Ctrl+C to cancel...
pause >nul

REM Run the PowerShell installer silently
powershell -ExecutionPolicy Bypass -File "%~dp0LlamaStudio_AirGap.ps1" -Silent

if %errorlevel% equ 0 (
    echo.
    echo Installation completed successfully!
) else (
    echo.
    echo Installation failed with error code: %errorlevel%
)

timeout /t 3 >nul