# Windows Setup

Everything installed for this pipeline, in install order, with where it lives and how to check it. Windows 11, RTX 4070 12 GB. Done 2026-12-07.

| # | What | Where | Check it works |
|---|---|---|---|
| 1 | Git for Windows | `C:\Program Files\Git` | `git --version` |
| 2 | Rokit 1.2.0 | `%USERPROFILE%\.rokit\` (shims in `bin\`, binaries in `tool-storage\`) | `rokit --version` |
| 3 | Rojo, Lune, Asphalt, luau-lsp, StyLua, Selene, Wally | via Rokit, see [Tools](../Tools/README.md) | `rojo --version` etc. |
| 4 | Rojo Studio plugin | `%LOCALAPPDATA%\Roblox\Plugins\RojoManagedPlugin.rbxm` (installed by `rojo plugin install`) | Rojo button in Studio's Plugins tab |
| 5 | Stravant ResizeAlign, GapFill, Redupe, ModelReflect 2 | `%LOCALAPPDATA%\Roblox\Plugins\Stravant-*.rbxm` (built from source) | Buttons in the Plugins tab |
| 6 | RBXMonkey Studio plugin 3.1.3 | `%LOCALAPPDATA%\Roblox\Plugins\RBXMonkey-3.1.3.rbxm` (built from source) | Plugins tab |
| 7 | Blender extensions: CurioMesh 1.0.0, NK Combine & Bake 1.0.0, RBXMonkey 3.1.3 | `%APPDATA%\Blender Foundation\Blender\5.3\extensions\user_default\` | Edit → Preferences → Add-ons |
| 8 | `roblox-dev-skill` (Claude skill) | `%USERPROFILE%\.claude\skills\roblox-dev-skill` | Claude lists it as a skill |
| 9 | Wally packages + Replica | `Scripts\Packages`, `Scripts\ServerPackages` (`wally install`); `Scripts\vendor\Replica` (`Tools\get-replica.ps1`) | `rojo sourcemap` shows them |
| 10 | luau-lsp Roblox definitions | `%USERPROFILE%\Tools\luau-lsp\globalTypes.None.d.luau` | `.\Tools\check.ps1` |
| 11 | trellis.cpp 0.8.1 (CUDA) + q8 weights | `%USERPROFILE%\Tools\trellis\v0.8.1`, `...\models\q8` (10 files, ~9.5 GB) | `trellis-cli.exe --help`; test in [3D-Models](../3D-Models/README.md) |
| 12 | CC0 asset packs (12 packs, ~190 MB) | `%USERPROFILE%\Documents\Roblox Asset Library\` + `SOURCES.md` | Open `SOURCES.md` |

Already on the PC before this: Roblox Studio (with the built-in MCP server), Blender 5.3, Python 3.13 with numpy and Pillow, Moon Animator 2, the owner's Claude skill packs, ForgeGUI / GitHub / Blender MCP connections.

## After installing

- Restart **Studio** so the new local plugins load.
- Restart **Blender**. If Blender was open during the extension install and saved its preferences on exit, re-tick the three add-ons in Preferences → Add-ons.
- For Blender MCP: open Blender and start the MCP server from its add-on panel.

## How each download was checked

- GitHub releases: SHA-256 compared with the release's published asset digest.
- Blender extensions: SHA-256 compared with `archive_hash` on extensions.blender.org (or the GitHub release digest for RBXMonkey).
- Hugging Face weights: SHA-256 compared with each file's LFS object id.
- Plugins built from source: scanned for `HttpService` requests, `require(<asset id>)` and `loadstring` before install.
- Asset packs: from the authors' own pages only; nothing in them was executed; `.exe`, scripts, `.url`, `.blend` and `.unitypackage` files removed.

## Not installed on purpose

Node.js (only needed for optional Node-based MCP servers), Python AI 3D stacks (trellis.cpp needs no Python), Foreman / Aftman (Rokit replaces them).
