# Item Roulette – Random Item Challenge

A client-side Don't Starve Together mod that adds a roulette wheel of 8 random items.

## Features

- Button in the main menu and in the HUD.
- Hotkey: `R`.
- 8 items are picked once from `AllRecipes`/`Prefabs`; the spin only randomizes the wheel angle.
- Client-only: no server changes, no items are granted.

## Install

1. Download `item-roulette.zip` from the latest GitHub release or use the Steam Workshop version.
2. Extract it into your DST `mods` folder, so that `modinfo.lua` is directly inside `mods/item-roulette/`.
3. Enable **Item Roulette – Random Item Challenge** in the in-game Mods menu.

## Publishing to Steam Workshop

DST does not have an upload button in the game itself. Use:

**Steam → Library → Tools → Don't Starve Mod Tools → Launch Mod Uploader**

Then switch the game to **Don't Starve Together**, click **Add**, select this folder, and use `preview.jpg` as the preview image.

When updating: increment `version` in `modinfo.lua`, create a new `v*` tag, and re-upload with **Update Data** checked.

## Development

```bash
luac -p modinfo.lua modmain.lua scripts/*.lua scripts/screens/*.lua
```

GitHub Actions validates Lua syntax and required mod files on every push/PR. Tags like `v0.1.0` also attach a ready-to-install ZIP to a GitHub release.

Author: **Susanich**
