# 🚀 Complete Linux Server Deployment Guide

## Overview
This guide will help you set up a complete deployment pipeline from your Windows development environment to a Linux server using WinSCP for file transfer.

## 📋 Prerequisites
- Windows development environment (already set up)
- Linux server with root/sudo access
- WinSCP installed on Windows
- Network connectivity between Windows and Linux server

---

## 🔧 Part 1: Linux Server Setup

### Step 1: Connect to Your Linux Server
```bash
# SSH to your server
ssh username@your-server-ip

# Or using PuTTY on Windows
```

### Step 2: Run Initial Setup Script
```bash
# Download and run the setup script
wget https://raw.githubusercontent.com/your-repo/ecom-crud/main/linux-setup.sh
# Or transfer the linux-setup.sh file via WinSCP

# Make executable and run
chmod +x linux-setup.sh
sudo ./linux-setup.sh

# Follow the prompts for your Linux distribution
```

### Step 3: Configure Firewall (if needed)
```bash
# Ubuntu/Debian
sudo ufw allow 8080
sudo ufw allow 22  # SSH
sudo ufw enable

# CentOS/RHEL/Fedora
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --permanent --add-port=22/tcp
sudo firewall-cmd --reload
```

---

## 💻 Part 2: WinSCP Configuration

### Step 1: Install WinSCP
1. Download from: https://winscp.net/
2. Install with default settings
3. Launch WinSCP

### Step 2: Create Server Connection
1. **File Protocol**: SFTP
2. **Host name**: Your Linux server IP
3. **Port number**: 22
4. **User name**: Your Linux username
5. **Password**: Your password (or use SSH key)
6. **Save** the session with a name like "Ecom-Server"

### Step 3: Test Connection
1. Click **Login** to test connection
2. Navigate to `/opt/ecom-crud/uploads/` on the server side
3. Keep local directory at your project root: `d:\Ecom\Ecom\demo\`

---

## 🔄 Part 3: Deployment Workflow

### Option A: Automated Deployment (Recommended)

Create this batch file on Windows:

**`deploy-to-server.bat`**
```batch
@echo off
echo ======================================
echo   E-Commerce CRUD - Server Deployment
echo ======================================
echo.

REM Build WAR file
echo [1/4] Building WAR file...
call mvn clean package -Dmaven.test.skip=true
if errorlevel 1 (
    echo ERROR: Failed to build WAR file
    pause
    exit /b 1
)

REM Check if WAR file exists
if not exist "target\ecom-crud.war" (
    echo ERROR: WAR file not found in target directory
    pause
    exit /b 1
)

echo [2/4] WAR file built successfully: target\ecom-crud.war

REM Upload via WinSCP
echo [3/4] Uploading to server via WinSCP...
"C:\Program Files (x86)\WinSCP\WinSCP.com" ^
    /command ^
    "open sftp://username:password@your-server-ip/" ^
    "put target\ecom-crud.war /opt/ecom-crud/uploads/" ^
    "call chmod 644 /opt/ecom-crud/uploads/ecom-crud.war" ^
    "exit"

if errorlevel 1 (
    echo ERROR: Failed to upload WAR file
    pause
    exit /b 1
)

