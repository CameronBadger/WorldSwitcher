# WorldSwitcher

A Minecraft data pack that lets players move between the worlds of a multi-world Fabric server
with `/trigger <world>`, and puts them back exactly where they last stood in the world they
return to.

Built for Minecraft 26.4 on Fabric, alongside the [Worlds](https://github.com/Wroud/mc-worlds)
mod. Confirmed working in game on a live server.

> Known as **WorldBack** before version 3.0.0. The scoreboards and storage it uses still carry
> the old `worldback` name on purpose, so saved positions survive the rename.

> **Written by AI.** This pack, its build tooling and this page were written by Claude, an AI
> assistant made by Anthropic, working to the repository owner's instructions. A human decided
> what it should do and tested it on a live server, but no one has hand-written or line-by-line
> audited the code. Read it before running it on a world you care about, and keep a backup.
> See [How this was made](#how-this-was-made) and [License](#license).

## What it does

- `/trigger plots` starts a short countdown, then moves the player to the `plots` world.
- If they have been there before, they arrive at the exact spot, facing the same way.
- The player must stand still and take no damage during the countdown, or it cancels.
- A sound and a puff of smoke play at their feet on departure and on arrival, and a different
  sound plays when a switch is refused or cancelled.
- Everyone nearby hears the teleport, and chat announces `<player> traveled to <world>.`

## Requirements

| Requirement | Why |
|---|---|
| Minecraft 26.4, Fabric | The pack declares data pack formats 95-999; only 26.4 has been tested. |
| [Worlds](https://github.com/Wroud/mc-worlds) (`mc-worlds`) | Provides the extra worlds and the `worlds tp` command the pack calls. |
| [LuckPerms](https://luckperms.net/) | Optional. Only needed to restrict who may enter a world. |
| [Vanilla Permissions](https://github.com/DrexHD/VanillaPermissions) | Optional. Lets data pack commands read LuckPerms nodes. Without it every world stays open to everyone. |

## Install

1. Download `WorldSwitcher-v<version>-mc<game version>.zip` from the
   [Releases](../../releases) page.
2. Drop it into `<world>/datapacks/` on the server, removing any older copy first.
3. Run `/reload`.
4. Check chat for the `[WorldSwitcher] v<version> loaded` line, and confirm with
   `/datapack list`.

Every player then has a trigger per world, ready to use.

## Using it

```
/trigger survival
/trigger plots
/trigger battle
```

Those three are the shipped defaults. While the countdown runs, the seconds remaining show
above the hotbar. Looking around is fine; stepping off the spot, taking a hit, dying or logging
out cancels the switch and says why in chat.

## Configuring

Two files are meant to be edited, both under
`data/worldswitcher/function/` inside the pack. Edit them, then run `/reload`.

### Worlds (`worlds.mcfunction`)

One line per world:

```mcfunction
function worldswitcher:internal/place {name:"plots",world:"minecraft:plots",resume:"yes"}
```

| Field | Meaning |
|---|---|
| `name` | What players type after `/trigger`. Lowercase, no spaces. |
| `world` | The world's id. |
| `resume` | `"yes"` returns the player to their last position; `"no"` always uses the world's spawn. |

Keep the `survival` line. Any world that is not listed counts as part of survival.

### Countdown length (`settings.mcfunction`)

```mcfunction
scoreboard players set #seconds worldback.timer 5
```

Set it to `0` for an instant switch with no countdown.

### Adding a new world

The Worlds mod keeps player inventories separate per *group*, not per world, so a new world
needs a group of its own or it will share survival's inventory:

```
/worlds create <name> from-preset minecraft:flat
/worlds group create <name>
/execute in minecraft:<name> run worlds group join <name>
/execute in minecraft:<name> run gamerule mc-worlds:default_game_mode creative
/execute in minecraft:<name> run gamerule mc-worlds:force_game_mode true
```

Then add a line to `worlds.mcfunction` and run `/reload`.

## Restricting access

Every world is open to everyone by default; the pack restricts nothing on its own. To close one
off, set a LuckPerms node:

```
/lp user <player> permission set worldswitcher.deny.battle true
```

Notes:

- Unset or `false` allows the world. Operator status makes no difference.
- Holders of `*` or `worldswitcher.*` are exempt, so a full admin does not match every deny.
- Do not deny `survival`; it can trap a player in another world with no way back.
- LuckPerms on Fabric drops the namespace in world contexts, so the context is `world=plots`,
  not `world=minecraft:plots`.

## Troubleshooting

An operator can run:

```
/function worldswitcher:check
```

It plays every sound the pack uses and spawns both particle effects, without teleporting
anyone. Silence from it means the sound is not reaching the client rather than the switching
logic being broken. The version printed on `/reload` is there to catch a stale copy of the pack
still installed.

## Building from source

```
pip install mecha beet
python3 tools/build.py
```

This checks every function for vanilla command syntax errors, refuses to build if the version
disagrees anywhere in the pack, and writes the release zip into `dist/`.

> **Note:** the checker validates the *shape* of a command, not whether a sound, particle or
> world id actually exists, and it cannot check the `worlds` or `if permission` commands at all.
> Verify new sound names against the game's own `sounds.json`.

## Known limits

- `/worlds tp`, `/tp` and portals bypass the pack entirely: no countdown, and no saved position.
- Saved positions are keyed by player name, so a name change starts that player fresh.
- If a saved world is deleted, the teleport fails without a message.
- Cancelling inside the last half second still plays the departure sound, because it has already
  started; the failure sound follows it.

## How this was made

Claude, an AI assistant made by Anthropic, wrote every function in this pack, the build script
and this README, across a series of sessions with the repository owner. The owner set the
requirements, edited the behaviour through conversation, ran the pack on a real Fabric server and
reported back what actually happened in game.

What that means in practice:

- **It has been tested by a human, not just generated.** Version 3.3.1 is the first version
  confirmed working on a live server, and the notes in `CLAUDE.md` record exactly what was and
  was not checked.
- **It has not been formally reviewed.** No human has read every line, and there has been no
  independent audit or security review.
- **Some behaviour is still marked unverified in the project notes.** Those notes are kept
  honest on purpose; read them rather than assuming.

AI-written code can be confidently wrong. Treat this the way you would treat any unfamiliar
data pack from the internet: read it, try it on a test world first, and keep backups.

## License

Copyright (C) 2027 Cameron Badger.

This program is free software: you can redistribute it and/or modify it under the terms of the
[GNU General Public License](LICENSE) as published by the Free Software Foundation, either
version 3 of the License, or (at your option) any later version.

It is distributed in the hope that it will be useful, but **WITHOUT ANY WARRANTY**, without even
the implied warranty of merchantability or fitness for a particular purpose. See the
[GNU General Public License](LICENSE) for more details.

In plain terms: use it, run it, change it and share it freely, but if you distribute a modified
version you must release your changes under this same license, with the source available.

See [CHANGELOG.md](CHANGELOG.md) for the version history.
