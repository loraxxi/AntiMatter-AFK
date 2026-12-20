@echo off
setlocal
title ANTIMATTER // BY @LORAXXI
color 07
chcp 65001 >nul
cd /d "%~dp0"

if not exist "%~dp0AntiMatter.ps1" (
    echo  [!] AntiMatter.ps1 not found next to this .bat file.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0AntiMatter.ps1"
if errorlevel 1 pause
endlocal
