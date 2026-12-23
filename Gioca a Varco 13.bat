@echo off
setlocal
cd /d "D:\Varco13"
if "%~1"=="--verifica" (
  start "" /wait "D:\Varco13\Varco13.exe" --verifica
) else (
  start "" "D:\Varco13\Varco13.exe"
)
