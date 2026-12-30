# ===== EDIT THIS FILE to add worlds, then run /reload =====
# name   = what players type: /trigger <name>   (lowercase, no spaces)
# world  = the world's id
# resume = "yes" returns players to their last position, "no" always uses the world's spawn
# Keep the survival line. Any world not listed here counts as part of survival.

function worldswitcher:internal/place {name:"survival",world:"minecraft:overworld",resume:"yes"}
function worldswitcher:internal/place {name:"plots",world:"minecraft:plots",resume:"yes"}
function worldswitcher:internal/place {name:"battle",world:"minecraft:battle",resume:"no"}
