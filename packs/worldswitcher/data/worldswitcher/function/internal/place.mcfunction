$execute if score #setup worldback.id matches 1 run return run function worldswitcher:internal/register {name:"$(name)",world:"$(world)"}
$scoreboard players enable @a $(name)
# @e[type=player] skips dead players
$execute as @e[type=minecraft:player,scores={$(name)=1..}] at @s run function worldswitcher:internal/go {name:"$(name)"}
$scoreboard players set @a[scores={$(name)=1..}] $(name) 0
$execute as @a[scores={worldback.to=1..}] if score @s worldback.to = #to.$(name) worldback.to at @s run function worldswitcher:internal/countdown {name:"$(name)",world:"$(world)",resume:"$(resume)"}
