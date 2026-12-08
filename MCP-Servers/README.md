# MCP Servers

The MCP servers Claude uses to act in Studio, Blender, ForgeGUI and GitHub, and the ones checked and left out.

Checked 2026-12-07.

## In use

| Server | What Claude does with it | Notes |
|---|---|---|
| **Roblox Studio MCP** (built into Studio, Assistant settings) | Runs Luau in Edit / Server / Client, edits scripts, screenshots, starts / stops play, inserts assets, generates meshes / materials / animations, Open Cloud calls | The official server. Pick the target with `datamodel_type`; DataStores only work from a playtest (Server), not Edit. |
| **Blender MCP** | Runs Python in an open Blender, screenshots, scene summaries | Needs Blender open with its add-on server started (`localhost:9876`). Without it, Claude uses Blender headless from the command line. |
| **ForgeGUI MCP** | 3D models, images, sounds, music, GUI generation, publishing to Roblox | Costs credits. Ask the owner before any paid generation. |
| **GitHub MCP** | Reads repos and searches code | Writing to a repo needs the GitHub app behind the connector to have **Contents: Read and write** on that repo; without it, pushes fail with 403 "Resource not accessible by integration". Otherwise push with git. |
| Meshy | 3D generation | Paid credits. |

## Optional

| Server | Licence | Notes |
|---|---|---|
| [Chrrxs/robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp) | MIT | v3.6.0: multiplayer playtests, breakpoints, microprofiler, monetization tools. Needs Node 22+ (not installed). Debugging only; overlaps the built-in server. |

## Not used

| Server | Why |
|---|---|
| Roblox/studio-rust-mcp-server | Archived; replaced by the server built into Studio. |
| boshyxd/robloxstudio-mcp | Archived 2026-06-06; continued as Chrrxs/robloxstudio-mcp. |
| Roblox/roblox-studio-agent-plugin | Same server plus a get-started skill: duplicate. |
| hope1026/weppy-roblox-mcp | Proprietary, telemetry. |
| studio-sidecar-mcp, Tripwire, roblox-devkit-ai, ZeroScript, Roqer | Thin, stale or unclear. |

### Spam / malware warning

Around 2026-09-22 a wave of repos appeared with only a README, an `index.html`, an SVG and a "download" badge pointing at a github.io page, and no source code. Examples: `Arther-hup/forge-context-engine`, `AallamR/RobloxForge-Intelligence`, `yarik-contr/mcp-forge-studio-bridge`, `arad01486-hash/studio-pulse-relay`, `chandtheblues99-ai/studio-bridge-mcp`, `fahad8236/ai-roblox-studio-bridge`, `DidiNUK/pet-99-companion-hub`. Treat anything shaped like that as a malware lure: no source, no install.

## Documentation feeds for Claude

- `https://create.roblox.com/docs/llms.txt`, `/docs/reference/engine/llms.txt`, `/docs/cloud/llms.txt`
- `https://create.roblox.com/docs/best-practices.json`
- Add `.md` to a Creator Docs page URL to get it as Markdown.
- [Roblox/creator-docs](https://github.com/Roblox/creator-docs) (CC BY 4.0, code samples MIT) and [Roblox/resources](https://github.com/Roblox/resources) (MIT: purchase handling, data store wrapper, leaderboard, retry, safe PlayerAdded examples).
