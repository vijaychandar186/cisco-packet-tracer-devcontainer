#!/bin/bash
set -e

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo ">>> Pulling PacketTracer.deb from Git LFS..."
git lfs install
git -C "$REPO_DIR" lfs pull --include="PacketTracer.deb"
[ -s "$REPO_DIR/PacketTracer.deb" ] || { echo "ERROR: PacketTracer.deb not found or empty."; exit 1; }

echo ">>> Installing dependencies..."
sudo apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    xvfb x11vnc novnc websockify openbox xterm x11-utils dbus-x11 python3-xdg \
    software-properties-common gnupg \
    libgl1-mesa-glx libglu1-mesa libpulse0 libxtst6 libxi6 libnss3 libxss1 \
    libasound2 libatk-bridge2.0-0 libgtk-3-0 libgbm1 libxcb-xinerama0 \
    libqt5widgets5 libqt5gui5 libqt5network5 libqt5printsupport5 \
    libqt5qml5 libqt5quick5 libqt5sql5 libqt5multimedia5

echo ">>> Installing Firefox ESR..."
sudo add-apt-repository ppa:mozillateam/ppa -y
sudo apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y firefox-esr
sudo update-alternatives --install /usr/bin/x-www-browser x-www-browser /usr/bin/firefox-esr 100
sudo update-alternatives --set x-www-browser /usr/bin/firefox-esr

echo ">>> Installing Packet Tracer..."
sudo dpkg -i "$REPO_DIR/PacketTracer.deb" || true
sudo apt-get -f install -y

echo ">>> Extracting AppImage to /opt/pt/..."
sudo chmod +x /opt/pt/packettracer.AppImage
cd /opt/pt && /opt/pt/packettracer.AppImage --appimage-extract

echo ">>> Done. Binary: /opt/pt/squashfs-root/AppRun"
