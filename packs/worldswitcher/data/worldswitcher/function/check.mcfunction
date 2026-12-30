# Operator self-test. Run it in game, standing somewhere you can see your feet:
#   /function worldswitcher:check
# It plays every sound this pack uses and spawns both particle effects, without
# teleporting anything. If this is silent, the problem is sound reaching the client,
# not the switching logic.
tellraw @s [{text:"[WorldSwitcher] ",color:"gold"},{text:"v3.3.1 self-test: expect a tick, a teleport whoosh, a dud, and smoke at your feet.",color:"white"}]
execute at @s run playsound minecraft:block.note_block.hat master @s ~ ~ ~ 0.8 1.2
function worldswitcher:internal/puff
function worldswitcher:internal/fail
tellraw @s [{text:"[WorldSwitcher] ",color:"gold"},{text:"Self-test done. Heard nothing? Check the Master and Players volume sliders, then say so.",color:"white"}]
