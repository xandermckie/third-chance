# Third Chance (Project Zomboid, Build 42)

A zombie you kill has a small chance (default 5%) to rise again 2-5 real minutes later,
**faster** (sprinter walk type) and **hunting the nearest player**. It only gets one extra life.
If you burn, move or loot away the corpse before it rises, it stays dead.

## Install
Copy the `ThirdChance` folder into `%UserProfile%\Zomboid\mods\` and enable it in the Mods menu.
Layout is Build 42 style: `ThirdChance/42/...` (mod.info + media) and an empty `ThirdChance/common/`.

## Sandbox options
Chance (%), minimum and maximum delay in real seconds (World/Sandbox settings > Third Chance).

## Status
Written against Build 42 modding conventions but **not yet tested in-game**. Engine calls that may
differ between builds (walk type, targeting, corpse removal) are wrapped in `pcall`, so a wrong call
costs one buff, not a crash. If zombies rise but aren't faster/aggressive, open an issue with your
game version and `console.txt`. Pending risings are lost on save/quit; the timer is real time, so
pausing the game doesn't pause it.
