# 🛠️ Building llama-server for Tesla P4 (sm_61) with CUDA 12.4

## Prerequisites (on a connected Windows machine)
1. **Visual Studio Build Tools 2022** (Desktop development with C++)
2. **CUDA Toolkit 12.4** (with Visual Studio integration)
3. **Git for Windows**

---

## Step 1: Install CUDA 12.4

1. Download from: https://developer.nvidia.com/cuda-12-4-0-download-archive
2. Choose **Windows → x86_64 → Local** installer
3. Run installer with **Custom** → select:
   - ✅ CUDA Toolkit 12.4
   - ✅ CUDA Samples (optional, but useful)
   - ❌ Documentation
   - ❌ Nsight

## Step 2: Build llama.cpp with Tesla P4 Support

Open **x64 Native Tools Command Prompt for VS 2022** (or Developer PowerShell):

```batch
# Clone and build
git clone https://github.com/ggerganov/llama.cpp
cd llama.cpp

# Configure with Tesla P4 (sm_61) compute capability
cmake -B build -G "Ninja" -DCMAKE_BUILD_TYPE=Release ^
  -DLLAMA_CUBLAS=ON ^
  -DLLAMA_CUDA_ARCH=61 ^
  -DLLAMA_CUDA_F16=ON ^
  -DLLAMA_NATIVE=ON

# Build
cmake --build build --config Release -j 8
```

### Compute Capability Notes:
- **Tesla P4**: sm_61 (Pascal architecture)
- `sm_61` is older than Volta (sm_70+)
- P4 supports FP16 and INT8 operations
- Flash Attention (sm_70+) is NOT supported

### Alternative: Build with all supported architectures
```batch
cmake -B build -G "Ninja" -DCMAKE_BUILD_TYPE=Release ^
  -DLLAMA_CUBLAS=ON ^
  -DLLAMA_CUDA_ARCH="86,75,70,61" ^
  -DLLAMA_CUDA_F16=ON ^
  -DLLAMA_NATIVE=ON
```

## Step 3: Extract Build Artifacts

After build completes, copy these files from `build/bin/Release/`:

```
llama-server.exe
cublas64_124.dll
cudart64_124.dll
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
```

Also copy from `C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.4\bin\`:
```
cudnn64_12.dll  (if available)
```

## Step 4: Test Your Build

```batch
# Create test directory
mkdir test_build
cd test_build

# Copy your quantized model (small one for testing)
copy D:\models\some-small-model-q4_k_m.gguf .

# Run server
..\llama-server.exe -m some-small-model-q4_k_m.gguf --n-gpu-layers 30 --port 8080

# Test from another terminal
curl http://localhost:8080/v1/models
```

Expected output:
```json
[
  {
    "id": "model",
    "object": "model",
    "created": 1234567890,
    "owned_by": "system"
  }
]
```

## Step 5: Run a Test Prompt

```bash
curl -X POST http://localhost:8080/v1/complete \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Hello, who are you?",
    "max_tokens": 100,
    "temperature": 0.7,
    "n_predict": 100
  }'
```

If you see a response, the build is working!

## Common Build Issues & Fixes

### Issue: "CUDA_ARCH not supported"
Solution: Tesla P4 (sm_61) is Pascal. Use `-DLLAMA_CUDA_ARCH=61` explicitly.

### Issue: "symbol lookup error" or missing DLLs
Solution: Copy ALL DLLs from both:
- `llama.cpp/build/bin/Release/`
- `CUDA\v12.4\bin\`

### Issue: "nvrtc compile failed"
Solution: Ensure nvrtc64_124.dll is in the same directory as llama-server.exe

### Issue: GPU not detected
Solution:
1. Run `nvidia-smi` and confirm P4 appears
2. Check driver version >= 535.x
3. Ensure CUDA 12.4 runtime matches toolkit version

## Memory Optimization for Tesla P4 (8GB VRAM)

### For 7B models:
```
--n-gpu-layers 35
--n_ctx 8192
--n_batch 512
```

### For 13B models:
```
--n-gpu-layers 25
--n_ctx 4096
--n_batch 256
```

### For larger models:
Reduce `--n-gpu-layers` progressively until it fits:
- 30 layers → ~6GB VRAM
- 20 layers → ~4GB VRAM
- 15 layers → ~3GB VRAM

## Creating the Air-Gap Bundle

After successful build and test:

1. Copy `llama-server.exe` and all DLLs to your bundle folder:
```
your-bundle/
├── llama-server.exe
├── *.dll
├── models/ (empty)
├── MicrosoftEdgeWebView2Setup.exe
└── offline_instructions.txt
```

2. Zip the bundle:
```batch
powershell Compress-Archive -Path your-bundle -DestinationPath LlamaStudio_P4_Cuda12.4.zip
```

## Verification Checklist

Before taking to air-gapped machine:
- [ ] `llama-server.exe` runs without error
- [ ] `curl http://localhost:8080/v1/models` returns JSON
- [ ] Model can generate text
- [ ] All DLLs copied
- [ ] WebView2 installer available
- [ ] Bundle tested with small model

---

## Performance Notes for Tesla P4

| Setting | Value | Notes |
|---------|-------|-------|
| Compute Capability | 61 | Pascal, no fp64 |
| FP16 Support | ✅ | Native |
| INT8/4-bit | ✅ | Via QNNPACK/CUDA |
| Flash Attention | ❌ | Not supported on Pascal |
| max VRAM | 8GB | Shared with system |

**Tip**: The P4 is optimized for inference at datacenter scale. It excels with quantized models and batch processing.