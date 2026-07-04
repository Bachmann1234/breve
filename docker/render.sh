#!/bin/bash
# Runs a breve .tz simulation under a virtual X display with software OpenGL,
# captures frames, and assembles an animated GIF next to the .tz file.
#
#   render.sh [sim.tz] [run-seconds] [gif-name]
#
set -euo pipefail
SIM="${1:-/work/Zombies.tz}"
RUN_SECONDS="${2:-60}"
GIF="${3:-out.gif}"

export DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1
# silence ALSA card probing (no audio device in a container)
printf 'pcm.!default { type null }\nctl.!default { type null }\n' > /root/.asoundrc

Xvfb :99 -screen 0 820x820x24 >/tmp/xvfb.log 2>&1 &
sleep 2

cd "$(dirname "$SIM")"
echo ">> running $(basename "$SIM") in breve for ${RUN_SECONDS}s ..."
/src/bin/breve -u -s 800x800 -t "$RUN_SECONDS" "$(basename "$SIM")" >/tmp/sim.log 2>&1 &
sleep 3

mkdir -p /tmp/frames && rm -f /tmp/frames/*.png
for i in $(seq -w 1 45); do
  import -window root "/tmp/frames/f_$i.png" 2>/dev/null || true
  sleep 0.35
done

convert -delay 9 -loop 0 /tmp/frames/f_*.png -resize 480x480 -layers Optimize "$(dirname "$SIM")/$GIF"
echo ">> wrote $(dirname "$SIM")/$GIF"
grep -viE 'ALSA|narrowing|warning:' /tmp/sim.log | tail -3 || true
