# Scripts

A Rojo project with the reusable Luau code: pinned Wally packages, Replica fetched at a pinned commit by `Tools/get-replica.ps1` (not committed), and the library's own modules, some of them taken from our games with ids and game-specific parts removed. Priority 6.

Checked 2026-12-07.

## Use it in a new game

```powershell
# once per PC: tools from the repo's rokit.toml (see Tools/README.md)
rokit install

.\Tools\get-replica.ps1           # Replica at its pinned commit, hash-checked (not committed)
cd Scripts
wally install                     # fetches Packages/ and ServerPackages/ from wally.lock (not committed)
rojo serve default.project.json   # then press Connect in Studio's Rojo plugin
```

Copy `Scripts/` into a new game's repo (or keep using it from here) and add the game's own code under `src/`. With Rojo serving, the files on disk are the source of truth: edits made in Studio to synced scripts (including Studio MCP `multi_edit`) are overwritten on the next sync.

Tree (from `default.project.json`):

| Studio location | Folder |
|---|---|
| ReplicatedStorage.Packages | `Packages/` (Wally, shared) |
| ReplicatedStorage.Shared | `src/Shared/` |
| ReplicatedStorage.ReplicaClient, ReplicaShared | `vendor/Replica/ReplicatedStorage/` |
| ServerScriptService.ServerPackages | `ServerPackages/` (Wally, server only) |
| ServerScriptService.Server | `src/Server/` |
| ServerScriptService.ReplicaServer | `vendor/Replica/ServerScriptService/` |
| StarterPlayer.StarterPlayerScripts.Client | `src/Client/` |

## Packages (`wally.toml`, locked in `wally.lock`)

| Package | Version | Licence | What for |
|---|---|---|---|
| [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) `lm-loleris/profilestore` | 1.0.3 | Apache-2.0 | Session-locked player data (server). Wrapped by `PlayerData`. |
| [Signal](https://github.com/Sleitnick/RbxUtil) `sleitnick/signal` | 2.0.3 | MIT | Events between modules. |
| [Trove](https://github.com/Sleitnick/RbxUtil) `sleitnick/trove` | 1.8.0 | MIT | Cleanup of connections and instances. |
| [Component](https://github.com/Sleitnick/RbxUtil) `sleitnick/component` | 2.4.10 | MIT | CollectionService-tag components (doors, pads, pickups). |
| [Cmdr](https://github.com/evaera/Cmdr) `evaera/cmdr` | 1.13.1 | MIT | Admin / debug command console. |
| [Iris](https://github.com/SirMallard/Iris) `sirmallard/iris` | 2.5.1 | MIT | Debug UI. |
| [VFX Forge emit module](https://github.com/vfx-forge/module) `zilibobi/forge-vfx` | 3.4.0 | VFX Forge Developer License 2.0 | Plays VFX; used by `Effects`. |

Pulled in as dependencies: `evaera/promise` 4.0.0, `sleitnick/symbol` 2.0.1.

### Replica (fetched, not a Wally package)

[MadStudioRoblox/Replica](https://github.com/MadStudioRoblox/Replica) (Apache-2.0) has no `wally.toml`. `Tools/get-replica.ps1` downloads its 6 source files and `LICENSE` at commit `9cae236` (2025-08-07) into `vendor/Replica/` and checks each file's SHA-256; `vendor/` is not committed. Its code expects `ReplicatedStorage.ReplicaShared`, which is where the project puts it. Use it to replicate server state to clients (player data views, plot state).

## Library modules (`src/`)

All `--!strict`, formatted with StyLua, linted with Selene and type-checked with luau-lsp. No place ids, product ids or other game-specific values.

| Module | Side | Origin | API |
|---|---|---|---|
| `Shared/Format` | Both | From one of our games | `Abbrev(1234) → "1.23K"`, `Cash`, `Commas`, `Time(75) → "1:15"`, `Odds(750) → "1 in 750"` |
| `Shared/Effects` | Client | New | `start()`, `play(name, position, { color, seed })`, `register(recipe)`, `has(name)`. See [VFX](../VFX/README.md). |
| `Shared/Effects/Recipes/HatchBurst` | Client | New | Egg hatch burst recipe (built-in textures only). |
| `Server/PlayerData` | Server | New, on ProfileStore, following our games' data rules | `start({ storeName, template, studioStore, keyFor })`, `get`, `canMutate`, `mutate(player, fn)`, `waitReady(player, timeout)`; Signals `loaded(player, data)` and `released(player)` (use `:Connect`) |
| `Server/ActionRouter` | Server | From one of our games, handlers removed | `new(remoteFunction, { getData, perSecond })`, `:handle(name, fn)`, `:start()`. One rate-limited RemoteFunction for every data-changing request. |
| `Server/PlotService` | Server | From one of our games, game-specific parts removed | `new(folder)`, `onAssigned` / `onFreed` callbacks, `:assign`, `:free`, `:get`, `:placeCharacter`, `:start()` |

### Wiring example (server)

```lua
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Server = ServerScriptService.Server

local PlayerData = require(Server.PlayerData)
local ActionRouter = require(Server.ActionRouter)
local PlotService = require(Server.PlotService)

PlayerData.start({ storeName = "PlayerData_v1", template = { cash = 0, pets = {} } })

local router = ActionRouter.new(ReplicatedStorage.Remotes.Action, { getData = PlayerData.get })
router:handle("Ping", function(player, data)
	return { ok = true, cash = data.cash }
end)
router:start()

local plots = PlotService.new(workspace.PlayerPlots)
plots:start()
```

### PlayerData rules (read before changing it)

- Studio play tests use `storeName .. "_Studio"` by default (or `studioStore = "mock"`), so test grants never touch live saves. Leftover Studio locks are taken over at once (test data only).
- A failed load kicks the player with a clear message and never saves default data over a real save.
- Grant valuable things only when `canMutate(player)` is true. In `ProcessReceipt`, call `waitReady` first and return `NotProcessedYet` unless it says `"ready"`; record the purchase id inside the same `mutate` as the grant.
- `mutate` callbacks must not yield.
- `loaded` and `released` are Signals from the `Signal` package, not BindableEvents: a BindableEvent copies the tables it carries, so a `loaded` handler would change a copy that is never saved. The `data` a `loaded` handler gets is the live save table. `released` fires only for players whose profile finished loading.

## Checks

From the repo root:

```powershell
.\Tools\check.ps1
```

Runs StyLua (format check), Selene (lint) and luau-lsp (type check) on `Scripts/src`.
