# AGENTS.md

SM64 Lua Redux: an SM64 TAS utility written in pure Lua, run inside the mupen64-rr-lua emulator.
It does not ship standalone (users get it through the repack at mupen64.com) and has no build step:
editing a script takes effect the next time the emulator loads it.
Full rules live in `CONTRIBUTING.md`; this file is a quick brief for coding agents.

## Project scope

- Intuitive for first-time users (reuse established UI and interaction patterns).
- Efficient for advanced users (hotkeys, etc.).
- Fast: the script must not lag mupen during regular operation.

## Layout

- `src/SM64Lua.lua`: entry point.
- `src/core`: core logic, `src/processors`: per-feature modules, `src/views`: UI, `src/res`: assets.
- `vendor/`: third-party libraries, do not edit them here (`api.lua`, `ugui-amalgamated.lua`, `breitbandgraphics-amalgamated.lua`, `json.lua`, `linq.lua`). ugui is developed in its own repository; update the amalgamated copy instead of patching it ad hoc.

## Conventions

- Formatting is defined by the `.luarc` file (sumneko/LuaLS). Use it, do not hand-format.
- Naming: locals and table keys `snake_case`, globals `PascalCase`, enums and constants `MACRO_CASE`.
- Add type annotations where inference fails, especially for `dofile` results (`---@module`, etc.).
- Copyright header on every non-library file (`SPDX-License-Identifier: GPL-3.0-or-later`), exact text in `CONTRIBUTING.md`.
- PRs target `main`.
