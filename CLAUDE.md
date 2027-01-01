# WorldSwitcher

A datapack for one multi-world Minecraft Fabric server. `/trigger <world>` moves a player
between worlds and returns them to their last position there. Current version: 3.3.1.

The owner may still say "WorldBack". That is WorldSwitcher's name before 3.0.0.

A second pack, ServerScores, was split out of this one at 2.1.0 and is developed elsewhere.
Nothing here may depend on it.

## Server

- Minecraft 26.4, Fabric.
- **Worlds** mod (`mc-worlds`, source: https://github.com/Wroud/mc-worlds). Facts below were read from its 2.3.9 source.
- **LuckPerms** is installed. **WorldEdit** is wanted in plots.
- **Vanilla Permissions** (https://github.com/DrexHD/VanillaPermissions) is needed for per-world denies. Not confirmed as installed.

| Trigger | World id | Worlds group | On arrival |
|---|---|---|---|
| `survival` | `minecraft:overworld` (plus Nether and End) | none (default) | last position |
| `plots` | `minecraft:plots` | `plots`, creative | last position |
| `battle` | `minecraft:battle` | `battle`, creative | world spawn |

These are the shipped defaults. Ask the owner for the live `worlds.mcfunction` and
`settings.mcfunction` before a release, because they may have been edited on the server.

## Commands

```
pip install mecha beet
python3 tools/build.py     # check and zip the pack into dist/
```

`tools/run_mecha.py` is a wrapper the build calls; it exists only so the checker can
print on Windows when its output is captured. Do not call it by hand.

**The check cannot tell whether a sound or particle name exists.** It validates the shape of a
command, so `playsound minecraft:entity.villager.not_real` passes and is then silent in game.
The four sound names this pack uses were checked by hand against `minecraft/sounds.json` in the
game's own downloaded assets (2049 entries); do the same for any new sound.

The check covers vanilla syntax only. It cannot check `worlds ...` or `if permission ...`, and it does not run anything.

To deploy: remove the pack's old zip from `<world>/datapacks`, add the new one, run `/reload`, confirm with `/datapack list`.

## Status

**Confirmed working in game by the owner on 2026-12-30, on version 3.3.0.** That is the owner's
own report, covering the pack as a whole rather than a checklist of individual behaviours. Before
that date nothing here had ever been run on a server.

What is known:

- The owner reported the early multi-world version (2.0.0) "working well".
- Inventories were shared at first because worlds had not joined a Worlds group. Fixed by joining them; not a pack bug.
- Earlier silence from the sounds was not a fault in the pack. The sound names, the command shape
  and the cancel path were all correct; what was missing was any way to tell which version the
  server had loaded. The reload message now names it.

Worth re-checking after any change:

1. `/trigger plots` and back: position, facing and dimension restored, including when leaving from the Nether.
2. Countdown: finishes at 5 seconds; cancelled by a hit; waits for landing if the player is mid-air at zero; cancelled by logging out.
3. `worldswitcher.deny.battle true` blocks a normal player, and does not block an admin with `*`.
4. Stand still through a whole countdown, then try again and take one step: the second attempt must cancel with "you moved", and looking around must not cancel it.
5. Effects: a tick sounds on each of 5, 4, 3, 2, 1; the teleport sound is heard before the world changes, and again on arrival; the arrival line appears in chat.
6. Failure sounds: cancel one switch by stepping away and another by taking a hit, and confirm the dud sound plays both times.

## Layout

All paths are under `packs/worldswitcher/data/worldswitcher/function/`.

**Files the owner edits:** `worlds.mcfunction` (one line per world) and `settings.mcfunction` (countdown seconds). Keep their format stable; changing it is a breaking change.

**`worlds.mcfunction` runs in two modes.** `load` sets `#setup` to 1 and calls it once, so each line registers its world. After that `tick` calls it every tick, so each line serves its world. `internal/place` picks the mode.

Flow for `/trigger plots`:

1. `internal/place` enables the trigger, sees the score, and calls `go`.
2. `internal/go` checks: already teleporting, already there, denied, on solid ground. Then it starts the countdown.
3. `internal/countdown` runs every tick: cancels, ticks and shows the number, plays `puff` ten
   ticks before the end, or finishes.
4. `internal/travel` runs `capture`, `save` (old place), then `restore` (new place), and
   announces the arrival in chat.
5. `internal/restore` calls `teleport` if there is a saved position and `resume` is `"yes"`; otherwise it runs `worlds tp`, which goes to the world's spawn.
6. `tick` plays `puff` again the tick after arrival, so the far-end effect happens in the new world.

Refusals go through `internal/deny` (message, then `internal/fail`); cancellations go through
`internal/cancel` (message, then `internal/fail`). `internal/fail` is the dud sound and smoke.

### State

| Where | Holds |
|---|---|
| storage `worldback:data` | `<place>.p<id>` = `{dim,x,y,z,yaw,pitch,...}`. **Persistent player data** |
| score `worldback.id` | Permanent number per player. Also `#next`, `#setup`, `#denied` |
| storage `worldback:config` | `homes."<dimension>"` = place name. Rebuilt on load |
| storage `worldback:tmp` | Working values, only valid within one function chain |
| score `worldback.to` | Pending destination number. Also `#count`, `#to.<name>` |
| score `worldback.timer` | Ticks left. Also `#seconds`, `#20`, `#part`, `#left` |
| scores `worldback.hurt`, `.absorbed`, `.left` | Stat counters, zeroed when a countdown starts |
| scores `worldback.lockx`, `.locky`, `.lockz` | Where the player stood when the countdown began, in hundredths of a block. Also `#moved` |
| score `worldback.arrive` | Set to 1 on arrival; `tick` plays the far-end effect and clears it |

### Rules to keep

- **Do not rename `worldback:*` storage or `worldback.*` scoreboards without a migration.** The names are old on purpose. Renaming them loses every saved position, and offline players' scores cannot be copied by command.
- **Do not store per-player state in entity tags.** Worlds saves tags separately per group, so a tag set in one world is missing or stale in another. Scores and storage are global.
- **Keep `if permission` alone in its own macro function** (`internal/check_denied`). Without Vanilla Permissions that line does not parse; isolated, only the check fails and worlds stay open.
- **Worlds stay open by default.** The owner asked for the pack not to restrict anything itself; LuckPerms decides.
- **Keep the solid-ground check at both start and finish.** It stops players cancelling a fall by switching worlds. Since 3.1.0 a fall also counts as moving, so it cancels anyway; the ground check stays as a second line of defence.
- **The stand-still tolerance is 0.2 of a block, written as `-20..20` in `internal/countdown`.** It is compared in hundredths of a block because scoreboards hold whole numbers only. Anything tighter cancels on floating-point jitter.
- **Sounds and particles live in three one-purpose functions** (`internal/puff`, `internal/fail`, `internal/deny`). Change the sound in one place, not at each call site.
- **The travel sound fires at `worldback.timer` 10, not at 0.** A sound started in the world the
  player is leaving stops when they leave it, so it needs a half-second head start to be heard.
  The countdown still runs its full length; the lead-in sits inside the last second, not after it.
- **The player's own feedback sounds use the `master` category, not `player`.** A guest with the
  Players slider down would otherwise get silent confirmation of everything. The travel sound
  keeps `player`, because it is a world sound that bystanders hear.
- **Keep the version in step across four places.** `pack.mcmeta`, line 1 of `load.mcfunction`,
  the reload message and `check.mcfunction`; the build fails if any copy disagrees.
- **Macro values are strings.** `resume` is `"yes"`/`"no"` because a boolean loses its type when passed through a macro.
- Any world not in the list counts as part of survival. That is right for a survival-type world and wrong for an ungrouped creative one.

### Diagnosing silence

`/function worldswitcher:check`, run in game by an operator, plays every sound and both particle
effects and teleports nobody. It exists because a silent pack has two very different causes: the
function never ran, or the sound never reached the client. The reload message names the version
for the same reason, so a stale install can be spotted in one line of chat.

The reload message stopped advertising the test in 3.3.1, once the pack was confirmed working.
Keep the test itself: it is the fastest way to tell those two causes apart, and it cost a day
not having it.

### Permissions

- `worldswitcher.deny.<name>` = true blocks that world. Unset or false allows it, and ops are not special.
- `worldswitcher.wildcard` is a probe, not something to grant. Only someone with `*` or `worldswitcher.*` has it, which is how full admins avoid matching every deny.
- Deny `survival` for no one; it can trap players in another world.
- Do not combine a deny with a `world=` context for its own world. LuckPerms checks where the player is now, so it never matches on the way in.
- LuckPerms on Fabric drops the `minecraft:` prefix: the context is `world=plots`, even though the editor suggests `world=minecraft:plots`.

### Known limits

- `/worlds tp`, `/tp` and portals bypass the pack: no countdown, no saved position.
- `worldback.id` is stored by player name, so a name change starts that player with no saved positions.
- If a saved world is deleted, the teleport fails with no message. After `battle` is replaced this does not matter, because it always uses spawn.
- `load` removes a scoreboard called `creative` (left over from 1.0.0) and re-adds it only if a world has that name.
- The arrival sound and smoke are fired a tick after the teleport, because the Worlds mod may not
  finish a cross-world move within the same tick. Unverified: nobody has watched it in game.
- Cancelling inside the last half second still plays the travel sound, because it has already
  started. The dud sound follows it. Shortening the lead-in would make the travel sound harder
  to hear, which is the problem it exists to solve.

## Worlds mod facts

- **Player data is separate per group, not per world.** Ungrouped worlds share one inventory with survival. Every new world needs `/worlds group create <g>` and `/execute in <world> run worlds group join <g>`.
- Any teleport between groups swaps player data, including vanilla `/tp`, so the pack does not handle inventories.
- A deleted and re-imported world is outside every group until it joins again.
- `mc-worlds:default_game_mode` and `mc-worlds:force_game_mode` only work once the world is in a group.
- Worlds created at runtime by other mods cannot join a group. This is why FabricPlots was rejected: creative items could reach survival.
- Scoreboards and storage are shared by the whole server.
- The mod has a last-position API for other mods (`returnTo` in its `API.md`), but no command for it. A small Fabric mod could use it instead of this pack.

Adding a world:

```
/worlds create <name> from-preset minecraft:flat
/worlds group create <name>
/execute in minecraft:<name> run worlds group join <name>
/execute in minecraft:<name> run gamerule mc-worlds:default_game_mode creative
/execute in minecraft:<name> run gamerule mc-worlds:force_game_mode true
```

Then add a line to `worlds.mcfunction` and run `/reload`.

## Releases

- Semantic versioning. Major = the owner must change something, or a command changes.
- The version is in two places, `pack.mcmeta` and line 1 of `load.mcfunction`. The build fails if they differ. Update `CHANGELOG.md` too.
- Release file name: `WorldSwitcher-v<version>-mc<game version>.zip`, built from the pack's own
  description line, so the name in `pack.mcmeta` decides it.
- `pack.mcmeta` declares formats 95 to 999 so the pack keeps loading after updates. Minecraft 26.4 is data pack format 129. Older versions are untested despite the declared range.
- Tell the owner about manual steps, and if edited files must be carried over.
- The repo is public on GitHub as `origin`, at https://github.com/CameronBadger/WorldSwitcher,
  branch `main`. There is no `gh` CLI on this machine; push with `git`, which needs no sign-in
  because the owner's GitHub credentials are already stored by Windows. `dist/` is ignored, so a
  release zip has to be attached to a GitHub release by hand.
- `README.md` is the public page: written for a server owner installing the pack, not for Claude.
  Keep it in step with the trigger table, the settings and the permission nodes.
- Licensed **GPL-3.0-or-later**, copyright Cameron Badger. `LICENSE` holds the unmodified
  official text; the notice lives at the top of `load.mcfunction` and in the README. The build
  copies `LICENSE` into the release zip, because the GPL requires it to travel with the pack. `README.md` and the release notes both
  state plainly that the pack was written by Claude and tested by the owner, and that no human
  has line-by-line reviewed it. Keep that disclaimer on both; do not soften it.

## Ideas raised, not requested

- One command to reset `battle`: delete, re-import, rejoin the group.
- Build battle rounds with themes, a timer and voting.
