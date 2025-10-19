#!/bin/bash

# E-Commerce CRUD Application - Linux Environment Setup
# This script sets up the environment on your Linux server

set -e  # Exit on any error

echo "========================================"
echo "  E-Commerce CRUD - Linux Setup"
echo "========================================"
echo

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        print_warning "Running as root. This is recommended for system-wide setup."
        return 0
    else
        print_info "Running as regular user. Some operations may require sudo."
        return 1
    fi
}

# Detect Linux distribution
detect_distro() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        DISTRO=$ID
        VERSION=$VERSION_ID
    else
        DISTRO="unknown"
    fi
    print_info "Detected OS: $DISTRO $VERSION"
}

# Install Java 8 if not present
install_java() {
    echo
    echo "Checking Java installation..."
    
    if command -v java &> /dev/null; then
        JAVA_VERSION=$(java -version 2>&1 | grep -oP 'version "1\.\K[0-9]+' || echo "unknown")
        print_status "Java is installed: $(java -version 2>&1 | head -1)"
        
        if [[ "$JAVA_VERSION" == "8" ]]; then
            print_status "Java 8 detected - compatible with your application"
            return 0
        else
            print_warning "Java version is not 8. Your app is configured for Java 8."
        fi
    else
        print_warning "Java not found. Installing OpenJDK 8..."
        
        case $DISTRO in
            "ubuntu"|"debian")
                sudo apt update
                sudo apt install -y openjdk-8-jdk openjdk-8-jre
                ;;
            "centos"|"rhel"|"fedora")
                sudo yum install -y java-1.8.0-openjdk java-1.8.0-openjdk-devel
                ;;
            "amazon")
                sudo yum install -y java-1.8.0-amazon-corretto java-1.8.0-amazon-corretto-devel
                ;;
            *)
                print_error "Unsupported distribution. Please install Java 8 manually."
                exit 1
                ;;
        esac
    fi
    
    # Set JAVA_HOME
    JAVA_PATH=$(update-alternatives --query java | grep -o '/usr/lib/jvm/[^/]*' | head -1)
    if [[ -n "$JAVA_PATH" ]]; then
        export JAVA_HOME="$JAVA_PATH"
        echo "export JAVA_HOME=\"$JAVA_PATH\"" >> ~/.bashrc
        print_status "JAVA_HOME set to: $JAVA_HOME"
    fi
}

# Install Maven if not present
install_maven() {
    echo
    echo "Checking Maven installation..."
    
    if command -v mvn &> /dev/null; then
        print_status "Maven is installed: $(mvn -version | head -1)"
        return 0
    else
        print_warning "Maven not found. Installing Maven..."
        
        case $DISTRO in
            "ubuntu"|"debian")
                sudo apt install -y maven
                ;;
            "centos"|"rhel"|"fedora")
                sudo yum install -y maven
                ;;
            "amazon")
                sudo yum install -y maven
                ;;
            *)
                # Install Maven manually
                MAVEN_VERSION="3.9.5"
                wget https://archive.apache.org/dist/maven/maven-3/$MAVEN_VERSION/binaries/apache-maven-$MAVEN_VERSION-bin.tar.gz
                sudo tar xzf apache-maven-$MAVEN_VERSION-bin.tar.gz -C /opt
                sudo ln -s /opt/apache-maven-$MAVEN_VERSION /opt/maven
                echo 'export PATH=/opt/maven/bin:$PATH' >> ~/.bashrc
                rm apache-maven-$MAVEN_VERSION-bin.tar.gz
                ;;
        esac
    fi
}

