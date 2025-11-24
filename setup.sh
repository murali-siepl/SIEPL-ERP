#!/bin/bash

# SIEPL-ERP Automated Setup Script
# Run this on a fresh VM to set up the entire environment

set -e  # Exit on any error

echo "=========================================="
echo "SIEPL-ERP Automated Setup"
echo "=========================================="

# Configuration
BENCH_DIR="$HOME/frappe-bench/clean/SIEPL-ERP"
FRAPPE_BRANCH="version-15"
ERPNEXT_BRANCH="version-15"
HRMS_BRANCH="version-15"
INDIA_COMPLIANCE_BRANCH="version-15"
PAYMENTS_BRANCH="version-14"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Step 1: Install system dependencies
echo ""
echo "Step 1: Installing system dependencies..."
if ! command -v git &> /dev/null || ! command -v python3 &> /dev/null; then
    print_warning "Installing required system packages..."
    sudo apt-get update
    sudo apt-get install -y \
        git \
        python3-dev \
        python3-pip \
        python3-venv \
        redis-server \
        mariadb-server \
        libmysqlclient-dev \
        software-properties-common \
        libssl-dev \
        libffi-dev \
        wkhtmltopdf \
        nginx \
        curl \
        build-essential
    
    # Install Node.js 18
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    sudo apt-get install -y nodejs
    
    # Install yarn
    sudo npm install -g yarn
    
    print_status "System dependencies installed"
else
    print_status "System dependencies already installed"
fi

# Step 2: Navigate to bench directory
echo ""
echo "Step 2: Setting up directory..."
cd "$BENCH_DIR"
print_status "Changed to directory: $BENCH_DIR"

# Step 3: Clone standard Frappe apps
echo ""
echo "Step 3: Cloning standard apps..."

if [ ! -d "apps/frappe" ]; then
    echo "Cloning Frappe..."
    git clone https://github.com/frappe/frappe.git --branch $FRAPPE_BRANCH --depth 1 apps/frappe
    print_status "Frappe cloned"
else
    print_status "Frappe already exists"
fi

if [ ! -d "apps/erpnext" ]; then
    echo "Cloning ERPNext..."
    git clone https://github.com/frappe/erpnext.git --branch $ERPNEXT_BRANCH --depth 1 apps/erpnext
    print_status "ERPNext cloned"
else
    print_status "ERPNext already exists"
fi

if [ ! -d "apps/hrms" ]; then
    echo "Cloning HRMS..."
    git clone https://github.com/frappe/hrms.git --branch $HRMS_BRANCH --depth 1 apps/hrms
    print_status "HRMS cloned"
else
    print_status "HRMS already exists"
fi

if [ ! -d "apps/india_compliance" ]; then
    echo "Cloning India Compliance..."
    git clone https://github.com/resilient-tech/india-compliance.git --branch $INDIA_COMPLIANCE_BRANCH --depth 1 apps/india_compliance
    print_status "India Compliance cloned"
else
    print_status "India Compliance already exists"
fi

if [ ! -d "apps/payments" ]; then
    echo "Cloning Payments..."
    git clone https://github.com/frappe/payments.git --branch $PAYMENTS_BRANCH --depth 1 apps/payments
    print_status "Payments cloned"
else
    print_status "Payments already exists"
fi

# Step 4: Create virtual environment
echo ""
echo "Step 4: Setting up Python virtual environment..."
if [ ! -d "env" ]; then
    python3 -m venv env
    print_status "Virtual environment created"
else
    print_status "Virtual environment already exists"
fi

# Activate virtual environment
source env/bin/activate
print_status "Virtual environment activated"

# Step 5: Install Python dependencies
echo ""
echo "Step 5: Installing Python dependencies..."
pip install --upgrade pip setuptools wheel
pip install -e apps/frappe
pip install -e apps/erpnext
pip install -e apps/hrms
pip install -e apps/india_compliance
pip install -e apps/payments
pip install -e apps/employee_self_service
pip install -e apps/siepl_theme
print_status "Python dependencies installed"

# Step 6: Install Node dependencies
echo ""
echo "Step 6: Installing Node dependencies..."
cd apps/frappe
yarn install
cd ../..

cd apps/erpnext
yarn install
cd ../..

print_status "Node dependencies installed"

# Step 7: Build assets
echo ""
echo "Step 7: Building assets..."
bench build
print_status "Assets built successfully"

echo ""
echo "=========================================="
echo -e "${GREEN}Setup completed successfully!${NC}"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Configure your site in sites/client.local/site_config.json"
echo "2. Run: source env/bin/activate"
echo "3. Run: bench start"
echo ""
