#!/bin/bash

# E-Commerce CRUD Application - Linux Deployment Management
# Use this script on your Linux server to manage deployments

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
APP_NAME="ecom-crud"
TOMCAT_HOME="/opt/tomcat"
WEBAPPS_DIR="$TOMCAT_HOME/webapps"
BACKUP_DIR="/opt/ecom-crud/backups"
LOG_DIR="/opt/ecom-crud/logs"
TOMCAT_SERVICE="tomcat"

print_status() { echo -e "${GREEN}[✓]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[!]${NC} $1"; }
print_error() { echo -e "${RED}[✗]${NC} $1"; }
print_info() { echo -e "${BLUE}[i]${NC} $1"; }

show_banner() {
    echo "========================================"
    echo "  E-Commerce CRUD - Deployment Manager"
    echo "========================================"
    echo
}

check_prerequisites() {
    if ! command -v systemctl &> /dev/null; then
        print_error "systemctl not found. This script requires systemd."
        exit 1
    fi
    
    if ! systemctl list-unit-files | grep -q "$TOMCAT_SERVICE"; then
        print_error "Tomcat service not found. Please run linux-setup.sh first."
        exit 1
    fi
    
    if [[ ! -d "$TOMCAT_HOME" ]]; then
        print_error "Tomcat directory not found: $TOMCAT_HOME"
        exit 1
    fi
}

show_status() {
    echo "========================================"
    echo "  Current Status"
    echo "========================================"
    echo
    
    # Tomcat status
    if systemctl is-active --quiet "$TOMCAT_SERVICE"; then
        print_status "Tomcat is running"
    else
        print_warning "Tomcat is stopped"
    fi
    
    # Application status
    if [[ -d "$WEBAPPS_DIR/$APP_NAME" ]]; then
        print_status "Application is deployed"
        APP_SIZE=$(du -sh "$WEBAPPS_DIR/$APP_NAME" 2>/dev/null | cut -f1)
        echo "    Directory: $WEBAPPS_DIR/$APP_NAME ($APP_SIZE)"
    else
        print_warning "Application not deployed"
    fi
    
    if [[ -f "$WEBAPPS_DIR/$APP_NAME.war" ]]; then
        WAR_SIZE=$(du -sh "$WEBAPPS_DIR/$APP_NAME.war" 2>/dev/null | cut -f1)
        WAR_DATE=$(stat -c %y "$WEBAPPS_DIR/$APP_NAME.war" 2>/dev/null | cut -d' ' -f1,2)
        echo "    WAR file: $WEBAPPS_DIR/$APP_NAME.war ($WAR_SIZE)"
        echo "    Modified: $WAR_DATE"
    fi
    
    # Server info
    IP=$(hostname -I | awk '{print $1}' 2>/dev/null || echo "localhost")
    echo
    print_info "Access URLs:"
    echo "    Application: http://$IP:8080/$APP_NAME/"
    echo "    Health Check: http://$IP:8080/$APP_NAME/actuator/health"
    echo "    Tomcat Manager: http://$IP:8080/manager/"
    echo
}

deploy_war() {
    local war_file="$1"
    
    if [[ -z "$war_file" ]]; then
        print_error "WAR file not specified"
        return 1
    fi
    
    if [[ ! -f "$war_file" ]]; then
        print_error "WAR file not found: $war_file"
        return 1
    fi
    
    echo "========================================"
    echo "  Deploying Application"
    echo "========================================"
    echo
    
    print_info "WAR file: $war_file"
    print_info "Size: $(du -sh "$war_file" | cut -f1)"
    echo
    
    # Create backup directory
    mkdir -p "$BACKUP_DIR"
    
    # Stop Tomcat
    print_info "Stopping Tomcat..."
    sudo systemctl stop "$TOMCAT_SERVICE"
    sleep 3
    
    # Backup existing deployment
    if [[ -d "$WEBAPPS_DIR/$APP_NAME" ]] || [[ -f "$WEBAPPS_DIR/$APP_NAME.war" ]]; then
        BACKUP_FILE="$BACKUP_DIR/$APP_NAME-backup-$(date +%Y%m%d-%H%M%S).tar.gz"
        print_info "Creating backup: $BACKUP_FILE"
        
        sudo tar czf "$BACKUP_FILE" -C "$WEBAPPS_DIR" \
            $(ls "$WEBAPPS_DIR" | grep "^$APP_NAME" | tr '\n' ' ') 2>/dev/null || true
        
        # Remove old deployment
        sudo rm -rf "$WEBAPPS_DIR/$APP_NAME"
        sudo rm -f "$WEBAPPS_DIR/$APP_NAME.war"
        print_status "Old deployment removed"
    fi
    
    # Deploy new WAR
    print_info "Deploying new WAR file..."
    sudo cp "$war_file" "$WEBAPPS_DIR/$APP_NAME.war"
    sudo chown tomcat: "$WEBAPPS_DIR/$APP_NAME.war"
    print_status "WAR file deployed"
    
    # Start Tomcat
    print_info "Starting Tomcat..."
    sudo systemctl start "$TOMCAT_SERVICE"
    
    # Wait for deployment
    print_info "Waiting for application to deploy..."
    for i in {1..30}; do
        if [[ -d "$WEBAPPS_DIR/$APP_NAME" ]]; then
            print_status "Application deployed successfully!"
            break
        fi
        echo -n "."
        sleep 2
    done
    echo
    
    # Check if deployment was successful
    if [[ -d "$WEBAPPS_DIR/$APP_NAME" ]]; then
        IP=$(hostname -I | awk '{print $1}' 2>/dev/null || echo "localhost")
        echo
        print_status "Deployment completed successfully!"
        print_info "Application URL: http://$IP:8080/$APP_NAME/"
        
        # Test health endpoint
        sleep 5
        if curl -s "http://localhost:8080/$APP_NAME/actuator/health" &>/dev/null; then
            print_status "Health check passed"
        else
            print_warning "Health check failed - application may still be starting"
        fi
    else
        print_error "Deployment failed!"
        return 1
    fi
}

