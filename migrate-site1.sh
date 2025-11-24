#!/bin/bash
# Migration Script for site1.local from ERP_Prod to SIEPL-ERP
set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

echo "=========================================="
echo "Migrating site1.local to Clean Installation"
echo "=========================================="

# Step 1: Navigate to new bench directory
print_info "Step 1: Navigating to new bench..."
cd ~/frappe-bench/clean/SIEPL-ERP
print_status "Current directory: $(pwd)"

# Step 2: Copy site folder from old installation
print_info "Step 2: Copying site1.local from old installation..."
if [ -d "sites/site1.local" ]; then
    print_error "site1.local already exists! Removing old copy..."
    rm -rf sites/site1.local
fi
cp -r ~/frappe-bench/apps/ERP_Prod/sites/site1.local sites/
print_status "Site folder copied successfully"

# Step 3: Register site in sites.txt
print_info "Step 3: Registering site in sites.txt..."
if grep -q "site1.local" sites/sites.txt 2>/dev/null; then
    print_status "site1.local already in sites.txt"
else
    echo "site1.local" >> sites/sites.txt
    print_status "site1.local added to sites.txt"
fi

# Step 4: Set as current site
print_info "Step 4: Setting site1.local as current site..."
echo "site1.local" > sites/currentsite.txt
print_status "Current site set"

# Step 5: Update hostname in site_config.json
print_info "Step 5: Updating hostname to localhost..."
sed -i.bak 's|"host_name": "https://siepl-erp.siepl.in"|"host_name": "http://localhost:8000"|g' sites/site1.local/site_config.json
print_status "Hostname updated (backup saved as site_config.json.bak)"

# Step 6: Activate virtual environment
print_info "Step 6: Activating virtual environment..."
source env/bin/activate
print_status "Virtual environment activated"

# Step 7: Run database migrations
print_info "Step 7: Running database migrations..."
echo "This may take a few minutes..."
bench --site site1.local migrate
print_status "Database migrations completed"

# Step 8: Clear cache
print_info "Step 8: Clearing cache..."
bench --site site1.local clear-cache
print_status "Cache cleared"

# Step 9: Build assets
print_info "Step 9: Building assets..."
bench build
print_status "Assets built successfully"

# Step 10: Enable scheduler
print_info "Step 10: Enabling scheduler..."
bench --site site1.local enable-scheduler
print_status "Scheduler enabled"

# Step 11: Install honcho (process manager)
print_info "Step 11: Checking for honcho..."
if command -v honcho &> /dev/null; then
    print_status "Honcho already installed"
else
    print_info "Installing honcho..."
    pip install honcho
    print_status "Honcho installed"
fi

# Display completion message
echo ""
echo "=========================================="
echo -e "${GREEN}Migration Completed Successfully!${NC}"
echo "=========================================="
echo ""
print_info "Site Details:"
echo "  Site Name: site1.local"
echo "  Database: client_db"
echo "  Location: ~/frappe-bench/clean/SIEPL-ERP"
echo ""
print_info "To start the application, run:"
echo "  bench start"
echo ""
print_info "Or press Enter to start now..."
read -r

# Start the application
print_info "Starting SIEPL-ERP..."
echo ""
echo "Access at: http://localhost:8000"
echo "Press Ctrl+C to stop"
echo ""
bench start

