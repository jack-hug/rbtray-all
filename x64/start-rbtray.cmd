@echo off
rem Launch both RBTray instances (normal + elevated).
rem Double-click THIS file. The real logic lives in scripts\start-rbtray.ps1
rem (kept in a subfolder so it is not opened by accident).
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-rbtray.ps1" -BaseDir "%~dp0." %*
if "%~1"=="" pause
