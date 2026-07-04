#!/bin/bash
# Build breve from this (already-patched) source tree on a modern toolchain.
# The source fixes for GCC 9 / PortAudio v19 are committed on this branch; this
# script only handles the build-environment bits.
set -euo pipefail

# Regenerate configure; the bundled autotools helpers are from 2002 and don't
# know aarch64, so refresh config.guess/config.sub afterwards.
autoreconf -fi
for f in config.guess config.sub; do
  cp "$(find /usr/share -name "$f" | head -1)" "./$f"
done

# Full engine (NOT --enable-engineonly, which skips sound); Python 2 disabled.
./configure --enable-python=no --build="$(sh ./config.guess)"

# The 2008 pthread autoconf macro fails on modern glibc; add the libs by hand.
sed -i '/^LIBS/ s/$/ -lpthread -ldl/' Makefile

make -j"$(nproc)"
echo "=== built: $(ls -la bin/breve) ==="
