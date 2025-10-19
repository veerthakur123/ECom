@echo off
title Local Development Server
echo ========================================
echo   E-Commerce CRUD - Local Development
echo ========================================
echo.

REM Set environment for this session
call :SET_ENVIRONMENT

REM Navigate to project
cd /d "d:\Ecom\Ecom\demo"

echo Environment Status:
echo   JAVA_HOME: %JAVA_HOME%
echo   Project: %CD%
echo.

:MENU
echo ========================================
echo   Development Options:
echo ========================================
echo   1. Start Local Server (http://localhost:8080)
echo   2. Run Tests
echo   3. Build WAR for Deployment
echo   4. Clean Project
echo   5. Compile Only
echo   6. Exit
echo ========================================
echo.
set /p choice="Select option (1-6): "

if "%choice%"=="1" goto RUN_LOCAL
if "%choice%"=="2" goto RUN_TESTS  
if "%choice%"=="3" goto BUILD_WAR
if "%choice%"=="4" goto CLEAN_PROJECT
if "%choice%"=="5" goto COMPILE_ONLY
if "%choice%"=="6" goto END
echo Invalid option. Please try again.
goto MENU

:RUN_LOCAL
echo.
echo ========================================
echo   Starting Local Development Server
echo ========================================
echo   URL: http://localhost:8080
echo   Press Ctrl+C to stop the server
echo ========================================
echo.
mvn spring-boot:run
goto MENU

:RUN_TESTS
echo.
echo ========================================
echo   Running Tests
echo ========================================
mvn test
echo.
pause
goto MENU

:BUILD_WAR
echo.
echo ========================================
echo   Building WAR for Deployment
echo ========================================
mvn clean package
if exist "target\ecom-crud.war" (
    echo.
    echo [✓] WAR file created successfully!
    echo     Location: target\ecom-crud.war
    for %%A in ("target\ecom-crud.war") do echo     Size: %%~zA bytes
    echo.
    echo Ready for WinSCP deployment!
    echo Deploy to: /path/to/tomcat/webapps/
    echo Access at: http://your-server:8080/ecom-crud/
) else (
    echo [✗] WAR build failed!
)
echo.
pause
goto MENU

:CLEAN_PROJECT
echo.
echo ========================================
echo   Cleaning Project
echo ========================================
mvn clean
echo.
pause
goto MENU

:COMPILE_ONLY
echo.
echo ========================================
echo   Compiling Project
echo ========================================
mvn compile
echo.
pause
goto MENU

:SET_ENVIRONMENT
if defined JAVA_HOME (
    echo [✓] JAVA_HOME already set: %JAVA_HOME%
) else (
    echo [!] Setting JAVA_HOME for this session...
    set "JAVA_HOME=C:\Program Files\Java\jdk1.8.0_171"
    set "PATH=C:\Program Files\Java\jdk1.8.0_171\bin;%PATH%"
)
goto:EOF

:END
echo.
echo Goodbye!
pause