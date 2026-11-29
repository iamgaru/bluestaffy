scoreboard players remove @s bs.zoom 1

# Tight, erratic arcs: swing up to ±110° every 5–7 ticks
scoreboard players remove @s bs.turn 1
execute if score @s bs.turn matches ..0 run function bluestaffy:zoomies/turn
execute store result entity @s Rotation[0] float 1 run scoreboard players get @s bs.yaw
execute rotated as @s rotated ~ 0 run function bluestaffy:zoomies/push

# Steak zoomies bark every 1.5–3 s
execute if entity @s[tag=bs.steak] run scoreboard players remove @s bs.bark 1
execute if entity @s[tag=bs.steak] if score @s bs.bark matches ..0 run function bluestaffy:zoomies/steak_bark

# Bump damage: 1.5 to anything it runs into, once per target per second
tag @s add bs.self
execute as @e[distance=..1.3,tag=!bs.self,type=!#bluestaffy:not_bumpable] unless score @s bs.cd matches 1.. run function bluestaffy:zoomies/bump
tag @s remove bs.self

execute if score @s bs.zoom matches ..0 run function bluestaffy:zoomies/stop
