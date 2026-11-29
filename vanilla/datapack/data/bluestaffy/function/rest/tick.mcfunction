scoreboard players add @s bs.rest 1
# Awake and sitting: an occasional soft whimper (~25 s apart on average)
execute if score @s bs.rest matches ..299 if predicate bluestaffy:chance_500 run playsound minecraft:entity.wolf_puglin.whine neutral @a ~ ~ ~ 0.6 1
# After 15 s of sitting quietly it dozes off: sleepy sighs every few seconds
execute if score @s bs.rest matches 300.. if predicate bluestaffy:chance_sigh run function bluestaffy:sound/sigh
execute if score @s bs.rest matches 300.. if predicate bluestaffy:chance_sigh run particle minecraft:white_smoke ~ ~0.7 ~ 0.1 0.05 0.1 0 1
