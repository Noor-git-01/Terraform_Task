#!/bin/bash
set -euxo pipefail

exec > >(tee /var/log/backend-user-data.log) 2>&1

apt-get update -y
apt-get install -y python3 python3-venv python3-pip

mkdir -p /opt/flask-backend

echo '${backend_app_b64}' | base64 -d > /opt/flask-backend/app.py
echo '${requirements_b64}' | base64 -d > /opt/flask-backend/requirements.txt

python3 -m venv /opt/flask-backend/venv

/opt/flask-backend/venv/bin/pip install -r /opt/flask-backend/requirements.txt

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

systemctl daemon-reload
systemctl enable flask
systemctl start flask