# Install Tomcat
install_tomcat() {
    echo
    echo "Checking Tomcat installation..."
    
    if systemctl is-active --quiet tomcat 2>/dev/null || [[ -d "/opt/tomcat" ]] || [[ -d "/var/lib/tomcat" ]]; then
        print_status "Tomcat appears to be installed"
        return 0
    else
        print_warning "Tomcat not found. Installing Tomcat 9..."
        
        # Create tomcat user
        sudo useradd -r -m -U -d /opt/tomcat -s /bin/false tomcat 2>/dev/null || true
        
        # Download and install Tomcat
        TOMCAT_VERSION="9.0.82"
        wget https://archive.apache.org/dist/tomcat/tomcat-9/v$TOMCAT_VERSION/bin/apache-tomcat-$TOMCAT_VERSION.tar.gz
        sudo tar xzf apache-tomcat-$TOMCAT_VERSION.tar.gz -C /opt/tomcat --strip-components=1
        sudo chown -R tomcat: /opt/tomcat
        sudo chmod +x /opt/tomcat/bin/*.sh
        rm apache-tomcat-$TOMCAT_VERSION.tar.gz
        
        # Create systemd service
        sudo tee /etc/systemd/system/tomcat.service > /dev/null <<EOF
[Unit]
Description=Apache Tomcat Web Application Container
Wants=network.target
After=network.target

[Service]
Type=forking

Environment=JAVA_HOME=$JAVA_HOME
Environment=CATALINA_PID=/opt/tomcat/temp/tomcat.pid
Environment=CATALINA_HOME=/opt/tomcat
Environment=CATALINA_BASE=/opt/tomcat
Environment='CATALINA_OPTS=-Xms512M -Xmx1024M -server -XX:+UseParallelGC'
Environment='JAVA_OPTS=-Djava.awt.headless=true -Djava.security.egd=file:/dev/./urandom'

ExecStart=/opt/tomcat/bin/startup.sh
ExecStop=/opt/tomcat/bin/shutdown.sh

User=tomcat
Group=tomcat
UMask=0007
RestartSec=10
Restart=always

[Install]
WantedBy=multi-user.target
EOF
        
        sudo systemctl daemon-reload
        sudo systemctl enable tomcat
        print_status "Tomcat installed and configured"
    fi
}

# Create deployment directory structure
setup_deployment() {
    echo
    echo "Setting up deployment structure..."
    
    # Create application directory
    sudo mkdir -p /opt/ecom-crud/{backups,logs,config}
    sudo chown -R tomcat: /opt/ecom-crud
    
    # Create deployment script
    sudo tee /opt/ecom-crud/deploy.sh > /dev/null <<'EOF'
#!/bin/bash

# E-Commerce CRUD Deployment Script
WAR_FILE="$1"
BACKUP_DIR="/opt/ecom-crud/backups"
WEBAPPS_DIR="/opt/tomcat/webapps"
APP_NAME="ecom-crud"

if [[ -z "$WAR_FILE" ]]; then
    echo "Usage: $0 <war-file>"
    exit 1
fi

if [[ ! -f "$WAR_FILE" ]]; then
    echo "WAR file not found: $WAR_FILE"
    exit 1
fi

echo "Deploying $WAR_FILE..."

# Stop Tomcat
sudo systemctl stop tomcat
sleep 5

# Backup existing deployment
if [[ -d "$WEBAPPS_DIR/$APP_NAME" ]]; then
    echo "Backing up existing deployment..."
    sudo tar czf "$BACKUP_DIR/$APP_NAME-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$WEBAPPS_DIR" "$APP_NAME"
    sudo rm -rf "$WEBAPPS_DIR/$APP_NAME"
fi

if [[ -f "$WEBAPPS_DIR/$APP_NAME.war" ]]; then
    sudo rm -f "$WEBAPPS_DIR/$APP_NAME.war"
fi

# Deploy new WAR
sudo cp "$WAR_FILE" "$WEBAPPS_DIR/$APP_NAME.war"
sudo chown tomcat: "$WEBAPPS_DIR/$APP_NAME.war"

# Start Tomcat
sudo systemctl start tomcat

echo "Deployment complete!"
echo "Application will be available at: http://$(hostname -I | awk '{print $1}'):8080/$APP_NAME/"
EOF

    sudo chmod +x /opt/ecom-crud/deploy.sh
    sudo chown tomcat: /opt/ecom-crud/deploy.sh
    
    print_status "Deployment structure created"
}

# Main execution
main() {
    detect_distro
    check_root
    
    echo
    read -p "Install Java 8? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_java
    fi
    
    echo
    read -p "Install Maven? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_maven
    fi
    
    echo
    read -p "Install Tomcat 9? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_tomcat
    fi
    
    echo
    read -p "Setup deployment structure? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        setup_deployment
    fi
    
    echo
    echo "========================================"
    print_status "Linux environment setup complete!"
    echo "========================================"
    echo
    print_info "Next steps:"
    echo "1. Source your bashrc: source ~/.bashrc"
    echo "2. Start Tomcat: sudo systemctl start tomcat"
    echo "3. Check status: sudo systemctl status tomcat"
    echo "4. Deploy WAR: /opt/ecom-crud/deploy.sh /path/to/ecom-crud.war"
    echo "5. View logs: tail -f /opt/tomcat/logs/catalina.out"
    echo
}

# Run main function
main "$@"