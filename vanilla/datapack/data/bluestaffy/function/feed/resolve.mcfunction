# Runs the tick after a player fed a Staffy. Advancements can't say which Staffy was fed,
# so look for one nearby whose health went up since last tick: that one ate while hurt.
scoreboard players set #steak bs.tmp 0
execute if entity @s[tag=bs.fed_steak] run scoreboard players set #steak bs.tmp 1
scoreboard players set #healed bs.tmp 0
execute as @e[type=wolf,tag=bs.staffy,distance=..8] at @s run function bluestaffy:feed/check
# Steak at full health: an excited triple bark, but no zoomies
execute if score #steak bs.tmp matches 1 if score #healed bs.tmp matches 0 as @e[type=wolf,tag=bs.staffy,distance=..8,sort=nearest,limit=1] at @s run function bluestaffy:sound/triple
tag @s remove bs.fed
tag @s remove bs.fed_steak
