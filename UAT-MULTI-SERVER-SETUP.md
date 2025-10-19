# 🏢 Multi-UAT Server Environment Setup

## Architecture Overview

```
Windows Development Environment
         ↓ (SFTP/SSH)
    ┌─────────────────┐
    │   UAT Environment   │
    └─────────────────┘
         ↓
┌─────────────┬─────────────┐
│    APP1     │    APP2     │
│ (Primary)   │ (Secondary) │
│ - Terminal  │ - Backup    │
│ - Files     │ - Testing   │
└─────────────┴─────────────┘
```

### Server Configuration

**APP1 (Primary UAT Server)**
- **Role**: Primary application server with terminal access
- **Features**: 
  - Linux terminal interface
  - Inbound file processing
  - Outbound file generation
  - Main application deployment
  - File monitoring service
  - Web-based file manager

**APP2 (Secondary UAT Server)**
- **Role**: Secondary/backup server
- **Features**:
  - Backup deployment
  - Load balancing
  - Testing environment
  - Failover capability

---

## � Quick Setup Guide

### Step 1: Initial Server Setup

1. **Set up both servers with basic environment:**
   ```bash
   # Run on both APP1 and APP2
   sudo ./linux-setup.sh
   ```

2. **Configure APP1 with file processing:**
   ```bash
   # Run only on APP1
   sudo ./uat-app1-setup.sh
   ```

### Step 2: Deploy Applications

Use the multi-server deployment script:
```batch
# From Windows development environment
uat-deploy.bat
```

**Deployment Options:**
- Deploy to APP1 only (Primary with file processing)
- Deploy to APP2 only (Secondary/backup)
- Deploy to both servers simultaneously
- Connect to APP1 terminal for file management
- Monitor file processing in real-time

### Step 3: Access Your Environment

**APP1 (Primary Server):**
- Application: `http://app1-ip:8080/ecom-crud/`
- File Manager: `http://app1-ip:8080/file-manager/`
- SSH Terminal: `ssh username@app1-ip`

**APP2 (Secondary Server):**
- Application: `http://app2-ip:8080/ecom-crud/`
- SSH Access: `ssh username@app2-ip`

---

## 📁 File Processing Workflow (APP1)

### Directory Structure
```
/opt/ecom-crud/files/
├── inbound/     # Files to be processed
├── outbound/    # Processed files
├── processing/  # Files currently being processed
├── archive/     # Completed files
└── error/       # Failed processing files
```

### File Processing Flow
1. **Upload** files to `/opt/ecom-crud/files/inbound/`
2. **Monitor** automatically detects new files
3. **Processing** moves files through the pipeline
4. **Results** appear in `/opt/ecom-crud/files/outbound/`
5. **Archive** stores completed files
6. **Error** handling for failed processing

### Terminal Commands (APP1)
```bash
# Quick status check
file-utils.sh status

# Upload test file
file-utils.sh test

# View processing logs
ecom-logs

# Check service status
ecom-status

# Navigate to directories
ecom-inbound    # Go to inbound directory
ecom-outbound   # Go to outbound directory
```

---

## �🔧 Configuration Files

### Environment Configuration (`uat-servers.properties`)

Contains server IPs, connection details, and file processing settings.

### Deployment Script (`uat-deploy.bat`)

Interactive script for managing deployments across both servers with options for:
- Individual server deployment
- Simultaneous deployment
- Terminal access to APP1
- File processing monitoring
- Server status checking
- File synchronization between servers

### APP1 Setup Script (`uat-app1-setup.sh`)

Configures APP1 with file processing capabilities including:
- File monitoring service
- Processing directories
- Terminal aliases and utilities
- Web-based file manager interface

---

## 🖥️ Terminal Access Features (APP1)

When you SSH into APP1, you get access to:

### Built-in Aliases
```bash
ecom-inbound     # Navigate to inbound files
ecom-outbound    # Navigate to outbound files  
ecom-processing  # Navigate to processing files
ecom-logs        # View real-time processing logs
ecom-status      # Check all service status
ecom-restart     # Restart services
```

### File Processing Utilities
```bash
# Check overall status
file-utils.sh status

# Upload a test file for processing
file-utils.sh test

# Clean old archived files (older than 7 days)
file-utils.sh clean

# Clean files older than specific days
file-utils.sh clean 30
```

### Real-time Monitoring
```bash
# Watch file directories
watch -n 5 'ls -la /opt/ecom-crud/files/inbound/ /opt/ecom-crud/files/outbound/'

# Monitor processing logs
tail -f /opt/ecom-crud/logs/file-processing/monitor.log

# Check system resources
htop
df -h
```

---

## 🌐 Web Interfaces

### APP1 File Manager
- **URL**: `http://app1-ip:8080/file-manager/`
- **Features**:
  - File directory overview
  - Processing status dashboard
  - Real-time log viewing
  - Test file upload
  - Service status monitoring

### Main Application (Both Servers)
- **APP1**: `http://app1-ip:8080/ecom-crud/`
- **APP2**: `http://app2-ip:8080/ecom-crud/`
- **Features**:
  - Full Spring Boot application
  - Health check endpoints
  - Actuator endpoints for monitoring

---

## 🔄 Deployment Workflow

### Daily Development Cycle

1. **Develop** on Windows with VS Code
2. **Build** WAR file: `mvn clean package`
3. **Deploy** using `uat-deploy.bat`
4. **Test** on APP1 with file processing
5. **Verify** on APP2 for backup/load testing
6. **Monitor** file processing via terminal or web interface

### File Processing Testing

1. **Upload test files** to APP1 inbound directory
2. **Monitor processing** via terminal or web interface
3. **Verify output** in outbound directory
4. **Check logs** for any processing errors
5. **Archive management** for cleanup

---

## 🛠️ Troubleshooting

### Common Issues

**File Processing Not Working:**
```bash
# Check file monitor service
sudo systemctl status ecom-file-monitor

# Restart if needed
sudo systemctl restart ecom-file-monitor

# Check logs
tail -f /opt/ecom-crud/logs/file-processing/monitor.log
```

**Permission Issues:**
```bash
# Fix file permissions
sudo chown -R tomcat: /opt/ecom-crud/files/
sudo chmod -R 755 /opt/ecom-crud/files/
```

**Server Connection Issues:**
```bash
# Test connectivity
ping app1-ip
ping app2-ip

# Test SSH access
ssh -v username@app1-ip
ssh -v username@app2-ip
```

### Performance Monitoring

```bash
# Check disk space
df -h /opt/ecom-crud/

# Monitor CPU/Memory
top
htop

# Check network
netstat -tlnp | grep :8080
```

---

## 🎯 Summary

Your UAT environment now provides:

✅ **Dual Server Setup** - APP1 (primary) and APP2 (secondary)  
✅ **File Processing** - Complete inbound/outbound workflow on APP1  
✅ **Terminal Access** - Full Linux shell access with convenient aliases  
✅ **Web Interfaces** - File manager and application monitoring  
✅ **Automated Deployment** - One-click deployment to single or multiple servers  
✅ **Real-time Monitoring** - File processing and system status  
✅ **Backup/Sync** - File synchronization between servers  

**Key Access Points:**
- **APP1 Terminal**: `ssh username@app1-ip`
- **APP1 Application**: `http://app1-ip:8080/ecom-crud/`  
- **APP1 File Manager**: `http://app1-ip:8080/file-manager/`
- **APP2 Application**: `http://app2-ip:8080/ecom-crud/`

This setup provides a complete UAT environment for testing your Spring Boot application with full file processing capabilities and terminal access as requested! 🚀