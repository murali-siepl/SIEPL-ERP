#!/bin/bash
# Site Setup Script for SIEPL-ERP
# This creates a new site or connects to existing database
set -e

echo "=========================================="
echo "SIEPL-ERP Site Setup"
echo "=========================================="

# Configuration
BENCH_DIR="$HOME/frappe-bench/clean/SIEPL-ERP"
SITE_NAME="client.local"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

# Navigate to bench
cd "$BENCH_DIR"
source env/bin/activate

echo ""
echo "Choose setup option:"
echo "1. Create new site with new database"
echo "2. Connect to existing database (clean_db)"
echo "3. Install apps on existing site"
echo ""
read -p "Enter option (1, 2, or 3): " OPTION

if [ "$OPTION" == "1" ]; then
    # New site setup
    echo ""
    read -p "Enter site name (default: client.local): " SITE_INPUT
    SITE_NAME=${SITE_INPUT:-client.local}
    
    read -p "Enter MariaDB root password: " MYSQL_ROOT_PASS
    read -p "Enter admin password for ERPNext: " ADMIN_PASS
    
    echo ""
    print_info "Creating new site: $SITE_NAME"
    bench new-site $SITE_NAME \
        --mariadb-root-password "$MYSQL_ROOT_PASS" \
        --admin-password "$ADMIN_PASS"
    
    print_status "Site created successfully!"
    
    # Ask if user wants to install apps
    echo ""
    read -p "Do you want to install apps now? (y/n): " INSTALL_APPS
    
    if [[ "$INSTALL_APPS" == "y" || "$INSTALL_APPS" == "Y" ]]; then
        OPTION="3"  # Jump to app installation
    fi

elif [ "$OPTION" == "2" ]; then
    # Connect to existing database
    echo ""
    read -p "Enter site name (default: client.local): " SITE_INPUT
    SITE_NAME=${SITE_INPUT:-client.local}
    
    read -p "Enter database name (default: clean_db): " DB_NAME
    DB_NAME=${DB_NAME:-clean_db}
    
    read -p "Enter database password: " DB_PASS
    
    # Create site directory
    mkdir -p "sites/$SITE_NAME"
    
    # Create site_config.json
    cat > "sites/$SITE_NAME/site_config.json" <<EOF
{
 "db_name": "$DB_NAME",
 "db_password": "$DB_PASS",
 "db_type": "mariadb",
 "db_host": "localhost",
 "db_port": 3306
}
EOF
    
    print_status "Site configuration created"
    
    # Update sites.txt
    if ! grep -q "$SITE_NAME" sites/sites.txt; then
        echo "$SITE_NAME" >> sites/sites.txt
        print_status "Site added to sites.txt"
    fi
    
    # Set as current site
    echo "$SITE_NAME" > sites/currentsite.txt
    print_status "Set as current site"
    
    # Run migrations
    echo ""
    print_info "Running database migrations..."
    bench --site $SITE_NAME migrate
    
    print_status "Connected to existing database successfully!"
    
    # Ask if user wants to install apps
    echo ""
    read -p "Do you want to install apps now? (y/n): " INSTALL_APPS
    
    if [[ "$INSTALL_APPS" == "y" || "$INSTALL_APPS" == "Y" ]]; then
        OPTION="3"  # Jump to app installation
    fi

elif [ "$OPTION" != "3" ]; then
    print_error "Invalid option selected"
    exit 1
fi

# App installation section
if [ "$OPTION" == "3" ]; then
    echo ""
    echo "=========================================="
    echo "App Installation"
    echo "=========================================="
    
    if [ -z "$SITE_NAME" ] || [ "$SITE_NAME" == "client.local" ]; then
        read -p "Enter site name (default: client.local): " SITE_INPUT
        SITE_NAME=${SITE_INPUT:-client.local}
    fi
    
    # Verify site exists
    if [ ! -d "sites/$SITE_NAME" ]; then
        print_error "Site $SITE_NAME does not exist!"
        exit 1
    fi
    
    echo ""
    print_info "Currently installed apps on $SITE_NAME:"
    bench --site $SITE_NAME list-apps
    
    echo ""
    print_info "Available apps to install:"
    echo "  1. hrms (Human Resource Management)"
    echo "  2. india_compliance (India Compliance)"
    echo "  3. payments (Payment Integration)"
    echo "  4. employee_self_service (Employee Self Service Portal)"
    echo "  5. siepl_theme (SIEPL Custom Theme)"
    echo "  6. Install all apps"
    echo ""
    read -p "Enter your choice (1-6 or comma-separated like 1,2,3): " APP_CHOICE
    
    # Define apps
    declare -a SELECTED_APPS
    
    if [ "$APP_CHOICE" == "6" ]; then
        SELECTED_APPS=("hrms" "india_compliance" "payments" "employee_self_service" "siepl_theme")
    else
        IFS=',' read -ra CHOICES <<< "$APP_CHOICE"
        for choice in "${CHOICES[@]}"; do
            choice=$(echo $choice | xargs)  # trim whitespace
            case $choice in
                1) SELECTED_APPS+=("hrms") ;;
                2) SELECTED_APPS+=("india_compliance") ;;
                3) SELECTED_APPS+=("payments") ;;
                4) SELECTED_APPS+=("employee_self_service") ;;
                5) SELECTED_APPS+=("siepl_theme") ;;
                *) print_warning "Invalid choice: $choice" ;;
            esac
        done
    fi
    
    # Install selected apps
    echo ""
    print_info "Installing selected apps..."
    
    for app in "${SELECTED_APPS[@]}"; do
        echo ""
        echo "----------------------------------------"
        print_info "Installing: $app"
        echo "----------------------------------------"
        
        if bench --site $SITE_NAME install-app $app 2>&1 | tee /tmp/install-$app.log; then
            print_status "$app installed successfully"
        else
            if grep -q "already installed" /tmp/install-$app.log; then
                print_warning "$app is already installed"
            else
                print_error "Failed to install $app"
                cat /tmp/install-$app.log
            fi
        fi
    done
fi

# Set as default site
echo "$SITE_NAME" > sites/currentsite.txt
bench use $SITE_NAME

# Enable scheduler
print_info "Enabling scheduler..."
bench --site $SITE_NAME enable-scheduler

echo ""
echo "=========================================="
echo -e "${GREEN}Setup completed!${NC}"
echo "=========================================="
echo ""
echo "Site: $SITE_NAME"
echo ""
print_info "Installed apps:"
bench --site $SITE_NAME list-apps
echo ""
echo "To start the application:"
echo "  cd $BENCH_DIR"
echo "  source env/bin/activate"
echo "  bench start"
echo ""
echo "Access at: http://localhost:8000"
echo "Username: Administrator"
echo ""
