@echo off
cd /d "%~dp0"
echo Starting local web server on http://localhost:8000
echo.
timeout /t 2 /nobreak >nul
start http://localhost:8000
python -m http.server 8000 2>nul || py -m http.server 8000

