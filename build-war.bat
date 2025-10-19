@echo off
title Build WAR File for Deployment
echo ========================================
echo   Building WAR File for Server Deployment
echo ========================================
echo.

REM Set Java Environment
if defined JAVA_HOME (
    echo Java environment: %JAVA_HOME%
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
echo Cleaning previous builds...
.\mvnw.cmd clean

echo.
echo Building WAR file...
.\mvnw.cmd package -DskipTests

echo.
echo ========================================
if exist "target\ecom-crud.war" (
    echo ✓ WAR file created successfully!
    echo.
    echo Location: target\ecom-crud.war
    echo Size: 
    for %%A in ("target\ecom-crud.war") do echo   %%~zA bytes
    echo.
    echo Ready for deployment via WinSCP!
    echo.
    echo Deployment Instructions:
    echo 1. Open WinSCP
    echo 2. Connect to your server
    echo 3. Navigate to Tomcat webapps directory
    echo 4. Upload: target\ecom-crud.war
    echo 5. Restart Tomcat server
    echo 6. Access: http://your-server:8080/ecom-crud
) else (
    echo ✗ Build failed! Check the output above for errors.
)
echo ========================================

echo.
echo Press any key to exit...
pause > nul