# Played when a switch is refused or cancelled, including moving and taking damage.
# Only the player hears it. Category "master" so a low Players slider cannot silence it.
execute at @s run playsound minecraft:entity.villager.no master @s ~ ~ ~ 1 0.7 1
execute at @s run playsound minecraft:block.note_block.bass master @s ~ ~ ~ 1 0.6 1
execute at @s run particle minecraft:smoke ~ ~0.2 ~ 0.2 0.1 0.2 0.01 15
