# Runs every tick for a player who is waiting to teleport
# Logged out during the countdown: drop it quietly
execute if score @s worldback.left matches 1.. run return run scoreboard players reset @s worldback.to
execute if data entity @s {Health:0.0f} run return run function worldswitcher:internal/cancel {reason:"you died"}
execute if score @s worldback.hurt matches 1.. run return run function worldswitcher:internal/cancel {reason:"you took damage"}
execute if score @s worldback.absorbed matches 1.. run return run function worldswitcher:internal/cancel {reason:"you took damage"}
# Stand still. Looking around is fine; leaving the spot by 0.2 of a block is not
execute store result score #moved worldback.lockx run data get entity @s Pos[0] 100
scoreboard players operation #moved worldback.lockx -= @s worldback.lockx
execute unless score #moved worldback.lockx matches -20..20 run return run function worldswitcher:internal/cancel {reason:"you moved"}
execute store result score #moved worldback.locky run data get entity @s Pos[1] 100
scoreboard players operation #moved worldback.locky -= @s worldback.locky
execute unless score #moved worldback.locky matches -20..20 run return run function worldswitcher:internal/cancel {reason:"you moved"}
execute store result score #moved worldback.lockz run data get entity @s Pos[2] 100
scoreboard players operation #moved worldback.lockz -= @s worldback.lockz
execute unless score #moved worldback.lockz matches -20..20 run return run function worldswitcher:internal/cancel {reason:"you moved"}
# Show the number and tick once per second
scoreboard players operation #part worldback.timer = @s worldback.timer
scoreboard players operation #part worldback.timer %= #20 worldback.timer
scoreboard players operation #left worldback.timer = @s worldback.timer
scoreboard players operation #left worldback.timer /= #20 worldback.timer
$execute if score @s worldback.timer matches 1.. if score #part worldback.timer matches 0 run title @s actionbar [{text:"Teleporting to $(name) in ",color:"yellow"},{score:{name:"#left",objective:"worldback.timer"},color:"gold",bold:true}]
execute if score @s worldback.timer matches 1.. if score #part worldback.timer matches 0 at @s run playsound minecraft:block.note_block.hat master @s ~ ~ ~ 0.8 1.2
# Half a second before the move, so the player hears it before the world changes
execute if score @s worldback.timer matches 10 run function worldswitcher:internal/puff
execute if score @s worldback.timer matches 1.. run return run scoreboard players remove @s worldback.timer 1
# Time is up. If they are in mid-air, wait for them to land (falling counts as moving)
execute if entity @s[gamemode=!creative,gamemode=!spectator] unless data entity @s {OnGround:1b} run return run title @s actionbar {text:"Stand on solid ground to teleport",color:"red"}
scoreboard players reset @s worldback.to
$function worldswitcher:internal/travel {name:"$(name)",world:"$(world)",resume:"$(resume)"}
