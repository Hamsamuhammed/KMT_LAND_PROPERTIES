#!/usr/bin/env bash
set -euo pipefail

### ====== CONFIG (عدّليهم) ======
DOMAIN_WEB="${DOMAIN_WEB:-aqario.example.com}"       # الدومين لواجهة الويب
DOMAIN_API="${DOMAIN_API:-api.aqario.example.com}"   # الدومين للـ API
ADMIN_EMAIL="${ADMIN_EMAIL:-admin@example.com}"      # لإصدار شهادات Let's Encrypt
WEB_PORT="${WEB_PORT:-3000}"                         # بورت Next.js (start)
API_PORT="${API_PORT:-4000}"                         # بورت API (Express)
PROJECT_ROOT="${PROJECT_ROOT:-$HOME/Aqario}"         # مسار المشروع
NODE_VERSION="${NODE_VERSION:-20}"                   # Node LTS
USE_LETSENCRYPT="${USE_LETSENCRYPT:-true}"           # true=Let's Encrypt | false=Self-signed
### ===============================

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err(){ printf "\033[1;31m[x]\033[0m %s\n" "$*" >&2; }

say "Aqario Production Setup"
say "ROOT = $PROJECT_ROOT"

### 0) تحديث أساسي + أدوات
sudo apt-get update -y
sudo apt-get install -y curl git ufw nginx jq

### 1) Node.js + PM2
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | sudo -E bash -
  sudo apt-get install -y nodejs build-essential
fi
sudo npm i -g pm2@latest pnpm@9

### 2) مجلدات وإعدادات المشروع
cd "$PROJECT_ROOT"
mkdir -p services/api services/web logs /var/www
mkdir -p /var/www/aqario_web
mkdir -p /var/www/aqario_api

# .envs أساسية
[ -f services/web/.env.production ] || cat > services/web/.env.production <<EOF
NODE_ENV=production
PORT=$WEB_PORT
NEXT_PUBLIC_API_URL=https://$DOMAIN_API/api
SITE_URL=https://$DOMAIN_WEB
EOF

[ -f services/api/.env ] || cat > services/api/.env <<EOF
NODE_ENV=production
PORT=$API_PORT
CORS_ORIGIN=https://$DOMAIN_WEB
EOF

### 3) Build الويب + تشغيل الإنتاج
say "Building Web (Next.js)…"
cd "$PROJECT_ROOT/services/web"
# لو بتستخدمي npm: npm ci || npm install
[ -f package-lock.json ] && npm ci || npm install
npm run build

### 4) API install
say "Installing API…"
cd "$PROJECT_ROOT/services/api"
[ -f package-lock.json ] && npm ci || npm install
# لو TypeScript لازم build (لو عندك script build)
if jq -er '.scripts.build' package.json >/dev/null 2>&1; then
  npm run build
fi

### 5) PM2 ecosystem
cd "$PROJECT_ROOT"
cat > ecosystem.config.cjs <<'EOF'
module.exports = {
  apps: [
    {
      name: "aqario-api",
      cwd: "services/api",
      script: "npm",
      args: "start",
      env: { NODE_ENV: "production" },
      time: true,
      instances: 1,
      exec_mode: "fork",
      watch: false,
      max_memory_restart: "512M",
      out_file: "../../logs/api.out.log",
      error_file: "../../logs/api.err.log"
    },
    {
      name: "aqario-web",
      cwd: "services/web",
      script: "npm",
      args: "start",
      env: { NODE_ENV: "production", PORT: process.env.WEB_PORT || "3000" },
      time: true,
      instances: 1,
      exec_mode: "fork",
      watch: false,
      max_memory_restart: "512M",
      out_file: "../../logs/web.out.log",
      error_file: "../../logs/web.err.log"
    }
  ]
}
EOF

# تشغيل PM2 + الإقلاع مع النظام
pm2 start ecosystem.config.cjs
pm2 save
sudo env PATH=$PATH:/usr/bin pm2 startup systemd -u "$USER" --hp "$HOME"

### 6) Nginx server blocks (Reverse Proxy + TLS)
sudo mkdir -p /etc/nginx/snippets

