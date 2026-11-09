@echo off
title Bridge Club 2.0 - Fast Web Runner
echo ========================================================
echo   Starting Bridge Club 2.0 (Fast Production Mode)
echo ========================================================
cd /d "%~dp0"

echo [1/2] Launching Backend Server on port 8000...
start "Bridge Club Backend (FastAPI)" cmd /k "cd /d %~dp0 && python run_backend.py"

timeout /t 2 >nul

echo [2/2] Serving Flutter Web on port 3000...
start "Bridge Club Frontend" cmd /k "cd /d %~dp0 && python -m http.server 3000 --directory build\web"

timeout /t 1 >nul
start http://localhost:3000

echo ========================================================
echo App running at: http://localhost:3000
echo Backend API at: http://127.0.0.1:8000
echo ========================================================
pause

