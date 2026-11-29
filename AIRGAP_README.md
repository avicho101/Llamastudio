# 📦 LlamaStudio Air-Gap Bundle - README

## What's Included
This bundle allows you to install LlamaStudio on an **air-gapped Windows machine** (no internet access) with full CUDA 12.4 support for your Tesla P4 GPU.

## Files in This Bundle
```
📦 LlamaStudio_AirGap_Win64/
├── 🖥️ llama-server.exe          # CUDA 12.4 build (place here from your build)
├── 🔗 *.dll                      # CUDA 12.4 runtime DLLs (cudart, cublas, etc.)
├── 🌐 MicrosoftEdgeWebView2Setup.exe  # Offline WebView2 installer
├── 🚀 install_offline.bat        # Legacy batch installer
├── ⚡ install_quick.bat          # Quick batch installer  
├── 📜 LlamaStudio_AirGap.ps1     # PowerShell installer (more reliable)
├── 📖 OFFLINE_AIRGAP_INSTRUCTIONS.md  # Detailed step-by-step guide
└── 📁 models/                    # Folder for your .gguf model files
```

## Quick Start

### Option 1: Quick Install (Recommended)
1. Copy ALL files to a folder on your target machine
2. Right-click `install_quick.bat` → **"Run as administrator"**
3. Follow the prompts
4. Launch from Start Menu → "LlamaStudio"

### Option 2: Manual Install
1. Create folder `C:\Tools\LlamaStudio\`
2. Copy these files there:
   - `llama-server.exe`
   - All `*.dll` files
   - `models\` folder (empty if you don't have models yet)
3. Run `MicrosoftEdgeWebView2Setup.exe` (if not already installed)
4. Launch `C:\Tools\LlamaStudio\llama-server.exe`

## Adding Your Models
1. Copy your `.gguf` model files to `models/` folder
2. Launch LlamaStudio
3. Click "Browse" next to Model field
4. Select your model from the dropdown
5. Click "Detect Environment"

## Tesla P4 Optimizations
For your Pascal-architecture P4 (8GB VRAM), use these settings:

### Recommended Flags in LlamaStudio:
```
--n-gpu-layers 30      # GPU layers (adjust based on model size)
--n_ctx 4096           # Context window
--n_batch 256          # Batch size
--flash-attn off       # P4 doesn't support flash-attn
--mmap on              # Memory map
```

### Model Size Guidelines:
| Model Size | Approx VRAM | P4 Compatible |
|------------|-------------|---------------|
| 7B Q4_K_M   | ~4GB        | ✅ Yes |
| 13B Q4_K_M  | ~8GB        | ✅ Marginal |
| 14B Q4_K_M  | ~9GB        | ⚠️ Tight |
| 30B Q4_K_XL | ~20GB       | ❌ No |

For reliable operation, use models up to ~14B parameters with Q4_K_M quantization.

## Troubleshooting

### WebGL Error
```
"The WebView2 Runtime is required"
```
Solution: Run `MicrosoftEdgeWebView2Setup.exe /silent /install` as Administrator

### CUDA Error
```
"CUDA error: invalid device function"
```
Solution: Your build requires compute capability 6.1 or higher. Check:
- `-DLLAMA_CUDA_ARCH=61` was used in CMake
- Tesla P4 is sm_61 (Pascal architecture)

### Out of Memory
```
"Failed to allocate memory"
```
Solution: Reduce `--n-gpu-layers` to 15-20, or use smaller quantized models

## Support
For issues with:
- **CUDA builds**: Contact the llama.cpp community
- **WebView2**: Microsoft Edge support
- **Tesla P4**: NVIDIA Compute forum

---

## Creating Your Own Bundle

Run this script on a connected machine after gathering all components:

```powershell
cd LlamaStudio/
python airgap_packager.py .
```

This creates `bundle_output/LlamaStudio_AirGap_Win64.zip` ready for transfer.