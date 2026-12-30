# The teleport itself: heard and seen by everyone nearby, not just the traveller
execute at @s run playsound minecraft:entity.enderman.teleport player @a[distance=..24] ~ ~ ~ 1 1
execute at @s run particle minecraft:poof ~ ~0.2 ~ 0.3 0.25 0.3 0.02 25
