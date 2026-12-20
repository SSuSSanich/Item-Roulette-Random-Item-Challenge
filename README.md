# Item Roulette – Random Item Challenge

A small client-only mod for **Don't Starve Together**. It adds a roulette wheel with 8 random items from the game's own item database.

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3859599361) · [Latest release](https://github.com/SSuSSanich/Item-Roulette-Random-Item-Challenge/releases/latest)

## What it does

- Adds an **Item Roulette** button to the main menu and to the in-game HUD.
- Hotkey: **R**.
- Picks 8 items once from `AllRecipes`/`Prefabs`; spinning only randomizes the wheel angle.
- Purely client-side: no server changes, no items are granted to the player.

## Install

### Steam Workshop (recommended)

1. [Subscribe to the mod](https://steamcommunity.com/sharedfiles/filedetails/?id=3859599361).
2. Enable **Item Roulette – Random Item Challenge** in the in-game **Mods** menu.
3. Restart the game if it does not appear immediately.

### From GitHub

1. Download `item-roulette.zip` from the [latest release](https://github.com/SSuSSanich/Item-Roulette-Random-Item-Challenge/releases/latest).
2. Extract it into your DST `mods` folder, keeping this layout:
   ```text
   mods/item-roulette/modinfo.lua
   mods/item-roulette/modmain.lua
   mods/item-roulette/scripts/...
   mods/item-roulette/modicon.tex
   mods/item-roulette/modicon.xml
   ```
3. Enable the mod in the **Mods** menu.

## Compatibility

- Requires Don't Starve Together (`api_version = 10`).
- Client-only: safe to use on any server; the server does not need the mod.
- Does not grant items or alter world generation.

## Development

```bash
luac -p modinfo.lua modmain.lua scripts/*.lua scripts/screens/*.lua
```

GitHub Actions runs the same validation on pushes and pull requests. Pushing a `v*` tag (for example `v0.1.0`) also builds `item-roulette.zip` and attaches it to a GitHub release.

When releasing an update: bump `version` in `modinfo.lua`, commit, then push a new tag. See [Publishing to Steam Workshop](docs/PUBLISHING.md) for upload instructions.

## License

MIT — see [LICENSE](LICENSE). Forks and improvements are welcome.

Author: **Susanich**
