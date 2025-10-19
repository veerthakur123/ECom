@echo off
title Complete Environment Setup
echo ========================================
echo   E-Commerce CRUD - Environment Setup
echo ========================================
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    echo [✓] Running as Administrator
    goto SETUP_ENV
) else (
    echo [!] This script should be run as Administrator for permanent setup
    echo [!] Right-click and select "Run as administrator"
    echo.
    echo [?] Continue with temporary setup? (Y/N)
    set /p choice=
    if /i "%choice%"=="Y" goto TEMP_SETUP
    if /i "%choice%"=="y" goto TEMP_SETUP
    goto END
)

:SETUP_ENV
echo Setting up permanent environment variables...
echo.

REM Set JAVA_HOME permanently
setx JAVA_HOME "C:\Program Files\Java\jdk1.8.0_171" /M
echo [✓] JAVA_HOME set to: C:\Program Files\Java\jdk1.8.0_171

REM Get current PATH
for /f "tokens=2*" %%A in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v PATH') do set CURRENT_PATH=%%B

REM Check if JAVA_HOME\bin is already in PATH
echo %CURRENT_PATH% | find /i "jdk1.8.0_171\bin" >nul
if %errorLevel% == 0 (
    echo [✓] Java bin directory already in PATH
) else (
    REM Add JAVA_HOME\bin to PATH
    setx PATH "%CURRENT_PATH%;C:\Program Files\Java\jdk1.8.0_171\bin" /M
    echo [✓] Added Java bin to PATH
)

echo.
echo [✓] Environment setup complete!
echo [!] Please restart VS Code and terminal for changes to take effect
goto END

:TEMP_SETUP
echo Setting up temporary environment (this session only)...
set "JAVA_HOME=C:\Program Files\Java\jdk1.8.0_171"
set "PATH=C:\Program Files\Java\jdk1.8.0_171\bin;%PATH%"
echo [✓] Temporary environment configured

:END
echo.
echo Press any key to exit...
pause > nul