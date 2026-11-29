# Unit vector for the current heading: put a marker 1 block ahead and diff the positions
execute store result score #x0 bs.tmp run data get entity @s Pos[0] 1000
execute store result score #z0 bs.tmp run data get entity @s Pos[2] 1000
summon minecraft:marker ^ ^ ^1 {Tags:["bs.vec"]}
execute store result score #dx bs.tmp run data get entity @e[type=minecraft:marker,tag=bs.vec,limit=1] Pos[0] 1000
execute store result score #dz bs.tmp run data get entity @e[type=minecraft:marker,tag=bs.vec,limit=1] Pos[2] 1000
kill @e[type=minecraft:marker,tag=bs.vec]
scoreboard players operation #dx bs.tmp -= #x0 bs.tmp
scoreboard players operation #dz bs.tmp -= #z0 bs.tmp

# ~0.45 blocks/tick ≈ 2.5× a wolf's normal pace
execute store result entity @s Motion[0] double 0.00045 run scoreboard players get #dx bs.tmp
execute store result entity @s Motion[2] double 0.00045 run scoreboard players get #dz bs.tmp

# Hop up single blocks instead of sliding into them
execute if entity @s[nbt={OnGround:1b}] positioned ^ ^ ^0.8 unless block ~ ~ ~ #minecraft:replaceable if block ~ ~1 ~ #minecraft:replaceable run data modify entity @s Motion[1] set value 0.42d
