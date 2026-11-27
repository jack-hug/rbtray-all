@echo off
rem Register RBTray autostart tasks (double-click this file, it will ask for UAC).
rem ASCII only on purpose: cmd reads .cmd files with the OEM code page,
rem so non-ASCII text here would break parsing.
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install-autostart.ps1" -BaseDir "%~dp0." %*
if "%~1"=="" pause
