$execute if data storage worldback:tmp args{resume:"yes"} if data storage worldback:data $(to).p$(id) run return run function worldswitcher:internal/teleport with storage worldback:data $(to).p$(id)
# Nothing saved yet, or resume is "no": use the world's spawn
$worlds tp $(world) @s
