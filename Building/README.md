# Building

Tools for building maps and plots: in Studio by hand (faster), and from code or Blender (automatic).

Checked 2026-12-07. Status: **Installed** = on this PC now · **Recommended** = verified, not installed yet · **Optional** = only if a game needs it · **Rejected** = do not use (reason given).

## Automatic map building (priority 1)

| Resource | Type | Licence | Status | How it is used |
|---|---|---|---|---|
| `roblox-map-builder` Claude skill | Claude skill (Blender headless) | Proprietary skill pack, **never redistribute** | Installed (`~/.claude/skills`) | Whole maps, lobbies, hubs from scripts; per-prop GLB MeshParts + an idempotent Luau setup module + a triangle-budget validator. Ask Claude "build a map / lobby / zone". |
| `roblox-biome-zones` Claude skill | Claude skill | Owner's skill pack | Installed | Studded biome zones for long throw / distance courses. |
| Roblox Studio MCP `generate_scene`, `generate_procedural_model`, `generate_mesh` | Built-in Studio MCP tools | Roblox | Built in | Quick blockouts and procedural props straight into the open place. |
| [stravant/roblox-roadhelper](https://github.com/stravant/roblox-roadhelper) | Studio plugin (source) | MIT | Recommended | Edits ProceduralModel road segments. No store copy found: build with `rojo build` like the plugins below. |
| [maddoxbouldin/roblox-runtime-terrain](https://github.com/maddoxbouldin/roblox-runtime-terrain) | Luau module | CC0 | Optional | Terrain generated at runtime. |
| [zblox164/PlacementService](https://github.com/zblox164/PlacementService) | Luau module | Apache-2.0 | Optional (last push 2025-05) | Player-side placement grid for plot decorating / tycoons. |

## Studio building plugins (installed, built from source)

Built with Rojo from the MIT source and written to `%LOCALAPPDATA%\Roblox\Plugins\`, so the code is the reviewed GitHub code (no Creator Store account action, no auto-updating `require(id)`). Each was scanned for `HttpService`, `require(<id>)` and `loadstring` before install: none.

| Plugin | Source | Commit | File in Plugins | What it does |
|---|---|---|---|---|
| ResizeAlign | [stravant/roblox-resizealign](https://github.com/stravant/roblox-resizealign) | `2106ffa` (2026-07-02) | `Stravant-ResizeAlign.rbxm` | Resize a face to meet another face exactly. |
| GapFill | [stravant/roblox-gapfill](https://github.com/stravant/roblox-gapfill) | `3a64335` (2026-02-16) | `Stravant-GapFill.rbxm` | Fill the gap between two edges with parts. |
| Redupe | [stravant/roblox-redupe](https://github.com/stravant/roblox-redupe) | `c1fdedb` (2026-02-01) | `Stravant-Redupe.rbxm` | Repeat / array copies along a path (fences, rails, rows of plots). |
| ModelReflect 2 | [stravant/roblox-modelreflect-2](https://github.com/stravant/roblox-modelreflect-2) | `c581677` (2026-02-08) | `Stravant-ModelReflect2.rbxm` | Mirror models across a plane (symmetric maps). |

Rebuild or update one (after the owner says yes):

```powershell
git clone https://github.com/stravant/roblox-resizealign; cd roblox-resizealign
rojo build default.project.json -o "$env:LOCALAPPDATA\Roblox\Plugins\Stravant-ResizeAlign.rbxm"
```

Restart Studio after installing or updating a local plugin.

## Optional store plugins

| Plugin | Licence | Notes |
|---|---|---|
| Brushtool 2.1 (XAXA), store 2268520847 | Free, closed source | Paint props onto surfaces; updated 2026-05-14. |
| AcesBrush, store 93910234453280 | Closed source, price unverified | v0.5.1, 2026-11-20. |

## Rejected

| Resource | Why |
|---|---|
| F3X Building Tools | No licence file; the plugin `require()`s asset 580330877 to auto-update (code can change under you). |
| Archimedes (store 144938633) | No source, last update 2024-10; ModelReflect / Redupe cover the common cases. |
| Quenty PartToTerrain, dungeon generators found on GitHub | Stale or not useful for simulator maps. |

## Rules for maps (from the owner's games)

- Plots for tycoon / pen / farm games: use `Scripts/src/Server/PlotService.luau` (folder of plot Models with a `PlotIndex` attribute and an optional `SpawnPoint` part).
- Keep each MeshPart under 20,000 triangles (Roblox limit) and check the triangle budget before import (the map-builder validator does this).
