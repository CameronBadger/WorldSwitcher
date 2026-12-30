# Needs the Vanilla Permissions mod; without it nothing is denied
# The second check stops admins with the * permission from being denied by accident
$execute if permission @s worldswitcher.deny.$(name) unless permission @s worldswitcher.wildcard run scoreboard players set #denied worldback.id 1
