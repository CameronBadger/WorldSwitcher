scoreboard players reset @s worldback.to
title @s actionbar ""
$tellraw @s {text:"Teleport cancelled: $(reason).",color:"red"}
function worldswitcher:internal/fail
