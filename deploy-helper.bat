@echo off
title Deployment Helper
echo ========================================
echo   E-Commerce CRUD - Deployment Helper
echo ========================================
echo.

REM Set environment
if not defined JAVA_HOME (
    set "JAVA_HOME=C:\Program Files\Java\jdk1.8.0_171"
    set "PATH=C:\Program Files\Java\jdk1.8.0_171\bin;%PATH%"
)

cd /d "d:\Ecom\Ecom\demo"

:MENU
echo ========================================
echo   Deployment Options:
echo ========================================
echo   1. Build WAR for Production
echo   2. Test Local Build
echo   3. Open WinSCP (if installed)
echo   4. Show Deployment Instructions
echo   5. Exit
echo ========================================
echo.
set /p choice="Select option (1-5): "

if "%choice%"=="1" goto BUILD_PRODUCTION
if "%choice%"=="2" goto TEST_LOCAL
if "%choice%"=="3" goto OPEN_WINSCP
if "%choice%"=="4" goto SHOW_INSTRUCTIONS
if "%choice%"=="5" goto END
echo Invalid option. Please try again.
goto MENU

:BUILD_PRODUCTION
echo.
echo ========================================
echo   Building Production WAR
echo ========================================
echo Cleaning previous builds...
mvn clean

echo Building WAR file...
mvn package -DskipTests

if exist "target\ecom-crud.war" (
    echo.
    echo ========================================
    echo   ✓ PRODUCTION BUILD SUCCESSFUL!
    echo ========================================
    echo   File: target\ecom-crud.war
    for %%A in ("target\ecom-crud.war") do echo   Size: %%~zA bytes
    echo   Created: %date% %time%
    echo.
    echo   Ready for deployment via WinSCP!
    echo ========================================
    
    echo.
    set /p open_folder="Open target folder? (Y/N): "
    if /i "%open_folder%"=="Y" start explorer "target"
    if /i "%open_folder%"=="y" start explorer "target"
) else (
    echo.
    echo ========================================
    echo   ✗ BUILD FAILED!
    echo ========================================
    echo   Please check the error messages above.
)
echo.
pause
goto MENU

:TEST_LOCAL
echo.
echo ========================================
echo   Testing Local Build
echo ========================================
echo Building and running tests...
mvn clean test
echo.
echo Starting local server for testing...
echo Press Ctrl+C to stop and return to menu
echo.
mvn spring-boot:run
goto MENU

:OPEN_WINSCP
echo.
echo ========================================
echo   Opening WinSCP
echo ========================================
if exist "C:\Program Files (x86)\WinSCP\WinSCP.exe" (
    start "" "C:\Program Files (x86)\WinSCP\WinSCP.exe"
    echo WinSCP opened successfully!
) else if exist "C:\Program Files\WinSCP\WinSCP.exe" (
    start "" "C:\Program Files\WinSCP\WinSCP.exe"
    echo WinSCP opened successfully!
) else (
    echo WinSCP not found in standard locations.
    echo Please install WinSCP from: https://winscp.net/
    echo.
    set /p manual="Do you want to browse for WinSCP.exe? (Y/N): "
    if /i "%manual%"=="Y" (
        echo Please navigate to your WinSCP installation...
        start explorer "C:\"
    )
)
echo.
pause
goto MENU

:SHOW_INSTRUCTIONS
echo.
echo ========================================
echo   DEPLOYMENT INSTRUCTIONS
echo ========================================
echo.
echo 1. BUILD WAR FILE:
echo    - Select option 1 to build production WAR
echo    - File will be created at: target\ecom-crud.war
echo.
echo 2. UPLOAD VIA WINSCP:
echo    - Open WinSCP (option 3 or manually)
echo    - Connect to your server
echo    - Navigate to Tomcat webapps directory
echo      Example: /opt/tomcat/webapps/
echo               /var/lib/tomcat/webapps/
echo               /usr/local/tomcat/webapps/
echo    - Upload: ecom-crud.war
echo.
echo 3. DEPLOY ON SERVER:
echo    - Stop Tomcat: sudo systemctl stop tomcat
echo    - Remove old deployment (if exists):
echo      rm -rf /path/to/webapps/ecom-crud/
echo      rm -f /path/to/webapps/ecom-crud.war
echo    - Upload new ecom-crud.war to webapps/
echo    - Start Tomcat: sudo systemctl start tomcat
echo    - Check logs: tail -f /path/to/tomcat/logs/catalina.out
echo.
echo 4. ACCESS APPLICATION:
echo    - URL: http://your-server-ip:8080/ecom-crud/
echo    - Home: http://your-server-ip:8080/ecom-crud/
echo    - Hello: http://your-server-ip:8080/ecom-crud/hello
echo    - Health: http://your-server-ip:8080/ecom-crud/actuator/health
echo.
echo ========================================
echo.
pause
goto MENU

:END
echo.
echo Deployment helper closed.
pause