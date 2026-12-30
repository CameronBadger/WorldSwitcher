# Changelog

WorldSwitcher (called WorldBack before 3.0.0).

## 3.3.1
- The reload message no longer advertises the sound self-test; it names the version only. The
  test itself stays, as `/function worldswitcher:check`.
- First version confirmed working in game by the owner.

## 3.3.0
- The reload message now names the version, so the running pack can be identified from chat.
- New `/function worldswitcher:check`: plays every sound and both particle effects without
  teleporting anything, to separate "no sound reaches the client" from "the switch did not run".
- The player's own feedback sounds (countdown tick, failure dud) moved from the Players sound
  category to Master, so a low Players slider cannot silence them. The travel sound stays in
  Players, because bystanders hear it as a world sound.
- The build now rejects a stale version left anywhere in the pack, not just in the two places
  it checked before.

## 3.2.0
- The travel sound and smoke now play half a second before the move instead of at it, so the
  player hears them before the world changes. With the countdown set to 0 seconds there is no
  room for the lead-in and only the arrival effect plays.
- A short tick sounds on every second of the countdown, alongside the number on screen.
- The failure sound is louder, doubled with a low thud, and given a minimum volume, so a cancel
  from moving or taking damage is unmistakable.

## 3.1.0
- The player must stand still for the whole countdown. Moving more than 0.2 of a block in any
  direction cancels it with "Teleport cancelled: you moved." Looking around is still allowed.
- A teleport sound and a puff of smoke now play at the spot the player leaves from and again at
  the spot they arrive at, for everyone within 24 blocks.
- Arriving announces "<player> traveled to <world>" in chat to the whole server.
- Every refusal and cancellation now plays a dud sound and a wisp of smoke for the player.
- Release files are named `WorldSwitcher-v<version>-mc<game version>.zip`.

## 3.0.0
- Renamed from WorldBack. Function namespace is now `worldswitcher`; scoreboards and storage keep `worldback`.
- Removed the in-pack restricted list. Worlds are open unless LuckPerms sets `worldswitcher.deny.<name>`.
- Gold `[WorldSwitcher] Loaded` message on reload.

## 2.3.0
- Countdown before teleporting (5 seconds by default), cancelled by damage, death or logging out.

## 2.2.0
- Restricted worlds needing `worldback.<name>` (replaced in 3.0.0). Built from 2.0.0, so it does not contain the 2.1.0 death counter.

## 2.1.0 (withdrawn)
- Added a survival-only death counter. Moved to the separate ServerScores pack, which is not part of this project. Do not run 2.1.0 beside ServerScores: deaths would be subtracted twice.

## 2.0.0
- Any number of worlds, listed in `worlds.mcfunction`. Replaced `/trigger creative` with one trigger per world.

## 1.0.0
- `/trigger creative` and `/trigger survival`, returning to the last position. Shipped as `worldback.zip`.
