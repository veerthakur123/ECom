@echo off
setlocal enabledelayedexpansion

echo ======================================
echo   SFTP Connection Helper
echo ======================================
echo.

REM Check if server details are provided
set /p SERVER_IP="Enter Server IP Address: "
set /p USERNAME="Enter Username: "
set /p DEPLOYMENT_PATH="Enter deployment path [/opt/ecom-crud/uploads/]: "

REM Set default deployment path if empty
if "%DEPLOYMENT_PATH%"=="" set DEPLOYMENT_PATH=/opt/ecom-crud/uploads/

echo.
echo Connection Details:
echo   Server: %USERNAME%@%SERVER_IP%
echo   Path: %DEPLOYMENT_PATH%
echo.

REM Check if WAR file exists
if not exist "target\ecom-crud.war" (
    echo WARNING: WAR file not found in target directory
    echo Building WAR file first...
    echo.
    call mvn clean package -Dmaven.test.skip=true
    if errorlevel 1 (
        echo ERROR: Failed to build WAR file
        pause
        exit /b 1
    )
)

echo Choose connection method:
echo 1. Upload WAR file only
echo 2. Upload and deploy automatically
echo 3. Connect to browse files
echo 4. Test connection
echo.

set /p CHOICE="Select option (1-4): "

if "%CHOICE%"=="1" goto upload_only
if "%CHOICE%"=="2" goto upload_deploy
if "%CHOICE%"=="3" goto browse_files
if "%CHOICE%"=="4" goto test_connection

echo Invalid choice. Exiting...
pause
exit /b 1

:upload_only
echo.
echo Uploading WAR file via SFTP...
sftp %USERNAME%@%SERVER_IP% << EOF
cd %DEPLOYMENT_PATH%
put target\ecom-crud.war
chmod 644 ecom-crud.war
ls -la ecom-crud.war
quit
EOF

if errorlevel 1 (
    echo ERROR: Upload failed
) else (
    echo SUCCESS: WAR file uploaded to %DEPLOYMENT_PATH%
    echo Next step: SSH to server and run deployment script
    echo   ssh %USERNAME%@%SERVER_IP%
    echo   sudo /opt/ecom-crud/linux-deploy.sh deploy %DEPLOYMENT_PATH%/ecom-crud.war
)
goto end

:upload_deploy
echo.
echo Uploading WAR file and deploying...
sftp %USERNAME%@%SERVER_IP% << EOF
cd %DEPLOYMENT_PATH%
put target\ecom-crud.war
chmod 644 ecom-crud.war
quit
EOF

if errorlevel 1 (
    echo ERROR: Upload failed
    goto end
)

echo Upload successful. Now deploying...
ssh %USERNAME%@%SERVER_IP% "sudo /opt/ecom-crud/linux-deploy.sh deploy %DEPLOYMENT_PATH%/ecom-crud.war"

if errorlevel 1 (
    echo ERROR: Deployment failed
) else (
    echo.
    echo ======================================
    echo   Deployment Complete!
    echo ======================================
    echo   Application URL: http://%SERVER_IP%:8080/ecom-crud/
    echo   Health Check: http://%SERVER_IP%:8080/ecom-crud/actuator/health
)
goto end

:browse_files
echo.
echo Connecting to SFTP for file browsing...
echo Commands you can use:
echo   ls          - list files
echo   cd path     - change directory
echo   pwd         - show current directory
echo   put file    - upload file
echo   get file    - download file
echo   quit        - exit
echo.
sftp %USERNAME%@%SERVER_IP%
goto end

:test_connection
echo.
echo Testing SFTP connection...
sftp %USERNAME%@%SERVER_IP% << EOF
pwd
ls
quit
EOF

if errorlevel 1 (
    echo ERROR: Connection test failed
    echo.
    echo Troubleshooting tips:
    echo 1. Check server IP address
    echo 2. Verify username/password
    echo 3. Ensure SSH service is running on server
    echo 4. Check firewall settings
) else (
    echo SUCCESS: SFTP connection working correctly
)
goto end

:end
echo.
pause