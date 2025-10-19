@echo off
title Java Environment Setup
echo ========================================
echo   Java Environment Setup for Spring Boot
echo ========================================
echo.
echo This will set JAVA_HOME permanently for your system.
echo You'll need to run this as Administrator.
echo.
echo Current JAVA_HOME: %JAVA_HOME%
echo Target JAVA_HOME: C:\Program Files\Java\jdk1.8.0_171
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    echo Running as Administrator... ✓
    echo.
    
    REM Set JAVA_HOME permanently
    echo Setting JAVA_HOME permanently...
    setx JAVA_HOME "C:\Program Files\Java\jdk1.8.0_171" /M
    
    REM Update PATH permanently (this is more complex in batch)
    echo.
    echo Please manually add to your system PATH:
    echo   %%JAVA_HOME%%\bin
    echo.
    echo Or run this PowerShell command as Admin:
    echo   [Environment]::SetEnvironmentVariable("PATH", [Environment]::GetEnvironmentVariable("PATH", "Machine") + ";%%JAVA_HOME%%\bin", "Machine")
    echo.
    echo ✓ JAVA_HOME set permanently!
    echo ✓ Restart your terminal/VS Code to use the new settings.
    
) else (
    echo ERROR: This script must be run as Administrator!
    echo Right-click on this file and select "Run as administrator"
)

echo.
echo Press any key to exit...
pause > nul