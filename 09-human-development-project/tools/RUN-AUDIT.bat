@echo off
REM VS Code AI-tools + API-key AUDIT launcher (double-click friendly)
REM Local-only: reports key LOCATIONS with last-4 fingerprints. Values never printed.
cd /d "%~dp0"
echo.
echo  ============================================================
echo   VS CODE + API KEY AUDIT
echo   Maps your AI tools, where their keys live, and project risks.
echo   You will REVIEW the report on your Desktop before sharing.
echo  ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Audit-VsCode-ApiKeys-And-Projects.ps1" %*
echo.
echo  Audit finished (or closed). Report folder path is shown above.
pause
