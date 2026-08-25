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
