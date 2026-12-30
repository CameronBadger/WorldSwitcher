title @s actionbar ""
function worldswitcher:internal/capture
# Moved there some other way during the countdown
$execute if data storage worldback:tmp args{from:"$(name)"} run return 0
function worldswitcher:internal/save with storage worldback:tmp args
# The departure sound and smoke already played half a second ago, in internal/countdown,
# so the player hears them before the world changes under them. Nothing to play here.
$data modify storage worldback:tmp args merge value {to:"$(name)",world:"$(world)",resume:"$(resume)"}
function worldswitcher:internal/restore with storage worldback:tmp args
# The same effect at the far end, one tick later, once the new world has them
scoreboard players set @s worldback.arrive 1
$tellraw @a [{selector:"@s"},{text:" traveled to $(name).",color:"gray"}]
