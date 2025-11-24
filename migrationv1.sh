#!/bin/bash
set -e
OLD_BENCH="$HOME/frappe-bench/apps/ERP_Prod"
NEW_BENCH="$HOME/frappe-bench/clean/SIEPL-ERP"
BACKUP_FILE="$HOME/backups/20251119_122129-site1_local-database.sql"
NEW_DB="_c42f62fc54a04959"
MYSQL_ROOT_PASS="Sieplns76#"
echo "Stopping processes..."
pkill -f bench 2>/dev/null || true
pkill -f redis 2>/dev/null || true
sudo systemctl stop redis-server 2>/dev/null || true
sleep 2
echo "Dropping old database..."
mysql -u root -p"$MYSQL_ROOT_PASS" -e "DROP DATABASE IF EXISTS \`$NEW_DB\`;"
echo "Creating new database..."
mysql -u root -p"$MYSQL_ROOT_PASS" -e "CREATE DATABASE \`$NEW_DB\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
echo "Restoring backup (this takes 5-10 minutes)..."
mysql -u root -p"$MYSQL_ROOT_PASS" "$NEW_DB" < "$BACKUP_FILE"
echo "Backup restored"
cd "$NEW_BENCH"
echo "Removing old site..."
rm -rf sites/site1.local
sed -i '/site1.local/d' sites/sites.txt 2>/dev/null || true
echo "Copying site from ERP_Prod..."
cp -r "$OLD_BENCH/sites/site1.local" sites/
echo "Updating configuration..."
cat > sites/site1.local/site_config.json <<EOF
{
 "db_name": "$NEW_DB",
 "db_password": "$MYSQL_ROOT_PASS",
 "db_type": "mariadb",
 "encryption_key": "9G_0-_ViBmpQDNVpNsUqWo00sOxOvakofmmR-LrPLak=",
 "host_name": "http://localhost:8000"
}
EOF
echo "site1.local" >> sites/sites.txt
echo "site1.local" > sites/currentsite.txt
echo "Creating virtual environment..."
rm -rf env
python3 -m venv env
source env/bin/activate
echo "Installing dependencies (5-8 minutes)..."
pip install --upgrade pip setuptools wheel -q
pip install -e apps/frappe -q
pip install -e apps/erpnext -q
pip install -e apps/hrms -q
pip install -e apps/india_compliance -q
pip install -e apps/payments -q
pip install -e apps/employee_self_service -q
pip install -e apps/siepl_theme -q
pip install honcho -q
echo "Running migrations..."
bench --site site1.local migrate
echo "Building assets..."
bench build --force
echo "Migration complete!"
echo "To start: cd $NEW_BENCH && source env/bin/activate && bench start"

