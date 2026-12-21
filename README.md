# Craft World app

The app for **Klamath Living Craft World**, the Klamath Basin building game from Lucky Duck Productions LLC.
Players sign in with their Craft World name and password and the app takes them straight into the
Klamath Basin world. Find out more and sign up at **https://klamathliving.com/game/**.

The app is built on the [Luanti](https://www.luanti.org) game engine, version 5.18.0, with a few small
changes. This repository is the complete source of the engine exactly as we build it, published under the
engine's license, the GNU Lesser General Public License version 2.1 or (at your option) any later version.
See [LICENSE.txt](LICENSE.txt), [COPYING.LESSER](COPYING.LESSER) and [CRAFTWORLD_NOTICE.txt](CRAFTWORLD_NOTICE.txt).

Craft World is not made or endorsed by the Luanti project. The engine's own README is kept as
[LUANTI_README.md](LUANTI_README.md).

## Source for the versions you can download today

The app downloads are at <https://play.klamathliving.com/app/>. Each one has its own branch and tag here:

| App version | Branch | Tag |
|---|---|---|
| Linux 5.18.1-cw5 | [`craftworld/5.18.1`](../../tree/craftworld/5.18.1) | `v5.18.1-cw5-linux` |
| Windows 5.18.1-cw5 | [`craftworld/5.18.1-cw5-windows`](../../tree/craftworld/5.18.1-cw5-windows) | `v5.18.1-cw5-windows` |
| Android 5.18.1-cw3 | [`craftworld/5.18.1-cw3-android`](../../tree/craftworld/5.18.1-cw3-android) | `v5.18.1-cw3-android` |

The rest of this page describes the first beta, 5.18.0-cw1, which is what this `main` branch holds.

## What we changed

Everything we changed is in the commits after upstream tag `5.18.0` (`e8f12bf`):

- `src/defaultsettings.cpp`, `CMakeLists.txt`: the app opens our main menu by default
  (`main_menu_script` = `builtin/craftworld_menu/init.lua`), the public server list and the content store
  are switched off (`serverlist_url` and `contentdb_url` empty), and the window and logs say "Craft World".
- `builtin/craftworld_menu/`: our main menu (player name, password, Play, Sign up, Forgot password, About),
  `world.json` (the one world Play connects to, the same public address the Craft World world list shows),
  the app icon and the menu background.
- `textures/base/pack/logo.png`: the window icon. `CRAFTWORLD_NOTICE.txt`: the license notice in every bundle.
- `craftworld/`, `README.md`, `RELEASE_NOTES.md`: this documentation and the build recipe (not part of the app).

The Craft World games, mods, art and server software are not part of this app and are not in this repository.

## Build (Linux)

With Docker, from the top of this repository:

```
docker build -f craftworld/linux.Dockerfile --build-arg CW_VER=5.18.0-cw1 -t craftworld-app-linux .
docker create --name cw-out craftworld-app-linux && docker cp cw-out:/out ./out && docker rm cw-out
```

`out/` then holds `craftworld-<version>-linux-x86_64.tar.gz` (unpack it and run `./craftworld`) and
`SHA256SUMS`.

Without Docker, install the dependencies listed in `craftworld/linux.Dockerfile` (the same list as the
engine's own Linux build) and run:

```
cmake . -DRUN_IN_PLACE=TRUE -DBUILD_SERVER=FALSE -DBUILD_CLIENT=TRUE -DBUILD_UNITTESTS=FALSE \
  -DENABLE_UPDATE_CHECKER=FALSE -DENABLE_GETTEXT=FALSE -DVERSION_EXTRA=cw1 -DCMAKE_BUILD_TYPE=Release
make -j$(nproc)
./bin/luanti
```

The engine's full build guide (Windows, macOS, Android) is in [doc/compiling/](doc/compiling/).

## Releases

Each release is a tag (`v5.18.0-cw1` is the first) and, on the Releases page, the source tarball of that
build and the app bundles. See [RELEASE_NOTES.md](RELEASE_NOTES.md).
