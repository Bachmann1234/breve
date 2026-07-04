# Builds breve from this patched source tree and runs .tz simulations, with a
# live in-browser view (noVNC). Works on Apple Silicon (arm64) and x86_64.
#
#   docker build -t breve -f docker/Dockerfile .
#   docker run -d --name breve-live -p 127.0.0.1:6080:6080 \
#       -v "$PWD/demos":/work breve /work/Braitenberg/Braitenberg.tz
#   open http://localhost:6080/vnc.html
FROM ubuntu:20.04
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential autoconf automake libtool flex bison pkg-config m4 gawk \
      libode-dev libgsl-dev libpng-dev libjpeg-dev libtiff-dev \
      libexpat1-dev zlib1g-dev libbz2-dev \
      libsndfile1-dev portaudio19-dev libosmesa6-dev \
      freeglut3-dev libglu1-mesa-dev libgl1-mesa-dev libgl1-mesa-dri \
      libxmu-dev libxi-dev libxext-dev libx11-dev \
      xvfb x11-utils imagemagick x11vnc novnc websockify \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . /src
RUN bash docker/build.sh

ENV BREVE_CLASS_PATH=/src/lib/classes
RUN cp docker/live.sh docker/render.sh /usr/local/bin/ \
  && chmod +x /usr/local/bin/live.sh /usr/local/bin/render.sh

WORKDIR /work
ENTRYPOINT ["/usr/local/bin/live.sh"]
