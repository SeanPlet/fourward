@echo off
rem Fourward supervisor: fourward.cmd status ^| preflight ^| test ^| smoke ^| backup-smoke ^| token-store ^| arm ^| run ^| stop ^| resume
setlocal
set "FWA_PY=%APPDATA%\uv\python\cpython-3.11-windows-x86_64-none\python.exe"
if not exist "%FWA_PY%" (echo Python 3.11 not found at %FWA_PY% & exit /b 9)
"%FWA_PY%" -I "%~dp0fourward.py" %*
exit /b %ERRORLEVEL%
