@echo off
cd /d "%~dp0"
echo === Checking Python Launcher (py) ===
py --version
if errorlevel 1 (
  echo ERROR: py launcher not found. Install Python.
  pause
  exit /b 1
)

echo.
echo === Checking pip ===
py -m pip --version
if errorlevel 1 (
  echo ERROR: pip not available.
  pause
  exit /b 1
)

echo.
echo === Checking requirements ===
py -c "import MetaTrader5, numpy; print('OK: MetaTrader5 + numpy installed')"
if errorlevel 1 (
  echo Missing packages. Run INSTALL_DEPS.bat
  pause
  exit /b 1
)

echo.
echo ALL GOOD.
pause
