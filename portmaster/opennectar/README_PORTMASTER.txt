OPEN NECTAR — PORTMASTER DEVELOPMENT PACKAGE
============================================

Status: development source adaptation. This is not yet a playable release.
No AArch64 game executable, proprietary game assets, screenshot or release
metadata are included.

TARGET
------
The intended target is an ARM64 Linux handheld such as the Anbernic RG35XX SP
running KNULLI and PortMaster. The build selects SDL2 + EGL/OpenGL ES 3 and
does not link X11 or desktop OpenGL. The device driver must expose GLES 3.0.

BUILD
-----
Use an AArch64 PortMaster build environment with SDL2, EGL and GLES development
headers/libraries for the target. From the repository root:

  cmake -S . -B build-portmaster \
    -DCMAKE_TOOLCHAIN_FILE=cmake/toolchain-portmaster-aarch64.cmake \
    -DPIKMIN_PORTMASTER=ON \
    -DPIKMIN_GLES=ON \
    -DPIKMIN_TOUCH=OFF \
    -DPIKMIN_BUILD_LAUNCHER=OFF \
    -DPIKMIN_BUILD_TESTS=OFF \
    -DPIKMIN_NATIVE_OPTIMIZE=OFF \
    -DPIKMIN_ENABLE_IPO=OFF \
    -DPIKMIN_GAME_VERSION=VERSION_GPIP01_00 \
    -DCMAKE_BUILD_TYPE=Release
  cmake --build build-portmaster -j2

The PAL build uses VERSION_GPIP01_00. Confirm the resulting ELF is AArch64
with `file` or `readelf -h`; do not copy an x86-64 build to the handheld.
The helper script BUILD_PORTMASTER.sh performs the same configuration and
copies a verified AArch64 executable to portmaster/opennectar/nectar.aarch64.

PERSONAL INSTALL LAYOUT
-----------------------
For a local test install, copy the contents of portmaster/opennectar/ to:

  /roms/ports/opennectar/

The folder must contain:

  OpenNectar.sh
  nectar.aarch64
  assets/.pikmin-assets
  assets/dataDir/parms/gamePrms.bin

The launcher uses PortMaster's control.txt, controller configuration and
platform helper. The game reads native SDL GameController input directly.
Settings and XDG-aware user data are redirected to conf/.

GAME DATA
---------
Open Nectar requires extracted data from a supported original Pikmin disc.
This package intentionally contains no disc image or proprietary game assets.
Use the project's supported installer on a desktop computer to extract the
assets, then copy the resulting assets/ directory into the port folder.

NOT YET VERIFIED
----------------
This source adaptation has not yet been cross-compiled or run on the RG35XX SP.
SDL KMSDRM/EGL initialization, GLES 3 feature support, controller mapping,
audio, save persistence, suspend/resume and performance must be tested on the
target device before calling this a working port.

OFFICIAL RELEASE PACKAGING
--------------------------
A public PortMaster submission also needs the current metadata and media
(port.json, gameinfo.xml, README.md and screenshot), plus a tested binary.
Those release files are intentionally not fabricated in this development tree.
