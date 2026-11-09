@echo off
title Bridge Club 2.0 - Starter
echo ========================================================
echo   Starting Bridge Club 2.0 (FastAPI + Flutter Web)
echo ========================================================
cd /d "%~dp0"

echo [1/3] Cleaning up any lingering background processes...
taskkill /F /IM dart.exe >nul 2>&1

echo [2/3] Launching Backend Server on port 8000...
start "Bridge Club Backend (FastAPI)" cmd /k "cd /d %~dp0 && python run_backend.py"

timeout /t 2 >nul

echo [3/3] Launching Frontend App on port 3000...
set "PATH=C:\Users\manom\flutter\flutter\bin;%PATH%"
start "Bridge Club Frontend (Flutter)" cmd /k "cd /d %~dp0 && flutter run -d chrome --web-port=3000 --web-hostname=127.0.0.1"

echo ========================================================
echo Both Backend and Frontend launched in dedicated windows!
echo Backend:  http://127.0.0.1:8000
echo Frontend: http://localhost:3000
echo ========================================================
pause
