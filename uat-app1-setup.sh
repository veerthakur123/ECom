#!/bin/bash

# UAT Multi-Server File Processing Setup
# Run this script on APP1 (Primary server) to set up file processing capabilities

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() { echo -e "${GREEN}[✓]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[!]${NC} $1"; }
print_error() { echo -e "${RED}[✗]${NC} $1"; }
print_info() { echo -e "${BLUE}[i]${NC} $1"; }

show_banner() {
    echo "========================================"
    echo "  UAT APP1 - File Processing Setup"
    echo "========================================"
    echo
}

setup_file_directories() {
    print_info "Setting up file processing directories..."
    
    # Create main directories
    sudo mkdir -p /opt/ecom-crud/files/{inbound,outbound,processing,archive,error}
    sudo mkdir -p /opt/ecom-crud/logs/file-processing
    
    # Set ownership
    sudo chown -R tomcat: /opt/ecom-crud/files/
    sudo chown -R tomcat: /opt/ecom-crud/logs/
    
    # Set permissions
    sudo chmod 755 /opt/ecom-crud/files/inbound
    sudo chmod 755 /opt/ecom-crud/files/outbound
    sudo chmod 755 /opt/ecom-crud/files/processing
    sudo chmod 755 /opt/ecom-crud/files/archive
    sudo chmod 755 /opt/ecom-crud/files/error
    
    print_status "File directories created"
    echo "  Inbound: /opt/ecom-crud/files/inbound"
    echo "  Outbound: /opt/ecom-crud/files/outbound"
    echo "  Processing: /opt/ecom-crud/files/processing"
    echo "  Archive: /opt/ecom-crud/files/archive"
    echo "  Error: /opt/ecom-crud/files/error"
}

