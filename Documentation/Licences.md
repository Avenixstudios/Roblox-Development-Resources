# Licences: what may go in this repo

**This repository is public.** Anything committed here is published to everyone. Rule of thumb: commit links, docs, configs and our own original code; get third-party code and assets through pinned installs instead of copying them in.

## May be committed

| Kind | Examples | Condition |
|---|---|---|
| Our own code | `Scripts/src/**`, `Blender/scripts/**`, `Tools/check.ps1` | Strip place ids, product / pass ids, asset ids tied to private games, webhook URLs, keys. |
| Configs and lockfiles | `rokit.toml`, `wally.toml`, `wally.lock`, `default.project.json`, `stylua.toml`, `selene.toml`, `asphalt.toml.example` | Keep the Asphalt creator id at `0` in the example. |
| Docs and links | every README, `Documentation/**` | No personal data. |
| Fetch scripts for code without a package | `Tools/get-replica.ps1` (Replica, Apache-2.0, pinned commit + SHA-256 per file) | The fetched code itself stays out (`Scripts/vendor/` is ignored). |

## Never committed

| Kind | Why | Where it lives instead |
|---|---|---|
| API keys, Open Cloud keys, tokens, `.env` | Secrets | Environment variables for the session (`ASPHALT_API_KEY`). `.gitignore` blocks `.env*`, `*.key`. |
| Wally packages (`Packages/`, `ServerPackages/`) | Reinstalled from `wally.lock`; some have their own licences (VFX Forge DL 2.0) | `wally install` |
| AI model weights (`*.gguf`, `*.safetensors`, `*.ckpt`) | Large; DINOv3 is under Meta's licence | `%USERPROFILE%\Tools\trellis\models` |
| CC0 asset packs | CC0 would allow it, but they are large (~190 MB) and easy to fetch again from the exact sources in `SOURCES.md` | `Documents\Roblox Asset Library` + `SOURCES.md` |
| Claude skill packs and their kits / icons (map-builder, treadmills, Stud UI kits, FOLK icons, LihFolk pack) | Proprietary or pack licences forbid redistribution | `~/.claude/skills`, the vaults |
| Place files (`*.rbxl`, `*.rbxlx`) | Hold ids, unreleased content | The game's own (private) folder |
| Generated outputs from paid tools (ForgeGUI, Meshy) | Their terms apply | In the game, published privately |

## Licences of the tools in use

| Licence | Tools | What it means for us |
|---|---|---|
| MIT / Apache-2.0 | Rokit, Asphalt, luau-lsp, trellis.cpp, Stravant plugins, RbxUtil, Cmdr, Iris, ProfileStore, Replica, roblox-dev-skill | Use, change, ship freely; keep the notice if code is copied. |
| MPL-2.0 | Rojo, Lune, StyLua, Selene, Wally | Using the tools has no effect on our code. Changes to their own files would have to stay MPL. |
| GPL-3.0 | CurioMesh, NK Combine & Bake, RBXMonkey (Blender + Studio plugin) | Using them is fine; models and animations we make are ours. Do not copy their code into our modules. |
| VFX Forge Developer License 2.0 (VFX-DL-2.0) | VFX Forge emit module | Free in Roblox games, commercial too. Studio plugins and effect-editor games need permission emailed by Viewport SIA. Your own or AI-assistant-written code may use it in your Studio session to play and test effects. Changed copies stay under VFX-DL; share it only with its licence notice; never sell it on its own; no AI training on it. Not committed here (installed by Wally). |
| CC0 | Kenney, Quaternius, KayKit packs | Any use, no credit needed. |
| Model licences | TRELLIS / TRELLIS.2 and BiRefNet MIT; DINOv3 Meta DINOv3 licence | Outputs are usable; read Meta's DINOv3 licence before any unusual use. |
