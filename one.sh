#!/bin/bash

# Pastikan script dijalankan sebagai root (sudo)
if [ "$EUID" -ne 0 ]; then
  echo "Tolong jalankan script ini sebagai root (gunakan: sudo ./setup-vps.sh)"
  exit 1
fi

echo "================================================="
echo "   🚀 VPS Auto Setup Script - Interaktif 🚀"
echo "================================================="
echo "Ketik 'y' untuk install, atau 'n' untuk lewati."
echo ""

# Sesi Pertanyaan Interaktif
read -p "1. Install Git, Curl, Unzip (Basic Tools)? [y/n]: " req_basic
read -p "2. Install Nginx (Web Server)? [y/n]: " req_nginx
read -p "3. Install PostgreSQL? [y/n]: " req_pg
read -p "4. Install MySQL Server? [y/n]: " req_mysql
read -p "5. Install Node.js (LTS) & PM2? [y/n]: " req_node_pm2
read -p "6. Install PHP & Composer (Untuk Laravel)? [y/n]: " req_php
read -p "7. Install Redis Server? [y/n]: " req_redis
read -p "8. Install Certbot (Let's Encrypt SSL)? [y/n]: " req_certbot
read -p "9. Install Btop (System Monitor)? [y/n]: " req_btop
read -p "10. Setup UFW Firewall (Allow SSH, HTTP, HTTPS)? [y/n]: " req_ufw

echo ""
echo "================================================="
echo "Memulai proses instalasi dalam 3 detik..."
echo "Kamu bisa tinggalkan terminal ini sebentar ☕"
echo "================================================="
sleep 3

# Update OS terlebih dahulu
echo "=> Mengupdate package list..."
apt update && apt upgrade -y

# 1. Basic Tools
if [[ "$req_basic" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall Basic Tools..."
    apt install -y git curl unzip wget software-properties-common
fi

# 2. Nginx
if [[ "$req_nginx" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall Nginx..."
    apt install -y nginx
    systemctl enable nginx
    systemctl start nginx
fi

# 3. PostgreSQL
if [[ "$req_pg" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall PostgreSQL..."
    apt install -y postgresql postgresql-contrib
    systemctl enable postgresql
    systemctl start postgresql
fi

# 4. MySQL
if [[ "$req_mysql" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall MySQL..."
    apt install -y mysql-server
    systemctl enable mysql
    systemctl start mysql
fi

# 5. Node.js & PM2
if [[ "$req_node_pm2" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall Node.js & PM2..."
    curl -fsSL https://deb.nodesource.com/setup_lts.x | bash -
    apt install -y nodejs
    npm install -g pm2
    pm2 startup systemd -u root --hp /root
fi

# 6. PHP & Composer
if [[ "$req_php" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall PHP & Composer..."
    apt install -y php-cli php-fpm php-mysql php-pgsql php-mbstring php-xml php-bcmath php-curl php-zip
    # Install Composer
    curl -sS https://getcomposer.org/installer | php
    mv composer.phar /usr/local/bin/composer
fi

# 7. Redis
if [[ "$req_redis" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall Redis Server..."
    apt install -y redis-server
    systemctl enable redis-server
    systemctl start redis-server
fi

# 8. Certbot
if [[ "$req_certbot" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall Certbot..."
    apt install -y certbot python3-certbot-nginx
fi

# 9. Btop
if [[ "$req_btop" =~ ^[Yy]$ ]]; then
    echo "=> Menginstall Btop..."
    apt install -y btop
fi

# 10. UFW (Firewall)
if [[ "$req_ufw" =~ ^[Yy]$ ]]; then
    echo "=> Konfigurasi Firewall (UFW)..."
    ufw allow OpenSSH
    ufw allow 'Nginx Full'
    ufw --force enable
fi

echo "================================================="
echo "✅ Selesai! Semua package pilihanmu sudah diinstall."
echo "================================================="