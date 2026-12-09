@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0Generate-HD-Pack.ps1" %*
if errorlevel 1 (
  echo.
  echo La generation a echoue. Consulte les messages ci-dessus.
  pause
)
endlocal
