# Busted

**Going down, getting tackled and giving up no longer cost the same.**

A single-player mod for GTA VI on PC.

<!-- Screenshots go here -->

> **Work in progress.** It is playable, but some things are not solved yet. See [Still to fix](#still-to-fix).

The base game takes the same small share of your BuckMe balance in all three cases. This mod turns it into a fee that depends on your wanted stars.

| What happened | Fee |
|---|---|
| Hospital | $750, plus $750 per star |
| Arrested by force | $600 per star |
| You gave yourself up | $300 per star |

## Features

- Counts five stars at most.
- The game still takes your pocket cash, as it always did.
- Nothing changes during missions.

## Requirements

- GTA VI **1.0.2.1**. Other versions are not supported.
- [VISE](https://github.com/letilav0/VISE). Developed with a lightly modified 0.9.5, and not tested yet with the standard version.
- Linux with **PengVIn**. For Windows, see below.

## Install

### Linux (PengVIn)

1. Download `busted-0.3.0-pengvin.zip` from the **Releases** page.
2. Extract the `busted` folder into PengVIn's `mods` folder, usually `~/.local/share/PengVIn/mods`.
3. Turn on VISE and Busted in PengVIn, then restart the game.

### Windows

**Experimental: not tested yet.** The mod is made of VISE scripts only, and VISE runs on Windows, so it should work.

1. Download `busted-0.3.0-vise-scripts.zip` from the **Releases** page.
2. Extract it into the folder that already holds VISE's `scripts` folder, and let the folders merge.

If you try it, please open an issue to say how it went.

## Settings

Settings are at the top of the scripts. The names and comments in the code are in French.

- `busted/scripts/busted.luau`: `FRAIS` holds the three fees.

## Still to fix

- With the standard VISE, the right total is taken but the game still shows its own amount on screen.

If you solve one of these, a pull request is very welcome.

## Build from source

`./build.sh` compiles the small native module with any C compiler and puts the archives in `dist/`.

## Make it yours

Fork it, take it apart, fix what bothers you, or use it as the starting point for your own mod. You do not need to ask. The licence only asks that you keep the credits and share your version's source under the same terms.

## Credits

- PengVIn (GPL-3.0): `pengvin_mod.h`, the mod interface
- [VISE](https://github.com/letilav0/VISE) by letilav0 (MIT): the script engine this mod runs on

Vibe-coded with Claude, tested in the game by hand.

## Licence

[GPL-3.0-or-later](LICENSE).

This is an unofficial fan project, not affiliated with Rockstar Games or Take-Two Interactive. It contains no game files.
