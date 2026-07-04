#!/bin/bash
# Runs a breve .tz simulation live with software OpenGL on a virtual display,
# and serves it BOTH as raw VNC (:5900) and in-browser via noVNC (:6080).
# Open http://localhost:6080/vnc.html in a browser to watch/interact.
#   live.sh [sim.tz]
set -euo pipefail
SIM="${1:-/work/Zombies.tz}"

export DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1
printf 'pcm.!default { type null }\nctl.!default { type null }\n' > /root/.asoundrc

# clear any stale X lock so `docker restart` works (container fs persists /tmp)
rm -f /tmp/.X99-lock /tmp/.X11-unix/X99 2>/dev/null || true

Xvfb :99 -screen 0 900x900x24 >/tmp/xvfb.log 2>&1 &
sleep 2

cd "$(dirname "$SIM")"
# no -t: run indefinitely so you can watch/interact until you quit
/src/bin/breve -u -s 900x900 "$(basename "$SIM")" >/tmp/sim.log 2>&1 &
sleep 2

# raw VNC (for native VNC clients), localhost only
x11vnc -display :99 -forever -shared -localhost -nopw -rfbport 5900 -quiet -bg

echo ">> breve is live. Open http://localhost:6080/vnc.html in your browser."
# noVNC in the browser — bypasses macOS Screen Sharing's own-screen restriction
exec websockify --web=/usr/share/novnc 6080 localhost:5900
