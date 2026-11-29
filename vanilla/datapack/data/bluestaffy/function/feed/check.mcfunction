execute store result score #now bs.tmp run data get entity @s Health 10
execute unless score #now bs.tmp > @s bs.hp run return 0
scoreboard players add #healed bs.tmp 1
execute if score #steak bs.tmp matches 1 run function bluestaffy:sound/triple
execute if score #steak bs.tmp matches 1 run function bluestaffy:zoomies/start_steak
execute if score #steak bs.tmp matches 0 run function bluestaffy:zoomies/start_meat
