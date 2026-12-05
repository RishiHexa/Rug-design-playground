# Reimagine on a cloud GPU (Qwen-Image-Edit)

Qwen-Image-Edit redraws each blurry shape as the motif it represents (flower, leaf, medallion)
while keeping layout and colors. It needs far more VRAM than a laptop has, so it runs on a rented GPU.

## 1. Rent a server
- GPU: 24 GB VRAM minimum (RTX 4090, L4, A5000); 48 GB (A6000, L40S) is faster and more comfortable.
- Disk: 60 GB or more. OS: Ubuntu with an NVIDIA driver (most providers' PyTorch images work).
- Use SSH-key login. Do **not** open port 8188 in the provider's firewall.

## 2. Install and start (on the server)
```bash
curl -O <copy of tools/cloud/setup-qwen-server.sh>   # or scp it from this repo
bash setup-qwen-server.sh --start
```
The first run downloads about 30 GB of models.

## 3. Connect the app (on your PC)
Stop the local ComfyUI first if it is using port 8188, then open a tunnel:
```powershell
ssh -N -L 8188:127.0.0.1:8188 <user>@<server-ip> -p <ssh-port>
```
Keep that window open. In the app: **ComfyUI** settings → Engine **Qwen-Image-Edit (cloud)** →
URL stays `http://127.0.0.1:8188` → **Test & Load Models**.

## Free alternative: Kaggle (no rental)
[kaggle/rug-ai-comfyui-kaggle.ipynb](kaggle/rug-ai-comfyui-kaggle.ipynb) runs the same setup on Kaggle's
free T4 with a 4-bit GGUF of Qwen-Image-Edit (about 23 GB of downloads) and opens a Cloudflare tunnel.
Upload it at kaggle.com (New Notebook -> File -> Import), set GPU T4 and Internet On, run all cells, and
paste the printed `https://….trycloudflare.com` URL into the app's ComfyUI settings. Expect slower
generations than a 24 GB card, and about 30 free GPU-hours a week.

## 4. Stop paying
Stop or delete the server in the provider dashboard when you are done; most bill per hour while it runs.
