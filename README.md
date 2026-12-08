# Roblox Development Resources

A reusable pipeline for building Roblox simulator, pet-collecting, egg-hatching and incremental games: verified tools, free asset sources, Blender → Studio routes, VFX recipes and Luau systems, so each new game starts from what already exists instead of from scratch.

Every resource listed here was checked on **2026-12-07** against its original source: licence, maintenance, Windows support, install steps. Spam, archived, unlicensed and duplicate tools were left out, with the reason written down.

## Start here

- **[The Pipeline](Documentation/Pipeline.md)**: how a game is built from this library, step by step.
- **[New Game Checklist](Documentation/New-Game-Checklist.md)**
- **[Windows Setup](Documentation/Windows-Setup.md)**: everything installed, where, and how to check it.
- **[Licences](Documentation/Licences.md)**: what may and may not be committed to this public repo.

## Folders

| Folder | What is in it | Highlights |
|---|---|---|
| [Building](Building/README.md) | Map building, by hand and automatic | map-builder skill, Stravant ResizeAlign / GapFill / Redupe / ModelReflect 2 (built from source) |
| [3D-Models](3D-Models/README.md) | Making and finding models | **trellis.cpp**: one picture → textured 3D model in ~1 min, 0 credits (tested); CC0 prop packs |
| [Animals](Animals/README.md) | Pets and creatures | Pet pipeline, Kenney Cube Pets, Quaternius animal and monster packs |
| [Eggs](Eggs/README.md) | Eggs and hatching | Hatch burst effect, odds rules for paid eggs |
| [Blender](Blender/README.md) | Blender → Studio | CurioMesh, NK Combine & Bake, RBXMonkey; decimate-and-compare script |
| [VFX](VFX/README.md) | Effects as code | `Effects` module + `HatchBurst` recipe on the VFX Forge emit module |
| [Animations](Animations/README.md) | Rigging and animation | RBXMonkey (Blender ↔ Studio), Clip Editor importer, CC0 clip libraries |
| [UI](UI/README.md) | Game UI | The installed UI skills (one style per game), Iris for debug UI |
| [Scripts](Scripts/README.md) | Rojo project with reusable Luau | `PlayerData` (ProfileStore), `ActionRouter`, `PlotService`, `Format`, `Effects`; pinned Wally packages |
| [MCP-Servers](MCP-Servers/README.md) | What Claude uses to act | Studio MCP, Blender MCP, ForgeGUI, GitHub; spam / malware warning |
| [Claude-Skills](Claude-Skills/README.md) | Skills for Claude | roblox-dev-skill, the owner's skill packs |
| [Tools](Tools/README.md) | Command-line toolchain | Rokit-pinned Rojo, Wally, Lune, Asphalt, luau-lsp, StyLua, Selene; `check.ps1` |
| [Documentation](Documentation/) | Guides | Pipeline, setup, checklist, licences |

## Quick start

```powershell
rokit install                         # toolchain from rokit.toml
.\Tools\get-replica.ps1               # Replica at a pinned commit, hash-checked
cd Scripts
wally install                         # Luau packages from wally.lock
rojo serve default.project.json       # Connect from Studio's Rojo plugin
```

Then wire the server and client entry scripts as shown in [Scripts](Scripts/README.md).

## What is not in this repo

Third-party packages, model weights, asset packs, skill-pack code, place files and any key or id stay out (see [Licences](Documentation/Licences.md)). They are installed from pinned sources or kept on the PC, and this repo records exactly where each came from.
