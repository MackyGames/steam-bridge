# Macky-Games as a Steam compatibility tool

A folder in `~/Library/Application Support/Steam/compatibilitytools.d/macky-games`. When the player chooses **Macky-Games** in a game's properties, Steam runs our `run` instead of the `.exe`, and `run` opens the MackyGames app of that game over Steam's own folder. Nothing is copied and Steam is not modified.

Steam for Mac only looks at that folder with Steam Play on. See [steam-play-switch.md](steam-play-switch.md).

## Use

```bash
./macky-steam install --app "/Applications/The Sims 2.app"
./macky-steam status
./macky-steam remove
```

Steam reads the folder when it starts, so it has to be restarted once. `install` can be repeated: it updates the tool and where the app is. `remove` deletes our folder and nothing else. The game keeps "macky-games" as its chosen tool in Steam's `config.vdf` until the player changes it there.

`macky-steam` never writes over a folder it did not make (marker `.macky-games`).

## What Steam for Mac does

Seen in Esteban's `console_log.txt` and `compat_log.txt`, 2026-11-27 and 2026-12-10, with the tool of NotProton:

| Step | Command |
|---|---|
| Install script, before a launch and after an install | `'<tool>/.'/run run '<client>/legacycompat/iscriptevaluator.exe' 'legacycompat\evaluatorscript_<id>.vdf'` |
| The game | `/bin/sh -c "'<tool>/.'/run waitforexitandrun  '<exe>'"` |
| Exit | Steam follows the pid it started and its children; the game stops being "Running" when they end |

## Tried in Steam

2026-12-27, client build 1797911173 with NotProton 1.2.7, Esteban's account:

- After `install` and one restart, `compat_log.txt` says `Registering tool macky-games` and `Loaded manifest for tool macky-games`. NotProton's tool stays next to it.
- Macky-Games shows up in the game's Compatibility tab. Once chosen: `Mapping AppID 3314070 to tool "macky-games"`. No other restart was needed.
- **Not tried: the launch.** The Steam copy of The Sims 2 does not start in our app yet (`Application load error S:0000065432`), so the running state, Stop, the exit code and macOS permission prompts are only covered by `tests/test_tool.sh`.

## What `run` does

| Verb | Result |
|---|---|
| `waitforexitandrun` | Finds the game by app ID, checks the exe, and **replaces itself** with the app (`exec`): same pid and exit code, so Steam's state and its Stop button work on the game |
| `run iscriptevaluator.exe` | Nothing, and says it went well: each MackyGames app has its own registry |
| `run` with anything else | Error. A helper never opens the game |
| `getcompatpath`, `getnativepath` | The same path: there is no prefix |

- The app ID is `STEAM_COMPAT_APP_ID`, then `SteamAppId`. `SteamAppId` and `SteamGameId` are set only for the game.
- The launch options the player writes in Steam are ignored, and noted in the log: they are for the `.exe`, and our apps do not pass them on yet.
- Log of the last launch, with the game's output: `~/Library/Logs/MackyGames/steam-<app id>.log`.
- If something is missing (app, external disk, game not supported) the player gets an alert. **Pending:** it is in English only; it must go through `macky::L` like the rest of our interface.
- Steam's overlay does not reach the game: `/bin/sh` is protected by the system and drops `DYLD_*`.

## Add a game

One file, `tool/games/<app id>.conf`: `name`, `bundle_id`, `program` (inside the `.app`), `exe` (from the game's folder) and `root_env` (the variable in which the app expects that folder). The app must accept `--exe <path>`.
