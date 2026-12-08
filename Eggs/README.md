# Eggs and Hatching

Everything an egg needs: the model, the odds, the hatch effect. Checked 2026-12-07.

No external egg / hatch resource is worth using: the GitHub results are exploit scripts. Eggs are built from the parts of this library.

| Part | Where | Status |
|---|---|---|
| Egg model | Blender scripted, or trellis.cpp from an egg picture ([3D-Models](../3D-Models/README.md)). An egg is simple: a scripted model with a painted texture is usually enough. | Route ready |
| Hatch burst effect | `Scripts/src/Shared/Effects/Recipes/HatchBurst.luau`, played with `Effects.play("HatchBurst", position, { color = rarityColour })` ([VFX](../VFX/README.md)) | Written, linted and type-checked; Studio visual check still to do |
| Odds and roll | One odds function used by both the server roll and the shop UI, so the odds shown are always the odds rolled | Planned as a library module (`Shared/Odds`); not written yet |
| Hatch reveal UI | Game-specific: each game builds its own reveal (show "1 in N" with `Format.Odds`) | Build per game |

## Rules for paid eggs

Eggs bought with Robux (directly or through a currency bought with Robux) are paid random items:

- Show the odds of every result before the purchase, and keep them identical to the real roll (one shared odds function).
- Roll on the server only. The client gets the result after the server has saved it.
- Grant through `ProcessReceipt` only once the player's data is ready (`PlayerData.waitReady`), and record the purchase id so a receipt is never granted twice.

Read before shipping a paid egg: LihFolk vault notes on paid random items and "Purchase Data and Receipts", and the Roblox Creator Docs on paid random items (the Creator Docs win if they disagree).
