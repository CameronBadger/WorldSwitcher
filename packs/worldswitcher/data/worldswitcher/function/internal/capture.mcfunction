# Give each player a permanent number the first time
execute unless score @s worldback.id matches 1.. store result score @s worldback.id run scoreboard players add #next worldback.id 1
data modify storage worldback:tmp args set value {from:"survival"}
execute store result storage worldback:tmp args.id int 1 run scoreboard players get @s worldback.id
data modify storage worldback:tmp args.dim set from entity @s Dimension
data modify storage worldback:tmp args.x set from entity @s Pos[0]
data modify storage worldback:tmp args.y set from entity @s Pos[1]
data modify storage worldback:tmp args.z set from entity @s Pos[2]
data modify storage worldback:tmp args.yaw set from entity @s Rotation[0]
data modify storage worldback:tmp args.pitch set from entity @s Rotation[1]
function worldswitcher:internal/find_from with storage worldback:tmp args
