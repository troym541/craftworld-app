# Build Craft World cw5 from the corresponding source at play.klamathliving.com/app/.
FROM debian:12-slim
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    g++ make libc6-dev cmake libpng-dev libjpeg-dev libgl1-mesa-dev libsqlite3-dev libogg-dev libvorbis-dev \
    libopenal-dev libcurl4-gnutls-dev libfreetype-dev zlib1g-dev libgmp-dev libjsoncpp-dev libzstd-dev libzip-dev \
    libluajit-5.1-dev gettext libsdl2-dev git ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
ADD craftworld-5.18.1-cw5-source.tar.gz /source/
ARG BUILD_JOBS=4
RUN cp -a /source/craftworld-5.18.1-cw5-source/. /src/ \
    && cmake . -DRUN_IN_PLACE=FALSE -DCUSTOM_SHAREDIR=. -DBUILD_SERVER=FALSE -DBUILD_CLIENT=TRUE \
       -DBUILD_UNITTESTS=FALSE -DENABLE_UPDATE_CHECKER=FALSE -DENABLE_GETTEXT=FALSE \
       -DVERSION_EXTRA=cw5 -DCMAKE_BUILD_TYPE=Release \
    && cmake --build . --parallel "$BUILD_JOBS"
RUN set -eu; bundle=craftworld-5.18.1-cw5-linux-x86_64; mkdir -p "/out/$bundle"; \
    cp -a bin builtin client fonts textures LICENSE.txt COPYING.LESSER README.md CRAFTWORLD_NOTICE.txt "/out/$bundle/"; \
    printf '%s\n' '#!/bin/sh' '# Craft World app launcher' \
      'export LUANTI_USER_PATH="${LUANTI_USER_PATH:-${XDG_DATA_HOME:-$HOME/.local/share}/craftworld}"' \
      'export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}/craftworld"' \
      'export SDL_VIDEO_ALLOW_SCREENSAVER="${SDL_VIDEO_ALLOW_SCREENSAVER:-1}"' \
      'cd "$(dirname "$0")" && exec ./bin/luanti "$@"' > "/out/$bundle/craftworld"; \
    chmod 755 "/out/$bundle/craftworld"; tar -C /out -czf "/out/$bundle.tar.gz" "$bundle"; \
    rm -rf "/out/$bundle"
