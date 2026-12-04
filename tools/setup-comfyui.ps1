# Installs ComfyUI + SD 1.5 + ControlNet (tile) into ./comfyui (git-ignored).
# Re-runnable: finished steps are skipped and interrupted downloads resume.
# Usage (from repo root):  powershell -ExecutionPolicy Bypass -File tools\setup-comfyui.ps1

# 'Continue' on purpose: git/pip/curl write progress to stderr, which 'Stop' would treat as failure.
# Every native call below is checked via $LASTEXITCODE instead.
$ErrorActionPreference = 'Continue'
$root   = Split-Path -Parent $PSScriptRoot
$base    = Join-Path $root 'comfyui'
$comfy   = Join-Path $base 'ComfyUI'
$venv    = Join-Path $base 'venv'
$py      = Join-Path $venv 'Scripts\python.exe'
$models  = Join-Path $comfy 'models'

New-Item -ItemType Directory -Force $base | Out-Null

# 1. ComfyUI source
if (-not (Test-Path (Join-Path $comfy 'main.py'))) {
  Write-Host '>> Cloning ComfyUI...'
  git clone --depth 1 https://github.com/comfyanonymous/ComfyUI.git $comfy
  if ($LASTEXITCODE -ne 0) { throw 'git clone failed' }
}

# 2. Python venv (3.12 has the widest PyTorch wheel support)
if (-not (Test-Path $py)) {
  Write-Host '>> Creating Python 3.12 venv...'
  py -3.12 -m venv $venv
  if ($LASTEXITCODE -ne 0) { throw 'venv creation failed' }
}

# 3. PyTorch (CUDA) + ComfyUI requirements
$hasTorch = & $py -c "import importlib.util as u; print(int(u.find_spec('torch') is not None))"
if ($hasTorch.Trim() -ne '1') {
  Write-Host '>> Installing PyTorch (CUDA 12.6)...'
  & $py -m pip install --upgrade pip
  & $py -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu126
  if ($LASTEXITCODE -ne 0) { throw 'torch install failed' }
}
Write-Host '>> Installing ComfyUI requirements...'
& $py -m pip install -r (Join-Path $comfy 'requirements.txt')
if ($LASTEXITCODE -ne 0) { throw 'requirements install failed' }

# 4. Models (curl -C - resumes partial downloads)
# Full path: curl.exe is not always on PATH inside non-interactive PowerShell sessions.
$curl = Join-Path $env:SystemRoot 'System32\curl.exe'
if (-not (Test-Path $curl)) { throw "curl.exe not found at $curl" }

function Get-Model($url, $dest) {
  if (Test-Path $dest) {
    $head = (& $curl -sIL $url | Select-String -Pattern '^content-length:\s*(\d+)' | Select-Object -Last 1)
    $want = if ($head) { [int64]$head.Matches[0].Groups[1].Value } else { -1 }
    if ((Get-Item $dest).Length -eq $want) { Write-Host "   have $(Split-Path -Leaf $dest)"; return }
  }
  New-Item -ItemType Directory -Force (Split-Path -Parent $dest) | Out-Null
  Write-Host ">> Downloading $(Split-Path -Leaf $dest)"
  & $curl -L --fail -C - --retry 5 -o $dest $url
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path $dest)) { throw "download failed: $url" }
}

Get-Model 'https://huggingface.co/Comfy-Org/stable-diffusion-v1-5-archive/resolve/main/v1-5-pruned-emaonly-fp16.safetensors' `
          (Join-Path $models 'checkpoints\v1-5-pruned-emaonly-fp16.safetensors')
Get-Model 'https://huggingface.co/comfyanonymous/ControlNet-v1-1_fp16_safetensors/resolve/main/control_v11f1e_sd15_tile_fp16.safetensors' `
          (Join-Path $models 'controlnet\control_v11f1e_sd15_tile_fp16.safetensors')
# Canny edges lock the outlines so the model can run at higher denoise without inventing motifs.
Get-Model 'https://huggingface.co/comfyanonymous/ControlNet-v1-1_fp16_safetensors/resolve/main/control_v11p_sd15_canny_fp16.safetensors' `
          (Join-Path $models 'controlnet\control_v11p_sd15_canny_fp16.safetensors')

Write-Host ''
Write-Host 'Setup complete. Start the server with:  tools\start-comfyui.bat'
