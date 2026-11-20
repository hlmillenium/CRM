@echo off
setlocal

set "script_dir=%~dp0"
set "exit_code=1"

where pwsh.exe >nul 2>&1
if not errorlevel 1 (
    pwsh.exe -NoProfile -ExecutionPolicy Bypass -File "%script_dir%increment_version.ps1" -Part patch %*
    set "exit_code=%ERRORLEVEL%"
) else (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%script_dir%increment_version.ps1" -Part patch %*
    set "exit_code=%ERRORLEVEL%"
)

endlocal & exit /b %exit_code%
