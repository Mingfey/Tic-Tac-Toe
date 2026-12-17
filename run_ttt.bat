@echo off
setlocal EnableDelayedExpansion
title Tic-Tac-Toe Integrated Launcher (C + 8086 MASM)

:: ============================================================
:: OPTIONAL PATH OVERRIDES (leave blank to auto-detect)
:: Example: set "W64_BIN=C:\w64devkit\bin"
:: ============================================================
set "W64_BIN="
set "DOSBOX_EXE="
set "MASM_DIR="

:: Use the folder where this .bat file is located
set "PROJECT_DIR=%~dp0"
if "%PROJECT_DIR:~-1%"=="\" set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"
cd /d "%PROJECT_DIR%"

echo ========================================================
echo   Tic-Tac-Toe Auto Builder ^& Launcher (C + 8086 MASM)
echo ========================================================
echo Project folder: %PROJECT_DIR%
echo.

:: Verify source files exist
if not exist "%PROJECT_DIR%\ttt.c" (
    echo [ERROR] ttt.c not found in %PROJECT_DIR%
    pause
    exit /b 1
)
if not exist "%PROJECT_DIR%\TTT.ASM" (
    echo [ERROR] TTT.ASM not found in %PROJECT_DIR%
    pause
    exit /b 1
)

:: ------------------------------------------------------------
:: 1. Locate GCC (w64devkit)
:: ------------------------------------------------------------
set "GCC_EXE="
if defined W64_BIN (
    if exist "%W64_BIN%\gcc.exe" set "GCC_EXE=%W64_BIN%\gcc.exe"
)
if not defined GCC_EXE (
    for /f "delims=" %%I in ('where gcc 2^>nul') do (
        if not defined GCC_EXE set "GCC_EXE=%%I"
    )
)
if not defined GCC_EXE (
    for %%P in (
        "C:\w64devkit\bin\gcc.exe"
        "C:\Program Files\w64devkit\bin\gcc.exe"
        "%USERPROFILE%\Desktop\w64devkit\bin\gcc.exe"
        "%USERPROFILE%\Downloads\w64devkit\bin\gcc.exe"
        "%PROJECT_DIR%\w64devkit\bin\gcc.exe"
    ) do (
        if not defined GCC_EXE if exist %%~P set "GCC_EXE=%%~P"
    )
)

if not defined GCC_EXE (
    echo [ERROR] Could not find gcc.exe from w64devkit.
    echo Right-click run_ttt.bat ^> Edit and set W64_BIN to your w64devkit\bin path.
    pause
    exit /b 1
)

:: ------------------------------------------------------------
:: 2. Locate DOSBox
:: ------------------------------------------------------------
if defined DOSBOX_EXE (
    if not exist "%DOSBOX_EXE%" set "DOSBOX_EXE="
)
if not defined DOSBOX_EXE (
    for /f "delims=" %%I in ('where dosbox 2^>nul') do (
        if not defined DOSBOX_EXE set "DOSBOX_EXE=%%I"
    )
)
if not defined DOSBOX_EXE (
    for %%P in (
        "C:\Program Files (x86)\DOSBox-0.74-3\DOSBox.exe"
        "C:\Program Files (x86)\DOSBox-0.74\DOSBox.exe"
        "C:\Program Files\DOSBox-0.74-3\DOSBox.exe"
        "C:\Program Files\DOSBox-0.74\DOSBox.exe"
        "C:\DOSBox\DOSBox.exe"
    ) do (
        if not defined DOSBOX_EXE if exist %%~P set "DOSBOX_EXE=%%~P"
    )
)

if not defined DOSBOX_EXE (
    echo [ERROR] Could not find DOSBox.exe.
    echo Right-click run_ttt.bat ^> Edit and set DOSBOX_EXE to your DOSBox.exe path.
    pause
    exit /b 1
)

:: ------------------------------------------------------------
:: 3. Locate 8086 MASM Tools (MASM.EXE + LINK.EXE)
:: ------------------------------------------------------------
if defined MASM_DIR (
    if not exist "%MASM_DIR%\MASM.EXE" set "MASM_DIR="
)
if not defined MASM_DIR (
    for %%D in (
        "%PROJECT_DIR%"
        "C:\MASM"
        "C:\8086"
        "C:\MASM611\BIN"
        "C:\TASM"
    ) do (
        if not defined MASM_DIR if exist "%%~D\MASM.EXE" set "MASM_DIR=%%~D"
    )
)

if not defined MASM_DIR (
    echo [ERROR] Could not find MASM.EXE.
    echo Right-click run_ttt.bat ^> Edit and set MASM_DIR to the folder containing MASM.EXE and LINK.EXE.
    pause
    exit /b 1
)

:: ------------------------------------------------------------
:: 4. Compile C program using w64devkit GCC
:: ------------------------------------------------------------
echo [1/3] Compiling ttt.c with GCC...
"%GCC_EXE%" "%PROJECT_DIR%\ttt.c" -o "%PROJECT_DIR%\ttt.exe" -Wall -Wextra
if errorlevel 1 (
    echo [ERROR] C compilation failed.
    pause
    exit /b 1
)
echo       Built ttt.exe successfully.

:: ------------------------------------------------------------
:: 5. Create temporary DOSBox config to auto-assemble TTT.ASM
:: ------------------------------------------------------------
set "CONF_FILE=%PROJECT_DIR%\_dosbox_ttt.conf"
echo [2/3] Launching DOSBox and assembling TTT.ASM...

>  "%CONF_FILE%" echo [sdl]
>> "%CONF