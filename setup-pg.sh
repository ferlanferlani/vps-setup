#!/bin/bash

# Pastikan script dijalankan sebagai root
if [ "$EUID" -ne 0 ]; then
  echo "Tolong jalankan script ini sebagai root (gunakan: sudo ./setup-pg.sh)"
  exit 1
fi

echo "================================================="
echo " 🐘 Setup PostgreSQL Database & Remote Access 🐘 "
echo "================================================="

# Meminta input interaktif dari user
read -p "Masukkan nama database baru: " db_name
read -p "Masukkan nama user baru: " db_user
read -s -p "Masukkan password untuk user tersebut: " db_pass
echo "" # Membuat baris baru setelah input password yang tersembunyi
echo "================================================="

echo "=> Membuat database dan user di PostgreSQL..."
# Menjalankan query PostgreSQL langsung dari terminal
sudo -u postgres psql -c "CREATE DATABASE $db_name;"
sudo -u postgres psql -c "CREATE USER $db_user WITH ENCRYPTED PASSWORD '$db_pass';"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE $db_name TO $db_user;"
sudo -u postgres psql -c "ALTER DATABASE $db_name OWNER TO $db_user;"

echo "=> Mencari lokasi file konfigurasi PostgreSQL..."
# Mencari otomatis file konfigurasi (berfungsi untuk versi 14, 15, 16, dst)
PG_CONF=$(find /etc/postgresql -name postgresql.conf | head -n 1)
PG_HBA=$(find /etc/postgresql -name pg_hba.conf | head -n 1)

if [ -z "$PG_CONF" ] || [ -z "$PG_HBA" ]; then
    echo "❌ File konfigurasi tidak ditemukan! Pastikan PostgreSQL sudah terinstal."
    exit 1
fi

echo "=> Membuka akses listen_addresses di $PG_CONF..."
# Mengganti listen_addresses agar menerima koneksi dari luar
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/g" "$PG_CONF"
sed -i "s/listen_addresses = 'localhost'/listen_addresses = '*'/g" "$PG_CONF"

echo "=> Menambahkan izin remote IP di pg_hba.conf..."
# Cek apakah konfigurasi 0.0.0.0/0 sudah ada agar tidak duplikat jika script dijalankan 2x
if ! grep -q "0.0.0.0/0" "$PG_HBA"; then
    echo "host    all             all             0.0.0.0/0               scram-sha-256" >> "$PG_HBA"
fi

echo "=> Membuka port 5432 di UFW Firewall..."
ufw allow 5432/tcp > /dev/null 2>&1

echo "=> Merestart service PostgreSQL..."
systemctl restart postgresql

# Mengambil IP Public Server secara otomatis
SERVER_IP=$(curl -s ifconfig.me)

echo "================================================="
echo "✅ Selesai! PostgreSQL siap diakses dari remote."
echo "================================================="
echo "Gunakan detail ini untuk koneksi di DBeaver/TablePlus/Project kamu:"
echo "Host / IP : $SERVER_IP"
echo "Port      : 5432"
echo "Database  : $db_name"
echo "User      : $db_user"
echo "Password  : (Password yang kamu input tadi)"
echo "================================================="