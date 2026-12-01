#!/usr/bin/env bash
# Build the European/PAL Open Nectar binary for PortMaster.
# Run from the repository root in an AArch64 PortMaster build environment,
# or on x86_64 with an AArch64 cross compiler and a complete target sysroot.

set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

BUILD_DIR="${BUILD_DIR:-build-portmaster}"
JOBS="${JOBS:-2}"
GAME_VERSION="${PIKMIN_GAME_VERSION:-VERSION_GPIP01_00}"
OUTPUT_DIR="$ROOT/portmaster/opennectar"
OUTPUT_BIN="$OUTPUT_DIR/nectar.aarch64"

die() {
    printf 'Open Nectar PortMaster build: ERROR: %s\n' "$*" >&2
    exit 1
}

command -v cmake >/dev/null 2>&1 || die "CMake is missing."
command -v pkg-config >/dev/null 2>&1 || die "pkg-config is missing."

if [[ "$(uname -m)" == "aarch64" || "$(uname -m)" == "arm64" ]]; then
    echo "[1/4] Native AArch64 build environment detected."
    TOOLCHAIN_ARGS=()
else
    echo "[1/4] Non-ARM64 host detected; checking cross compiler and sysroot."
    command -v aarch64-linux-gnu-gcc >/dev/null 2>&1 || die \
        "aarch64-linux-gnu-gcc is missing. Use an AArch64 PortMaster build environment."
    command -v aarch64-linux-gnu-g++ >/dev/null 2>&1 || die \
        "aarch64-linux-gnu-g++ is missing. Use an AArch64 PortMaster build environment."
    if [[ -n "${PORTMASTER_SYSROOT:-}" ]]; then
        [[ -d "$PORTMASTER_SYSROOT" ]] || die \
            "PORTMASTER_SYSROOT does not point to a directory: $PORTMASTER_SYSROOT"
        export PORTMASTER_SYSROOT
        export PKG_CONFIG_SYSROOT_DIR="$PORTMASTER_SYSROOT"
        export PKG_CONFIG_LIBDIR="$PORTMASTER_SYSROOT/usr/lib/aarch64-linux-gnu/pkgconfig:$PORTMASTER_SYSROOT/usr/share/pkgconfig:$PORTMASTER_SYSROOT/usr/lib/pkgconfig"
    elif [[ -d /usr/lib/aarch64-linux-gnu/pkgconfig ]]; then
        # Debian/Ubuntu multiarch cross-build: target packages are installed
        # alongside the host packages and pkg-config must see only ARM64 .pc files.
        unset PKG_CONFIG_SYSROOT_DIR
        unset PKG_CONFIG_PATH
        export PKG_CONFIG_LIBDIR="/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig:/usr/lib/pkgconfig"
    else
        die "No ARM64 sysroot or Debian multiarch target pkg-config directory found."
    fi
    TOOLCHAIN_ARGS=(-DCMAKE_TOOLCHAIN_FILE=cmake/toolchain-portmaster-aarch64.cmake)
fi

echo "[2/4] Checking SDL2 development metadata."
pkg-config --exists sdl2 || die \
    "SDL2 development files are missing from this build environment."

echo "[3/4] Configuring and compiling ${GAME_VERSION}."
cmake -S "$ROOT" -B "$BUILD_DIR" \
    "${TOOLCHAIN_ARGS[@]}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DPIKMIN_PORTMASTER=ON \
    -DPIKMIN_GLES=ON \
    -DPIKMIN_TOUCH=OFF \
    -DPIKMIN_BUILD_LAUNCHER=OFF \
    -DPIKMIN_BUILD_TESTS=OFF \
    -DPIKMIN_NATIVE_OPTIMIZE=OFF \
    -DPIKMIN_ENABLE_IPO=OFF \
    -DPIKMIN_GAME_VERSION="$GAME_VERSION"

cmake --build "$BUILD_DIR" --parallel "$JOBS"

BUILT_BIN="$BUILD_DIR/bin/nectar"
[[ -f "$BUILT_BIN" ]] || die "Build completed but $BUILT_BIN was not produced."

if command -v readelf >/dev/null 2>&1; then
    readelf -h "$BUILT_BIN" | grep -q 'AArch64' || die \
        "The output is not an AArch64 ELF; refusing to package it."
fi

echo "[4/4] Installing the binary into the PortMaster package folder."
mkdir -p "$OUTPUT_DIR"
install -m 0755 "$BUILT_BIN" "$OUTPUT_BIN"
echo "Success: $OUTPUT_BIN"
echo "Copy portmaster/opennectar/ to /roms/ports/ on the handheld."
echo "The game data must be installed separately from your own supported Pikmin disc."
