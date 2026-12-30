title @s actionbar ""
function worldswitcher:internal/capture
# Moved there some other way during the countdown
$execute if data storage worldback:tmp args{from:"$(name)"} run return 0
function worldswitcher:internal/save with storage worldback:tmp args
# Seen and heard where they are leaving from, while they are still there
function worldswitcher:internal/puff
$data modify storage worldback:tmp args merge value {to:"$(name)",world:"$(world)",resume:"$(resume)"}
function worldswitcher:internal/restore with storage worldback:tmp args
# The same effect at the far end, one tick later, once the new world has them
scoreboard players set @s worldback.arrive 1
$tellraw @a [{selector:"@s"},{text:" traveled to $(name).",color:"gray"}]
