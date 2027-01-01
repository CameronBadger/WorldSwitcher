# WorldSwitcher v3.3.1 for Minecraft 26.4 (needs the Worlds mod)
# Copyright (C) 2027 Cameron Badger. Free software under the GNU General Public License,
# version 3 or later, with NO WARRANTY. See LICENSE or <https://www.gnu.org/licenses/>.
# Formerly WorldBack: scoreboards and storage keep the old name so saved positions carry over
scoreboard objectives add worldback.id dummy
scoreboard objectives add worldback.to dummy
scoreboard objectives add worldback.timer dummy
scoreboard objectives add worldback.hurt minecraft.custom:minecraft.damage_taken
scoreboard objectives add worldback.absorbed minecraft.custom:minecraft.damage_absorbed
scoreboard objectives add worldback.left minecraft.custom:minecraft.leave_game
# Where the player stood when the countdown began, in hundredths of a block
scoreboard objectives add worldback.lockx dummy
scoreboard objectives add worldback.locky dummy
scoreboard objectives add worldback.lockz dummy
# Marks a player who arrived this tick, so the far-end effect plays in the new world
scoreboard objectives add worldback.arrive dummy
# Left over from the first version of this pack; re-added below if still listed
scoreboard objectives remove creative
# Drop any countdowns that were running
scoreboard players reset * worldback.to
scoreboard players reset * worldback.arrive
scoreboard players set #20 worldback.timer 20
function worldswitcher:settings
data modify storage worldback:config homes set value {}
data remove storage worldback:config restricted
scoreboard players set #count worldback.to 0
scoreboard players set #setup worldback.id 1
function worldswitcher:worlds
scoreboard players set #setup worldback.id 0
# The version is printed so the running pack can always be identified from chat
tellraw @a [{text:"[WorldSwitcher] ",color:"gold"},{text:"v3.3.1 loaded",color:"yellow"}]
