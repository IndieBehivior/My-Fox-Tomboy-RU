@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "%~dp0Install-RU.ps1"
if errorlevel 1 (echo Installation failed. See README.md.) else (echo Installed. Launch from Steam.)
pause
