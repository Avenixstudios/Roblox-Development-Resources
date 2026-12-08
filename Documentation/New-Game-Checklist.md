# New Game Checklist

Tick through this when starting a game and again before publishing.

## Start

- [ ] Make a game repo (private if it will hold ids) and copy `Scripts/` in, or point Rojo at this repo's `Scripts/`.
- [ ] `rokit install`, `wally install`, `rojo serve`, Connect in Studio.
- [ ] Make the game's vault (notes, changelog, references) like the existing games' vaults.
- [ ] Choose **one** UI skill style.
- [ ] Server entry script: `PlayerData.start` with a versioned store name (`PlayerData_v1`), `ActionRouter`, `PlotService` if plots.
- [ ] Client entry script: `Effects.start()`, the UI, a listener for the server's effect remote.
- [ ] Map: map-builder / biome-zones skill, or the Stravant plugins by hand.
- [ ] Models: CC0 packs → Blender scripted → trellis.cpp → ForgeGUI (ask first). Keep each MeshPart ≤ 20k tris (pets ≤ 10k).

## Data and money (read the LihFolk notes' Common mistakes + Checklist first)

- [ ] Template has every field; `Reconcile` fills new fields for old saves.
- [ ] Studio tests use the `_Studio` store (default) or the mock store.
- [ ] Every Robux purchase: `ProcessReceipt` waits for `PlayerData.waitReady`, grants inside one `mutate`, records the purchase id, returns `NotProcessedYet` when not ready.
- [ ] Paid random items (eggs bought with Robux or a Robux-bought currency): odds shown before purchase, from the same function the server rolls with.
- [ ] All data-changing requests go through `ActionRouter`; every handler checks its arguments' types and ranges.
- [ ] The client never sends amounts, prices or results: the server works them out.

## Before publishing

- [ ] `.\Tools\check.ps1` passes.
- [ ] Playtest: fresh player (tutorial), rejoin (data kept), two quick rejoins (session lock), leave during load.
- [ ] Phone / small-screen check (HUD scale, thumbstick area).
- [ ] Console clean in a full playtest.
- [ ] All asset ids are owned by the game's creator (user or group) and uploaded private where licences require it.
- [ ] Icon and model licences checked (CC0 / your own / ForgeGUI terms); no skill-pack assets redistributed outside the game.
- [ ] Product and pass ids filled in config; shop hides any product without an id.
- [ ] No API keys, ids or secrets committed to a public repo.
