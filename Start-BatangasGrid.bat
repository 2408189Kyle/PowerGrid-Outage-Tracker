@echo off
setlocal
cd /d "%~dp0"

if not exist ".env" (
    echo Creating .env from the example. Set a private JWT_SECRET of at least 32 characters before continuing.
    copy ".env.example" ".env" >nul
    start "" notepad "%~dp0.env"
    echo Save .env, then run this launcher again.
    pause
    exit /b 1
)

where docker >nul 2>nul
if errorlevel 1 (
    echo Docker Desktop is required. Install it, then run this launcher again.
    pause
    exit /b 1
)

docker info >nul 2>nul
if errorlevel 1 (
    echo Waiting for Docker Desktop to start...
    if exist "%ProgramFiles%\Docker\Docker\Docker Desktop.exe" (
        start "" "%ProgramFiles%\Docker\Docker\Docker Desktop.exe"
    )
)

set "WAIT_COUNT=0"
:wait_engine
docker info >nul 2>nul
if not errorlevel 1 goto start_app
set /a WAIT_COUNT=WAIT_COUNT+1
if %WAIT_COUNT% GEQ 90 goto engine_timeout
timeout /t 2 /nobreak >nul
goto wait_engine

:start_app
echo Starting BatangasGrid. The first start may take several minutes.
docker compose up -d --build
if errorlevel 1 goto startup_failed

set "WAIT_COUNT=0"
:wait_health
curl.exe --silent --fail --max-time 3 http://localhost:3003/health >nul 2>nul
if not errorlevel 1 goto open_site
set /a WAIT_COUNT=WAIT_COUNT+1
if %WAIT_COUNT% GEQ 90 goto startup_failed
timeout /t 2 /nobreak >nul
goto wait_health

:open_site
echo BatangasGrid is ready. Opening the login page.
start "" "http://localhost:3003/Login.html"
exit /b 0

:engine_timeout
echo Docker Desktop did not become ready. Start it manually and run this launcher again.
pause
exit /b 1

:startup_failed
echo The app did not become healthy. Showing service status and app logs:
docker compose ps
docker compose logs --tail=60 app
pause
exit /b 1
