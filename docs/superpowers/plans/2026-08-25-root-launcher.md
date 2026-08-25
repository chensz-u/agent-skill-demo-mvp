# Root launcher Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a root-anchored Windows launcher that starts the current FastAPI checkout and opens its local URL after readiness.

**Architecture:** A single batch file derives the project directory from `%~dp0`, validates `run.py`, chooses the local virtual-environment Python when available, and runs the existing entrypoint. A background PowerShell probe opens the browser only after the local server responds. One focused pytest guards the launcher’s path and entrypoint contract.

**Tech Stack:** Windows batch, PowerShell, Python 3.11+, pytest, FastAPI.

---

### Task 1: Specify the launcher contract with a failing test

**Files:**
- Create: `tests/test_root_launcher.py`
- Test: `tests/test_root_launcher.py`

- [ ] **Step 1: Write the failing test**

```python
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
LAUNCHER = ROOT / "启动CodeNavi.bat"


def test_root_launcher_targets_the_current_checkout() -> None:
    content = LAUNCHER.read_text(encoding="utf-8-sig")

    assert 'cd /d "%~dp0"' in content
    assert 'if not exist "run.py"' in content
    assert '%~dp0.venv\\Scripts\\python.exe' in content
    assert 'call "%PYTHON_EXE%" %PYTHON_ARGS% run.py' in content
    assert 'http://127.0.0.1:8000/' in content
    assert 'Invoke-WebRequest' in content
```

- [ ] **Step 2: Run the test to verify it fails because the launcher is absent**

Run: `python -m pytest tests/test_root_launcher.py -q -p no:cacheprovider`

Expected: `FileNotFoundError` for `启动CodeNavi.bat`.

### Task 2: Implement the root-anchored launcher

**Files:**
- Create: `启动CodeNavi.bat`
- Test: `tests/test_root_launcher.py`

- [ ] **Step 1: Add the minimal launcher behavior**

```bat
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
```

- [ ] **Step 2: Run the focused test to verify the contract passes**

Run: `python -m pytest tests/test_root_launcher.py -q -p no:cacheprovider`

Expected: `1 passed`.

- [ ] **Step 3: Run a controlled Windows smoke test**

Run a PowerShell command that first confirms port 8000 is free, starts
`cmd.exe /c 启动CodeNavi.bat`, waits for
`http://127.0.0.1:8000/api/v1/health/live`, verifies the response, and uses
`taskkill /PID <test-process-id> /T /F` only for that newly created process.

Expected: HTTP 200 from the health endpoint and no remaining test process.

- [ ] **Step 4: Commit the implementation**

```powershell
git add -- 启动CodeNavi.bat tests/test_root_launcher.py docs/superpowers/plans/2026-08-25-root-launcher.md
git commit -m "feat: add root launcher"
```
