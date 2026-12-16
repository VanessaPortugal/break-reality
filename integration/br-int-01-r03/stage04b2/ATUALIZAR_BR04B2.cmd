@echo off
setlocal
where py >nul 2>nul
if not errorlevel 1 (
  py -3 "%~dp0tools\update_local_stage04b2.py" %*
) else (
  python "%~dp0tools\update_local_stage04b2.py" %*
)
if errorlevel 1 echo BLOCKED: arquivo original preservado. Consulte o erro acima.
pause
