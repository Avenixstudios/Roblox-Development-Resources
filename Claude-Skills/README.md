# Claude Skills

Skills that give Claude Roblox knowledge and repeatable workflows. Priority 7.

Checked 2026-12-07. Skills live in `%USERPROFILE%\.claude\skills\`.

## Installed

| Skill | Source | Licence | Version | What it adds |
|---|---|---|---|---|
| `roblox-dev-skill` | [MSayib/roblox-dev-skill](https://github.com/MSayib/roblox-dev-skill) | MIT | v2.24.0, commit `b0e07a3` (git clone) | Verified current Roblox / Luau facts (engine 0.749), Studio's 41 MCP tools and 18 rbx-* skills, 20 reference guides, tested workflows. No hooks. |
| `roblox-map-builder` | Owner's skill pack | Proprietary, **never redistribute** | — | Blender maps → Roblox. |
| `folk-treadmills` | Owner's skill pack | Proprietary, **never redistribute** | — | Voxel treadmills for speed games. |
| `lihfolk-stud-voxel` | Owner's skill pack (LihFolk) | Pack licence | — | Stud / voxel pets, bosses, vehicles. |
| `roblox-biome-zones` | Owner's skill pack | Pack licence | — | Biome zones for distance courses. |
| `cartoon-game-icons` | Owner's skill pack | Pack licence | — | Cartoon UI icons. |
| `folk-stud-ui`, `studui`, `stud-ui-clean-roblox` | Owner's skill packs | Pack licences | — | UI styles (one per game). |
| Superpowers | Claude plugin | — | — | Planning, TDD, debugging, review workflows. |

Update `roblox-dev-skill` (when the owner says yes):

```powershell
git -C "$env:USERPROFILE\.claude\skills\roblox-dev-skill" pull
```

## Knowledge vaults (local, not in this repo)

`Documents\Roblox Vaults\`: the LihFolk Vault V2 (deep notes, `INDEX_SLIM.md`, `SYMPTOMS.md`, `ROUTER.md`) and the Adam Does Roblox vault (short notes, CC0 asset lists). Claude reads these before building systems: grep `INDEX_SLIM.md` (or `SYMPTOMS.md` for bugs), read the note's TL;DR, and read the full "Common mistakes" and "Checklist" sections for data, purchases and remotes.

## Optional

| Skill | Licence | Notes |
|---|---|---|
| [EL4CTEO/roblox-skills](https://github.com/EL4CTEO/roblox-skills) | MIT | 23-skill plugin (v1.1.6). Overlaps `roblox-dev-skill`; add only if a specific skill is missing. |

## Rejected

| Skill | Why |
|---|---|
| brockmartin/roblox-game-skill | No licence. |
| SyphoDev-yt/roblox-ai-skills | Custom licence that forbids bundling. |
| AshExplained, nonlooped/roblox-suite, claude-roblox-game-studio | Thin or duplicate. |
| dig1t/claude-luau-lsp | Wrapper; luau-lsp is run directly instead (see [Tools](../Tools/README.md)). |
