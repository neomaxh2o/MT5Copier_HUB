@echo off
setlocal enabledelayedexpansion

REM --- Build standalone executable: mt5_hub ---
REM Requires: py -m pip install pyinstaller

if not exist dist mkdir dist
if not exist build mkdir build

pyinstaller --noconfirm --clean --onefile --name mt5_hub apps/hub_server_tk.py

echo.
echo Build done. Output:
echo   dist\mt5_hub.exe
echo.
pause
