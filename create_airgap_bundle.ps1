# ============================================
# LlamaStudio CUDA 12.4 Bundle Constructor (PowerShell)
# For Tesla P4 Air-Gapped Windows Machine
# ============================================

param(
    [string]$SourceDir = "C:\Test\LLAMA-CUDA-12.4",
    [string]$OutputName = "LlamaStudio_TeslaP4_Cuda12.4.zip"
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "LlamaStudio CUDA 12.4 Air-Gap Bundle Creator" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verify source directory
Write-Host "🔍 Checking source directory: $SourceDir" -ForegroundColor Yellow
if (-not (Test-Path $SourceDir)) {
    Write-Host "❌ Source directory not found!" -ForegroundColor Red
    Write-Host "Please specify correct path:" -ForegroundColor Yellow
    $SourceDir = Read-Host "Enter CUDA 12.4 folder path (e.g., C:\Test\LLAMA-CUDA-12.4)"
    if (-not (Test-Path $SourceDir)) {
        Write-Host "❌ Still not found - aborting" -ForegroundColor Red
        exit 1
    }
}

# Create bundle directory
$BundleDir = Join-Path $SourceDir "airgap_bundle"
if (Test-Path $BundleDir) {
    Remove-Item -Recurse -Force $BundleDir
}
New-Item -ItemType Directory -Path $BundleDir | Out-Null

Write-Host "📁 Creating bundle at: $BundleDir" -ForegroundColor Yellow
Write-Host ""

# Required DLLs for CUDA 12.4 + Tesla P4
$requiredDLLs = @(
    "cudart64_124.dll",
    "cublas64_124.dll",
    "cublasLt64_124.dll",
    "cusolver64_124.dll",
    "cusparse64_124.dll",
    "curand64_124.dll",
    "cufft64_124.dll",
    "nvrtc64_124.dll",
    "nppc64_124.dll",
    "nppial64_124.dll",
    "nppic64_124.dll",
    "nppid64_124.dll",
    "nppima64_124.dll",
    "nppimc64_124.dll",
    "npps64_124.dll"
)

# Copy llama-server.exe
Write-Host "🔍 Looking for llama-server.exe..." -ForegroundColor Yellow
$serverExe = $null
if (Test-Path "$SourceDir\bin\llama-server.exe") {
    $serverExe = "$SourceDir\bin\llama-server.exe"
} elseif (Test-Path "$SourceDir\llama-server.exe") {
    $serverExe = "$SourceDir\llama-server.exe"
}

if ($serverExe) {
    Copy-Item $serverExe -Destination $BundleDir -Force
    Write-Host "   ✅ llama-server.exe" -ForegroundColor Green
} else {
    Write-Host "   ❌ llama-server.exe NOT FOUND" -ForegroundColor Red
    Write-Host "   Expected in: $SourceDir\bin\ or $SourceDir\" -ForegroundColor Gray
}

# Copy DLLs
Write-Host "`n📦 Copying CUDA 12.4 DLLs..." -ForegroundColor Yellow
$dllCount = 0
$binDir = "$SourceDir\bin"

foreach ($dll in $requiredDLLs) {
    $dllPath = Join-Path $binDir $dll
    if (Test-Path $dllPath) {
        Copy-Item $dllPath -Destination $BundleDir -Force
        Write-Host "   ✅ $dll" -ForegroundColor Green
        $dllCount++
    } else {
        Write-Host "   ⚠️  $dll (not found)" -ForegroundColor DarkYellow
    }
}
Write-Host "   Total: $dllCount DLLs copied" -ForegroundColor Cyan

# Download WebView2
Write-Host "`n📥 Downloading WebView2 installer..." -ForegroundColor Yellow
$webviewUrl = "https://go.microsoft.com/fwlink/p/?LinkId=2124703"
$webviewPath = Join-Path $BundleDir "MicrosoftEdgeWebView2Setup.exe"

try {
    Invoke-WebRequest -Uri $webviewUrl -OutFile $webviewPath -UseBasicParsing -TimeoutSec 60
    Write-Host "   ✅ MicrosoftEdgeWebView2Setup.exe" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Could not download WebView2" -ForegroundColor Red
    Write-Host "   Manual download: https://go.microsoft.com/fwlink/p/?LinkId=2124703" -ForegroundColor Gray
}

# Create models folder
New-Item -ItemType Directory -Path (Join-Path $BundleDir "models") -Force | Out-Null
Write-Host "`n📁 Created empty models/ folder" -ForegroundColor Green

# Copy documentation
Write-Host "`n📝 Copying documentation..." -ForegroundColor Yellow
$docs = @("AIRGAP_README.md", "CUDA_12_4_BUILD_GUIDE.md", "OFFLINE_AIRGAP_INSTRUCTIONS.md")
foreach ($doc in $docs) {
    $docPath = Join-Path (Split-Path $MyInvocation.MyCommand.Path) $doc
    if (Test-Path $docPath) {
        Copy-Item $docPath -Destination $BundleDir -Force
        Write-Host "   ✅ $doc" -ForegroundColor Green
    }
}

# Copy installers
$installers = @("install_quick.bat", "install_offline.bat", "LlamaStudio_AirGap.ps1")
foreach ($inst in $installers) {
    $instPath = Join-Path (Split-Path $MyInvocation.MyCommand.Path) $inst
    if (Test-Path $instPath) {
        Copy-Item $instPath -Destination $BundleDir -Force
        Write-Host "   ✅ $inst" -ForegroundColor Green
    }
}

# Create ZIP
Write-Host "`n📦 Creating ZIP archive..." -ForegroundColor Yellow
$zipPath = Join-Path $BundleDir $OutputName

try {
    Compress-Archive -Path (Join-Path $BundleDir "*") -DestinationPath $zipPath -Force
    Remove-Item $zipPath -PathType Leaf -ErrorAction SilentlyContinue
    Copy-Item -Path $zipPath -Destination $BundleDir -Force
    Write-Host "   ✅ $OutputName" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Could not create ZIP: $_" -ForegroundColor Red
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "✅ Bundle Ready!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Bundle location: $BundleDir" -ForegroundColor Yellow
Write-Host ""
Write-Host "Files included:" -ForegroundColor Cyan
Get-ChildItem $BundleDir | ForEach-Object { Write-Host "  $($_.Name)" -ForegroundColor Gray }

if (Test-Path "$BundleDir\$OutputName") {
    Write-Host ""
    Write-Host "📦 ZIP available at: $BundleDir\$OutputName" -ForegroundColor Green
}

Write-Host ""
Write-Host "📋 Next steps:" -ForegroundColor Cyan
Write-Host "  1. Copy the bundle folder to your air-gapped machine" -ForegroundColor Gray
Write-Host "  2. Extract all files to a new folder (e.g., C:\LlamaStudio)" -ForegroundColor Gray
Write-Host "  3. Copy your model files (.gguf) to the models\ subfolder" -ForegroundColor Gray
Write-Host "  4. Run 'install_quick.bat' as Administrator" -ForegroundColor Gray
Write-Host "  5. Launch LlamaStudio and select your model" -ForegroundColor Gray
Write-Host ""