#!/usr/bin/env bash
# Sets up ComfyUI + Qwen-Image-Edit 2511 on a rented Linux GPU server (24 GB+ VRAM, ~60 GB free disk).
# Re-runnable: finished steps are skipped and interrupted downloads resume.
#
#   bash setup-qwen-server.sh            # install
#   bash setup-qwen-server.sh --start    # install (if needed) and start the server
#
# The server listens on 127.0.0.1 only. ComfyUI has no login, so never expose port 8188 publicly;
# reach it from your PC through an SSH tunnel (see tools/cloud/README.md).
set -euo pipefail

BASE="${COMFY_BASE:-$HOME/rug-ai}"
COMFY="$BASE/ComfyUI"
VENV="$BASE/venv"
MODELS="$COMFY/models"

mkdir -p "$BASE"

if [ ! -f "$COMFY/main.py" ]; then
  echo ">> Cloning ComfyUI"
  git clone --depth 1 https://github.com/comfyanonymous/ComfyUI.git "$COMFY"
fi

if [ ! -x "$VENV/bin/python" ]; then
  echo ">> Creating venv"
  python3 -m venv "$VENV"
fi
PY="$VENV/bin/python"

if ! "$PY" -c "import torch, sys; sys.exit(0 if torch.cuda.is_available() else 1)" 2>/dev/null; then
  echo ">> Installing PyTorch (CUDA)"
  "$PY" -m pip install --upgrade pip
  "$PY" -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128
fi
echo ">> Installing ComfyUI requirements"
"$PY" -m pip install -r "$COMFY/requirements.txt"

get_model() { # url dest
  local url="$1" dest="$2" want have
  mkdir -p "$(dirname "$dest")"
  want=$(curl -sIL "$url" | grep -i '^content-length' | tail -1 | tr -dc '0-9')
  have=$( [ -f "$dest" ] && stat -c %s "$dest" || echo 0 )
  if [ -n "$want" ] && [ "$have" = "$want" ]; then echo "   have $(basename "$dest")"; return; fi
  echo ">> Downloading $(basename "$dest")"
  curl -L --fail -C - --retry 5 -o "$dest" "$url"
  have=$(stat -c %s "$dest")
  if [ -n "$want" ] && [ "$have" != "$want" ]; then echo "size mismatch for $dest" >&2; exit 1; fi
}

HF=https://huggingface.co
get_model "$HF/Comfy-Org/Qwen-Image-Edit_ComfyUI/resolve/main/split_files/diffusion_models/qwen_image_edit_2511_fp8mixed.safetensors" \
          "$MODELS/diffusion_models/qwen_image_edit_2511_fp8mixed.safetensors"          # 20.5 GB
get_model "$HF/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors" \
          "$MODELS/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors"                  # 9.4 GB
get_model "$HF/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/vae/qwen_image_vae.safetensors" \
          "$MODELS/vae/qwen_image_vae.safetensors"                                       # 0.25 GB

echo "Setup complete."
if [ "${1:-}" = "--start" ]; then
  echo ">> Starting ComfyUI on 127.0.0.1:8188"
  exec "$PY" "$COMFY/main.py" --listen 127.0.0.1 --port 8188 --enable-cors-header "*"
fi
