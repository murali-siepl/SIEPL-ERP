#!/bin/bash
# Complete Migration Script for SIEPL-ERP
# Migrates site1.local (client_db) to clean installation

set -e

echo "=========================================="
echo "SIEPL-ERP Complete Migration Script"
echo "=========================================="

# Configuration
OLD_BENCH="$HOME/frappe-bench/apps/ERP_Prod"
NEW_BENCH="$HOME/frappe-bench/clean/SIEPL-ERP"
SITE_NAME="client.local"
DB_NAME="client_db"
MYSQL_ROOT_PASS="Sieplns76#"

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

# Step 1: Kill all existing processes
print_info "Step 1: Stopping all bench processes..."
pkill -9 -f "bench" 2>/dev/null || true
pkill -9 -f "frappe" 2>/dev/null || true
pkill -9 -f "redis" 2>/dev/null || true
pkill -9 -f "node" 2>/dev/null || true
sudo systemctl stop redis-server 2>/dev/null || true
sleep 2
print_status "All processes stopped"

# Step 2: Verify database exists
print_info "Step 2: Verifying database..."
DB_EXISTS=$(mysql -u root -p"$MYSQL_ROOT_PASS" -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME = '$DB_NAME';" | grep -c "$DB_NAME" || echo "0")
if [ "$DB_EXISTS" -eq "0" ]; then
    print_error "Database $DB_NAME does not exist!"
    exit 1
fi
print_status "Database $DB_NAME verified"

# Step 3: Navigate to new bench
print_info "Step 3: Navigating to new bench..."
cd "$NEW_BENCH"
print_status "Current directory: $(pwd)"

# Step 4: Create new independent virtual environment
print_info "Step 4: Creating fresh virtual environment..."
if [ -d "env" ]; then
    print_warning "Removing old virtual environment..."
    rm -rf env
fi
python3 -m venv env
source env/bin/activate
print_status "Virtual environment created"

# Step 5: Install Python dependencies
print_info "Step 5: Installing Python dependencies (this may take 5-10 minutes)..."
pip install --upgrade pip setuptools wheel
pip install -e apps/frappe
pip install -e apps/erpnext
pip install -e apps/hrms
pip install -e apps/india_compliance
pip install -e apps/payments
pip install -e apps/employee_self_service
pip install -e apps/siepl_theme
pip install honcho
print_status "Dependencies installed"

# Step 6: Clean up old site if exists
print_info "Step 6: Cleaning up old site configuration..."
if [ -d "sites/$SITE_NAME" ]; then
    rm -rf "sites/$SITE_NAME"
fi
sed -i "/$SITE_NAME/d" sites/sites.txt 2>/dev/null || true
print_status "Old configuration removed"

# Step 7: Copy site from old installation
print_info "Step 7: Copying site from old installation..."
cp -r "$OLD_BENCH/sites/site1.local" "sites/$SITE_NAME"
print_status "Site copied"

# Step 8: Update site configuration
print_info "Step 8: Updating site configuration..."
# Update hostname
sed -i 's|https://siepl-erp.siepl.in|http://localhost:8000|g' "sites/$SITE_NAME/site_config.json"

# Verify configuration
DB_IN_CONFIG=$(python3 -c "import json; print(json.load(open('sites/$SITE_NAME/site_config.json'))['db_name'])")
if [ "$DB_IN_CONFIG" != "$DB_NAME" ]; then
    print_error "Configuration error: Expected $DB_NAME but got $DB_IN_CONFIG"
    exit 1
fi
print_status "Configuration updated - pointing to $DB_NAME"

# Step 9: Register site
print_info "Step 9: Registering site..."
echo "$SITE_NAME" >> sites/sites.txt
echo "$SITE_NAME" > sites/currentsite.txt
print_status "Site registered"

# Step 10: Clear all caches
print_info "Step 10: Clearing caches..."
rm -rf sites/$SITE_NAME/locks
rm -rf sites/$SITE_NAME/task-logs
rm -rf sites/*/sessions
rm -rf sites/assets/*
find . -type f -name "*.pyc" -delete 2>/dev/null || true
find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
print_status "Caches cleared"

# Step 11: Verify database connectivity
print_info "Step 11: Verifying database connectivity..."
COMPANY_COUNT=$(mysql -u root -p"$MYSQL_ROOT_PASS" -e "USE $DB_NAME; SELECT COUNT(*) FROM tabCompany;" -N)
print_status "Found $COMPANY_COUNT companies in database"

# Step 12: Build assets
print_info "Step 12: Building assets (this may take 2-3 minutes)..."
bench build --force 2>&1 | grep -E "DONE|Total Build Time" || true
print_status "Assets built"

# Step 13: Display summary
echo ""
echo "=========================================="
echo -e "${GREEN}Migration Completed Successfully!${NC}"
echo "=========================================="
echo ""
print_info "Configuration Summary:"
echo "  Old Installation: $OLD_BENCH"
echo "  New Installation: $NEW_BENCH"
echo "  Site Name: $SITE_NAME"
echo "  Database: $DB_NAME"
echo "  Companies: $COMPANY_COUNT"
echo ""
print_info "To start the application:"
echo "  cd $NEW_BENCH"
echo "  source env/bin/activate"
echo "  bench start"
echo ""
print_info "Access at: http://localhost:8000"
echo "  Username: Administrator"
echo ""
print_warning "Note: The old installation at $OLD_BENCH is untouched as backup"
echo ""

# Step 14: Ask to start now
read -p "Do you want to start the application now? (y/n): " START_NOW

if [[ "$START_NOW" == "y" || "$START_NOW" == "Y" ]]; then
    print_info "Starting SIEPL-ERP..."
    echo ""
    echo "Press Ctrl+C to stop"
    echo ""
    bench start
fi

