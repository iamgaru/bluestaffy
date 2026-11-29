# Zoomies override sitting
data modify entity @s Sitting set value 0b
scoreboard players set @s bs.sit 0
scoreboard players set @s bs.rest 0
execute store result score @s bs.yaw run data get entity @s Rotation[0]
scoreboard players set @s bs.turn 0
execute store result score @s bs.bark run random value 30..60
function bluestaffy:sound/bark
