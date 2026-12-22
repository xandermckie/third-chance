<p align="center">
  <img src="docs/media/banner.png" alt="Third Chance: a zombie silhouette in front of a full moon" width="100%">
</p>

# Third Chance (Project Zomboid, Build 42)

A zombie you kill has a small chance (default 5%) to rise again 2-5 real minutes later,
**faster** (sprinter walk type) and **hunting the nearest player**. It only gets one extra life.
If you burn, move or loot away the corpse before it rises, it stays dead.

## How it plays

<p align="center">
  <img src="docs/media/demo.gif" alt="Concept animation: a zombie is killed, a timer runs, it rises and sprints at the player" width="760">
</p>

*Concept animation drawn for this README. It is not in-game footage.*

1. You kill a zombie. The mod rolls against your **Chance** setting.
2. If it hits, a hidden timer starts for that body.
3. If the body is still there when the timer ends, it gets up as a sprinter and hunts the nearest player.
4. Kill it again and it stays down.

Bodies are a chore in most zombie games. Here, leaving one behind is a gamble.

## Install
Copy the `ThirdChance` folder into `%UserProfile%\Zomboid\mods\` and enable it in the Mods menu.
Layout is Build 42 style: `ThirdChance/42/...` (mod.info + media) and an empty `ThirdChance/common/`.

## Sandbox options
Chance (%), minimum and maximum delay in real seconds (World/Sandbox settings > Third Chance).

## How the code works
Everything runs from one server-side Lua file, [`ThirdChance.lua`](ThirdChance/42/media/lua/server/ThirdChance.lua), hooked into three game events:

| Event | What the mod does |
| --- | --- |
| `OnZombieDead` | Rolls the chance and queues the body's position with a rise time |
| `OnTick` | Every 30 ticks, checks the queue and raises any body that is due |
| `OnZombieUpdate` | Keeps risen zombies sprinting and re-targets every two seconds |

## Status
Written against Build 42 modding conventions but **not yet tested in-game**. Engine calls that may
differ between builds (walk type, targeting, corpse removal) are wrapped in `pcall`, so a wrong call
costs one buff, not a crash. If zombies rise but aren't faster/aggressive, open an issue with your
game version and `console.txt`. Pending risings are lost on save/quit; the timer is real time, so
pausing the game doesn't pause it.

This is an unofficial fan mod. It is not affiliated with The Indie Stone.
