# Reimagine with Qwen-Image-Edit on a free Kaggle GPU

Runs the app's **Qwen-Image-Edit** engine on Kaggle's free T4 GPU (16 GB). Nothing to pay and no
server to rent; Kaggle gives a weekly quota of GPU hours (see your Kaggle settings).

It uses a 4-bit GGUF of Qwen-Image-Edit 2511 so the model fits the T4, plus the 8-step Lightning LoRA
so each image takes 8 steps instead of 30. The app detects both and switches to 8 steps at CFG 1.

## 1. One-time setup
- Make a Kaggle account and verify your phone number (needed to turn on Internet in notebooks).
- Kaggle → **Create** → **New Notebook** → **File** → **Import Notebook** → upload
  `tools/kaggle/rug-ai-qwen-kaggle.ipynb`.

## 2. Each session
1. Right-hand panel → **Session options**: Accelerator **GPU T4 x2**, Internet **on**.
2. **Run All**. Cell 1 downloads about 23 GB of models (a few minutes; it repeats every session,
   because Kaggle starts each session from a clean machine).
3. Cell 3 prints a link like `https://some-words.trycloudflare.com/<secret>`.
4. In the app: **ComfyUI settings** → paste the whole link into **ComfyUI Server URL** →
   Engine **Qwen-Image-Edit** → **Test & Load Models**. It should say
   `Connected · Qwen-Image-Edit: qwen-image-edit-2511-Q4_K_M.gguf · Lightning 8 steps`.
5. Leave cell 4 running and the Kaggle tab open while you work.
6. When you are done, stop the session (power icon, top right) so it stops using GPU hours.

Start with **Candidates: 1** to see how long one image takes on the T4, then raise it.
The first image of a session is slowest because the models load from disk.

## How it connects
ComfyUI listens only inside the Kaggle machine. A free Cloudflare quick tunnel gives it a public
`trycloudflare.com` address, and a small proxy in front of ComfyUI only answers requests that start
with the secret part of the link, so a stranger who finds the address gets "Not found".
Anyone with the whole link can use the GPU until the session stops, so don't share it.
Your crops are processed on Kaggle's machines.

## Troubleshooting
- **"No GPU"** in cell 1: set Accelerator to GPU T4 x2 and Run All again.
- **"Cannot reach …"** in cell 1: turn Internet on (phone verification needed).
- **App says it cannot reach ComfyUI**: the session stopped or the link is from an older session.
  Run cell 3 again and paste the new link.
- **Out of memory** on the GPU: set **Candidates** to 1 and use smaller selections.
