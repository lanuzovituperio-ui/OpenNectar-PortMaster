#!/bin/bash
# Open Nectar / Pikmin — PortMaster launcher (AArch64 only)

set -u

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster" ]; then
    controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster" ]; then
    controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster" ]; then
    controlfolder="$XDG_DATA_HOME/PortMaster"
else
    controlfolder="/roms/ports/PortMaster"
fi

if [ ! -f "$controlfolder/control.txt" ]; then
    echo "Open Nectar: PortMaster control.txt not found at $controlfolder" >&2
    exit 1
fi

# PortMaster supplies $directory, $DEVICE_ARCH, $ESUDO, get_controls,
# pm_platform_helper and pm_finish through control.txt.
source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/opennectar"
CONFDIR="$GAMEDIR/conf"
mkdir -p "$CONFDIR"
cd "$GAMEDIR" || exit 1

: > "$GAMEDIR/log.txt"
exec > >(tee "$GAMEDIR/log.txt") 2>&1

if [ "${DEVICE_ARCH:-}" != "aarch64" ]; then
    echo "Open Nectar currently requires an AArch64 PortMaster device."
    echo "Detected DEVICE_ARCH=${DEVICE_ARCH:-unset}"
    exit 1
fi

# Keep settings and any XDG-aware data inside the port's writable folder.
export HOME="$CONFDIR"
export XDG_DATA_HOME="$CONFDIR/data"
export XDG_CONFIG_HOME="$CONFDIR/config"
export SDL_GAMECONTROLLERCONFIG="${sdl_controllerconfig:-}"
export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:${LD_LIBRARY_PATH:-}"

BINARY="$GAMEDIR/nectar.${DEVICE_ARCH}"
if [ ! -f "$BINARY" ]; then
    echo "Open Nectar: missing AArch64 executable: $BINARY"
    exit 1
fi

# ZIP extraction may drop executable permissions; restore them using the
# privilege helper supplied by PortMaster.
${ESUDO:-} chmod +x "$BINARY" || exit 1

if [ ! -f "$GAMEDIR/assets/.pikmin-assets" ] || \
   [ ! -f "$GAMEDIR/assets/dataDir/parms/gamePrms.bin" ]; then
    echo "Open Nectar: legally extracted Pikmin game data is missing."
    echo "Install data extracted from your own supported Pikmin disc into:"
    echo "  $GAMEDIR/assets/"
    echo "Expected files include .pikmin-assets and dataDir/parms/gamePrms.bin."
    exit 1
fi

# The game reads SDL GameController input directly; gptokeyb is intentionally
# not started so it cannot duplicate or remap the native controller events.
pm_platform_helper "$BINARY"
"$BINARY"
STATUS=$?
pm_finish
exit "$STATUS"
