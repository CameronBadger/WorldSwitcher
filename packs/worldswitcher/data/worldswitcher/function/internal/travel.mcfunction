title @s actionbar ""
function worldswitcher:internal/capture
# Moved there some other way during the countdown
$execute if data storage worldback:tmp args{from:"$(name)"} run return 0
function worldswitcher:internal/save with storage worldback:tmp args
$data modify storage worldback:tmp args merge value {to:"$(name)",world:"$(world)",resume:"$(resume)"}
function worldswitcher:internal/restore with storage worldback:tmp args
