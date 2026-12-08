# Animals and Pets

How to get pets and creatures for collecting / hatching games, from free packs to custom models.

Checked 2026-12-07. There is **no open-source pet system or pet model repo on GitHub worth using**: searches for pets / eggs / "steal a" return exploit scripts, executor lures and a wave of 2026-09-22 HTML-only spam repos. Build pets with the pipeline below and the library code in `Scripts/`.

## Pet pipeline

1. **Model.** Pick the cheapest route that fits the art style:
   - stud / voxel / blocky pets: `lihfolk-stud-voxel` skill (Blender headless, rig and clips included)
   - smooth cartoon pets: a picture (render, concept, icon) → **trellis.cpp** → decimate to ~5–10k tris (see [3D-Models](../3D-Models/README.md))
   - simple shapes: Claude-scripted Blender model
   - hero pets only: ForgeGUI (ask first, ~8.8k credits)
2. **Clean up** in Blender: CurioMesh (low-poly retopology, LODs) or the Decimate modifier; NK Combine & Bake to get one MeshPart with one texture ([Blender](../Blender/README.md)).
3. **Rig** (if it walks): Rigify Basic Quadruped / Cat / Wolf / Horse metarigs. Roblox allows 4 bone influences per vertex.
4. **Animate**: idle, walk, jump. Use RBXMonkey or the Animation Clip Editor importer to get clips into Studio ([Animations](../Animations/README.md)). Floating / bobbing pets need no rig: tween them in code.
5. **Import**: Studio 3D Importer, or Asphalt for `.rbxm` models ([Tools](../Tools/README.md)).

Conventions from the owner's games:
- Model the pet facing **−Z**. Imported ForgeGUI pets arrive ~1 stud tall and facing −Z.
- Template heights used so far: pets 3.4 studs, eggs 6 studs.
- ForgeGUI meshes' SurfaceAppearance does not render: copy the ColorMap into `MeshPart.TextureID`.

## CC0 animal and creature packs

All CC0 (any use, no credit). Downloaded to `%USERPROFILE%\Documents\Roblox Asset Library\` (see its `SOURCES.md`).

| Pack | Author | Contents | Status |
|---|---|---|---|
| Cube Pets | Kenney | 24 blocky animals (beaver, bee, bunny, cat, chick, cow, dog, fox, lion, panda, penguin, pig, polar bear, tiger …), GLB / FBX / OBJ, rigged with 8 clips (idle, walk, run, eat, dance, gestures) | **Downloaded** → `Pets\Kenney - Cube Pets` |
| Ultimate Animated Animals | Quaternius | 12 animals (Alpaca, Bull, Cow, Deer, Donkey, Fox, Horse ×2, Husky, Shiba Inu, Stag, Wolf), animated, glTF | **Download by hand** (Google Drive quota block) → `Animals\` |
| Cute Animated Monsters | Quaternius | 21 cute creatures (Bat, Bee, Chicken, Crab, Ghost, Mushroom, Panda, Penguin, Pig, Yeti, Dragon …) | **Download by hand** → `Monsters\` |
| Ultimate Monsters | Quaternius | 50 monsters (Big, Blob, Flying, with "Evolved" variants: good for pet evolutions) | **Download by hand** → `Monsters\` |
| Cube World Kit | Quaternius | 107 blocky models incl. 9 animals | **Download by hand** → `Kits\` |
| Farm Animal Pack | Quaternius (2018) | 7 farm animals, no glTF | Skipped (old) |

The four Quaternius packs are on Google Drive, which refused automated downloads ("Quota exceeded"). Open the Drive links listed in `SOURCES.md` in a browser and download the glTF subfolders; if Drive still refuses, retry after 24 h or copy the folder into your own Drive first. Their destination folders already exist.

KayKit has no animal packs (characters and props only).

## Rejected

| Source | Why |
|---|---|
| GitHub "pet system" / "egg hatch" / PetFollowModule repos | No licence, or exploit scripts. |
| Omabuarts animal packs | No clear licence. |
| Old Quaternius itch.io animal uploads | Superseded by the packs above. |
| Sketchfab (unfiltered) | Mixed licences; use the CC0 filter only. |
