@echo off
title E-Commerce Spring Boot App - Java 21
echo ========================================
echo   E-Commerce CRUD Application Launcher
echo   Running with Java 21
echo ========================================
echo.

REM Set Java environment for this session
set "JAVA_HOME=C:\Program Files\OpenLogic\jdk-21.0.8.9-hotspot"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo Java environment configured: %JAVA_HOME%

echo.
echo Navigating to project directory...
cd /d "%~dp0"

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