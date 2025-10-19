# 🌐 SFTP Connection Guide for Server Deployment

## Overview
This guide covers multiple ways to connect to your Linux server via SFTP for deploying your Spring Boot application.

---

## 🔧 Method 1: WinSCP (Recommended for File Transfer)

### Step 1: Download and Install WinSCP
1. Download from: https://winscp.net/eng/download.php
2. Install with default settings
3. Launch WinSCP

### Step 2: Create New Session
1. Click **"New Session"** or press `Ctrl+N`
2. Fill in connection details:
   ```
   File Protocol: SFTP
   Host name: YOUR_SERVER_IP (e.g., 192.168.1.100 or domain.com)
   Port number: 22 (default SSH port)
   User name: YOUR_USERNAME (e.g., ubuntu, root, admin)
   Password: YOUR_PASSWORD
   ```

### Step 3: Advanced Settings (Optional)
1. Click **"Advanced"** button
2. **Environment → SFTP**:
   - SFTP server: `sftp` (default)
   - Max packet size: `4096` (default)
3. **Connection → Tunnel** (if using SSH tunnel):
   - Check "Connect through SSH tunnel"
   - Configure tunnel settings

### Step 4: Save and Connect
1. Click **"Save"** and give it a name like "Ecom-Production-Server"
2. Click **"Login"** to connect
3. Accept server certificate if prompted

### Step 5: Navigate to Deployment Directory
- **Remote side (server)**: Navigate to `/opt/ecom-crud/uploads/`
- **Local side (your PC)**: Navigate to `d:\Ecom\Ecom\demo\target\`

---

## 🖥️ Method 2: Windows PowerShell SFTP

### Using PowerShell 7+ (Built-in SFTP)
```powershell
# Connect to server
sftp username@your-server-ip

# Example commands after connecting:
# List remote files
ls

# Navigate to upload directory
cd /opt/ecom-crud/uploads/

# Upload WAR file
put d:\Ecom\Ecom\demo\target\ecom-crud.war

# Set permissions
chmod 644 ecom-crud.war

# Exit
exit
```

### Using Posh-SSH Module
```powershell
# Install Posh-SSH module (one-time)
Install-Module -Name Posh-SSH -Force -AllowClobber

# Import module
Import-Module Posh-SSH

# Create credential object
$credential = Get-Credential

# Connect via SFTP
$sftpSession = New-SFTPSession -ComputerName "your-server-ip" -Credential $credential

# Upload file
Set-SFTPItem -SFTPSession $sftpSession -Path "d:\Ecom\Ecom\demo\target\ecom-crud.war" -Destination "/opt/ecom-crud/uploads/"

# Close session
Remove-SFTPSession $sftpSession
```

---

## 🐧 Method 3: Using PuTTY Suite (Windows)

### Step 1: Install PuTTY
1. Download from: https://www.putty.org/
2. Install complete suite (includes PSFTP)

### Step 2: Use PSFTP Command Line
```cmd
# Open Command Prompt and run:
"C:\Program Files\PuTTY\psftp.exe" username@your-server-ip

# After connecting:
cd /opt/ecom-crud/uploads/
lcd d:\Ecom\Ecom\demo\target\
put ecom-crud.war
chmod 644 ecom-crud.war
quit
```

### Step 3: Use PuTTY for SSH (Terminal Access)
```
Host: your-server-ip
Port: 22
Connection Type: SSH
Username: your-username
```

---

## 🔐 Method 4: SSH Key Authentication (More Secure)

### Step 1: Generate SSH Key Pair (Windows)
```powershell
# Generate SSH key pair
ssh-keygen -t rsa -b 4096 -C "your-email@domain.com"

# Keys will be saved to: C:\Users\YourUsername\.ssh\
# Private key: id_rsa
# Public key: id_rsa.pub
```

### Step 2: Copy Public Key to Server
```powershell
# Method A: Using ssh-copy-id (if available)
ssh-copy-id username@your-server-ip

# Method B: Manual copy
type C:\Users\YourUsername\.ssh\id_rsa.pub | ssh username@your-server-ip "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

### Step 3: Connect Using Private Key
**WinSCP with SSH Key:**
1. In WinSCP session settings
2. **Advanced → Authentication**
3. **Private key file**: Browse to `C:\Users\YourUsername\.ssh\id_rsa`
4. Convert to PuTTY format (.ppk) if prompted

