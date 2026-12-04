#!/usr/bin/env bash
# Installer for Psiphon on Linux (Zorin OS / Ubuntu / Debian).
# Downloads the official Psiphon tunnel core binary and sets up a
# config, launcher, systemd service and desktop entry.
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "This installer must run as root. Use: sudo bash install.sh" >&2
  exit 1
fi

ARCH="$(uname -m)"
case "$ARCH" in
  x86_64) BIN="psiphon-tunnel-core-x86_64" ;;
  *) echo "Unsupported architecture: $ARCH (only x86_64 supported)" >&2; exit 1 ;;
esac

BASE_URL="https://raw.githubusercontent.com/Psiphon-Labs/psiphon-tunnel-core-binaries/master/linux"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "== Downloading Psiphon tunnel core ($BIN) =="
curl -fL --retry 5 --retry-all-errors -o "$TMP/$BIN" "$BASE_URL/$BIN"
chmod 755 "$TMP/$BIN"

echo "== Installing binary =="
mkdir -p /usr/lib/psiphon
install -m 0755 "$TMP/$BIN" /usr/lib/psiphon/psiphon-tunnel-core

echo "== Downloading Psiphon Windows client (GUI) =="
curl -fL --retry 5 --retry-all-errors -o "$TMP/psiphon3.exe" "https://psiphon.ca/psiphon3.exe"
mkdir -p /usr/share/psiphon
install -m 0644 "$TMP/psiphon3.exe" /usr/share/psiphon/psiphon3.exe

echo "== Installing config =="
mkdir -p /etc/psiphon
if [ ! -f /etc/psiphon/psiphon.config ]; then
  install -m 0644 "$SCRIPT_DIR/psiphon.config" /etc/psiphon/psiphon.config
else
  echo "Keeping existing /etc/psiphon/psiphon.config"
fi

echo "== Installing launcher =="
install -m 0755 "$SCRIPT_DIR/psiphon" /usr/bin/psiphon
install -m 0755 "$SCRIPT_DIR/psiphon-gui" /usr/bin/psiphon-gui

echo "== Installing systemd service =="
install -m 0644 "$SCRIPT_DIR/psiphon.service" /etc/systemd/system/psiphon.service
mkdir -p /var/lib/psiphon
chmod 0755 /var/lib/psiphon
systemctl daemon-reload || true

echo "== Installing desktop entry & icon =="
install -m 0644 "$SCRIPT_DIR/psiphon.desktop" /usr/share/applications/psiphon.desktop
mkdir -p /usr/share/icons/hicolor/256x256/apps
install -m 0644 "$SCRIPT_DIR/icons/psiphon.png" /usr/share/icons/hicolor/256x256/apps/psiphon.png
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications 2>/dev/null || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true
fi

echo
echo "Installation complete."
echo "  Start manually:   sudo psiphon"
echo "  Or as a service:  sudo systemctl enable --now psiphon"
echo "  HTTP proxy:       127.0.0.1:8081"
echo "  SOCKS proxy:      127.0.0.1:1081"
echo "  Config file:      /etc/psiphon/psiphon.config (edit EgressRegion there)"