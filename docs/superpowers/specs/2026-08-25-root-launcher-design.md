# Root launcher design

## Goal

Provide a double-clickable Windows launcher for the current primary checkout. It
must never depend on a worktree path, start the FastAPI application defined by
`run.py`, and open the local site only after the service responds.

## Scope

The new root-level `启动CodeNavi.bat` will:

1. Change to the directory containing the batch file via `%~dp0`.
2. Refuse to run when `run.py` is absent, so copying the file elsewhere cannot
   silently start the wrong project.
3. Prefer `.venv\\Scripts\\python.exe`; otherwise use the Windows `py -3`
   launcher, then `python` if available.
4. Start `run.py` in the visible command window.
5. Use a short background readiness probe for `http://127.0.0.1:8000/` and
   open that URL once it is reachable.
6. Print a clear dependency/runtime error and keep the window open on failure.

It will not create virtual environments, install dependencies, start Docker,
or manage existing server processes.

## Verification

Verify the file contains the root-directory anchor and the expected entrypoint.
When port 8000 is free, launch it in a disposable command process, confirm the
health endpoint responds, confirm the script's project path is the primary
checkout, then terminate only that test process tree.
