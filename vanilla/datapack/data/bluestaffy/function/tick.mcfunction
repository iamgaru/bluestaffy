# Name a wolf "Blue Staffy" or "Staffy" with a name tag to turn it into one
execute as @e[type=wolf,tag=!bs.staffy,name="Blue Staffy"] run function bluestaffy:convert
execute as @e[type=wolf,tag=!bs.staffy,name="Staffy"] run function bluestaffy:convert

# Tag Staffies once (spawn eggs, natural spawns, /summon) so later selectors stay cheap
execute as @e[type=wolf,tag=!bs.seen] run function bluestaffy:classify

# Players who just fed a Staffy (set by the feeding advancements)
execute as @a[tag=bs.fed] at @s run function bluestaffy:feed/resolve

execute as @e[type=wolf,tag=bs.staffy] at @s run function bluestaffy:staffy_tick

scoreboard players remove @e[scores={bs.cd=1..}] bs.cd 1