**Command Line with SSH Key:**
```powershell
sftp -i C:\Users\YourUsername\.ssh\id_rsa username@your-server-ip
```

---

## 🚀 Method 5: Automated Deployment Script

Create this PowerShell script for automated deployment:

### `deploy-via-sftp.ps1`
```powershell
param(
    [Parameter(Mandatory=$true)]
    [string]$ServerIP,
    
    [Parameter(Mandatory=$true)]
    [string]$Username,
    
    [string]$Password,
    [string]$KeyPath
)

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  SFTP Deployment to Linux Server" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan

# Build WAR file first
Write-Host "[1/4] Building WAR file..." -ForegroundColor Yellow
& mvn clean package -Dmaven.test.skip=true

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to build WAR file" -ForegroundColor Red
    exit 1
}

$warFile = "target\ecom-crud.war"
if (-not (Test-Path $warFile)) {
    Write-Host "ERROR: WAR file not found: $warFile" -ForegroundColor Red
    exit 1
}

Write-Host "[2/4] WAR file built successfully" -ForegroundColor Green

# Upload via SFTP
Write-Host "[3/4] Uploading via SFTP..." -ForegroundColor Yellow

if ($KeyPath) {
    # Using SSH key
    $sftpCommand = @"
sftp -i "$KeyPath" $Username@$ServerIP << EOF
cd /opt/ecom-crud/uploads/
put $warFile
chmod 644 ecom-crud.war
quit
EOF
"@
} else {
    # Using password (less secure)
    Write-Host "Enter password when prompted..." -ForegroundColor Yellow
    $sftpCommand = @"
sftp $Username@$ServerIP << EOF
cd /opt/ecom-crud/uploads/
put $warFile
chmod 644 ecom-crud.war
quit
EOF
"@
}

Invoke-Expression $sftpCommand

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: SFTP upload failed" -ForegroundColor Red
    exit 1
}

Write-Host "[4/4] Deploying on server..." -ForegroundColor Yellow

# SSH to deploy
if ($KeyPath) {
    ssh -i "$KeyPath" "$Username@$ServerIP" "sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war"
} else {
    ssh "$Username@$ServerIP" "sudo /opt/ecom-crud/linux-deploy.sh deploy /opt/ecom-crud/uploads/ecom-crud.war"
}

Write-Host "======================================" -ForegroundColor Green
Write-Host "  Deployment Complete!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host "Application URL: http://$ServerIP:8080/ecom-crud/" -ForegroundColor Cyan
Write-Host "Health Check: http://$ServerIP:8080/ecom-crud/actuator/health" -ForegroundColor Cyan
```

### Usage Examples:
```powershell
# With password authentication
.\deploy-via-sftp.ps1 -ServerIP "192.168.1.100" -Username "ubuntu"

# With SSH key authentication
.\deploy-via-sftp.ps1 -ServerIP "192.168.1.100" -Username "ubuntu" -KeyPath "C:\Users\YourName\.ssh\id_rsa"
```

---

## 🔍 Common Connection Issues and Solutions

### Issue 1: "Connection Refused"
```bash
# Check if SSH service is running on server
sudo systemctl status ssh
sudo systemctl start ssh

# Check firewall
sudo ufw status
sudo ufw allow ssh
```

### Issue 2: "Permission Denied"
- Verify username and password
- Check if user has SSH access
- Ensure SSH key is correctly configured

### Issue 3: "Host Key Verification Failed"
```powershell
# Remove old host key (Windows)
ssh-keygen -R your-server-ip

# Or manually edit: C:\Users\YourUsername\.ssh\known_hosts
```

### Issue 4: "SFTP Subsystem Not Found"
```bash
# On server, check SFTP subsystem
sudo nano /etc/ssh/sshd_config

# Ensure this line exists:
Subsystem sftp /usr/lib/openssh/sftp-server

# Restart SSH service
sudo systemctl restart ssh
```

---

## 🎯 Quick Connection Test

Use this simple test to verify SFTP connection:

```powershell
# Test SFTP connection
sftp username@your-server-ip << EOF
pwd
ls
quit
EOF
```

If successful, you should see the remote directory listing.

---

## 📋 Summary

**Recommended Workflow:**
1. **Setup**: Use WinSCP for GUI-based file management
2. **Automation**: Use PowerShell script for automated deployments
3. **Security**: Set up SSH key authentication
4. **Testing**: Use command-line SFTP for quick tests

Your SFTP connection should now be ready for deploying your Spring Boot application to the Linux server! 🚀