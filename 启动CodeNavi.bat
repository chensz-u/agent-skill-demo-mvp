@echo off
setlocal EnableExtensions
cd /d "%~dp0"

if not exist "run.py" (
  echo [ERROR] run.py was not found beside this launcher.
  pause
  exit /b 1
)

if exist "%~dp0.venv\Scripts\python.exe" (
  set "PYTHON_EXE=%~dp0.venv\Scripts\python.exe"
  set "PYTHON_ARGS="
  goto :start
)

py -3 -c "import sys" >nul 2>&1
if not errorlevel 1 (
  set "PYTHON_EXE=py"
  set "PYTHON_ARGS=-3"
  goto :start
)

python -c "import sys" >nul 2>&1
if not errorlevel 1 (
  set "PYTHON_EXE=python"
  set "PYTHON_ARGS="
  goto :start
)

echo [ERROR] Python 3 was not found. Create .venv or install Python 3.
pause
exit /b 1

:start
set "URL=http://127.0.0.1:8000/"
start "Code Navi browser" /b powershell -NoProfile -Command "$url='%URL%'; $deadline=(Get-Date).AddSeconds(20); while ((Get-Date) -lt $deadline) { try { $response=Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 2; if ($response.StatusCode -ge 200 -and $response.StatusCode -lt 500) { Start-Process $url; exit 0 } } catch {}; Start-Sleep -Milliseconds 500 }; Write-Host 'Code Navi did not become ready within 20 seconds.'"
call "%PYTHON_EXE%" %PYTHON_ARGS% run.py
set "APP_EXIT_CODE=%ERRORLEVEL%"
if not "%APP_EXIT_CODE%"=="0" (
  echo [ERROR] Code Navi exited with code %APP_EXIT_CODE%.
  pause
)
exit /b %APP_EXIT_CODE%
