@echo off
setlocal
where py >nul 2>nul
if not errorlevel 1 (
  py -3 "%~dp0tools\update_local.py" %*
) else (
  python "%~dp0tools\update_local.py" %*
)
if errorlevel 1 echo A atualizacao foi bloqueada. O original nao foi substituido.
pause
