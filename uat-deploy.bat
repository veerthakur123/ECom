@echo off
setlocal enabledelayedexpansion

echo ======================================
echo   UAT Multi-Server Deployment Manager
echo ======================================
echo.

REM Load configuration
if not exist "uat-servers.properties" (
    echo ERROR: uat-servers.properties not found
    echo Please ensure the configuration file exists
    pause
    exit /b 1
)

# Parse basic configuration (simplified)
set APP1_IP=192.168.1.101
set APP2_IP=192.168.1.102
set SSH_USER=ubuntu

echo ⚠️  WARNING: Using example IP addresses!
echo   These are sample IPs - you need to update with your actual server IPs
echo.
echo UAT Server Environment:
echo   APP1 (Primary): %SSH_USER%@%APP1_IP% - Terminal + File Processing
echo   APP2 (Secondary): %SSH_USER%@%APP2_IP% - Backup/Testing
echo.
echo If you get connection errors, run: find-server.bat
echo.

REM Check if WAR file exists
if not exist "target\ecom-crud.war" (
    echo Building WAR file first...
    call mvn clean package -Dmaven.test.skip=true
    if errorlevel 1 (
        echo ERROR: Failed to build WAR file
        pause
        exit /b 1
    )
)

echo WAR file ready: target\ecom-crud.war
echo Size: 
for %%A in (target\ecom-crud.war) do echo %%~zA bytes
echo.
echo Upload Destinations:
echo   APP1: /opt/ecom-crud/uploads/ecom-crud.war
echo   APP2: /opt/ecom-crud/uploads/ecom-crud.war
echo.

echo Deployment Options:
echo 1. Deploy to APP1 only (Primary)
echo 2. Deploy to APP2 only (Secondary)
echo 3. Deploy to both servers
echo 4. Connect to APP1 terminal
echo 5. Monitor file processing on APP1
echo 6. Check server status
echo 7. Sync files between servers
echo 8. Exit
echo.

set /p CHOICE="Select option (1-8): "

if "%CHOICE%"=="1" goto deploy_app1
if "%CHOICE%"=="2" goto deploy_app2
if "%CHOICE%"=="3" goto deploy_both
if "%CHOICE%"=="4" goto connect_terminal
if "%CHOICE%"=="5" goto monitor_files
if "%CHOICE%"=="6" goto check_status
if "%CHOICE%"=="7" goto sync_files
if "%CHOICE%"=="8" goto exit

echo Invalid choice. Exiting...
pause
exit /b 1

:deploy_app1
echo.
echo ======================================
echo   Deploying to APP1 (Primary Server)
echo ======================================
echo.

echo [1/3] Uploading WAR file to APP1...
echo   Source: %CD%\target\ecom-crud.war
echo   Destination: %APP1_IP%:/opt/ecom-crud/uploads/
sftp %SSH_USER%@%APP1_IP% << EOF
cd /opt/ecom-crud/uploads/
put target\ecom-crud.war
chmod 644 ecom-crud.war
ls -la ecom-crud.war
quit
EOF

if errorlevel 1 (
    echo ERROR: Failed to upload to APP1
    goto end
)

echo [2/3] Deploying on APP1...
ssh %SSH_USER%@%APP1_IP% "sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war"

echo [3/3] Setting up file processing directories on APP1...
ssh %SSH_USER%@%APP1_IP% << EOF
sudo mkdir -p /opt/ecom-crud/files/inbound /opt/ecom-crud/files/outbound
sudo chown -R tomcat: /opt/ecom-crud/files/
sudo chmod 755 /opt/ecom-crud/files/inbound /opt/ecom-crud/files/outbound
EOF

echo.
echo APP1 Deployment Complete!
echo   Application: http://%APP1_IP%:8080/ecom-crud/
echo   Terminal Access: ssh %SSH_USER%@%APP1_IP%
echo   File Directories:
echo     Inbound: /opt/ecom-crud/files/inbound
echo     Outbound: /opt/ecom-crud/files/outbound
goto end

:deploy_app2
echo.
echo ======================================
echo   Deploying to APP2 (Secondary Server)
echo ======================================
echo.

echo [1/2] Uploading WAR file to APP2...
sftp %SSH_USER%@%APP2_IP% << EOF
cd /opt/ecom-crud/uploads/
put target\ecom-crud.war
chmod 644 ecom-crud.war
quit
EOF

if errorlevel 1 (
    echo ERROR: Failed to upload to APP2
    goto end
)

echo [2/2] Deploying on APP2...
ssh %SSH_USER%@%APP2_IP% "sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war"

echo.
echo APP2 Deployment Complete!
echo   Application: http://%APP2_IP%:8080/ecom-crud/
goto end

:deploy_both
echo.
echo ======================================
echo   Deploying to Both Servers
echo ======================================
echo.

echo Deploying to APP1 (Primary)...
call :deploy_app1_silent

echo.
echo Deploying to APP2 (Secondary)...
call :deploy_app2_silent

echo.
echo Both servers deployed successfully!
echo   APP1: http://%APP1_IP%:8080/ecom-crud/
echo   APP2: http://%APP2_IP%:8080/ecom-crud/
goto end

