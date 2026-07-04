# Building breve on a modern system (2020s)

This branch patches the 2015 `jonklein/breve` source so it builds and runs on a
current toolchain (tested: Ubuntu 20.04, GCC 9, arm64 **and** x86_64, Mesa
software OpenGL, PortAudio v19). The original code assumes a ~2008 environment.

## Quick start (Docker, with a live in-browser view)

```sh
docker build -t breve -f docker/Dockerfile .

# run any .tz; the mounted folder is the working dir inside the container
docker run -d --name breve-live -p 127.0.0.1:6080:6080 \
    -v "$PWD/demos/Braitenberg":/work breve /work/Braitenberg.tz
open http://localhost:6080/vnc.html            # macOS; or just open in a browser
```

Drag to orbit the camera. Restart the sim with `docker restart breve-live`,
stop with `docker rm -f breve-live`.

To render a simulation to an animated GIF instead of viewing it live:

```sh
docker run --rm -v "$PWD/demos/Braitenberg":/work \
    --entrypoint /usr/local/bin/render.sh breve /work/Braitenberg.tz 60 out.gif
```

## Building without Docker

Install the dependencies (Debian/Ubuntu names):

```
build-essential autoconf automake libtool flex bison pkg-config m4 gawk
libode-dev libgsl-dev libpng-dev libjpeg-dev libtiff-dev
libexpat1-dev zlib1g-dev libbz2-dev
libsndfile1-dev portaudio19-dev libosmesa6-dev
freeglut3-dev libglu1-mesa-dev libgl1-mesa-dev libgl1-mesa-dri
libxmu-dev libxi-dev libxext-dev libx11-dev
```

Then:

```sh
bash docker/build.sh        # autoreconf, refresh config.guess/sub, configure, make
export BREVE_CLASS_PATH="$PWD/lib/classes"
./bin/breve -x -u -t 10 demos/Braitenberg/Braitenberg.tz   # -x = headless
```

## What was changed, and why

Four source fixes (see this branch's diff):

1. **`include/breve/slutil.h`** — `DLLEXPORT` expanded to
   `__attribute__((visibility("default")))`, which is illegal *before*
   `extern "C"` on modern g++. Made it empty (this is a static engine build).
2. **`include/breve/sound.h`, `kernel/sound.cc`** — PortAudio **v18 → v19** API:
   `PortAudioStream`→`PaStream`, `PaTimestamp`→`PaTime`, the new stream-callback
   signature (`PaStreamCallbackTimeInfo*` + `PaStreamCallbackFlags`),
   `Pa_OpenDefaultStream` dropped its `numberOfBuffers` argument, and
   `Pa_StreamActive`→`Pa_IsStreamActive`.
3. **`include/breve/sound.h`** — forward-declare `brSoundData` /
   `brSoundPlayer`, which `brSoundMixer` references before they're defined.
4. **`kernel/internalFunctions/breveFunctionsSound.cc`** — `_soundMixer` is a
   pointer but the (rarely built) sound path dereferenced it with `.` not `->`.

Build-environment bits (handled by `docker/build.sh`, not committed to source):

- refresh the 2002-era `config.guess` / `config.sub` so `configure` recognizes
  aarch64;
- configure a **full** build (not `--enable-engineonly`, which skips
  sndfile/PortAudio) with Python 2 disabled;
- link `-lpthread -ldl`, which the old pthread autoconf macro misses on modern
  glibc.

## Notes

- Rendering uses **software OpenGL** (Mesa llvmpipe), so no GPU is required and
  it runs headless. There's no audio device in a container, but `.wav`s still
  load via libsndfile — which is what simulations that use sound require to run.
- The `docker/` scripts default to `Zombies.tz`-style usage but take any `.tz`.
