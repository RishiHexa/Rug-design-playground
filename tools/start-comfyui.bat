@echo off
rem Starts the local ComfyUI server used by the Rug Design Tracer "Reimagine" feature.
rem CORS is opened so index.html (file:// or any local origin) can talk to it; the server
rem only listens on 127.0.0.1. --lowvram keeps SD 1.5 + ControlNet inside a 4 GB GPU.
set "ROOT=%~dp0.."
"%ROOT%\comfyui\venv\Scripts\python.exe" "%ROOT%\comfyui\ComfyUI\main.py" --listen 127.0.0.1 --port 8188 --enable-cors-header "*" --lowvram