# Snippet: أمان + Gzip/Brotli (لو مركّب)
sudo tee /etc/nginx/snippets/aqario_security.conf >/dev/null <<'EOF'
# Basic hardening + sane defaults
add_header X-Content-Type-Options nosniff;
add_header X-Frame-Options SAMEORIGIN;
add_header Referrer-Policy strict-origin-when-cross-origin;
add_header X-XSS-Protection "1; mode=block";
gzip on;
gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss application/font-woff application/font-woff2 image/svg+xml;
client_max_body_size 25m;
EOF

# API server block (HTTP؛ هنبدّله بTLS تحت)
sudo tee /etc/nginx/sites-available/aqario_api.conf >/dev/null <<EOF
server {
  listen 80;
  server_name $DOMAIN_API;

  location / {
    return 301 https://\$host\$request_uri;
  }
}

server {
  listen 443 ssl http2;
  server_name $DOMAIN_API;

  # TLS certs placeholder (Let's Encrypt هيعدلهم certbot)
  ssl_certificate     /etc/ssl/$DOMAIN_API/fullchain.pem;
  ssl_certificate_key /etc/ssl/$DOMAIN_API/privkey.pem;

  include /etc/nginx/snippets/aqario_security.conf;

  location /api/ {
    proxy_pass http://127.0.0.1:$API_PORT/api/;
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;
  }
}
EOF

# WEB server block
sudo tee /etc/nginx/sites-available/aqario_web.conf >/dev/null <<EOF
server {
  listen 80;
  server_name $DOMAIN_WEB;

  location / {
    return 301 https://\$host\$request_uri;
  }
}

server {
  listen 443 ssl http2;
  server_name $DOMAIN_WEB;

  # TLS certs placeholder
  ssl_certificate     /etc/ssl/$DOMAIN_WEB/fullchain.pem;
  ssl_certificate_key /etc/ssl/$DOMAIN_WEB/privkey.pem;

  include /etc/nginx/snippets/aqario_security.conf;

  # Proxy Next.js
  location / {
    proxy_pass http://127.0.0.1:$WEB_PORT;
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;
  }

  # Static cache hint
  location ~* \.(?:js|css|png|jpg|jpeg|gif|ico|svg|woff2?)$ {
    expires 7d;
    access_log off;
    proxy_pass http://127.0.0.1:$WEB_PORT;
  }
}
EOF

sudo ln -sf /etc/nginx/sites-available/aqario_api.conf /etc/nginx/sites-enabled/aqario_api.conf
sudo ln -sf /etc/nginx/sites-available/aqario_web.conf /etc/nginx/sites-enabled/aqario_web.conf
sudo nginx -t

### 7) SSL
if [ "$USE_LETSENCRYPT" = "true" ]; then
  say "Installing certbot & issuing Let's Encrypt certificates…"
  sudo apt-get install -y certbot python3-certbot-nginx
  # خلي بالك: لازم الـ DNS يشاور على السيرفر قبل الأمر ده
  sudo certbot --nginx -d "$DOMAIN_WEB" -d "$DOMAIN_API" --non-interactive --agree-tos -m "$ADMIN_EMAIL" --redirect
else
  warn "Using SELF-SIGNED TLS certs (DEV ONLY)"
  for D in "$DOMAIN_WEB" "$DOMAIN_API"; do
    sudo mkdir -p /etc/ssl/$D
    sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
      -keyout /etc/ssl/$D/privkey.pem -out /etc/ssl/$D/fullchain.pem \
      -subj "/CN=$D"
  done
  sudo nginx -t && sudo systemctl reload nginx
fi

### 8) Firewall (UFW)
sudo ufw allow OpenSSH || true
sudo ufw allow 80/tcp || true
sudo ufw allow 443/tcp || true
echo "y" | sudo ufw enable || true
sudo ufw status

### 9) Rate Limit بسيط للـ API (اختياري)
# ممكن تضيف limit_req_zone … لكن هنكتفي بالـ proxy + headers دلوقتي.

### 10) Health Checks + Summary
sleep 2
say "Checking services…"
curl -fsS "https://$DOMAIN_API/api/health" || warn "API health over HTTPS not ready yet."
say "Done. PM2 + Nginx + TLS configured."
say "Logs: tail -f $PROJECT_ROOT/logs/*.log  |  pm2 logs"
