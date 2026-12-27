
#!/bin/bash
set -euxo pipefail

exec > >(tee /var/log/user-data.log) 2>&1

apt-get update -y
apt-get install -y python3 python3-venv python3-pip nodejs npm

mkdir -p /opt/flask-backend
mkdir -p /opt/express-frontend/public

# Decode Flask files
echo '${backend_app_b64}' | base64 -d > /opt/flask-backend/app.py
echo '${requirements_b64}' | base64 -d > /opt/flask-backend/requirements.txt

# Decode Express files
echo '${frontend_server_b64}' | base64 -d > /opt/express-frontend/server.js
echo '${package_json_b64}' | base64 -d > /opt/express-frontend/package.json
echo '${index_html_b64}' | base64 -d > /opt/express-frontend/public/index.html

# Install Flask
python3 -m venv /opt/flask-backend/venv
/opt/flask-backend/venv/bin/pip install -r /opt/flask-backend/requirements.txt

# Install Express
cd /opt/express-frontend
npm install --omit=dev

# Flask systemd service
cat > /etc/systemd/system/flask.service <<'EOF'
[Unit]
Description=Flask Backend
After=network.target

[Service]
WorkingDirectory=/opt/flask-backend
ExecStart=/opt/flask-backend/venv/bin/python app.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Express systemd service
cat > /etc/systemd/system/express.service <<'EOF'
[Unit]
Description=Express Frontend
After=network.target flask.service

[Service]
WorkingDirectory=/opt/express-frontend
Environment=PORT=3000
Environment=BACKEND_URL=http://127.0.0.1:5000
ExecStart=/usr/bin/node server.js
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable flask express
systemctl start flask express

echo "Flask and Express deployment completed"
