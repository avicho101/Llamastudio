# 🚀 LlamaStudio Offline Bundle for Air-Gapped Windows (Tesla P4 + CUDA 12.4)

## Contents
1. **llama-server.exe** — CUDA 12.4 build with P4 optimizations (Pascal sm_61)
2. **install_offline.bat** — Extracts everything and sets up the app
3. **models/** — Empty folder ready for your .gguf models
4. **README_AIRGAP.txt** — Step-by-step installation guide

---

## Prerequisites (on a connected machine)

Before creating this offline bundle, you need these files on an internet-connected Windows machine:

### 1. CUDA Toolkit 12.4 Runtime
Download: https://developer.nvidia.com/cuda-12-4-0-download-archive
- Run the installer, select "Custom" installation
- **Uncheck** CUDA Samples, Documentation, NSight
- Only select "CUDA Toolkit 12.4" → "Runtime" → "x86_64"
- This creates `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.4\bin\cudart64_124.dll`

### 2. llama-server.exe (CUDA 12.4 build)
Option A - Pre-built from Hugging Face (if available):
```
https://huggingface.co/TheBloke/Llama-2-7B-GGUF/releases
```

Option B - Build locally:
```bash
# On a machine with CUDA 12.4 installed
git clone https://github.com/ggerganov/llama.cpp
cd llama.cpp
# Build with CUDA 12.4 and P4 compute capability
cmake -B build -DLLAMA_CUBLAS=on -DLLAMA_CUDA_ARCH=86,75,70,61 -DLLAMA_CUDA_F16=on
cmake --build build --config Release
```
The Tesla P4 is sm_61 (Pascal), so `-DLLAMA_CUDA_ARCH=61` or include in the list above.

### 3. Install Chrome WebView2 Runtime
Download the **Evergreen Standalone Offline Installer**:
```
https://go.microsoft.com/fwlink/p/?LinkId=2124703
```
File: `MicrosoftEdgeWebView2Setup.exe`

---

## Creating the Offline Bundle

On the connected machine, organize files like this:

```
LlamaStudio_AirGap_Win64/
├── llama-server.exe                 # From llama.cpp build
├── cudart64_124.dll                 # From CUDA 12.4 Runtime
├── nppc64_124.dll                   # CUDA Performance Primitives
├── cublas64_124.dll                 # CUDA BLAS
├── cusolver64_124.dll               # CUDA Solver
├── cusparse64_124.dll               # CUDA Sparse
├── curand64_124.dll                 # CUDA Random
├── cufft64_124.dll                  # CUDA FFT
├── nvrtc64_124.dll                  # CUDA Runtime Compilation
├── MicrosoftEdgeWebView2Setup.exe     # For headless Windows registration
├── install_offline.bat
├── models/                          # Empty folder
├── LlamaStudio_AirGap.exe           # This bundle installer
└── README_AIRGAP.txt
```

---

## Transfer to Air-Gapped Machine

1. Copy the entire `LlamaStudio_AirGap_Win64` folder to your air-gapped machine
2. Run `install_offline.bat` as Administrator

---

## Installation Steps

### Step 1: Register WebView2 (Offline)
```batch
REM Run this first (requires admin)
MicrosoftEdgeWebView2Setup.exe /silent /install
```

If that fails, try:
```batch
REM Alternative: register via registry (no download needed if WebView2 already exists)
reg add "HKLM\SOFTWARE\Microsoft\EdgeUpdate\Clients\{8A69D345-D564-463C-AFF1-A69D9E530F96}" /v "Path" /t REG_SZ /d "C:\Program Files (x86)\Microsoft\EdgeWebView\Application\%version%" /f
```

### Step 2: Install LlamaStudio
- ExtractLlamaStudio_AirGap.exe (if using wrapped installer)
- Or simply copy:
  - `llama-server.exe` → `C:\Tools\LlamaStudio\`
  - All DLL files → same folder
  - `models/` folder → same level (for GGUF files)

### Step 3: Configure LlamaStudio
1. Launch `LlamaStudio.exe`
2. Click "Browse" next to the binary path field
3. Select `llama-server.exe`
4. Set your models directory (e.g., `D:\models\`)
5. Click "Detect Environment"

### Step 4: Add Your Models
1. Copy your `.gguf` model files to `D:\models\`
2. LlamaStudio should auto-detect them
3. Select your model from the dropdown
4. For Gemma 4 26B A4B MoE, ensure you have:
   - `gemma-2_26b-it-A4B-Instruct-Q4_K_XL.gguf` (model)
   - `gemma-2_26b-it-A4B-mtp.pt` (mmproj if needed)

---

## Tesla P4 Specific Settings

For optimal performance on your P4 (sm_61, 8GB VRAM):

### Recommended llama-server flags:
```
--n-gpu-layers 35          # Max offload (leaves ~0.5GB for P4 overhead)
--n_ctx 8192               # Context size
--n_batch 512              # Batch size
--n_threads 4              # CPU threads (adjust for your CPU)
--gpu-layers 35            # Same as n-gpu-layers
--flash-attn               # If compiled with this
--mmap                     # Memory map models
--mul_mat_q                # Quantized matmul
```

### Model Size Limits for P4 (8GB):
- **Q4_K_XL**: ~26B params → ~16GB → **Won't fit**
- **Q4_K_M**: ~26B params → ~14GB → **Won't fit**
- **Q5_K_S**: ~26B params → ~17GB → **Won't fit**
- **Q3_K_M**: ~26B params → ~12GB → **May fit** (tight)

For reliable operation, consider:
- **Q4_K_XL** models up to ~17B parameters
- Or use **Q5_K_S** quantized models designed for 8GB VRAM

---

## Troubleshooting

### WebView2 Errors
If you see "WebView2 Runtime not found":
1. Ensure `MicrosoftEdgeWebView2Setup.exe` ran successfully
2. Check `C:\Program Files (x86)\Microsoft\EdgeWebView\` exists
3. Try running with: `MicrosoftEdgeWebView2Setup.exe /help`

### CUDA Errors
If you see "CUDA error: unknown error":
1. Verify `cudart64_124.dll` is in the same folder as `llama-server.exe`
2. Check `nvidia-smi` output shows Tesla P4
3. Ensure driver is >= 535.104.05 (supports CUDA 12.4)

### Not Enough VRAM
If llama-server crashes with OOM:
1. Reduce `--n-gpu-layers` to 25 or 15
2. Use smaller quantized models
3. Consider CPU-only mode: `--no-gpu`

---

## Quick Test
After installation, test with a small model:
```
llama-server.exe -m models/reasoning-llama-3-8b-q4_k_m.gguf --n-gpu-layers 35 --port 8080
```

Then verify from the UI or browser: `http://127.0.0.1:8080/v1/models`