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
rem Keep both customizations in the launcher preserved by upstream sync.
set "boot=import runpy, sys; sys.argv.pop(0); from config import config; config['gui_title']='MyOKWW'; "
set "boot=%boot%from ok.ui.qt.MainWindow import MainWindow; original=MainWindow.setWindowTitle; MainWindow.setWindowTitle=lambda window,title: original(window,'MyOKWW'); "
start "" "%app%\python\MyOKWW.exe" -c "%boot%runpy.run_path('main.py',run_name='__main__')" main.py
