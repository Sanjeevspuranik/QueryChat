@echo off
setlocal enabledelayedexpansion

title QueryChat Launcher
cd /d "%~dp0"

echo ==================================================
echo   Starting QueryChat (FastAPI + Next.js)
echo ==================================================
echo.

:: 1. Verify directory structure
if not exist "backend\app\main.py" (
    echo [ERROR] backend\app\main.py not found. Place start.bat in the repository root.
    pause
    exit /b 1
)

if not exist "frontend\package.json" (
    echo [ERROR] frontend\package.json not found. Place start.bat in the repository root.
    pause
    exit /b 1
)

:: 2. Check Backend Virtual Environment
if not exist "backend\.venv\Scripts\python.exe" (
    echo [ERROR] Python virtual environment not found at backend\.venv
    echo         Run: cd backend ^&^& python -m venv .venv ^&^& .venv\Scripts\activate ^&^& pip install -r requirements.txt
    pause
    exit /b 1
)

:: 3. Ensure backend\.env exists
if not exist "backend\.env" (
    if exist "backend\.env.example" (
        echo [INFO] Creating backend\.env from backend\.env.example...
        copy /Y "backend\.env.example" "backend\.env" >nul
        echo [WARN] Remember to set OPENAI_API_KEY, SECRET_KEY, and ENCRYPTION_KEY in backend\.env
    ) else (
        echo [ERROR] Neither backend\.env nor backend\.env.example was found.
        pause
        exit /b 1
    )
)

:: 4. Check Frontend node_modules
if not exist "frontend\node_modules" (
    echo [INFO] frontend\node_modules not found. Installing dependencies...
    pushd frontend
    call npm install
    if errorlevel 1 (
        echo [ERROR] npm install failed.
        popd
        pause
        exit /b 1
    )
    popd
)

:: 5. Launch FastAPI Backend (Port 8000)
echo [1/2] Starting FastAPI Backend on http://localhost:8000 ...
start "QueryChat Backend (8000)" cmd /k "cd /d "%~dp0backend" && .venv\Scripts\activate && uvicorn app.main:get_app --factory --reload --port 8000"

:: Brief pause so backend initializes migrations before frontend connects
timeout /t 2 /nobreak >nul

:: 6. Launch Next.js Frontend (Port 3000)
echo [2/2] Starting Next.js Frontend on http://localhost:3000 ...
start "QueryChat Frontend (3000)" cmd /k "cd /d "%~dp0frontend" && npm run dev"

:: 7. Open browser after short warmup
timeout /t 3 /nobreak >nul
start "" "http://localhost:3000"

echo.
echo ==================================================
echo   QueryChat is running!
echo   Frontend : http://localhost:3000
echo   Backend  : http://localhost:8000/docs
echo   Close the two spawned terminal windows to stop.
echo ==================================================
echo.
pause