rollback() {
    echo "========================================"
    echo "  Available Backups"
    echo "========================================"
    echo
    
    if [[ ! -d "$BACKUP_DIR" ]] || [[ -z "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]]; then
        print_warning "No backups found"
        return 1
    fi
    
    # List backups
    local backups=($(ls -1t "$BACKUP_DIR"/*.tar.gz 2>/dev/null))
    
    for i in "${!backups[@]}"; do
        local backup="${backups[$i]}"
        local date=$(stat -c %y "$backup" | cut -d' ' -f1,2)
        local size=$(du -sh "$backup" | cut -f1)
        echo "$((i+1)). $(basename "$backup") ($size, $date)"
    done
    
    echo
    read -p "Select backup to restore (1-${#backups[@]}): " choice
    
    if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le "${#backups[@]}" ]]; then
        local selected_backup="${backups[$((choice-1))]}"
        print_info "Restoring from: $(basename "$selected_backup")"
        
        # Stop Tomcat
        sudo systemctl stop "$TOMCAT_SERVICE"
        
        # Remove current deployment
        sudo rm -rf "$WEBAPPS_DIR/$APP_NAME"
        sudo rm -f "$WEBAPPS_DIR/$APP_NAME.war"
        
        # Restore backup
        sudo tar xzf "$selected_backup" -C "$WEBAPPS_DIR"
        sudo chown -R tomcat: "$WEBAPPS_DIR/$APP_NAME"*
        
        # Start Tomcat
        sudo systemctl start "$TOMCAT_SERVICE"
        
        print_status "Rollback completed!"
    else
        print_error "Invalid selection"
    fi
}

view_logs() {
    echo "========================================"
    echo "  Log Viewer"
    echo "========================================"
    echo
    echo "1. Tomcat Catalina Log (live)"
    echo "2. Tomcat Access Log"
    echo "3. Application Log"
    echo "4. All Recent Errors"
    echo
    read -p "Select log to view (1-4): " choice
    
    case $choice in
        1)
            tail -f "$TOMCAT_HOME/logs/catalina.out"
            ;;
        2)
            tail -f "$TOMCAT_HOME/logs/localhost_access_log.$(date +%Y-%m-%d).txt" 2>/dev/null || \
            echo "Access log not found"
            ;;
        3)
            tail -f "$LOG_DIR/ecom-crud.log" 2>/dev/null || \
            echo "Application log not found"
            ;;
        4)
            echo "Recent errors from catalina.out:"
            tail -100 "$TOMCAT_HOME/logs/catalina.out" | grep -i "error\|exception" | tail -20
            ;;
        *)
            print_error "Invalid selection"
            ;;
    esac
}

manage_tomcat() {
    echo "========================================"
    echo "  Tomcat Management"
    echo "========================================"
    echo
    echo "1. Start Tomcat"
    echo "2. Stop Tomcat"
    echo "3. Restart Tomcat"
    echo "4. Tomcat Status"
    echo "5. Enable Tomcat (auto-start)"
    echo "6. Disable Tomcat"
    echo
    read -p "Select action (1-6): " choice
    
    case $choice in
        1) sudo systemctl start "$TOMCAT_SERVICE" && print_status "Tomcat started" ;;
        2) sudo systemctl stop "$TOMCAT_SERVICE" && print_status "Tomcat stopped" ;;
        3) sudo systemctl restart "$TOMCAT_SERVICE" && print_status "Tomcat restarted" ;;
        4) systemctl status "$TOMCAT_SERVICE" ;;
        5) sudo systemctl enable "$TOMCAT_SERVICE" && print_status "Tomcat enabled" ;;
        6) sudo systemctl disable "$TOMCAT_SERVICE" && print_status "Tomcat disabled" ;;
        *) print_error "Invalid selection" ;;
    esac
}

show_menu() {
    echo "========================================"
    echo "  Main Menu"
    echo "========================================"
    echo
    echo "1. Show Status"
    echo "2. Deploy WAR File"
    echo "3. Rollback Deployment"
    echo "4. View Logs"
    echo "5. Manage Tomcat"
    echo "6. Exit"
    echo
}

main() {
    show_banner
    check_prerequisites
    
    if [[ $# -gt 0 ]] && [[ "$1" == "deploy" ]] && [[ -n "$2" ]]; then
        # Direct deployment mode
        deploy_war "$2"
        exit $?
    fi
    
    while true; do
        show_menu
        read -p "Select option (1-6): " choice
        echo
        
        case $choice in
            1) show_status ;;
            2) 
                read -p "Enter WAR file path: " war_path
                if [[ -n "$war_path" ]]; then
                    deploy_war "$war_path"
                fi
                ;;
            3) rollback ;;
            4) view_logs ;;
            5) manage_tomcat ;;
            6) print_info "Goodbye!"; exit 0 ;;
            *) print_error "Invalid option" ;;
        esac
        
        echo
        read -p "Press Enter to continue..."
        clear
    done
}

main "$@"