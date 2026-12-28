# steam-bridge

The piece of MackyGames that connects our game apps with Steam for Mac, so you can open them from your Steam library.

> This repository is not a game and contains no files from Steam or from any game. We are not affiliated with Valve, Microsoft, Apple or any game company. [Details](#not-affiliated-with-anyone).

## What Macky is and where it comes from

**Macky** (MackyGames) is an open source project to play classic PC games on Macs with Apple Silicon, without Wine or Rosetta. The shared part is [`macky-core`](https://github.com/MackyGames/macky-core); each game has its own repository on top of it.

MackyGames is made by Lovozeto (Esteban Loboguerrero), who wanted to play these games on a Mac. We are not engineers. We build it with the help of two AI tools, Claude and Antigravity, and we check the results by running the tests and the games. If you know more than we do about any of this, [we would love your help](#we-are-looking-for-help).

## What this repository does

It adds **Macky-Games** to the compatibility tools of Steam for Mac. When you choose it for a game, Steam opens the MackyGames app of that game instead of the Windows program. It does not modify Steam or copy the game.

It does not give you games or skip the purchase: you need the game in your own Steam account. The part that asks Steam whether the account owns the game is in [`macky-core`](https://github.com/MackyGames/macky-core/tree/main/src/steam_bridge).

**Games it is for:** *The Sims 2 Legacy Collection* (Electronic Arts Inc.) is the first one. *Age of Mythology: Retold* (Microsoft) is planned.

## Status

In development. Steam loads the tool and lets you choose it, but **no game has been opened with it from Steam yet**: the Steam copy of *The Sims 2* does not start in our app for now.

## What you need

- A Mac with Apple Silicon and macOS 26 or later.
- Steam for Mac with Steam Play on. Today that needs [NotProton](https://github.com/NotProtonNot/NotProton), a separate project; [why](docs/steam-play-switch.md).
- The MackyGames app of the game, already built.

## Install and remove

There is nothing to build.

```bash
git clone https://github.com/MackyGames/steam-bridge.git
cd steam-bridge
./macky-steam install --app "/Applications/The Sims 2.app"
./macky-steam status
```

Restart Steam once. Then open the game's properties in Steam, go to **Compatibility** and choose **Macky-Games**.

To remove it:

```bash
./macky-steam remove
```

To run the tests, which use a separate folder and not your Steam:

```bash
tests/test_tool.sh
```

## We are looking for help

You do not need to be an expert. This is what helps most:

- **People with Steam on a Mac:** install the tool, tell us whether it shows up, and on which version of Steam and macOS.
- **People who know Steam Play or Proton:** review how the tool talks to Steam, in [docs/compat-tool.md](docs/compat-tool.md).
- **Programmers:** shell scripts here, C++ for the part in `macky-core`.

**How to start**

1. Look through the [open issues](https://github.com/MackyGames/steam-bridge/issues), or open a new one and tell us what you found or what you want to try.
2. For a change, make a branch named `type/short-description` (for example `fix/window-focus`), keep it to one thing and open a pull request. Say what you tested and on which Mac.
3. Write issues, code and pull requests in English. It does not have to be perfect.

**Never send** game files, cracks, serial numbers, modules translated from a game, or logs with personal data.

## Learn more

- [docs/compat-tool.md](docs/compat-tool.md): how the tool works and how to add a game.
- [AGENTS.md](AGENTS.md): rules and findings. [PLAN.md](PLAN.md): the plan.

## Not affiliated with anyone

This is an independent, open source project. It is **not affiliated with, endorsed by or sponsored by** any of the companies named here.

- *The Sims 2* is a trademark of Electronic Arts Inc. *Age of Mythology* is a trademark of the Microsoft group of companies.
- Windows, DirectX, Direct3D and Xbox are trademarks of Microsoft. Steam is a trademark of Valve Corporation. Apple, Mac, macOS and Metal are trademarks of Apple Inc.
- Any other name belongs to its owner. We use names only to say what the project works with.

## License

The code in this repository is released under the [MIT license](LICENSE), © Lovozeto - Esteban Loboguerrero. The license covers our code only.

- Games, their files and their trademarks belong to their owners.
- MackyGames is a trademark of Lovozeto - Esteban Loboguerrero. The MIT license does not cover the name or the mark.
