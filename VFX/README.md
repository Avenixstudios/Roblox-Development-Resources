# VFX

Effects as code: each effect is a **recipe** (a Luau module that builds the effect from Studio's own particle textures) played through the VFX Forge emit module. Recipes are reusable in every game, need no uploads, and can be reviewed in git like any other code.

Checked 2026-12-07.

## Installed

| Resource | Version | Licence | How it is installed |
|---|---|---|---|
| [VFX Forge emit module](https://github.com/vfx-forge/module) | 3.4.0 | VFX Forge Developer License 2.0 (VFX-DL-2.0): free to use in Roblox games, commercial included. Studio plugins and effect-editor games may run it only with permission emailed by Viewport SIA. Code you or an AI assistant writes may use it in your own Studio session to play and test effects. Changed copies of the module carry the same licence; it may be shared only with its licence notice and never sold on its own; no AI training on it. | Wally: `ForgeVFX = "zilibobi/forge-vfx@3.4.0"` in `Scripts/wally.toml`. Not committed: `wally install` fetches it. |
| Kenney Particle Pack (96 textures, transparent and black-background sets) + Smoke Particles (77 textures) | — | CC0 | Downloaded to `Roblox Asset Library\VFX-Textures\`. Upload the ones you use with Asphalt. |

## The Effects module

`Scripts/src/Shared/Effects/` (ReplicatedStorage.Shared.Effects):

| File | What it is |
|---|---|
| `init.luau` | `Effects.start()`, `Effects.play(name, position, { color, seed })`, `Effects.register(recipe)`, `Effects.has(name)`. Client only. Clones the recipe's template, tints it, emits it with VFX Forge, cleans it up after `recipe.lifetime`. |
| `Recipes/HatchBurst.luau` | Egg hatch: Flash (soft glow) + Ring (flat shockwave on the ground) + Sparkles + four colours of fluttering Confetti. Built from `rbxasset://textures/particles/` textures only. |

```lua
-- LocalScript
local Effects = require(ReplicatedStorage.Shared.Effects)
Effects.start()
Remotes.PlayEffect.OnClientEvent:Connect(function(name, position, color)
	Effects.play(name, position, { color = color })
end)

-- Server (after the hatch result is saved)
Remotes.PlayEffect:FireAllClients("HatchBurst", egg:GetPivot().Position, rarityColour)
```

VFX Forge plays nothing on the server: the server only tells clients what to play.

### Add a recipe

1. Copy `Recipes/HatchBurst.luau`, rename it, change `Recipe.name`, `Recipe.lifetime` and `build()`.
2. Each `ParticleEmitter` stays `Enabled = false` and carries the VFX Forge attributes `EmitCount`, `EmitDelay` (seconds) and `EmitDuration` (0 = one burst).
3. Set the attribute `RarityTint = true` on layers that should take the rarity colour.
4. Add it to the `recipes` table in `init.luau` (or `Effects.register` it from game code).

### Gotchas found while building it

- VFX Forge's `vfx.recolor(color, "multiply", ...)` **rotates hue** (it is not an RGB multiply): a white layer comes out in the opposite colour. Effects therefore writes its own white → colour gradient on `RarityTint` layers. Use `"replace"` if you call `vfx.recolor` yourself.
- An emitter **outside the workspace** is played on a pooled clone placed where its source part is, so either parent the effect into the workspace (what Effects does) or move the template before emitting.
- A `ColorSequence` changes colour over a particle's life; it does not give each particle its own colour. Confetti uses one emitter per colour.
- `Orientation = VelocityPerpendicular` with a tiny upward speed lays a particle flat on the ground (rings, shockwaves).

### Status

Lint (Selene), format (StyLua) and type check (luau-lsp, strict) pass. The visual check in Studio was started in a play session but Studio disconnected before a frame of the burst was captured: **look at it once in a playtest before using it in a game.**

## Built-in particle textures (no upload)

`rbxasset://textures/particles/<name>`: `sparkles_main.dds`, `forcefield_glow_main.dds`, `forcefield_vortex_main.dds`, `explosion01_core_main.dds`, `explosion01_shockwave_main.dds`, `explosion01_implosion_main.dds`, `explosion01_smoke_main.dds`, `fire_main.dds`, `fire_sparks_main.dds`, `smoke_main.dds`, `SquareParticle.png` (Studio version-7f4fdf0456f844a4).

## Recommended / optional (not installed)

| Resource | Licence | Notes |
|---|---|---|
| [fraktality/spr](https://github.com/fraktality/spr) | MIT | Spring animation for UI and parts. |
| [AlexanderLindholt/TweenPlus](https://github.com/AlexanderLindholt/TweenPlus) | MIT | Tweens with more control (2026-11). |
| [Sleitnick/RbxCameraShaker](https://github.com/Sleitnick/RbxCameraShaker) | MIT | Camera shake (VFX Forge also has one). |
| [SamyBlue/Lightning-Beams](https://github.com/SamyBlue/Lightning-Beams) | MIT | Lightning bolts. |
| [Effect Designer Suite](https://github.com/MiaGobble/Effect-Design-Suite) | GPL-3.0 (presets: licence unknown) | Editor plugin, store 109890065116916. Use for designing; do not ship its presets. |
| [sebasvcx/ViewportStencil](https://github.com/sebasvcx/ViewportStencil) | MIT | Stencil / outline tricks. |
| VFX Forge plugin | Paid ($24.99, itch.io) | Visual editor and sequencer for the same emit module. |
| ParticleEmitter2D | Studio beta | Wait until it leaves beta. |

Rejected: egg-hatch VFX repos (exploit scripts), EvLightning, VFX Editor (VirtualButFake), Advanced VFX Plugin, Sine VFX.
