@echo off
REM Human Development Project - SAFE scanner launcher (double-click friendly)
REM Runs the PowerShell scanner in Safe mode. You will be asked which folders to scan.
cd /d "%~dp0"
echo.
echo  ============================================================
echo   HDP SAFE SCANNER
echo   Safe mode: file names/sizes/dates/tree + README headings.
echo   Secret files (.env, keys, passwords) are skipped entirely.
echo   You will REVIEW the report before sharing anything.
echo  ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Scan-HumanDevelopmentProjects.ps1"
echo.
echo  Scanner finished (or closed). Check the report folder path above.
pause
