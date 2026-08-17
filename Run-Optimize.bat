@echo off
chcp 65001 >nul
title Windows Optimizer for Low-End Laptops (Lenovo IdeaPad 330)

:: Check for Admin
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo [ERROR] This script must be run as Administrator!
    echo Right-click this file and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo   Windows 10/11 Optimizer for Low-End Laptops
echo   Target: Lenovo IdeaPad 330 (N4000 / 4GB / HDD)
echo ============================================================
echo.

echo Downloading latest optimizer script from GitHub...
powershell -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/aminzyn3214/windows-optimizer-lowend/main/Optimize-LowEndLaptop.ps1 | iex"

echo.
echo ============================================================
echo Done. Press any key to exit...
echo ============================================================
pause >nul
