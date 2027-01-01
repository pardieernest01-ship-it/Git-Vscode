@echo off
REM ED-DIBEN06 COMPANY HQ - System Readiness Test launcher (read-only checks)
cd /d "%~dp0"
echo.
echo  ============================================================
echo   SYSTEM READINESS TEST - can this laptop handle our plans?
echo   Read-only. Changes nothing.
echo  ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Test-SystemReadiness.ps1" %*
echo.
pause
