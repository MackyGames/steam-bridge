# steam-bridge

First read the org rules in `../AGENTS.md` and the symptoms index in `../macky-core/docs/sintomas.md`.

@../AGENTS.md

## Status

- **Compatibility tool** (`tool/`, `macky-steam`): "Macky-Games" in Steam for Mac. [docs/compat-tool.md](docs/compat-tool.md). Steam loads it and lets the player choose it; **no game has been launched with it from Steam yet**.
- **Steam Play without NotProton:** design only, waiting for a decision on Steam's terms. [docs/steam-play-switch.md](docs/steam-play-switch.md).
- The connector the games use lives in `macky-core/src/steam_bridge/`. The plan is in [PLAN.md](PLAN.md).

## How to run it

`tests/test_tool.sh` (nothing to build; it uses its own HOME and Steam folder) and `shellcheck tool/run macky-steam tests/test_tool.sh`.

## Findings

Data from this project that is of no use to others: addresses, its own formats, measurements. Whatever is useful to another port goes in `../macky-core/docs/sintomas.md`.

- **Never run Valve's `Steam.app` starter in a test, not even with another HOME.** It talks to the Steam already open: on 2026-12-27 it made Esteban's Steam rewrite `registry.vdf` and show a "Restart Needed" window.

- **Steam's windows belong to `Steam Helper`**, a process that computer use cannot see or click. Choosing the tool in the game's properties needs a person.

## Open

[#4](https://github.com/MackyGames/steam-bridge/issues/4).
