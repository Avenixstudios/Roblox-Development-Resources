# The Pipeline

How a new simulator / pet / egg game is put together from this library, step by step, and which tool does each step. The goal: start every game from what already exists, and only make what is new.

```
 idea / reference images
        │
        ▼
 ┌─────────────┐   ┌──────────────────────┐   ┌──────────────────┐
 │ Map         │   │ Models               │   │ Code             │
 │ map-builder │   │ trellis.cpp (0 cr)   │   │ Scripts/ (Rojo)  │
 │ biome-zones │   │ Blender scripted     │   │ Wally packages   │
 │ Stravant    │   │ CC0 packs            │   │ PlayerData,      │
 │ plugins     │   │ ForgeGUI (ask first) │   │ ActionRouter,    │
 └──────┬──────┘   └──────────┬───────────┘   │ PlotService …    │
        │                     ▼               └────────┬─────────┘
        │          Blender: decimate / CurioMesh,      │
        │          bake (NK), rig (Rigify),            │
        │          animate (RBXMonkey)                 │
        │                     │                        │
        ▼                     ▼                        ▼
 ┌──────────────────────────────────────────────────────────────┐
 │ Roblox Studio  ← Rojo (code) · 3D Importer / Asphalt (assets) │
 │ VFX recipes (Effects) · UI skill (one style) · Studio MCP     │
 └──────────────────────────────┬───────────────────────────────┘
                                ▼
                 playtest → screenshots → fix → publish
```

## 1. Map (priority 1)

- Whole maps, lobbies, plots: ask Claude to use the `roblox-map-builder` skill (Blender → GLB MeshParts + a Luau setup module + a triangle validator).
- Distance / throw courses: `roblox-biome-zones`.
- Hand edits in Studio: ResizeAlign, GapFill, Redupe, ModelReflect 2 ([Building](../Building/README.md)).
- Plots: a folder of plot Models with `PlotIndex`, handled by `PlotService`.

## 2. Models: pets, eggs, props (priorities 2, 8)

Cheapest first:
1. A CC0 pack already on disk (`Documents\Roblox Asset Library`, see `SOURCES.md`).
2. Blender scripted model or the `lihfolk-stud-voxel` skill (stud style).
3. **trellis.cpp** from one picture: ~1 minute, 0 credits ([3D-Models](../3D-Models/README.md)).
4. ForgeGUI, only for hero models and only after asking (~8.8k credits).

## 3. Blender → Studio (priority 3)

1. Decimate (`Blender/scripts/trellis_post.py`) or retopologize (CurioMesh) to ≤ 10k tris for a pet (Roblox limit 20k per MeshPart).
2. Bake to one texture (NK Combine & Bake).
3. Face −Z, apply transforms, export GLB with `export_apply=True` (or FBX with `FBX_SCALE_UNITS`).
4. Import with the Studio 3D Importer, or put `.rbxm` files through Asphalt.

## 4. Animation and VFX (priority 4)

- Rig pets with Rigify quadruped metarigs; animate in Blender; send to Studio with RBXMonkey, or import clips with the Animation Clip Editor importer. CC0 clip libraries need retargeting to R15.
- Effects are code recipes in `Scripts/src/Shared/Effects/Recipes/`, played with `Effects.play`. Start from `HatchBurst`.

## 5. UI (priority 5)

Pick one UI skill per game (`stud-ui-clean-roblox`, `folk-stud-ui` or `studui`) and icons from `cartoon-game-icons`. Debug panels use Iris.

## 6. Systems (priority 6)

Every game starts with: `PlayerData` (saves), `ActionRouter` (all data-changing requests), `PlotService` (if plots), `Format` (numbers), `Effects` (VFX). Game rules go in the game's own modules on top. When a game's system proves useful in a second game, strip its ids and game-specific parts and move it into `Scripts/src`.

## 7. Test and ship

- Playtest through Studio MCP (start play, screenshots, console). DataStores only work in a playtest, not from Edit.
- `.\Tools\check.ps1` before committing code.
- Before publishing: run the [New Game Checklist](New-Game-Checklist.md).

## What stays out of this public repo

See [Licences](Licences.md): no API keys, no place / product ids, no skill-pack code, no third-party packs or model weights.
