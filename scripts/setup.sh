#!/bin/bash
set -euo pipefail

APP_DIR="/opt/devops-app"
APP_USER="devops"
REPO_URL="https://github.com/ganeshoraon707-Luffy/DevOps-Endterm.git"

echo "======================================"
echo " DEVOPS SERVER AUTOMATED DEPLOYMENT"
echo "======================================"

if [ "$EUID" -ne 0 ]; then
    echo "Please run this script with sudo."
    exit 1
fi

echo "[1/8] Installing required packages..."
apt-get update
apt-get install -y git python3 python3-venv python3-pip nginx curl

echo "[2/8] Preparing application user and directories..."
if ! id "$APP_USER" >/dev/null 2>&1; then
    useradd --system --create-home --shell /usr/sbin/nologin "$APP_USER"
fi

mkdir -p "$APP_DIR"/{app,config,docs,logs,scripts}

echo "[3/8] Retrieving application source..."

if [ ! -f "$APP_DIR/app/app.py" ]; then
    TEMP_DIR="$(mktemp -d)"
    git clone --depth 1 "$REPO_URL" "$TEMP_DIR/repo"

    if [ ! -f "$TEMP_DIR/repo/app/app.py" ]; then
        echo "Application source not found in repository."
        rm -rf "$TEMP_DIR"
        exit 1
    fi

    cp "$TEMP_DIR/repo/app/app.py" "$APP_DIR/app/app.py"
    cp "$TEMP_DIR/repo/requirements.txt" "$APP_DIR/requirements.txt"
    rm -rf "$TEMP_DIR"
fi

if [ ! -f "$APP_DIR/requirements.txt" ]; then
    echo "requirements.txt is missing."
    exit 1
fi

echo "[4/8] Preparing Python virtual environment..."
if [ ! -x "$APP_DIR/venv/bin/python" ]; then
    python3 -m venv "$APP_DIR/venv"
fi

"$APP_DIR/venv/bin/python" -m pip install --upgrade pip
"$APP_DIR/venv/bin/python" -m pip install -r "$APP_DIR/requirements.txt"

echo "[5/8] Configuring Gunicorn systemd service..."
cat > /etc/systemd/system/devops-app.service <<EOF
[Unit]
Description=DevOps Flask Application
After=network.target

[Service]
User=$APP_USER
Group=$APP_USER
WorkingDirectory=$APP_DIR/app
Environment="PATH=$APP_DIR/venv/bin"
Environment="APP_NAME=DevOps Server Monitor"
ExecStart=$APP_DIR/venv/bin/gunicorn --workers 1 --timeout 60 --bind 127.0.0.1:8000 app:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

echo "[6/8] Configuring Nginx reverse proxy..."
cat > /etc/nginx/sites-available/devops-app <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

ln -sfn /etc/nginx/sites-available/devops-app /etc/nginx/sites-enabled/devops-app
rm -f /etc/nginx/sites-enabled/default

echo "[7/8] Applying permissions and starting services..."
chown -R "$APP_USER:$APP_USER" "$APP_DIR"
chmod 750 "$APP_DIR"
nginx -t

systemctl daemon-reload
systemctl enable --now devops-app
systemctl enable --now nginx
systemctl reload nginx

echo "[8/8] Verifying deployment..."
systemctl is-active --quiet devops-app
systemctl is-active --quiet nginx
curl -fsS http://127.0.0.1/health

echo
echo "======================================"
echo " DEPLOYMENT COMPLETED SUCCESSFULLY"
echo "======================================"
echo "Application: http://127.0.0.1/"
echo "Health: http://127.0.0.1/health"