function worldswitcher:worlds
# Arrival sound and smoke, a tick after the teleport so they land in the new world
execute as @a[scores={worldback.arrive=1..}] at @s run function worldswitcher:internal/puff
scoreboard players reset @a[scores={worldback.arrive=1..}] worldback.arrive
