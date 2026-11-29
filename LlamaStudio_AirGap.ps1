# PowerShell AirGap Installer for LlamaStudio
# Usage: Run LlamaStudio_AirGap.ps1 from the extracted bundle folder
# Requires: PowerShell 5.1+ (built into Windows 10+)

param(
    [switch]$Silent = $false,
    [string]$InstallDir = "$env:LOCALAPPDATA\LlamaStudio"
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "LlamaStudio Air-Gap Installer" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verify WebView2 is available
function Test-WebView2 {
    $webviewPath = "C:\Program Files (x86)\Microsoft\EdgeWebView\Application"
    if (Test-Path $webviewPath) {
        $apps = Get-ChildItem $webviewPath -Directory | Sort-Object Name -Descending | Select-Object -First 1
        if ($apps) {
            Write-Host "✅ WebView2 found: $($apps.Name)" -ForegroundColor Green
            return $true
        }
    }
    Write-Host "⚠️ WebView2 not found - will attempt to install" -ForegroundColor Yellow
    return $false
}

# Install WebView2 from bundled installer
function Install-WebView2 {
    $installer = "$PSScriptRoot\MicrosoftEdgeWebView2Setup.exe"
    if (-not (Test-Path $installer)) {
        Write-Host "❌ WebView2 installer not found in bundle" -ForegroundColor Red
        return $false
    }
    
    Write-Host "📥 Installing WebView2..." -ForegroundColor Yellow
    try {
        $process = Start-Process -FilePath $installer -ArgumentList "/silent", "/install" -Wait -PassThru
        if ($process.ExitCode -eq 0) {
            Write-Host "✅ WebView2 installed successfully" -ForegroundColor Green
            return $true
        } else {
            Write-Host "⚠️ WebView2 installer returned: $($process.ExitCode)" -ForegroundColor Yellow
            Write-Host "You may need to run as Administrator or WebView2 already exists" -ForegroundColor Yellow
            return $true  # Often succeeds if already installed
        }
    } catch {
        Write-Host "❌ WebView2 installation failed: $_" -ForegroundColor Red
        return $false
    }
}

# Copy application files
function Install-LlamaStudio {
    Write-Host "📁 Installing to: $InstallDir" -ForegroundColor Yellow
    
    # Create directory
    if (-not (Test-Path $InstallDir)) {
        New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    }
    
    # Copy all application files
    $files = Get-ChildItem "$PSScriptRoot\*" -File | Where-Object {
        $_.Name -ne "LlamaStudio_AirGap.ps1" -and 
        $_.Name -ne "install_offline.bat" -and
        $_.Name -ne "README_AIRGAP.txt"
    }
    
    foreach ($file in $files) {
        $dest = Join-Path $InstallDir $file.Name
        Copy-Item $file.FullName $dest -Force
        Write-Host "  Copied: $($file.Name)" -ForegroundColor Gray
    }
    
    # Copy models if they exist
    $modelsDir = "$PSScriptRoot\models"
    if (Test-Path $modelsDir) {
        $destModels = Join-Path $InstallDir "models"
        if (-not (Test-Path $destModels)) {
            New-Item -ItemType Directory -Path $destModels -Force | Out-Null
        }
        Get-ChildItem $modelsDir -File | ForEach-Object {
            Copy-Item $_.FullName (Join-Path $destModels $_.Name) -Force
            Write-Host "  Model: $($_.Name)" -ForegroundColor Gray
        }
    }
}

# Create start menu/shortcut
function Create-StartMenuShortcut {
    $startMenu = [Environment]::GetFolderPath("CommonStartMenu")
    $shortcutPath = Join-Path $startMenu "LlamaStudio.lnk"
    
    $target = Join-Path $InstallDir "llama-server.exe"
    if (-not (Test-Path "C:\Program Files\Windows Resource Kits\Tools\shortcut.exe")) {
        # Use COM object for shortcut creation
        $wshell = New-Object -ComObject WScript.Shell
        $shortcut = $wshell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $target
        $shortcut.WindowStyle = 1
        $shortcut.Save()
        Write-Host "✅ Start menu shortcut created" -ForegroundColor Green
    }
}

# Main execution
try {
    # Check admin rights for WebView2
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "⚠️ Not running as Administrator - WebView2 installation may fail" -ForegroundColor Yellow
    } else {
        Write-Host "✅ Running as Administrator" -ForegroundColor Green
    }
    
    # Check/install WebView2
    if (-not (Test-WebView2)) {
        if (-not (Install-WebView2)) {
            Write-Host "⚠️ WebView2 installation had issues - continuing anyway" -ForegroundColor Yellow
        }
    } else {
        Write-Host "Skipping WebView2 installation (already present)" -ForegroundColor Gray
    }
    
    # Install LlamaStudio
    Write-Host ""
    Install-LlamaStudio
    
    # Create shortcut (optional)
    if (-not $Silent) {
        Write-Host ""
        Create-StartMenuShortcut
    }
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "✅ Installation Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Launch LlamaStudio from Start Menu or:" -ForegroundColor Gray
    Write-Host "     $InstallDir\llama-server.exe" -ForegroundColor Gray
    Write-Host "  2. Click 'Browse' and select your llama-server.exe" -ForegroundColor Gray
    Write-Host "  3. Point Models folder to your GGUF files" -ForegroundColor Gray
    Write-Host "  4. Click 'Detect Environment'" -ForegroundColor Gray
    Write-Host ""
    
    if (-not $Silent) {
        Read-Host "Press Enter to exit..."
    }
    
} catch {
    Write-Host "❌ Installation failed: $_" -ForegroundColor Red
    if (-not $Silent) {
        Read-Host "Press Enter to exit..."
    }
    exit 1
}