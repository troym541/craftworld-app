# Package the already-built Linux client. Keep its corresponding source beside the AppImage.
ARG BUILD_IMAGE=craftworld-app-mq344-linux:5.18.1-cw2
FROM ${BUILD_IMAGE}
ARG CW_VER
# cw4 on: the portable tar.gz is the AppDir tree (bundled libs + launcher), not the Debian-linked bare build
ARG CW_PORTABLE_FROM_APPDIR=
RUN apt-get update && apt-get install -y --no-install-recommends file && rm -rf /var/lib/apt/lists/*
COPY linux-appimage/ /appimage/
WORKDIR /appimage
RUN --network=none set -eu; \
    sha256sum -c tools.sha256; \
    chmod +x appimagetool linuxdeploy AppRun; \
    bundle="craftworld-${CW_VER}-linux-x86_64"; \
    mkdir -p AppDir/usr; \
    tar -xzf "/out/${bundle}.tar.gz" -C AppDir/usr --strip-components=1; \
    mv AppDir/usr/craftworld AppDir/usr/launch-craftworld; \
    cp AppDir/usr/builtin/craftworld_menu/icon.png craftworld.png; \
    ./linuxdeploy --appimage-extract-and-run --appdir AppDir \
        --deploy-deps-only AppDir/usr/bin/luanti --desktop-file craftworld.desktop \
        --icon-file craftworld.png --custom-apprun AppRun; \
    ARCH=x86_64 ./appimagetool --appimage-extract-and-run --runtime-file runtime-x86_64 \
        --no-appstream AppDir "/out/${bundle}.AppImage"; \
    if [ -n "${CW_PORTABLE_FROM_APPDIR:-}" ]; then \
      rm -rf /tmp/portable; mkdir -p "/tmp/portable/${bundle}"; cp -a AppDir/usr/. "/tmp/portable/${bundle}/"; \
      rm "/tmp/portable/${bundle}/launch-craftworld"; install -m 755 craftworld-portable "/tmp/portable/${bundle}/craftworld"; \
      tar -C /tmp/portable --owner=0 --group=0 -czf "/out/${bundle}.tar.gz" "${bundle}"; rm -rf /tmp/portable; \
    fi; \
    cd /out; sha256sum ./*.AppImage ./*.tar.gz > SHA256SUMS; sha256sum -c SHA256SUMS
