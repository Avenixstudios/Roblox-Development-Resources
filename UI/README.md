# UI

Game UI for simulators: one style per game, built from the installed Claude UI skills. Priority 5.

Checked 2026-12-07.

## Installed (Claude skills, `~/.claude/skills`)

| Skill | Style | Use |
|---|---|---|
| `stud-ui-clean-roblox` | Chunky 3D stud buttons, dark glass windows, rarity ladder | Tested Luau kit (StudUI, StudMotion) + 1022-icon library. |
| `folk-stud-ui` | White studded sheets, thick outlines, light rays | Ready HUD rail, shop, quests, backpack, index, settings, rebirth. |
| `studui` | Studded slabs, sticker text, reward windows | Daily / playtime / group rewards, rebirth, juicy effects. |
| `cartoon-game-icons` | Cartoon inventory / currency icons | Transparent PNG icons for shops and HUD. |

Pick **one** UI style per game. The skills' kits and icon packs are not committed here: they belong to their skill packs. Check icon licences before release (in the FOLK Icon Pack only `Ranks` and `Keyboard Keys` are CC0).

## Libraries

| Resource | Licence | Status | Notes |
|---|---|---|---|
| [Iris](https://github.com/SirMallard/Iris) | MIT | In `Scripts/wally.toml` (2.5.1) | Immediate-mode debug UI for admin / tuning panels. Not for player-facing UI. |
| [Fusion](https://github.com/dphfox/Fusion) | MIT | Optional | First choice if a game ever needs a reactive UI framework (v0.3 beta). |
| [Vide](https://github.com/centau/vide) | MIT | Optional | Lighter reactive UI (0.4.1). |
| [UI Labs](https://github.com/PepeElToro41/ui-labs) | GPL-3.0 plugin | Optional | Storybook for UI components (store 14293316215). |
| [TopbarPlus](https://github.com/1ForeverHD/TopbarPlus) | MPL-2.0 + credit condition | Optional | Topbar icons. |

Rejected: Roact (archived), react-lua (stale), Hoarcekat (replaced by UI Labs).

## Rules from the owner's games

- HUD scale: `clamp(min(viewportX / 1280, (viewportY − inset) / 620), 0.45, 1.15)`.
- Short screens (viewport height < 520): side buttons form a 4×2 grid top-left, clear of the thumbstick.
- A shop lists only products whose id is set (no broken buy buttons in test places).
- Toggling windows: check `Visible` before opening from a prompt, if the open call toggles.
