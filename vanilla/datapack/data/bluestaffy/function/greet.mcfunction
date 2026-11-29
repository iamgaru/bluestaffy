# `on owner` keeps this Staffy's position, so distance checks measure owner ↔ Staffy
execute on owner if entity @s[distance=16..] run scoreboard players set #far bs.tmp 1
execute on owner if entity @s[distance=..6] run scoreboard players set #near bs.tmp 1
execute if score #far bs.tmp matches 1 run scoreboard players add @s bs.away 1
execute if score #near bs.tmp matches 1 if score @s bs.away matches 600.. if score #sit bs.tmp matches 0 unless score @s bs.zoom matches 1.. run function bluestaffy:zoomies/start_greet
execute if score #near bs.tmp matches 1 run scoreboard players set @s bs.away 0
scoreboard players reset #far bs.tmp
scoreboard players reset #near bs.tmp
