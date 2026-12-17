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
start "" "%app%\python\MyOKWW.exe" -c "import sys;exec(open(sys.argv[1],encoding='utf8').read().split('# PYTHON'+' ENTRY',1)[1])" "%~f0"
exit /b
# PYTHON ENTRY
import ctypes
import runpy
import subprocess
import sys
from pathlib import Path

launcher = Path(sys.argv[1]).resolve()
root = launcher.parent
# UAC may start with a fresh environment.
sys.path[:0] = [str(root), str(Path(sys.executable).parent.parent / 'working')]
sys.argv[:] = [str(root / 'main.py')]
from config import config
config['gui_title'] = 'MyOKWW'
from ok.ui.qt.MainWindow import MainWindow, Dialog, QCoreApplication
from PySide6.QtWidgets import QMessageBox

def restart_admin(window):
    dialog = Dialog(window, 'MyOKWW', QCoreApplication.translate(
        'StartController', 'PC version requires admin privileges, Please restart this app with admin privileges!'))
    accepted = dialog.exec()
    dialog.deleteLater()
    if not accepted:
        return
    # Wait for Windows to accept the same launcher before quitting.
    execute = ctypes.windll.shell32.ShellExecuteW
    execute.restype = ctypes.c_void_p
    args = subprocess.list2cmdline(['-c', sys.orig_argv[2], str(launcher)])
    result = execute(None, 'runas', sys.executable, args, str(root), 1) or 0
    if result > 32:
        window.app.quit()
    else:
        QMessageBox.warning(window, 'MyOKWW', f'\u672a\u80fd\u4ee5\u7ba1\u7406\u5458\u8eab\u4efd\u91cd\u542f (Windows {result})')

MainWindow.restart_admin = restart_admin
original = MainWindow.setWindowTitle
MainWindow.setWindowTitle = lambda window, title: original(window, 'MyOKWW')
runpy.run_path(sys.argv[0], run_name='__main__')
