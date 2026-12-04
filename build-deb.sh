#!/usr/bin/env bash
# Build a .deb package for psiphon-linux (amd64).
# Downloads the official Psiphon tunnel core and packages it.
set -euo pipefail

VERSION="${VERSION:-1.0.0}"
ARCH="amd64"
PKG="psiphon-linux_${VERSION}_${ARCH}"
BASE_URL="https://raw.githubusercontent.com/Psiphon-Labs/psiphon-tunnel-core-binaries/master/linux"
BIN="psiphon-tunnel-core-x86_64"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/$PKG/DEBIAN" "$WORK/$PKG/usr/bin" "$WORK/$PKG/usr/lib/psiphon" "$WORK/$PKG/etc/psiphon" \
  "$WORK/$PKG/etc/systemd/system" "$WORK/$PKG/usr/share/applications" \
  "$WORK/$PKG/usr/share/icons/hicolor/256x256/apps" \
  "$WORK/$PKG/usr/share/psiphon"

echo "== Downloading Psiphon tunnel core =="
curl -fL --retry 5 --retry-all-errors -o "$WORK/$BIN" "$BASE_URL/$BIN"
chmod 0755 "$WORK/$BIN"
install -m 0755 "$WORK/$BIN" "$WORK/$PKG/usr/lib/psiphon/psiphon-tunnel-core"

echo "== Downloading Psiphon Windows client (GUI) =="
GUI_BIN="psiphon3.exe"
GUI_URL="https://psiphon.ca/psiphon3.exe"
curl -fL --retry 5 --retry-all-errors -o "$WORK/$GUI_BIN" "$GUI_URL"
install -m 0644 "$WORK/$GUI_BIN" "$WORK/$PKG/usr/share/psiphon/psiphon3.exe"

install -m 0755 "$ROOT/psiphon" "$WORK/$PKG/usr/bin/psiphon"
install -m 0755 "$ROOT/psiphon-gui" "$WORK/$PKG/usr/bin/psiphon-gui"
install -m 0644 "$ROOT/psiphon.config" "$WORK/$PKG/etc/psiphon/psiphon.config"
install -m 0644 "$ROOT/psiphon.service" "$WORK/$PKG/etc/systemd/system/psiphon.service"
install -m 0644 "$ROOT/psiphon.desktop" "$WORK/$PKG/usr/share/applications/psiphon.desktop"
install -m 0644 "$ROOT/icons/psiphon.png" "$WORK/$PKG/usr/share/icons/hicolor/256x256/apps/psiphon.png"

cat > "$WORK/$PKG/DEBIAN/control" <<EOF
Package: psiphon-linux
Version: $VERSION
Section: net
Priority: optional
Architecture: $ARCH
Maintainer: yashar-limit <yashar-limit@users.noreply.github.com>
Depends: wine, wine32, ca-certificates
Description: Psiphon circumvention tool for Linux
 Packages the official Psiphon Windows client (full GUI) run under Wine,
 plus the Linux tunnel core for headless/service use. Exposes a local
 HTTP (8081) and SOCKS (1081) proxy.
 .
 Upstream tunnel core: Psiphon-Labs/psiphon-tunnel-core-binaries (x86_64).
Homepage: https://github.com/yashar-limit/psiphon-linux
EOF

printf '/etc/psiphon/psiphon.config\n' > "$WORK/$PKG/DEBIAN/conffiles"

cat > "$WORK/$PKG/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
mkdir -p /etc/psiphon
mkdir -p /var/lib/psiphon
chmod 0755 /var/lib/psiphon
if command -v systemctl >/dev/null 2>&1; then
  systemctl daemon-reload >/dev/null 2>&1 || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
fi
exit 0
EOF

cat > "$WORK/$PKG/DEBIAN/prerm" <<'EOF'
#!/bin/sh
set -e
if command -v systemctl >/dev/null 2>&1; then
  systemctl stop psiphon >/dev/null 2>&1 || true
  systemctl disable psiphon >/dev/null 2>&1 || true
fi
exit 0
EOF

cat > "$WORK/$PKG/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
if command -v systemctl >/dev/null 2>&1; then
  systemctl daemon-reload >/dev/null 2>&1 || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications >/dev/null 2>&1 || true
fi
exit 0
EOF

chmod 0755 "$WORK/$PKG/DEBIAN/postinst" "$WORK/$PKG/DEBIAN/prerm" "$WORK/$PKG/DEBIAN/postrm"

OUT="$ROOT/${PKG}.deb"
fakeroot dpkg-deb --build --root-owner-group "$WORK/$PKG" "$OUT"
echo "Built: $OUT"