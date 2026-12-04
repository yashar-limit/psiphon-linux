# Psiphon for Linux (Zorin OS / Ubuntu / Debian)

A Linux port of the Psiphon circumvention tool. The Windows client
(`psiphon3.exe`) is a GUI wrapper around Psiphon's Go tunnel core; this
repository packages the **official Linux build** of that same core together
with a config, launcher, systemd service and desktop entry so it runs
natively on Zorin OS / Ubuntu / Debian.

The application icon bundled here was extracted from the official Windows
installer at `https://psiphon.ca/psiphon3.exe` (UPX-packed PE, resources
extracted with `wrestool`/`icotool`).

## What you get

- The **original Psiphon graphical client** (Windows build) running under Wine — full GUI, region selection, connection status, etc.
- `/usr/share/psiphon/psiphon3.exe` — the Psiphon Windows client (run via Wine)
- `/usr/bin/psiphon-gui` — launcher for the graphical client
- `/usr/lib/psiphon/psiphon-tunnel-core` — official Psiphon tunnel core (x86_64), for headless/service use
- `/usr/bin/psiphon` — console launcher (runs the core with `/etc/psiphon/psiphon.config`)
- `/etc/psiphon/psiphon.config` — config (edit `EgressRegion` to pick a country)
- `psiphon.service` — optional systemd unit (headless)
- A desktop entry + icon so Psiphon appears in the app menu

Once running, Psiphon exposes a local proxy:
- HTTP/HTTPS: `127.0.0.1:8081`
- SOCKS 4/5:   `127.0.0.1:1081`

## Download (.deb)

A pre-built package is available on the [Releases](https://github.com/yashar-limit/psiphon-linux/releases) page.

```bash
wget https://github.com/yashar-limit/psiphon-linux/releases/latest/download/psiphon-linux_1.0.0_amd64.deb
apt install ./psiphon-linux_1.0.0_amd64.deb
systemctl enable --now psiphon
```

## Install (Zorin OS / Ubuntu / Debian)

```bash
git clone https://github.com/yashar-limit/psiphon-linux.git
cd psiphon-linux
sudo bash install.sh
```

## Start

Graphical client (recommended):

- Click **Psiphon** in the app menu, or run `psiphon-gui`.
- On first launch Wine initialises a private prefix (may take a few seconds).

Headless / background service:

```bash
sudo systemctl enable --now psiphon
sudo systemctl status psiphon
```

Note: the GUI and the headless service both bind ports 8081/1081, so run only one at a time.

## Use the proxy

Point your browser/apps at `127.0.0.1:8081` (HTTP) or `127.0.0.1:1081`
(SOCKS5). Verify with https://whatismyipaddress.com.

## Choose a region

Edit `/etc/psiphon/psiphon.config` and set `EgressRegion` to a country code,
e.g. `"US"`, `"GB"`, `"DE"`, `"JP"`, `"CA"`. Leave it empty for automatic.

## Uninstall

```bash
sudo bash uninstall.sh
```

## Notes

- Only 64-bit (x86_64) is supported, matching Psiphon's Linux builds.
- The binary is downloaded at install time from the official
  `Psiphon-Labs/psiphon-tunnel-core-binaries` repository, so you always get
  the latest upstream build.
- Psiphon tunnel core is GPL-3.0 (see `LICENSE`).
- This is the console core only; there is no GUI on Linux (the Windows GUI
  is not portable). A desktop entry is provided that launches the core in a
  terminal.

## Files

- `install.sh` — installer
- `uninstall.sh` — uninstaller
- `psiphon` — launcher
- `psiphon.config` — default config
- `psiphon.service` — systemd unit
- `psiphon.desktop` — desktop entry
- `icons/psiphon.png` — icon extracted from `psiphon3.exe`
- `LICENSE` — GPL-3.0