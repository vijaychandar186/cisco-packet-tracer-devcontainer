#!/bin/bash
set -e

pkill -f PacketTracer 2>/dev/null || true
pkill -f AppRun       2>/dev/null || true
pkill x11vnc          2>/dev/null || true
pkill openbox         2>/dev/null || true
pkill Xvfb            2>/dev/null || true
pkill websockify      2>/dev/null || true
sleep 1
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1

echo ">>> Starting Xvfb..."
Xvfb :1 -screen 0 1280x800x24 &
sleep 2

echo ">>> Starting Openbox..."
DISPLAY=:1 openbox-session &
sleep 2

echo ">>> Starting x11vnc..."
mkdir -p "$HOME/.vnc"
x11vnc -display :1 -passwd password -rfbport 5901 -forever -noxdamage -quiet &
sleep 2

echo ">>> Starting noVNC..."
websockify --web=/usr/share/novnc 6080 localhost:5901 &
sleep 2

echo ">>> Launching Cisco Packet Tracer..."
DISPLAY=:1 QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --disable-gpu --disable-dev-shm-usage" \
  nohup /opt/pt/squashfs-root/AppRun >/tmp/packettracer.log 2>&1 &

echo ""
echo "======================================================"
echo "  Packet Tracer is ready!"
echo "  Open: https://<codespace-name>-6080.app.github.dev/vnc.html"
echo "  VNC password: password"
echo "======================================================"
