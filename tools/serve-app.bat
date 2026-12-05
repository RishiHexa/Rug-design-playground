@echo off
rem Serves the Rug Design Tracer at http://127.0.0.1:8000 and opens it in the browser.
rem Served over http the app can load samples\ (a page opened as a file cannot), and its
rem History is stored per address, so always open it through this URL.
cd /d "%~dp0.."
start "" http://127.0.0.1:8000/index.html
python -m http.server 8000 --bind 127.0.0.1
