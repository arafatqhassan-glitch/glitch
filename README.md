# Glitch

<div align="center">
  <img src="textures/base/pack/logo.png" width="32%" alt="Glitch logo">
  <h1>Glitch</h1>
  <p><strong>Glitch is an open-source voxel game client built on the Luanti engine.</strong></p>
  <a href="https://github.com/arafatqhassan-glitch/glitch/actions"><img src="https://github.com/arafatqhassan-glitch/glitch/actions/workflows/android.yml/badge.svg" alt="Android workflow status"></a>
  <a href="https://www.gnu.org/licenses/old-licenses/lgpl-2.1.en.html"><img src="https://img.shields.io/badge/license-LGPL--2.1--or--later-blue.svg" alt="License: LGPL-2.1-or-later"></a>
</div>

Glitch is a customizable, open-source voxel game client focused on bringing a polished experience to Android while retaining the flexibility, modding support, and cross-platform foundations of its engine.

**Project status:** 1.0.0-alpha — early development. Features and interfaces may change, and builds may contain bugs.

## Project goals

- Give the client its own Glitch identity and Android application package.
- Improve the mobile interface and touch experience.
- Make performance and usability improvements without removing established engine functionality.
- Support the existing voxel-game, world, server, and mod ecosystem.
- Add optional client features while keeping familiar engine behavior available.

## Planned client features

The following are development goals, not claims that every feature is already implemented:

- Android system-font option in Advanced settings.
- Modernized menus and settings.
- Customizable touch controls and HUD.
- Performance and graphics profiles for different devices.
- Improved resource-pack and mod management.
- Additional accessibility and Android integration options.

## Getting started

Glitch is an engine/client project rather than a standalone game. You can use compatible games and content supported by the underlying engine.

For Android, install a Glitch APK produced by a successful build workflow. Only install builds from sources you trust; alpha builds are intended for testing.

## Controls

Controls can be configured in the in-game settings. On desktop, the default keyboard and mouse controls include:

| Input | Action |
|---|---|
| W, A, S, D | Move |
| Mouse | Look around |
| Space | Jump / move up |
| Shift | Sneak / move down |
| Left mouse button | Dig / punch / use |
| Right mouse button | Place / use |
| I | Inventory |
| T | Chat |
| / | Command |
| Esc | Pause menu / exit |
| 0–9 | Select hotbar item |
| Mouse wheel | Select item |

Games and user settings may change these bindings.

## Data and configuration

Glitch retains the engine's established data layout. Exact locations vary by platform and build type:

- **Binaries:** compiled application files.
- **Shared data:** read-only game and engine assets.
- **User data:** worlds, configuration, mods, and other user-created content.

Worlds are normally stored in the user data directory under `worlds/`. The configuration file is commonly named `minetest.conf` for compatibility with the underlying engine; this filename does not change the Glitch application identity.

## Building from source

Glitch uses the existing CMake-based engine build system, with Android build configuration under `android/`.

Start with the project documentation:

- [Build instructions](doc/compiling/README.md)
- [GNU/Linux build instructions](doc/compiling/linux.md)
- [Windows build instructions](doc/compiling/windows.md)
- [macOS build instructions](doc/compiling/macos.md)
- [Developer documentation](doc/developing/)

Build requirements and steps can vary by platform. Check the relevant guide and the Android workflow configuration before building.

## Project and issue tracking

- **Glitch source code:** https://github.com/arafatqhassan-glitch/glitch
- **Glitch build workflows:** https://github.com/arafatqhassan-glitch/glitch/actions
- **Upstream engine project:** https://github.com/luanti-org/luanti
- **Engine documentation:** https://docs.luanti.org/

## Version

Current project version: **1.0.0-alpha**.

Glitch follows a `major.minor.patch` version format, with a prerelease label such as `alpha` or `beta` where applicable.

## Credits and license

Glitch is based on the Luanti open-source voxel engine. The original engine and contributions from its authors and contributors remain acknowledged; see source-file headers and the upstream version history for detailed attribution.

This project retains the applicable **GNU Lesser General Public License, version 2.1 or later (LGPL-2.1-or-later)** terms. See [LICENSE](LICENSE) and the individual source-file notices for details.
