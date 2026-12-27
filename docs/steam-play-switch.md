# Turning on Steam Play on Steam for Mac without NotProton

Design for step 2 of [#4](https://github.com/MackyGames/steam-bridge/issues/4). **Nothing here is implemented.** It waits for Esteban's decision on Steam's terms, below.

Studied on 2026-12-27: client build 1797911173, NotProton `4c1f277` (GPLv3: read to learn the mechanism, no code or signatures taken).

## Steam's terms come first

[Steam Subscriber Agreement](https://store.steampowered.com/subscriber_agreement/), last updated 2026-09-10:

- **4.B** forbids tampering with the execution of Steam, and using unauthorized third-party software to control its processes or interface.
- **2.G** forbids modifying or reverse engineering it, except where the law allows it regardless.
- **4.D and 9.C**: Valve may restrict or close the account, without notice or refund.

No clause names compatibility tools, and none permits this. Loading our code into Steam, in either way below, falls under 4.B as written. The risk is the player's account, so the player would have to be told before accepting. This is a reading of the text, not legal advice. The Online Conduct Rules were not read. The tool folder alone (step 1) loads nothing into Steam.

## Two ways to load the switch

| | A. Patch `Steam.app` (NotProton's way) | B. Open Steam with our library |
|---|---|---|
| How | `LSEnvironment` in `Info.plist`, then sign again ad hoc | Our launcher starts the client with `DYLD_INSERT_LIBRARIES` |
| Files of Steam changed | `Info.plist`, `steam_osx`, signature | None |
| Valve's signature | Lost, with its entitlements | Kept |
| macOS permissions | Tied to the signature; NotProton resets them | Not affected, in principle |
| Undo | Restore the original | Open Steam normally |
| Weak point | A Steam update can undo it | Only works when Steam is opened from MackyGames |

**If we go ahead, B.** It never leaves Steam broken, because nothing of Steam changes on disk.

What was tested for B, with a library that writes a line and exits before Steam runs:

- `Steam.AppBundle/Steam/Contents/MacOS/steam_osx`, the real client, signed by Valve **without hardened runtime** (the macOS protection that rejects foreign libraries): the library loaded.
- `Steam.app` as Valve ships it (from `SteamMacBootstrapper.tar.gz`), the small starter: **has** hardened runtime and ignored the variable. B has to start the real client directly.

Not tested: a whole session started that way, whether the client restarts itself through the starter after an update, and whether Valve adds hardened runtime one day (B would then stop working, and Steam would open normally).

## What the switch must change inside Steam

1. **Enabled flag of the compatibility manager** (`CCompatManager`), before the step after sign-in that reads the tool folders.
2. **Valid platforms**: a Windows-only game with a tool counts as installable.
3. **Tool folder**: `STEAM_EXTRA_COMPAT_TOOLS_PATHS`, a variable Steam already reads.
4. **Compatibility tab**: the page exists in the Mac interface, and one check in its code hides it, in the game's properties and in Settings. What that check reads was not looked at.

Out: DRM (CEG, `CDRM`). Ownership is always checked by Steam.

## Finding the functions with our own means

No signature file per build. `CCompatManager` keeps its C++ type name in the binary, and that leads to its table of virtual functions: type name → type information → table → first function. On this build the first function is the "is it enabled" query, two instructions that read one byte (`0x810` of the object). The rest can be reached from log texts still in the binary (`Registering tool %s, AppID`). Checked by reading the file; nothing was changed in memory.

**Rule after an update:** every function is found and has the expected shape, or nothing is touched and Steam opens as usual, with a notice from us.

## The open questions of the issue

| Question | Answer |
|---|---|
| Steam Cloud when the tool's name has no "proton" | Not a problem for The Sims 2 Legacy: it has no Steam Cloud (quota 0, no rules in `appinfo`). For other games it stays open: our saves live in `~/Documents/Games`, not in a prefix, so the name alone would not fix it |
| Permissions asked again after a new signature | NotProton resets them on purpose. With B the signature does not change. Not tested |
| Steam's terms | Above |
| Environment for `steam_bridge` | `run` sets `SteamAppId` and `SteamGameId`. The Sims 2 does not depend on them: its app ID is fixed in its code |

## With NotProton installed

If `LSEnvironment` of `Steam.app` already loads a library, or `notproton.dylib` is in the process, our switch does nothing: only the tool is added. Two switches never run together.

## Without touching Steam

SteamCMD is Valve's own command-line client and can download the Windows version of a game on a Mac (`@sSteamCmdForcePlatformType windows`) with the player's account. It loads nothing into Steam, but the game is not installed or played from the Steam window, which is what #4 asks for. It is the way out if the terms rule out the switch. Not tested.
