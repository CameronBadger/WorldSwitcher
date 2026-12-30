# Runs every tick for a player who is waiting to teleport
# Logged out during the countdown: drop it quietly
execute if score @s worldback.left matches 1.. run return run scoreboard players reset @s worldback.to
execute if data entity @s {Health:0.0f} run return run function worldswitcher:internal/cancel {reason:"you died"}
execute if score @s worldback.hurt matches 1.. run return run function worldswitcher:internal/cancel {reason:"you took damage"}
execute if score @s worldback.absorbed matches 1.. run return run function worldswitcher:internal/cancel {reason:"you took damage"}
# Show the number once per second
scoreboard players operation #part worldback.timer = @s worldback.timer
scoreboard players operation #part worldback.timer %= #20 worldback.timer
scoreboard players operation #left worldback.timer = @s worldback.timer
scoreboard players operation #left worldback.timer /= #20 worldback.timer
$execute if score @s worldback.timer matches 1.. if score #part worldback.timer matches 0 run title @s actionbar [{text:"Teleporting to $(name) in ",color:"yellow"},{score:{name:"#left",objective:"worldback.timer"},color:"gold",bold:true}]
execute if score @s worldback.timer matches 1.. run return run scoreboard players remove @s worldback.timer 1
# Time is up. If they are in mid-air, wait for them to land (fall damage cancels)
execute if entity @s[gamemode=!creative,gamemode=!spectator] unless data entity @s {OnGround:1b} run return run title @s actionbar {text:"Stand on solid ground to teleport",color:"red"}
scoreboard players reset @s worldback.to
$function worldswitcher:internal/travel {name:"$(name)",world:"$(world)",resume:"$(resume)"}
