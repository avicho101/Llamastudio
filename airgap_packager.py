#!/usr/bin/env python3
"""
Air-gap Bundle Packager for LlamaStudio
Usage: python3 airgap_packager.py /path/to/output/directory

This script creates a self-contained offline bundle for air-gapped Windows machines.
It expects:
1. llama-server.exe (CUDA 12.4 build)
2. CUDA 12.4 DLLs
3. MicrosoftEdgeWebView2Setup.exe (offline installer)
4. Your model files in a "models" subfolder
"""

import os
import sys
import zipfile
import shutil
import subprocess
from pathlib import Path

def create_bundle(source_dir: str, output_path: str):
    """Create a ZIP bundle for air-gapped installation."""
    
    source = Path(source_dir).resolve()
    output = Path(output_path).resolve()
    
    if not source.exists():
        print(f"❌ Source directory not found: {source}")
        return False
    
    # Create the bundle
    bundle_name = "LlamaStudio_AirGap_Win64.zip"
    bundle_path = output / bundle_name
    
    required_files = [
        "llama-server.exe",
        "cudart64_124.dll", 
        "nppc64_124.dll",
        "cublas64_124.dll",
        "cusolver64_124.dll",
        "cusparse64_124.dll",
        "curand64_124.dll",
        "cufft64_124.dll",
        "nvrtc64_124.dll",
        "MicrosoftEdgeWebView2Setup.exe",
        "OFFLINE_AIRGAP_INSTRUCTIONS.md"
    ]
    
    # Check what we have
    print("📦 Checking required files:")
    missing = []
    for f in required_files:
        if (source / f).exists():
            print(f"  ✓ {f}")
        else:
            print(f"  ❌ {f} (missing)")
            missing.append(f)
    
    if missing:
        print(f"\n⚠️  Missing {len(missing)} files - bundle will be incomplete")
        print("Please copy these files to the source directory:")
        for m in missing:
            print(f"  - {m}")
    
    # Check models folder (optional)
    if (source / "models").exists():
        model_count = len(list((source / "models").glob("*.gguf")))
        print(f"\n📁 Models: {model_count} GGUF files found")
    else:
        print(f"\n📁 Models folder: not found (will be created empty)")
    
    # Create installer batch file
    install_script = '''
@echo off
setlocal enabledelayedexpansion

echo ========================================
echo LlamaStudio Air-Gap Installer
echo ========================================
echo.

REM Check for admin privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Warning: Running without admin privileges
    echo WebView2 installation may require admin rights
)

REM Create installation directory
set "INSTALL_DIR=%%LOCALAPPDATA%%\\LlamaStudio"
echo Installing to: !INSTALL_DIR!
if not exist "!INSTALL_DIR!" mkdir "!INSTALL_DIR!"

REM Copy all files
echo Copying application files...
copy /Y llama-server.exe "!INSTALL_DIR!\\" >nul
copy /Y *.dll "!INSTALL_DIR!\\" >nul
if exist models (
    echo Copying model files (this may take a while)...
    xcopy /Y /E models "!INSTALL_DIR!\\models\\"
)

REM Install WebView2
echo.
echo Installing WebView2 Runtime...
if exist MicrosoftEdgeWebView2Setup.exe (
    MicrosoftEdgeWebView2Setup.exe /silent /install
    if !errorlevel! equ 0 (
        echo WebView2 installed successfully
    ) else (
        echo WebView2 installation returned: !errorlevel!
        echo You may need to run this script as Administrator
    )
) else (
    echo WebView2 installer not found - assuming it's already installed
)

echo.
echo ========================================
echo Installation Complete!
echo ========================================
echo.
echo To start LlamaStudio:
echo   1. Open %LOCALAPPDATA%\\LlamaStudio\\llama-server.exe
echo   2. Use the GUI to select your model
echo   3. Click Detect Environment
echo.
pause
'''
    
    with open(source / "install_offline.bat", "w", encoding="utf-8") as f:
        f.write(install_script.strip())
    
    print("\n✅ Created install_offline.bat")
    
    # Create the ZIP bundle
    print(f"\n📦 Creating bundle: {bundle_path}")
    
    with zipfile.ZipFile(bundle_path, 'w', zipfile.ZIP_DEFLATED) as zf:
        for item in required_files + ["install_offline.bat"]:
            item_path = source / item
            if item_path.exists():
                zf.write(item_path, item)
                print(f"  Added: {item}")
            elif item != "OFFLINE_AIRGAP_INSTRUCTIONS.md":
                # Create empty placeholder for missing files
                if item.endswith('.dll'):
                    print(f"  ⚠️  Placeholder: {item} (will fail if needed)")
                elif item == "models":
                    # Copy models folder if exists
                    if (source / "models").exists():
                        for m in (source / "models").glob("*"):
                            if m.is_file():
                                zf.write(m, f"models/{m.name}")
                                print(f"  Added: models/{m.name}")
    
    print(f"\n✅ Bundle created: {bundle_path}")
    print(f"\n📎 Transfer this ZIP to your air-gapped Windows machine")
    print("📎 Extract all files to a folder")
    print("📎 Run install_offline.bat as Administrator")
    
    return True

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 airgap_packager.py /path/to/source/directory")
        print("\nExpected structure in source directory:")
        print("  ├── llama-server.exe")
        print("  ├── *.dll (CUDA 12.4)")
        print("  ├── MicrosoftEdgeWebView2Setup.exe")
        print("  ├── models/")
        print("  └── OFFLINE_AIRGAP_INSTRUCTIONS.md")
        return
    
    source = sys.argv[1]
    output = Path(source) / "bundle_output"
    
    create_bundle(source, output)

if __name__ == "__main__":
    main()