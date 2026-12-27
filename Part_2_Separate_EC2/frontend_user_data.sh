#!/bin/bash
set -euxo pipefail

exec > >(tee /var/log/frontend-user-data.log) 2>&1

apt-get update -y
apt-get install -y nodejs npm

mkdir -p /opt/express-frontend/public

echo '${frontend_server_b64}' | base64 -d > /opt/express-frontend/server.js
echo '${package_json_b64}' | base64 -d > /opt/express-frontend/package.json
echo '${index_html_b64}' | base64 -d > /opt/express-frontend/public/index.html

cd /opt/express-frontend
npm install --omit=dev

cat > /etc/systemd/system/express.service <<'EOF'
[Unit]
Description=Express Frontend
After=network.target

[Service]
WorkingDirectory=/opt/express-frontend
Environment=PORT=3000
Environment=BACKEND_URL=http://${backend_private_ip}:5000
ExecStart=/usr/bin/node server.js
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable express
systemctl start express