:connect_terminal
echo.
echo ======================================
echo   Connecting to APP1 Terminal
echo ======================================
echo.
echo Connecting to APP1 Linux terminal...
echo You can access file processing directories:
echo   cd /opt/ecom-crud/files/inbound
echo   cd /opt/ecom-crud/files/outbound
echo.
ssh %SSH_USER%@%APP1_IP%
goto end

:monitor_files
echo.
echo ======================================
echo   File Processing Monitor (APP1)
echo ======================================
echo.
echo Checking file processing directories on APP1...

ssh %SSH_USER%@%APP1_IP% << EOF
echo "=== Inbound Files ==="
ls -la /opt/ecom-crud/files/inbound/ 2>/dev/null || echo "Inbound directory not found"
echo
echo "=== Outbound Files ==="
ls -la /opt/ecom-crud/files/outbound/ 2>/dev/null || echo "Outbound directory not found"
echo
echo "=== Disk Usage ==="
df -h /opt/ecom-crud/files/ 2>/dev/null || echo "Files directory not found"
echo
echo "=== Recent File Activity ==="
find /opt/ecom-crud/files/ -type f -mtime -1 -ls 2>/dev/null || echo "No recent file activity"
EOF

echo.
echo Would you like to monitor files in real-time? (y/n)
set /p MONITOR_CHOICE=""
if /i "%MONITOR_CHOICE%"=="y" (
    echo Monitoring APP1 file directories... Press Ctrl+C to stop
    ssh %SSH_USER%@%APP1_IP% "watch -n 5 'ls -la /opt/ecom-crud/files/inbound/ /opt/ecom-crud/files/outbound/'"
)
goto end

:check_status
echo.
echo ======================================
echo   Server Status Check
echo ======================================
echo.

echo Checking APP1 (Primary Server)...
ssh %SSH_USER%@%APP1_IP% << EOF
echo "=== APP1 Status ==="
echo "Hostname: \$(hostname)"
echo "Uptime: \$(uptime)"
echo "Tomcat: \$(sudo systemctl is-active tomcat)"
echo "Application: \$(curl -s http://localhost:8080/ecom-crud/actuator/health | head -1 || echo 'Not responding')"
echo "File Processing:"
echo "  Inbound files: \$(ls /opt/ecom-crud/files/inbound/ 2>/dev/null | wc -l) files"
echo "  Outbound files: \$(ls /opt/ecom-crud/files/outbound/ 2>/dev/null | wc -l) files"
EOF

echo.
echo Checking APP2 (Secondary Server)...
ssh %SSH_USER%@%APP2_IP% << EOF
echo "=== APP2 Status ==="
echo "Hostname: \$(hostname)"
echo "Uptime: \$(uptime)"
echo "Tomcat: \$(sudo systemctl is-active tomcat)"
echo "Application: \$(curl -s http://localhost:8080/ecom-crud/actuator/health | head -1 || echo 'Not responding')"
EOF

echo.
echo Status check complete!
goto end

:sync_files
echo.
echo ======================================
echo   File Synchronization
echo ======================================
echo.
echo Syncing files from APP1 to APP2...

echo [1/2] Creating backup of APP2 files...
ssh %SSH_USER%@%APP2_IP% "sudo mkdir -p /opt/ecom-crud/files/backup && sudo cp -r /opt/ecom-crud/files/outbound/* /opt/ecom-crud/files/backup/ 2>/dev/null || echo 'No files to backup'"

echo [2/2] Syncing outbound files from APP1 to APP2...
ssh %SSH_USER%@%APP1_IP% "sudo tar czf /tmp/outbound-files.tar.gz -C /opt/ecom-crud/files outbound 2>/dev/null || echo 'No outbound files found'"
scp %SSH_USER%@%APP1_IP%:/tmp/outbound-files.tar.gz ./temp-outbound.tar.gz 2>/dev/null
scp ./temp-outbound.tar.gz %SSH_USER%@%APP2_IP%:/tmp/ 2>/dev/null
ssh %SSH_USER%@%APP2_IP% "cd /opt/ecom-crud/files && sudo tar xzf /tmp/outbound-files.tar.gz && sudo chown -R tomcat: outbound && sudo rm /tmp/outbound-files.tar.gz"

REM Cleanup
del temp-outbound.tar.gz 2>nul
ssh %SSH_USER%@%APP1_IP% "rm /tmp/outbound-files.tar.gz 2>/dev/null"

echo File synchronization complete!
goto end

:deploy_app1_silent
REM Silent deployment for APP1 (used by deploy_both)
sftp %SSH_USER%@%APP1_IP% << EOF
cd /opt/ecom-crud/uploads/
put target\ecom-crud.war
chmod 644 ecom-crud.war
quit
EOF
ssh %SSH_USER%@%APP1_IP% "sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war"
exit /b

:deploy_app2_silent
REM Silent deployment for APP2 (used by deploy_both)
sftp %SSH_USER%@%APP2_IP% << EOF
cd /opt/ecom-crud/uploads/
put target\ecom-crud.war
chmod 644 ecom-crud.war
quit
EOF
ssh %SSH_USER%@%APP2_IP% "sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war"
exit /b

:end
echo.
pause

:exit
echo Goodbye!
exit /b 0