echo [4/4] Deploying on server...
REM SSH to deploy (using PuTTY's plink or similar)
"C:\Program Files\PuTTY\plink.exe" -ssh username@your-server-ip -pw password ^
    "sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war"

echo.
echo ======================================
echo   Deployment Complete!
echo ======================================
echo   Application URL: http://your-server-ip:8080/ecom-crud/
echo   Health Check: http://your-server-ip:8080/ecom-crud/actuator/health
echo.
pause
```

### Option B: Manual Deployment Steps

1. **Build WAR File** (Windows)
   ```powershell
   # In your project directory
   cd d:\Ecom\Ecom\demo
   mvn clean package
   ```

2. **Upload WAR File** (WinSCP)
   - Open WinSCP and connect to your server
   - Navigate to local: `d:\Ecom\Ecom\demo\target\`
   - Navigate to remote: `/opt/ecom-crud/uploads/`
   - Drag and drop `ecom-crud.war` from local to remote

3. **Deploy on Server** (Linux Terminal)
   ```bash
   # SSH to server
   ssh username@your-server-ip
   
   # Run deployment
   sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war
   ```

---

## 🔍 Part 4: Verification and Monitoring

### Check Deployment Status
```bash
# On Linux server
sudo /opt/ecom-crud/linux-deploy.sh

# Select option 1 to show status
```

### Access Your Application
- **Main App**: http://your-server-ip:8080/ecom-crud/
- **Hello Page**: http://your-server-ip:8080/ecom-crud/hello
- **Health Check**: http://your-server-ip:8080/ecom-crud/actuator/health

### Monitor Logs
```bash
# Real-time logs
sudo tail -f /opt/tomcat/logs/catalina.out

# Or use the deployment script
sudo /opt/ecom-crud/linux-deploy.sh
# Select option 4 for log viewer
```

---

## 🛠️ Part 5: Troubleshooting

### Common Issues and Solutions

1. **Connection Refused on Port 8080**
   ```bash
   # Check Tomcat status
   sudo systemctl status tomcat
   
   # Start if stopped
   sudo systemctl start tomcat
   
   # Check firewall
   sudo netstat -tlnp | grep :8080
   ```

2. **WAR File Upload Fails**
   - Check disk space: `df -h`
   - Verify permissions: `ls -la /opt/ecom-crud/uploads/`
   - Check WinSCP logs in the interface

3. **Application Not Deploying**
   ```bash
   # Check Tomcat logs
   sudo tail -100 /opt/tomcat/logs/catalina.out
   
   # Check WAR file
   ls -la /opt/tomcat/webapps/ecom-crud*
   
   # Manual deployment
   sudo systemctl stop tomcat
   sudo rm -rf /opt/tomcat/webapps/ecom-crud*
   sudo cp /opt/ecom-crud/uploads/ecom-crud.war /opt/tomcat/webapps/
   sudo chown tomcat: /opt/tomcat/webapps/ecom-crud.war
   sudo systemctl start tomcat
   ```

4. **Java Version Issues**
   ```bash
   # Check Java version
   java -version
   
   # Should show Java 8 (1.8.x)
   # If not, run the setup script again
   ```

### Performance Optimization
```bash
# Increase Tomcat memory (if needed)
sudo nano /opt/tomcat/bin/setenv.sh

# Add these lines:
export CATALINA_OPTS="$CATALINA_OPTS -Xms512m"
export CATALINA_OPTS="$CATALINA_OPTS -Xmx1024m"
export CATALINA_OPTS="$CATALINA_OPTS -XX:+UseG1GC"

sudo systemctl restart tomcat
```

---

## 📚 Part 6: Maintenance Commands

### Regular Maintenance
```bash
# Backup before updates
sudo /opt/ecom-crud/linux-deploy.sh
# Select option 3 for rollback management

# Update system packages
sudo apt update && sudo apt upgrade -y  # Ubuntu/Debian
sudo yum update -y                      # CentOS/RHEL

# Clean old backups (keep last 5)
find /opt/ecom-crud/backups -name "*.tar.gz" -type f -printf '%T@ %p\n' | sort -n | head -n -5 | cut -d' ' -f2- | xargs rm -f
```

### Quick Commands Reference
```bash
# Start/Stop Application
sudo systemctl start tomcat
sudo systemctl stop tomcat
sudo systemctl restart tomcat

# Check Status
sudo systemctl status tomcat
sudo /opt/ecom-crud/linux-deploy.sh

# View Logs
sudo tail -f /opt/tomcat/logs/catalina.out

# Quick Deploy (after WAR upload)
sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war
```

---

## 🎯 Summary

You now have a complete deployment pipeline:

1. **Development**: Code and test on Windows with VS Code
2. **Build**: Use `mvn clean package` to create WAR file
3. **Transfer**: Use WinSCP to upload WAR to Linux server
4. **Deploy**: Use deployment script to deploy and manage application
5. **Monitor**: Access application and check logs as needed

Your application will be accessible at `http://your-server-ip:8080/ecom-crud/` once deployed successfully.

For any issues, check the troubleshooting section or examine the Tomcat logs for detailed error information.