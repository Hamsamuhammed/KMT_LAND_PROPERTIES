#!/usr/bin/env bash
set -euo pipefail

### ====== CONFIG (يُفضّل تحديدهم عبر env قبل التشغيل) ======
DOMAIN_WEB="${DOMAIN_WEB:-aqario.example.com}"
DOMAIN_API="${DOMAIN_API:-api.aqario.example.com}"
WEB_PORT="${WEB_PORT:-3000}"
API_PORT="${API_PORT:-4000}"

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err(){ printf "\033[1;31m[x]\033[0m %s\n" "$*" >&2; }

say "Aqario Nginx Hardening + Brotli + Caching"
sudo apt-get update -y
sudo apt-get install -y nginx jq curl || true

### 0) جرّب إضافة وحدات Brotli إن متاحة في الريبو
if ! nginx -V 2>&1 | grep -qi brotli; then
  warn "Brotli module not detected in nginx build; trying to install dynamic module…"
  sudo apt-get install -y nginx-module-brotli || true
  if [ -f /usr/lib/nginx/modules/ngx_http_brotli_filter_module.so ] && [ -f /usr/lib/nginx/modules/ngx_http_brotli_static_module.so ]; then
    sudo tee /etc/nginx/modules-enabled/50-brotli.conf >/dev/null <<'EOF'
load_module /usr/lib/nginx/modules/ngx_http_brotli_filter_module.so;
load_module /usr/lib/nginx/modules/ngx_http_brotli_static_module.so;
EOF
    say "Brotli dynamic module loaded."
  else
    warn "Brotli module still unavailable; gzip fallback will be used."
  fi
fi

### 1) Global zones: Rate limit / Connection limit (http context)
sudo tee /etc/nginx/conf.d/aqario_limits.conf >/dev/null <<'EOF'
# Per-IP request rate & connection limits
limit_req_zone $binary_remote_addr zone=api_per_ip:10m rate=5r/s;
limit_conn_zone $binary_remote_addr zone=conn_per_ip:10m;
EOF

### 2) Security & encoding snippet (included per server)
sudo tee /etc/nginx/snippets/aqario_security.conf >/dev/null <<'EOF'
# ---- Security Headers ----
add_header X-Content-Type-Options nosniff always;
add_header X-Frame-Options SAMEORIGIN always;
add_header Referrer-Policy strict-origin-when-cross-origin always;
add_header X-XSS-Protection "1; mode=block" always;
add_header Permissions-Policy "geolocation=(), microphone=(), camera=(), interest-cohort=()" always;
# HSTS: يُفعّل فقط على HTTPS servers
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;

# ---- Compression (gzip + optional brotli) ----
gzip on;
gzip_comp_level 6;
gzip_min_length 1024;
gzip_proxied any;
gzip_types
  text/plain text/css text/javascript application/javascript application/x-javascript
  application/json application/xml application/xml+rss application/vnd.ms-fontobject
  application/x-font-ttf font/opentype application/manifest+json image/svg+xml;

# Brotli (لو الموديول متاح)
brotli on;
brotli_comp_level 5;
brotli_static on;
brotli_types
  text/plain text/css text/javascript application/javascript application/x-javascript
  application/json application/xml application/xml+rss image/svg+xml font/woff2;
EOF

### 3) API server blocks (HTTPS + Rate limit)
sudo tee /etc/nginx/sites-available/aqario_api.conf >/dev/null <<EOF
server {
  listen 80;
  server_name $DOMAIN_API;
  return 301 https://\$host\$request_uri;
}

server {
  listen 443 ssl http2;
  server_name $DOMAIN_API;

  # NOTE: certbot سيستبدل المسارات دي تلقائيًا عند الإصدار
  ssl_certificate     /etc/ssl/$DOMAIN_API/fullchain.pem;
  ssl_certificate_key /etc/ssl/$DOMAIN_API/privkey.pem;

  include /etc/nginx/snippets/aqario_security.conf;

  # Basic timeouts
  proxy_connect_timeout 5s;
  proxy_send_timeout    60s;
  proxy_read_timeout    60s;
  send_timeout          60s;

  # Rate limiting + conn limiting
  limit_req  zone=api_per_ip burst=20 nodelay;
  limit_conn conn_per_ip 40;

  # API
  location /api/ {
    proxy_pass http://127.0.0.1:$API_PORT/api/;
    proxy_http_version 1.1;
    proxy_set_header Upgrade \$http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;

    # Cache headers عامة (تعتمد على الـ endpoint)
    add_header Cache-Control "no-store";
  }
}
EOF

sudo ln -sf /etc/nginx/sites-available/aqario_api.conf /etc/nginx/sites-enabled/aqario_api.conf

### 4) WEB server blocks (HTTPS + Cache-Control متقدّم)
# CSP مُتساهلة نسبيًا لتفادي كسر الـ Next أثناء التطوير، يمكن تشديدها لاحقًا
CSP="default-src 'self' data: blob: https:; connect-src 'self' https://$DOMAIN_API wss://$DOMAIN_WEB; img-src 'self' data: https:; style-src 'self' 'unsafe-inline' https:; script-src 'self' 'unsafe-inline' 'unsafe-eval' https:; font-src 'self' data: https:; frame-ancestors 'self'; base-uri 'self';"

sudo tee /etc/nginx/sites-available/aqario_web.conf >/dev/null <<EOF
server {
  listen 80;
  server_name $DOMAIN_WEB;
  return 301 https://\$host\$request_uri;
}

server {
  listen 443 ssl http2;
  server_name $DOMAIN_WEB;

  ssl_certificate     /etc/ssl/$DOMAIN_WEB/fullchain.pem;
  ssl_certificate_key /etc/ssl/$DOMAIN_WEB/privkey.pem;

  include /etc/nginx/snippets/aqario_security.conf;

  # CSP (يمكن تشديدها لاحقًا)
  add_header Content-Security-Policy "$CSP" always;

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

  # Next.js hashed assets → سنة + immutable
  location /_next/static/ {
    proxy_pass http://127.0.0.1:$WEB_PORT;
    expires 365d;
    add_header Cache-Control "public, max-age=31536000, immutable";
    access_log off;
  }

  # صور وأيقونات → 30 يوم
  location ~* \.(?:png|jpg|jpeg|gif|ico|svg|webp)$ {
    proxy_pass http://127.0.0.1:$WEB_PORT;
    expires 30d;
    add_header Cache-Control "public, max-age=2592000";
    access_log off;
  }

  # خطوط و CSS/JS غير الـ _next/static → 30 يوم
  location ~* \.(?:css|js|woff2?)$ {
    proxy_pass http://127.0.0.1:$WEB_PORT;
    expires 30d;
    add_header Cache-Control "public, max-age=2592000";
    access_log off;
  }
}
EOF

sudo ln -sf /etc/nginx/sites-available/aqario_web.conf /etc/nginx/sites-enabled/aqario_web.conf

### 5) اختبار وإعادة التحميل
sudo nginx -t
sudo systemctl reload nginx
say "Nginx reloaded."

### 6) ملخص
say "Hardening done: Rate limit + Brotli(if available) + Cache-Control + Security Headers."
echo "• API:    https://$DOMAIN_API/api/health"
echo "• WEB:    https://$DOMAIN_WEB"
echo "• Logs:   sudo tail -f /var/log/nginx/access.log /var/log/nginx/error.log"
