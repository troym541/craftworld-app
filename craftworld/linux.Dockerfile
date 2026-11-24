# Craft World app, Linux desktop build from this repository (Luanti 5.18.0 + the Craft World changes).
# Same dependency list as the engine's own Linux build recipe.
#   docker build -f craftworld/linux.Dockerfile --build-arg CW_VER=5.18.0-cw1 -t craftworld-app-linux .
# Output inside the image: /out/craftworld-<ver>-linux-x86_64.tar.gz (run-in-place bundle) and /out/SHA256SUMS.
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    g++ make libc6-dev cmake libpng-dev libjpeg-dev libgl1-mesa-dev libsqlite3-dev libogg-dev libvorbis-dev \
    libopenal-dev libcurl4-gnutls-dev libfreetype-dev zlib1g-dev libgmp-dev libjsoncpp-dev libzstd-dev libzip-dev \
    libluajit-5.1-dev gettext libsdl2-dev ca-certificates && rm -rf /var/lib/apt/lists/*
COPY . /src
WORKDIR /src
ARG CW_VER=5.18.0-cw1
ARG CW_EXTRA=cw1
RUN cmake . -DRUN_IN_PLACE=TRUE -DBUILD_SERVER=FALSE -DBUILD_CLIENT=TRUE -DBUILD_UNITTESTS=FALSE \
      -DENABLE_UPDATE_CHECKER=FALSE -DENABLE_GETTEXT=FALSE -DVERSION_EXTRA="$CW_EXTRA" -DCMAKE_BUILD_TYPE=Release \
 && make -j"$(nproc)" && ls -la bin
RUN set -e; B="craftworld-${CW_VER}-linux-x86_64"; mkdir -p "/out/$B"; \
    cp -a bin builtin client fonts textures LICENSE.txt COPYING.LESSER README.md CRAFTWORLD_NOTICE.txt "/out/$B/"; \
    printf '#!/bin/sh\n# Craft World app launcher (run-in-place bundle)\ncd "$(dirname "$0")" && exec ./bin/luanti "$@"\n' > "/out/$B/craftworld"; \
    chmod 755 "/out/$B/craftworld"; tar -C /out -czf "/out/$B.tar.gz" "$B"; rm -rf "/out/$B"; \
    cd /out && sha256sum *.tar.gz > SHA256SUMS && cat SHA256SUMS
