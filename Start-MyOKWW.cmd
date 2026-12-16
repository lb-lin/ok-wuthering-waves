@echo off
setlocal
cd /d "%~dp0"
set "app=%CD%\.runtime\ok-ww\data\apps\ok-ww"
if not exist "%app%\python\pythonw.exe" (
  echo Extract the official v3.8.30 China full zip into .runtime first.
  pause
  exit /b 1
)
set "PYTHONPATH=%app%\working"
if not exist "%app%\python\MyOKWW.exe" copy /y "%app%\python\pythonw.exe" "%app%\python\MyOKWW.exe" >nul
start "" "%app%\python\MyOKWW.exe" main.py
