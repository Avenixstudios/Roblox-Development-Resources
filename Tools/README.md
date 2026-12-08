# Tools

The command-line toolchain, pinned in the repo's [`rokit.toml`](../rokit.toml). Checked 2026-12-07; every binary's SHA-256 matched its GitHub release digest (Wally's 2023 release has no published digest, so the installed exe's hash was recorded instead: `3C758CC1…F0B3CBF9`).

| Tool | Version | Licence | What it does here |
|---|---|---|---|
| [Rokit](https://github.com/rojo-rbx/rokit) | 1.2.0 | MIT | Installs and pins the tools below. |
| [Rojo](https://github.com/rojo-rbx/rojo) | 7.7.1 | MPL-2.0 | Syncs `Scripts/` into Studio; builds plugins from source. The Rojo Studio plugin is installed as `RojoManagedPlugin.rbxm`. |
| [Wally](https://github.com/UpliftGames/wally) | 0.3.2 | MPL-2.0 | Luau packages (`Scripts/wally.toml`). |
| [Lune](https://github.com/lune-org/lune) | 0.11.2 | MPL-2.0 | Luau scripts outside Studio: reads and writes `.rbxl` / `.rbxm` (for example, to list a place's scripts). |
| [Asphalt](https://github.com/jackTabsCode/asphalt) | 2.0.2 | MIT | Uploads images, sounds, animations and models with a lockfile, and generates a Luau module of their ids. |
| [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) | 1.70.1 | MIT | Type checker (`luau-lsp analyze`). |
| [StyLua](https://github.com/JohnnyMorganz/StyLua) | 2.6.0 | MPL-2.0 | Formatter (`Scripts/stylua.toml`: tabs, 120 columns). |
| [Selene](https://github.com/Kampfkarren/selene) | 0.33.0 | MPL-2.0 | Linter (`Scripts/selene.toml`: `std = "roblox"`). |

## Install on a new PC

```powershell
# 1. Rokit: download rokit-1.2.0-windows-x86_64.zip from the GitHub release, check its SHA-256, run:
.\rokit.exe self-install
# 2. Open a new terminal in this repo, then:
rokit install
```

Rokit asks before trusting a tool. In a non-interactive shell, trust each tool first (`rokit trust rojo-rbx/rojo`, …) and then install.

## luau-lsp type definitions

`luau-lsp analyze` needs Roblox's type definitions. Download them from the luau-lsp repo (MIT) to `%USERPROFILE%\Tools\luau-lsp\`:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\Tools\luau-lsp"
curl.exe -L -o "$env:USERPROFILE\Tools\luau-lsp\globalTypes.None.d.luau" https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.None.d.luau
```

Then `.\Tools\check.ps1` runs StyLua, Selene and luau-lsp on `Scripts/src`. Refresh the definitions file when Roblox adds APIs you use.

## Asphalt

1. Copy `asphalt.toml.example` to the game's repo as `asphalt.toml` and set the creator (user or group id).
2. Create an Open Cloud API key at create.roblox.com → Dashboard → Credentials with **asset:read** and **asset:write**, for the same creator, limited to your IP.
3. Put it in the environment for the session only, never in a file in the repo:

```powershell
$k = Read-Host -AsSecureString "Asphalt API key"; $env:ASPHALT_API_KEY = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($k))
```

(The key is typed hidden and lives only in that terminal session.)

4. Sync:

```powershell
asphalt sync debug    # see what would be processed, writes .asphalt-debug/
asphalt sync studio   # copy into Studio's content folder to test locally
asphalt sync cloud    # upload; commit asphalt.lock.toml
```

The installed 2.0.2 CLI takes the target as a subcommand (`asphalt sync cloud`), not `--target` as the project README shows.

## Other local tools

| Tool | Where | Notes |
|---|---|---|
| trellis.cpp 0.8.1 + q8 weights | `%USERPROFILE%\Tools\trellis\` | Image → 3D. See [3D-Models](../3D-Models/README.md). |
| Blender 5.3 | `C:\Program Files\Blender Foundation\Blender 5.3\` | See [Blender](../Blender/README.md). |
| Python 3.13 (`py`), numpy, Pillow | system | Used by the skill packs' scripts. |
