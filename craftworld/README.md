# Rebuilding Craft World 5.18.1

Craft World is based on Luanti `5.18.1` (`d4692a50d06084b2ad422a8c6b050693563225af`). Get the source for your platform and `SHA256SUMS` from <https://play.klamathliving.com/app/>. Verify the downloaded files against that manifest, then unpack the matching source. The sources already have the Craft World patches and assets applied. See `LICENSE.txt`, `COPYING.LESSER`, and `CRAFTWORLD_NOTICE.txt` in each archive for license terms and credits.

| Download | Corresponding source |
|---|---|
| Linux cw5 x86-64 AppImage and portable tar.gz | `craftworld-5.18.1-cw5-source.tar.gz` |
| Windows cw5 x64 portable ZIP | `craftworld-5.18.1-cw5-windows-source.tar.gz` |
| Android cw3 arm64-v8a, armeabi-v7a and x86_64 APKs | `craftworld-5.18.1-cw3-android-release-source.tar.gz` |

## Linux cw5

In the build kit directory, put the Linux source tarball next to `linux-from-source.Dockerfile`. Build for x86-64 with Docker. The Dockerfile starts with Debian 12 and copies in the downloaded source rather than fetching or patching a checkout. You can also replace that archive with a modified tree using the same top-level directory name.

```sh
docker build --platform linux/amd64 -t craftworld-cw5-source-build \
  -f linux-from-source.Dockerfile .
```

To build the AppImage and self-contained portable tar.gz, get the same packaging tools used for cw5 (all three are checked against `linux-appimage/tools.sha256`):

```sh
curl -fL https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage \
  -o linux-appimage/appimagetool
curl -fL https://github.com/linuxdeploy/linuxdeploy/releases/download/1-alpha-20251107-1/linuxdeploy-x86_64.AppImage \
  -o linux-appimage/linuxdeploy
curl -fL https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64 \
  -o linux-appimage/runtime-x86_64
(cd linux-appimage && sha256sum --strict -c tools.sha256)
docker build --platform linux/amd64 -t craftworld-cw5-source-package \
  --build-arg BUILD_IMAGE=craftworld-cw5-source-build \
  --build-arg CW_VER=5.18.1-cw5 --build-arg CW_PORTABLE_FROM_APPDIR=1 \
  -f appimage.Dockerfile .
container=$(docker create craftworld-cw5-source-package)
mkdir -p out
docker cp "$container:/out/." out/
docker rm -v "$container"
```

`out/` contains the rebuilt AppImage, portable tar.gz, and checksums. Package bytes can differ with archive timestamps and build dependency revisions. To compare the client itself, extract `usr/bin/luanti` from the AppImage or `bin/luanti` from the portable tar.gz. `linuxdeploy` sets the executable's library search path during packaging. The portable launcher and AppImage both use shared libraries; they can run a replacement client built from modified source.

`linux-library-notices/LIBRARIES.tsv` lists the bundled Debian libraries and their source package versions. The same directory contains their Debian copyright files and referenced common licenses. For an exact Debian source package, look up the source name and version at <https://snapshot.debian.org/>. AppImage's outer runtime is the pinned [type2-runtime release](https://github.com/AppImage/type2-runtime/releases/tag/20251108); its source and license are in that upstream repository.

## Windows cw5

From the build kit, use the source directory path produced by extracting the Windows source archive (`craftworld-5.18.1-cw5-source`, the same top-level name as Linux, so unpack these into different directories). On a Linux x86-64 host install `cmake make git wget unzip zip xz-utils ca-certificates gettext` and use the downloaded source’s own pinned MinGW recipe. Keep the source, toolchain and output paths free from spaces.

```sh
src=$(realpath path/to/windows/craftworld-5.18.1-cw5-source)
work=$(mktemp -d)
mkdir "$work/toolchain"
(cd "$work/toolchain" && "$src/util/buildbot/download_toolchain.sh" "$PWD")
export PATH="$work/toolchain/bin:$PATH"
export EXISTING_MINETEST_DIR="$src"
bash "$src/util/buildbot/buildwin64.sh" "$work/windows" -DVERSION_EXTRA=cw5 \
  -DENABLE_UPDATE_CHECKER=FALSE -DRUN_IN_PLACE=TRUE
mkdir "$work/stage"
unzip -q "$work"/windows/build/luanti-*-win64.zip -d "$work/stage"
mv "$work"/stage/luanti-*-win64 "$work/stage/craftworld-5.18.1-cw5-win64"
cp "$src"/{LICENSE.txt,COPYING.LESSER,CRAFTWORLD_NOTICE.txt} \
  "$work/stage/craftworld-5.18.1-cw5-win64/"
(cd "$work/stage" && zip -qr9 "$work/craftworld-5.18.1-cw5-win64.zip" craftworld-5.18.1-cw5-win64)
```

The portable ZIP is in `$work`. Extract it and start `bin/luanti.exe` on Windows x64.

## Android cw3

Use JDK 17, `gettext` (for `msgfmt`), and the Android SDK on Linux x86-64. Install SDK platform 36, build tools 36.1.0, NDK 30.0.16248370, and CMake 3.31.6. From a fresh extraction of the Android source (`craftworld-5.18.1-cw3-source`):

```sh
export ANDROID_HOME=/path/to/android-sdk
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export GRADLE_USER_HOME=$(mktemp -d)
export ANDROID_USER_HOME=$(mktemp -d)
sdkmanager 'platforms;android-36' 'build-tools;36.1.0' \
  'ndk;30.0.16248370' 'cmake;3.31.6'
printf 'sdk.dir=%s\ncmake.dir=%s/cmake/3.31.6\n' "$ANDROID_HOME" "$ANDROID_HOME" > android/local.properties
(cd android && bash ./gradlew --no-daemon --console=plain app:assembleRelease)
```

The split unsigned APKs are under `android/app/build/outputs/apk/release/`. The shipped APKs are aligned and separately signed. A local build can be aligned with `zipalign -P 16 -f 4 input.apk aligned.apk` and signed with `apksigner` using your own key. Android won't install a build signed with a different key over an existing official installation. Use a separate device profile or emulator for your test build.
