#!/bin/bash
# Instala Kinkmatic como servicio systemd (arranque al encender)
set -euo pipefail

USER_NAME="${SUDO_USER:-$USER}"
HOME_DIR=$(eval echo "~$USER_NAME")
# Preferir ~/kinkmatic si existe; si no, el directorio del repo actual
if [ -d "$HOME_DIR/kinkmatic" ]; then
  APP_DIR="$HOME_DIR/kinkmatic"
else
  APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
fi
SERVICE_PATH="/etc/systemd/system/kinkmatic.service"

echo "Usuario: $USER_NAME"
echo "App:     $APP_DIR"

# Dependencias
sudo apt-get update -qq
sudo apt-get install -y python3-flask python3-rpi.gpio 2>/dev/null || true
pip3 install --user -r "$APP_DIR/requirements.txt" 2>/dev/null || true

# Añadir usuario al grupo gpio
sudo usermod -aG gpio "$USER_NAME" || true

# Crear unit
sudo tee "$SERVICE_PATH" > /dev/null <<EOF
[Unit]
Description=Kinkmatic - control de relés
After=network.target

[Service]
Type=simple
User=$USER_NAME
WorkingDirectory=$APP_DIR
ExecStart=/usr/bin/python3 $APP_DIR/app.py
Restart=on-failure
RestartSec=3
Environment=PYTHONUNBUFFERED=1
SupplementaryGroups=gpio

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable kinkmatic.service
sudo systemctl restart kinkmatic.service
sudo systemctl status kinkmatic.service --no-pager

echo ""
echo "Listo. Arranca solo al encender la Pi."
echo "Web: http://$(hostname -I | awk '{print $1}'):666"
echo "Logs: journalctl -u kinkmatic -f"
