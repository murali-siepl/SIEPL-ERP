# SIEPL-ERP Quick Setup Guide

## For New VM Setup (First Time)

### 1. Prerequisites
Ensure you have sudo access and internet connection.

### 2. Clone Repository
```bash
cd ~
mkdir -p frappe-bench/clean
cd frappe-bench/clean
git clone <YOUR-REPO-URL> SIEPL-ERP
cd SIEPL-ERP
```

### 3. Run Setup
```bash
./setup.sh
```

This will:
- Install system dependencies (Node.js, Python, MariaDB, Redis)
- Clone all standard apps (frappe, erpnext, hrms, etc.)
- Set up Python virtual environment
- Install all dependencies
- Build assets

### 4. Configure Site
```bash
./setup-site.sh
```

Choose option 1 for new site or option 2 for existing database.

### 5. Start Application
```bash
./start.sh
```

Access at: http://localhost:8000

---

## Daily Usage (After Initial Setup)

### Start Application
```bash
cd ~/frappe-bench/clean/SIEPL-ERP
./start.sh
```

### Useful Commands
```bash
# Activate environment
source env/bin/activate

# Clear cache
bench --site client.local clear-cache

# Migrate database
bench --site client.local migrate

# Build assets
bench build

# Build specific app
bench build --app siepl_theme

# List apps
bench --site client.local list-apps
```

---

## File Structure
```
SIEPL-ERP/
├── setup.sh              # Initial setup script
├── setup-site.sh         # Site configuration script
├── start.sh              # Start application script
├── apps/
│   ├── frappe/          # (cloned by setup)
│   ├── erpnext/         # (cloned by setup)
│   ├── hrms/            # (cloned by setup)
│   ├── india_compliance/# (cloned by setup)
│   ├── payments/        # (cloned by setup)
│   ├── employee_self_service/  # Custom app
│   └── siepl_theme/     # Custom app
├── sites/
│   ├── apps.txt
│   ├── client.local/
│   │   └── site_config.json
│   └── currentsite.txt
└── env/                 # Python virtual environment
```

---

## Troubleshooting

### Port already in use
```bash
sudo lsof -i :8000
sudo kill -9 <PID>
```

### Permission issues
```bash
chmod -R 755 ~/frappe-bench/clean/SIEPL-ERP
```

### Rebuild after code changes
```bash
source env/bin/activate
bench build --app siepl_theme
bench restart
```
