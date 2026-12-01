# Open Nectar / Pikmin — PortMaster work in progress

This tree contains the upstream C++ game source and an initial Linux handheld
adaptation. It is not a finished binary port.

## Work completed in this iteration

- Reviewed the actual source tree, Android APK contents and PortMaster launcher.
- Confirmed the APK ships ARM64 Android shared libraries (`libnectar.so`,
  `libnectar-pal.so`, `libSDL2.so`), not a Linux ELF executable. Those Android
  binaries depend on Android/Bionic and cannot be launched by PortMaster.
- Kept the Linux build path based on the C++ source tree with SDL2 + EGL/GLES.
- Updated `portmaster/opennectar/OpenNectar.sh` to use the standard PortMaster
  control-folder fallback, source `control.txt` and CFW mod settings, load
  controller mappings, restore executable permissions, call
  `pm_platform_helper`, and finish with `pm_finish`.
- Added explicit AArch64-only and extracted-game-data checks to the launcher.
- Kept native SDL GameController input; the launcher does not start gptokeyb,
  avoiding duplicate input events.
- Updated the local-install and release-packaging notes.
- Verified both shell scripts with `bash -n`.

## Build status

A real build is still blocked in this environment. A PortMaster-mode CMake
configuration was attempted and stopped at SDL2 discovery:

```
Package 'sdl2', required by 'virtual:world', not found
```

This environment is x86_64 and does not have the SDL2 development package,
EGL/GLES development headers, an AArch64 GNU cross compiler, or a target sysroot.
The APK's Android libraries are not a substitute for Linux target libraries.
No AArch64 executable has been produced.

## Intended target

An ARM64 Linux handheld such as the Anbernic RG35XX SP running KNULLI and
PortMaster. The build selects SDL2 + EGL/OpenGL ES 3 and avoids X11/desktop GL.
The target driver must expose GLES 3.0.

## Legal game data

No disc image or proprietary game assets are included. The user must extract
the required data from their own supported Pikmin disc with the project's
installer and place the resulting `assets/` directory in the port folder.
The launcher checks for `assets/.pikmin-assets` and
`assets/dataDir/parms/gamePrms.bin`.

## Remaining work before a playable test

1. Build on a real AArch64 PortMaster SDK/sysroot with SDL2, EGL and GLES dev files.
2. Verify the resulting ELF is AArch64 and resolve its runtime dependencies.
3. Test SDL KMSDRM/EGL initialization and GLES 3.0 shader/rendering support.
4. Test RG35XX SP controls, audio, save persistence, suspend/resume and performance.
5. Only then create release metadata and screenshots for a formal PortMaster package.


## Latest iteration — reproducible ARM64 build path

- Added `.github/workflows/portmaster-aarch64.yml`, a manual and path-triggered
  GitHub Actions workflow that installs an AArch64 cross compiler plus ARM64
  SDL2/EGL/GLES development packages, builds the PAL target, verifies the ELF
  machine type, and archives the PortMaster folder.
- Updated `BUILD_PORTMASTER.sh` to support Debian/Ubuntu multiarch cross-builds
  without requiring a separately assembled sysroot. When a custom
  `PORTMASTER_SYSROOT` is supplied, that sysroot remains supported.
- Updated the toolchain's CMake search roots for Debian/Ubuntu multiarch.

This is build automation, not evidence that a target build has succeeded.
The workflow must be run in GitHub Actions; this local environment still lacks
the ARM64 compiler and SDL2/EGL/GLES development packages.
