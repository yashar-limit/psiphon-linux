#!/usr/bin/env bash
# Uninstaller for the Psiphon Linux install.sh setup.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "This uninstaller must run as root. Use: sudo bash uninstall.sh" >&2
  exit 1
fi

echo "== Stopping service =="
systemctl stop psiphon 2>/dev/null || true
systemctl disable psiphon 2>/dev/null || true

echo "== Removing files =="
rm -f /etc/systemd/system/psiphon.service
rm -f /usr/bin/psiphon /usr/lib/psiphon/psiphon-tunnel-core
rmdir /usr/lib/psiphon 2>/dev/null || true
rm -rf /var/lib/psiphon
rm -f /usr/share/applications/psiphon.desktop
rm -f /usr/share/icons/hicolor/256x256/apps/psiphon.png
rm -rf /etc/psiphon

systemctl daemon-reload || true
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications 2>/dev/null || true
fi

echo "Psiphon uninstalled."