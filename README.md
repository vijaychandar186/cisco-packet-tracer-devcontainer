# Cisco Packet Tracer in GitHub Codespaces

Run Cisco Packet Tracer in a GitHub Codespace and access it from any browser via noVNC — no local install needed.

---

## Requirements

- A GitHub account with Codespaces access
- A [Cisco NetAcad](https://www.netacad.com/) account (free) for login

---

## Repo Structure

```
cisco-packet-tracer/
├── .gitattributes              ← tells Git LFS to track the .deb
├── .gitignore
├── start.sh                    ← run this after the codespace builds
├── PacketTracer.deb            ← stored in Git LFS (~391 MB)
└── .devcontainer/
    ├── devcontainer.json       ← codespace config
    └── setup.sh                ← runs automatically on first build
```

---

## First-Time Setup (pushing to GitHub)

1. **Install Git LFS locally** (only needed once):
   ```bash
   git lfs install
   ```

2. **Clone and push:**
   ```bash
   git clone https://github.com/<your-username>/cisco-packet-tracer
   cd cisco-packet-tracer
   git add .
   git commit -m "Initial commit"
   git push origin main
   ```

---

## Usage

### 1. Open a Codespace

Go to your repo on GitHub → click **Code** → **Codespaces** → **Create codespace on main**.

The devcontainer will automatically:
- Pull `PacketTracer.deb` from Git LFS
- Install all dependencies (Xvfb, x11vnc, noVNC, Firefox ESR, Qt libs)
- Install and extract the AppImage to `/opt/pt/` (FUSE is not available in Codespaces)

This takes **3–5 minutes** on first build.

### 2. Start Packet Tracer

```bash
bash start.sh
```

### 3. Open in Browser

```
https://<your-codespace-name>-6080.app.github.dev/vnc.html
```

VNC password: **password**

### 4. Log In

- Click **Login** in the PT window — Firefox will open automatically
- Sign in with your **NetAcad account**
- Packet Tracer will load once authentication completes

---

## Working with .pkt Files

VNC does not support drag and drop from your local machine.

### Upload a .pkt file

In VS Code, right-click the file explorer → **Upload...** → select your `.pkt` file. It will land in `/workspaces/cisco-packet-tracer/`.

Then in PT, use **File → Open** and type the path:

```
/workspaces/cisco-packet-tracer/yourfile.pkt
```

Or open directly from the terminal:

```bash
DISPLAY=:1 /opt/pt/squashfs-root/AppRun /workspaces/cisco-packet-tracer/yourfile.pkt &
```

### Save a .pkt file

In PT, use **File → Save As** and enter:

```
/workspaces/cisco-packet-tracer/yourfile.pkt
```

Then right-click the file in VS Code explorer → **Download**.

---

## Killing All Processes

```bash
pkill -f PacketTracer; pkill -f AppRun; pkill x11vnc; pkill Xvfb; pkill openbox; pkill websockify
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
```

Then run `bash start.sh` again.

---

## How It Works

| Component | Role |
|-----------|------|
| `Xvfb` | Virtual display (replaces physical monitor) |
| `x11vnc` | Exposes the virtual display over VNC |
| `noVNC + websockify` | Converts VNC to WebSocket so a browser can connect |
| `openbox` | Lightweight window manager |
| `firefox-esr` | Handles the NetAcad OAuth login flow |
| `AppImage --appimage-extract` | Extracts PT since FUSE is unavailable in containers |

---

## Notes

- Base image: `mcr.microsoft.com/devcontainers/base:ubuntu-22.04`
- VNC on port `5901` internally; noVNC proxies to port `6080`
- VNC password is hardcoded as `password` — change it in `start.sh` if needed
- Firefox ESR is installed via `ppa:mozillateam/ppa` (not in default Ubuntu 22.04 repos)
