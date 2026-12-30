# Played when a switch is refused or cancelled, including moving and taking damage.
# Only the player hears it. Loud enough to carry over whatever hit them.
execute at @s run playsound minecraft:entity.villager.no player @s ~ ~ ~ 1 0.7
execute at @s run playsound minecraft:block.note_block.bass player @s ~ ~ ~ 1 0.6
execute at @s run particle minecraft:smoke ~ ~0.2 ~ 0.2 0.1 0.2 0.01 15
