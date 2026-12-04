#!/bin/bash
set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    exec sudo bash "$0" "$@"
fi

getent group input >/dev/null || groupadd input

install -d -m 755 /etc/udev/rules.d

cat > /etc/udev/rules.d/70-hid-access.rules <<'EOF'
KERNEL=="hidraw*", SUBSYSTEM=="hidraw", MODE="0660", GROUP="input"
EOF

usermod -aG input "${SUDO_USER:-$(logname)}"

udevadm control --reload-rules
udevadm trigger --subsystem-match=hidraw

echo "HID access configured. Log out and log in again."
