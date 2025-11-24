#!/bin/bash
# Start Script for SIEPL-ERP

set -e

# Configuration
BENCH_DIR="$HOME/frappe-bench/clean/SIEPL-ERP"
PORT=8000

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

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

echo "=========================================="
echo "Starting SIEPL-ERP"
echo "=========================================="

# Navigate to bench
cd "$BENCH_DIR"
source env/bin/activate

# Check if honcho is installed
if ! command -v honcho &> /dev/null; then
    print_info "Honcho not found. Installing..."
    pip install honcho
    print_status "Honcho installed"
fi

# Check if site exists
if [ ! -d "sites/client.local" ]; then
    print_error "Site 'client.local' not found!"
    echo ""
    echo "Please create a site first:"
    echo "  ./setup-site.sh"
    exit 1
fi

# Set current site
echo "client.local" > sites/currentsite.txt

echo ""
print_info "Starting Frappe services..."
echo ""
echo "Access the application at:"
echo -e "${GREEN}http://localhost:$PORT${NC}"
echo ""
echo "Press Ctrl+C to stop"
echo ""

# Start bench
bench start

# This line only executes if bench start fails
print_error "Bench failed to start"
echo ""
echo "Try running manually:"
echo "  cd $BENCH_DIR"
echo "  source env/bin/activate"
echo "  bench serve --port $PORT"
