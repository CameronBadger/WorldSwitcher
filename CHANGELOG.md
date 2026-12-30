# Changelog

WorldSwitcher (called WorldBack before 3.0.0).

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
