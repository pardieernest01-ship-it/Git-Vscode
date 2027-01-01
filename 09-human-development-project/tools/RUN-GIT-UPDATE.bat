@echo off
REM ED-DIBEN06 HQ - Git for Windows updater (download + hash verify + install)
REM Safe to run anytime: if you already have the latest Windows build it just says so.
cd /d "%~dp0"
echo.
echo  ============================================================
echo   GIT FOR WINDOWS UPDATER (official GitHub release + SHA-256 check)
echo   Tip: close VS Code before the install step.
echo  ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Update-Git-Windows.ps1"
echo.
pause
