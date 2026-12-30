$scoreboard objectives add $(name) trigger
$data modify storage worldback:config homes."$(world)" set value "$(name)"
# Number each world so a player's destination can be kept as a score
scoreboard players add #count worldback.to 1
$scoreboard players operation #to.$(name) worldback.to = #count worldback.to
