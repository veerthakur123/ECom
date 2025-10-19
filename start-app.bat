@echo off
title E-Commerce Spring Boot App
echo ========================================
echo   E-Commerce CRUD Application Launcher
echo ========================================
echo.

REM Check if JAVA_HOME is already set
if defined JAVA_HOME (
    echo Java environment already configured: %JAVA_HOME%
) else (
    echo ERROR: JAVA_HOME not set. Please run setup-java21-env.bat first!
    echo.
    echo Press any key to exit...
    pause > nul
    exit /b 1
)

echo.
echo Navigating to project directory...
cd /d "d:\Ecom\Ecom\demo"

echo.
echo Starting Spring Boot application...
echo ----------------------------------------
echo Application will be available at: 
echo   http://localhost:8080
echo.
echo Press Ctrl+C to stop the application
echo ========================================
echo.

.\mvnw.cmd spring-boot:run

echo.
echo Application stopped. Press any key to exit...
pause > nul