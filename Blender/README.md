# Blender

Blender 5.3 is the workshop between "a model" and "a Roblox-ready MeshPart". Priority 3: Blender → Studio.

Checked 2026-12-07. Roblox limits to design for: **20,000 triangles per MeshPart**, **4 bone influences per vertex**.

## Installed extensions

Installed with Blender's own command line (`blender -c extension install-file -r user_default -e <zip>`), each zip checked against the `archive_hash` on extensions.blender.org or the GitHub release. All three load in Blender 5.3 (Python 3.13).

| Extension | Version | Licence | What it is for |
|---|---|---|---|
| [CurioMesh](https://extensions.blender.org/add-ons/curiomesh/) | 1.0.0 | GPL-3.0-or-later | Quad low-poly retopology, Bake Detail, LODs, a **Roblox export preset**. Offline. Turns a 150K-tri AI model into a clean game mesh. |
| [NK Combine & Bake](https://extensions.blender.org/add-ons/nk-combine-bake/) | 1.0.0 | GPL-3.0-or-later | Bakes many materials into one atlas, so a prop becomes one MeshPart with one texture. |
| [RBXMonkey (Blender Animations Plugin)](https://github.com/Cautioned/Blender-Animations-Plugin) | 3.1.3 | GPL-3.0-or-later | Rig and animation sync Blender ↔ Studio (bones → Motor6D). Pairs with the Studio plugin, see [Animations](../Animations/README.md). |

GPL applies to the add-ons' own code. Models you make with them are yours.

After installing, restart Blender. If Blender saved its preferences on exit while the add-ons were being installed, re-tick them in Edit → Preferences → Add-ons.

## Scripts in this folder

| Script | What it does |
|---|---|
| `scripts/trellis_post.py` | Imports a trellis.cpp GLB, joins it, makes a decimated copy at a target triangle count, exports it as GLB with JPEG textures (Roblox-safe), and renders a side-by-side comparison with an optional reference model (add `back` for a rear view). |

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b --factory-startup --python Blender\scripts\trellis_post.py -- pet.glb - out 8000
```

## Export settings that work (owner's games)

- FBX: `apply_scale_options='FBX_SCALE_UNITS'` (the default exports 100× too big).
- GLB: `export_apply=True` (otherwise modifiers such as bevels and normals are dropped).
- Preview renders: set `view_settings.view_transform = "Standard"`, or colours look washed out compared with Roblox.
- Run Blender scripts headless: `blender.exe --background --factory-startup --python <script>.py`.

## Blender MCP

The Blender MCP server is configured for Claude, but it needs Blender open with its add-on's server started (it listens on `localhost:9876`). Without it, Claude runs Blender headless from the command line, which covers modelling, exporting and rendering.

## Recommended / optional (not installed)

| Resource | Licence | Notes |
|---|---|---|
| Rigify (built into Blender) | GPL | Basic Quadruped, Cat, Wolf, Horse metarigs for pets. Enable in Preferences. |
| Rigi-All | GPL | v1.6.0, extra rig helpers. |
| Roblox Blender plugin (Roblox/roblox-blender-plugin) | MIT | v1.0.5 (2026-04-20), "Upload to Roblox". Already covered by the map-builder skill's route. |
| Texel Density Checker, Polygraph | GPL | Polygraph has a Roblox budget preset. |
| Tree generators: Generate Tree, Modular Tree (GoodPie fork), Sapling | GPL | Only for organic trees; stylised trees come from the map-builder skill. |

## Rejected

building_tools (Blender 4.0 only), TexTools, QRemeshify, Instant Meshes (CurioMesh covers retopology), Den_S pastebin exporter (no source control or licence), Low Poly Colorizer, Animal Animator, Pinokio.
