# Animations

Getting animations onto pets, NPCs and players. Priority 4.

Checked 2026-12-07.

## Routes

| Route | Licence | Status | Use for |
|---|---|---|---|
| Animation Clip Editor importer (Roblox, generally available 2026-03-31; 2026-08 update auto-saves to AnimSaves, Rig Type R15 / Custom) | Built in | Built in | Importing FBX / glTF animations onto R15 and custom rigs. |
| Adaptive Animation (Custom Humanoid, HumanoidRigDescription) | Built in | Built in | Humanoid rigs only. |
| **RBXMonkey**: Blender add-on + Studio plugin ([Cautioned/Blender-Animations-Plugin](https://github.com/Cautioned/Blender-Animations-Plugin)) | GPL-3.0 | **Installed** 3.1.3 | Animate in Blender, sync to Studio (bones → Motor6D, local port 31337). Works for pets with custom rigs. |
| Moon Animator 2 (store 4725618216) | Paid | Installed | Keyframe animation inside Studio. |
| Roblox Studio MCP `generate_animation` | Roblox | Built in | Quick generated clips. |
| Rigify (Blender built-in) | GPL | Recommended | Quadruped / cat / wolf / horse metarigs for pets. |

### RBXMonkey install details

- Blender side: extension `roblox_animations_importer_exporter` 3.1.3, from the GitHub release zip (Windows cp313 wheels), SHA-256 checked. Loads in Blender 5.3.
- Studio side: built from source at tag 3.1.3 (commit `48a1ea0`) with Rojo, saved as `%LOCALAPPDATA%\Roblox\Plugins\RBXMonkey-3.1.3.rbxm`. The repo's TestEZ test runner was **excluded** from the build (it would otherwise run as a plugin script). Scanned: every web request goes to `http://localhost:<port>/...` (the Blender link); other `HttpService` uses are JSON encoding; no `require(<id>)`, no `loadstring`.
- The store copy is plugin 16708835782 (same author); do not install both.

## CC0 animation libraries

Downloaded to `%USERPROFILE%\Documents\Roblox Asset Library\Animations\` (see its `SOURCES.md`).

| Library | Author | Contents | Licence |
|---|---|---|---|
| Universal Animation Library 2 (free tier) | Quaternius | 43 clips on a 65-joint mannequin, in-place and root-motion GLBs (farming, throwing, tree chopping, carrying, combat, zombie) | CC0 |
| Character Animations 1.1 (free) | KayKit | 173 clips on Medium and Large rigs (movement, combat, tools, simulation) | CC0 |
| Universal Base Characters (free tier) | Quaternius | 2 rigged humanoid bodies + hair / brow meshes, glTF | CC0 |
| Mini Characters | Kenney | 20 rigged characters with 32 clips + 23 accessories | CC0 |

**None of these rigs are R15.** Retarget the clips onto an R15 rig in Blender (or the Clip Editor importer's Custom rig type) before using them on Roblox characters. Universal Animation Library 1 (45 free, Pro $9.99) is the older set; UAL2 replaces it.

## Optional

| Resource | Licence | Notes |
|---|---|---|
| Mixamo | Free incl. games | Humanoid only; raw files may not be redistributed or put on the Creator Store. |
| Apex Animator (store 122196150020773) | Free | v1.7.0 (2026-10-19), alternative to Moon. |
| AccuRIG 2 | Free (ActorCore account) | Windows auto-rigger for humanoids. |
| Auto-Rig Pro | Paid ($25 / $50) | Quadruped rigging in Blender 2.93–5.3. |

## To build in-house

No maintained open-source procedural pet animation module exists (follow, hop, bob, look-at). Write one into `Scripts/` when the next pet game needs it, using `IKControl` and tweens.

Rejected: Den_S pastebin tools, Bandai Namco mocap (non-commercial), CMU mocap (cleanup cost), Styloo.