setup_file_monitoring() {
    print_info "Setting up file monitoring service..."
    
    # Create file monitor script
    sudo tee /opt/ecom-crud/bin/file-monitor.sh > /dev/null << 'EOF'
#!/bin/bash

INBOUND_DIR="/opt/ecom-crud/files/inbound"
PROCESSING_DIR="/opt/ecom-crud/files/processing"
OUTBOUND_DIR="/opt/ecom-crud/files/outbound"
ARCHIVE_DIR="/opt/ecom-crud/files/archive"
ERROR_DIR="/opt/ecom-crud/files/error"
LOG_FILE="/opt/ecom-crud/logs/file-processing/monitor.log"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

process_file() {
    local file="$1"
    local filename=$(basename "$file")
    
    log_message "Processing file: $filename"
    
    # Move to processing directory
    mv "$file" "$PROCESSING_DIR/"
    
    # Simulate file processing (customize based on your needs)
    if [[ "$filename" == *.txt ]]; then
        # Process text files
        cp "$PROCESSING_DIR/$filename" "$OUTBOUND_DIR/processed_$filename"
        log_message "Text file processed: $filename"
    elif [[ "$filename" == *.csv ]]; then
        # Process CSV files
        cp "$PROCESSING_DIR/$filename" "$OUTBOUND_DIR/processed_$filename"
        log_message "CSV file processed: $filename"
    else
        # Unknown file type
        mv "$PROCESSING_DIR/$filename" "$ERROR_DIR/"
        log_message "Unknown file type moved to error: $filename"
        return 1
    fi
    
    # Archive processed file
    mv "$PROCESSING_DIR/$filename" "$ARCHIVE_DIR/"
    log_message "File archived: $filename"
    
    return 0
}

# Monitor inbound directory
while true; do
    for file in "$INBOUND_DIR"/*; do
        if [[ -f "$file" ]]; then
            process_file "$file"
        fi
    done
    sleep 10
done
EOF

    sudo chmod +x /opt/ecom-crud/bin/file-monitor.sh
    sudo chown tomcat: /opt/ecom-crud/bin/file-monitor.sh
    
    # Create systemd service for file monitoring
    sudo tee /etc/systemd/system/ecom-file-monitor.service > /dev/null << EOF
[Unit]
Description=E-Commerce File Processing Monitor
After=network.target

[Service]
Type=simple
User=tomcat
Group=tomcat
ExecStart=/opt/ecom-crud/bin/file-monitor.sh
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

    sudo systemctl daemon-reload
    sudo systemctl enable ecom-file-monitor
    
    print_status "File monitoring service created"
}

setup_terminal_access() {
    print_info "Configuring terminal access..."
    
    # Create convenient aliases for file operations
    sudo tee -a /etc/bash.bashrc > /dev/null << 'EOF'

# E-Commerce File Processing Aliases
alias ecom-inbound='cd /opt/ecom-crud/files/inbound && ls -la'
alias ecom-outbound='cd /opt/ecom-crud/files/outbound && ls -la'
alias ecom-processing='cd /opt/ecom-crud/files/processing && ls -la'
alias ecom-logs='tail -f /opt/ecom-crud/logs/file-processing/monitor.log'
alias ecom-status='systemctl status ecom-file-monitor tomcat'
alias ecom-restart='sudo systemctl restart ecom-file-monitor tomcat'
EOF
    
    # Create file processing utility script
    sudo tee /opt/ecom-crud/bin/file-utils.sh > /dev/null << 'EOF'
#!/bin/bash

show_file_status() {
    echo "========================================"
    echo "  File Processing Status"
    echo "========================================"
    echo
    echo "Inbound files: $(ls /opt/ecom-crud/files/inbound/ 2>/dev/null | wc -l)"
    echo "Processing files: $(ls /opt/ecom-crud/files/processing/ 2>/dev/null | wc -l)"
    echo "Outbound files: $(ls /opt/ecom-crud/files/outbound/ 2>/dev/null | wc -l)"
    echo "Archive files: $(ls /opt/ecom-crud/files/archive/ 2>/dev/null | wc -l)"
    echo "Error files: $(ls /opt/ecom-crud/files/error/ 2>/dev/null | wc -l)"
    echo
    echo "Monitor service: $(systemctl is-active ecom-file-monitor)"
    echo "Tomcat service: $(systemctl is-active tomcat)"
    echo
}

upload_test_file() {
    local filename="test_$(date +%Y%m%d_%H%M%S).txt"
    echo "Test file created at $(date)" > "/opt/ecom-crud/files/inbound/$filename"
    echo "Test file uploaded: $filename"
}

clean_old_files() {
    local days=${1:-7}
    echo "Cleaning files older than $days days..."
    find /opt/ecom-crud/files/archive/ -name "*" -type f -mtime +$days -delete
    find /opt/ecom-crud/files/error/ -name "*" -type f -mtime +$days -delete
    echo "Cleanup complete"
}

case "$1" in
    status) show_file_status ;;
    test) upload_test_file ;;
    clean) clean_old_files "$2" ;;
    *)
        echo "Usage: $0 {status|test|clean [days]}"
        echo "  status - Show file processing status"
        echo "  test   - Upload a test file"
        echo "  clean  - Clean old archived/error files (default: 7 days)"
        ;;
esac
EOF

    sudo chmod +x /opt/ecom-crud/bin/file-utils.sh
    sudo chown tomcat: /opt/ecom-crud/bin/file-utils.sh
    
    # Add to PATH
    echo 'export PATH=$PATH:/opt/ecom-crud/bin' | sudo tee -a /etc/environment
    
    print_status "Terminal access configured"
}

setup_web_interface() {
    print_info "Setting up web-based file management interface..."
    
    # Create simple web interface directory
    sudo mkdir -p /opt/tomcat/webapps/file-manager
    
    # Create basic HTML interface
    sudo tee /opt/tomcat/webapps/file-manager/index.html > /dev/null << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>UAT File Processing Manager</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        .container { max-width: 1200px; margin: 0 auto; }
        .section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; }
        .files { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 10px; }
        .file-box { padding: 10px; background: #f5f5f5; border-radius: 5px; }
        button { padding: 8px 16px; margin: 5px; background: #007bff; color: white; border: none; border-radius: 3px; cursor: pointer; }
        button:hover { background: #0056b3; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🗂️ UAT File Processing Manager - APP1</h1>
        
        <div class="section">
            <h2>📊 Status Dashboard</h2>
            <div id="status">Loading...</div>
            <button onclick="refreshStatus()">🔄 Refresh Status</button>
            <button onclick="uploadTestFile()">📁 Upload Test File</button>
        </div>
        
        <div class="section">
            <h2>📂 File Directories</h2>
            <div class="files">
                <div class="file-box">
                    <h3>📥 Inbound</h3>
                    <div id="inbound-files">Loading...</div>
                </div>
                <div class="file-box">
                    <h3>⚙️ Processing</h3>
                    <div id="processing-files">Loading...</div>
                </div>
                <div class="file-box">
                    <h3>📤 Outbound</h3>
                    <div id="outbound-files">Loading...</div>
                </div>
                <div class="file-box">
                    <h3>❌ Errors</h3>
                    <div id="error-files">Loading...</div>
                </div>
            </div>
        </div>
        
        <div class="section">
            <h2>📋 Recent Logs</h2>
            <div id="logs">Loading...</div>
            <button onclick="refreshLogs()">🔄 Refresh Logs</button>
        </div>
    </div>
    
    <script>
        function refreshStatus() {
            // In a real implementation, this would call your Spring Boot API
            document.getElementById('status').innerHTML = 
                'Monitor Service: Active<br>' +
                'Tomcat: Running<br>' +
                'Last Update: ' + new Date().toLocaleString();
        }
        
        function uploadTestFile() {
            alert('Test file upload functionality would be implemented here');
        }
        
        function refreshLogs() {
            document.getElementById('logs').innerHTML = 
                '2025-10-19 10:30:15 - Processing file: data.csv<br>' +
                '2025-10-19 10:30:16 - CSV file processed: data.csv<br>' +
                '2025-10-19 10:30:17 - File archived: data.csv';
        }
        
        // Auto-refresh every 30 seconds
        setInterval(refreshStatus, 30000);
        
        // Initial load
        refreshStatus();
        refreshLogs();
    </script>
</body>
</html>
EOF

    sudo chown -R tomcat: /opt/tomcat/webapps/file-manager/
    
    print_status "Web interface created at: http://your-server:8080/file-manager/"
}

start_services() {
    print_info "Starting file processing services..."
    
    # Start file monitor
    sudo systemctl start ecom-file-monitor
    
    # Restart Tomcat to load new web interface
    sudo systemctl restart tomcat
    
    print_status "Services started"
}

show_summary() {
    echo
    echo "========================================"
    echo "  Setup Complete - APP1 Configuration"
    echo "========================================"
    echo
    print_status "File processing directories created"
    print_status "File monitoring service installed"
    print_status "Terminal access configured"
    print_status "Web interface available"
    echo
    print_info "Access Information:"
    echo "  SSH Terminal: ssh username@your-server-ip"
    echo "  File Manager: http://your-server-ip:8080/file-manager/"
    echo "  Application: http://your-server-ip:8080/ecom-crud/"
    echo
    print_info "Useful Commands:"
    echo "  file-utils.sh status  - Check processing status"
    echo "  file-utils.sh test    - Upload test file"
    echo "  ecom-logs            - View processing logs"
    echo "  ecom-status          - Check service status"
    echo
    print_info "File Directories:"
    echo "  Inbound:  /opt/ecom-crud/files/inbound"
    echo "  Outbound: /opt/ecom-crud/files/outbound"
    echo "  Archive:  /opt/ecom-crud/files/archive"
    echo "  Error:    /opt/ecom-crud/files/error"
}

main() {
    show_banner
    
    # Check if running as root/sudo
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root or with sudo"
        exit 1
    fi
    
    # Create bin directory
    mkdir -p /opt/ecom-crud/bin
    
    setup_file_directories
    setup_file_monitoring
    setup_terminal_access
    setup_web_interface
    start_services
    show_summary
}

main "$@"