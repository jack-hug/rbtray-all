@echo off
rem Stop both RBTray instances.
rem Double-click THIS file. The real logic lives in scripts\stop-rbtray.ps1
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\stop-rbtray.ps1" -BaseDir "%~dp0." %*
if "%~1"=="" pause
