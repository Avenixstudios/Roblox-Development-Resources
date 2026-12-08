# 3D Models

Ways to get 3D models for pets, eggs and props, cheapest first. Priority 2 and 8: make custom models and spend fewer ForgeGUI credits.

Checked 2026-12-07.

## Generation routes

| Route | Cost per model | Licence | Status | Best for |
|---|---|---|---|---|
| **trellis.cpp** (local, image to 3D) | 0 credits, ~1 min on an RTX 4070 | MIT code; weights: see below | **Installed and tested** | Any pet / prop you have a picture of (a render, concept art, a 2D icon). |
| Blender scripted models (Claude writes the Python) | 0 credits | Your own | In use | Stud / voxel pets (`lihfolk-stud-voxel` skill), simple props, anything with exact shapes. |
| Roblox Studio MCP `generate_mesh` / `generate_procedural_model` | Free (Roblox) | Roblox | Built in | Quick props directly in Studio. |
| ForgeGUI `generation_model_3d` | ~8.8k credits (high quality) | ForgeGUI terms | In use, **ask the owner before every generation** | Hero models when trellis is not good enough. |
| Meshy | Meshy credits | Meshy terms | Connected | Alternative paid route. |

## trellis.cpp (installed)

[pwilkin/trellis.cpp](https://github.com/pwilkin/trellis.cpp), a C++/GGML port of Microsoft TRELLIS.2-4B. Windows CUDA build, no Python.

| Item | Value |
|---|---|
| Runtime | v0.8.1, `trellis-cuda-windows-x64.zip` (SHA-256 checked against the GitHub release digest) |
| Install path | `%USERPROFILE%\Tools\trellis\v0.8.1\` (`trellis-cli.exe`, `trellis-server.exe`) |
| Weights | q8 GGUF set from Hugging Face `ilintar/trellis2-gguf` (10 files, each checked against its LFS SHA-256), in `%USERPROFILE%\Tools\trellis\models\q8\` |
| Licences | Code MIT. Source models: TRELLIS / TRELLIS.2 MIT, BiRefNet MIT, DINOv3 under Meta's DINOv3 licence. Weights are **never committed** (`*.gguf` is in `.gitignore`). |

### Test, 2026-12-07 (RTX 4070 12 GB)

Input: a 800×800 render of a cub pet on a snowy floor (background removed automatically by BiRefNet).

| Measure | Result |
|---|---|
| Time | 57 s end to end (flow sampling ~4 s per stage) |
| VRAM | ~3.8 GB peak at `--res 512` (sampled every 0.5 s) |
| Output | 149,456 triangles, 1024 px texture atlas, GLB 4.8 MB |
| After Blender decimate to 8,000 tris | 430 KB GLB, still reads well (face, cheeks, hat kept) |
| Back side (not in the picture) | Plausible shape; colours of nearby parts can bleed (the tail picked up hat green) |

Compared with the hand-built Blender model of the same pet (4,052 tris), the trellis copy matched the silhouette and markings from one image. ForgeGUI models live only in Roblox (published straight to the account), so the ForgeGUI comparison is on cost: 0 credits vs ~8.8k.

### Use it

```powershell
$T = "$env:USERPROFILE\Tools\trellis"
& "$T\v0.8.1\trellis-cli.exe" pet.png "out\pet.glb" --models "$T\models\q8" --res 512 --require-gpu --webp off
```

- `--res 512` is the light path (fits 12 GB easily). `--res 1024` uses the cascade and the README says it needs ~16 GB; not tested here.
- `--webp off` writes PNG textures; Roblox's importer may not read WebP inside a GLB.
- Output is ~150K faces: always decimate before Roblox (20,000 tris per MeshPart limit). Use `Blender/scripts/trellis_post.py` (decimate + JPEG-texture GLB + a comparison render) or CurioMesh for clean low-poly retopology.
- `--seed N` gives another variant of the same image; `--no-texture` for geometry only.
- `trellis-server.exe` serves `POST /generate` for batch jobs.

### Other local image-to-3D (not installed)

| Resource | Licence | Notes |
|---|---|---|
| Pixal3D (TencentARC), runs in the same `trellis-cli --model pixal3d` | MIT code; model licence signals conflict | Confirm the weight licence before shipping anything made with it. |
| TRELLIS.2-stableprojectorz (IgorAherne) | MIT fork | Windows one-click installer, claims 8 GB. Second route if trellis.cpp breaks. |
| Stable Fast 3D (Stability AI) | Stability Community licence (free under $1M revenue, registration) | ~6 GB, quick props, Windows experimental, last push 2025-01. |
| Hunyuan3D-2 / 2mini | Tencent licence excludes the EU, UK and South Korea | Only usable outside those territories. |

## CC0 asset packs (downloaded)

Downloaded to `%USERPROFILE%\Documents\Roblox Asset Library\` (not in this repo; see its `SOURCES.md` for the exact source of every pack). All CC0: free for any use, no credit needed.

| Pack | Author | Models | Folder | Use |
|---|---|---|---|---|
| Food Kit | Kenney | 200 (GLB / FBX / OBJ) | `Props\` | Food shop items, café / restaurant props |
| Holiday Kit | Kenney | 99 | `Props\` | Christmas / winter maps (log cabins, trees, presents, sleds, lights) |
| Factory Kit 3.0 | Kenney | 143 (38 conveyor pieces) | `Props\` | Tycoon conveyors, machines, pipes |
| Restaurant Bits | KayKit | 144 glTF | `Props\` | Kitchen and restaurant props |
| Holiday Bits (free) | KayKit | 98 glTF | `Props\` | Christmas props |
| Mini Characters | Kenney | 20 rigged characters + 23 accessories | `Characters\` | NPCs |
| Universal Base Characters (free) | Quaternius | 2 rigged bodies + hair meshes | `Characters\` | Human NPC bases |
| Cube Pets | Kenney | 24 rigged animals | `Pets\` | Blocky pets, see [Animals](../Animals/README.md) |
| Particle Pack, Smoke Particles | Kenney | 96×2 + 77 textures | `VFX-Textures\` | Particle textures, see [VFX](../VFX/README.md) |

Animation libraries: see [Animations](../Animations/README.md). Four Quaternius packs (animals, two monster sets, Cube World) need a manual download: see [Animals](../Animals/README.md).

| Other source | Licence | Notes |
|---|---|---|
| Poly Pizza | Per model (CC0 or CC-BY) | CC-BY needs credit; check each model. |
| Roblox reference project files (create.roblox.com/docs/art/modeling/project-files) | Roblox | Skinned creature FBX, R15, trees: good rigging references. |
| Sketchfab | Mixed | Only with the CC0 filter. |
