execute if score @s worldback.to matches 1.. run return run function worldswitcher:internal/deny {msg:"You are already teleporting.",color:"yellow"}
function worldswitcher:internal/capture
$execute if data storage worldback:tmp args{from:"$(name)"} run return run function worldswitcher:internal/deny {msg:"You are already in $(name).",color:"yellow"}
# Open to everyone unless LuckPerms sets worldswitcher.deny.<name> to true
scoreboard players set #denied worldback.id 0
$function worldswitcher:internal/check_denied {name:"$(name)"}
execute if score #denied worldback.id matches 1 run return run function worldswitcher:internal/deny {msg:"You don't have access to that world.",color:"red"}
# Stops players using the switch to cancel a fall
execute if entity @s[gamemode=!creative,gamemode=!spectator] unless data entity @s {OnGround:1b} run return run function worldswitcher:internal/deny {msg:"Stand on solid ground first.",color:"red"}
# Remember where they are standing: moving from this spot cancels the countdown
execute store result score @s worldback.lockx run data get entity @s Pos[0] 100
execute store result score @s worldback.locky run data get entity @s Pos[1] 100
execute store result score @s worldback.lockz run data get entity @s Pos[2] 100
# Start the countdown
$scoreboard players operation @s worldback.to = #to.$(name) worldback.to
scoreboard players operation @s worldback.timer = #seconds worldback.timer
scoreboard players operation @s worldback.timer *= #20 worldback.timer
scoreboard players set @s worldback.hurt 0
scoreboard players set @s worldback.absorbed 0
scoreboard players set @s worldback.left 0
