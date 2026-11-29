# ── Unsitting → short zoomies (3–5 s) ───────────────────────────────────────
execute store result score #sit bs.tmp run data get entity @s Sitting
execute if score @s bs.sit matches 1 if score #sit bs.tmp matches 0 unless score @s bs.zoom matches 1.. run function bluestaffy:zoomies/start_short
scoreboard players operation @s bs.sit = #sit bs.tmp

# ── Out of the water onto solid ground → post-bath zoomies (3–5 s) ──────────
execute if block ~ ~ ~ minecraft:water run scoreboard players set @s bs.wet 1
execute if score @s bs.wet matches 1 unless block ~ ~ ~ minecraft:water if entity @s[nbt={OnGround:1b}] run function bluestaffy:zoomies/bath

# ── Triple-bark burst (barks on ticks 9, 5 and 1) ───────────────────────────
execute if score @s bs.trip matches 1.. run function bluestaffy:sound/triple_tick

# ── Zoomies in progress ─────────────────────────────────────────────────────
execute if score @s bs.zoom matches 1.. run function bluestaffy:zoomies/tick

# ── Sitting: whimpers, then dozing off with sighs ──────────────────────────
execute if score #sit bs.tmp matches 1 run function bluestaffy:rest/tick
execute if score #sit bs.tmp matches 0 run scoreboard players set @s bs.rest 0

# ── Greeting: owner comes back after being away ≥30 s → mini zoomies ───────
function bluestaffy:greet

# Health ×10 as of this tick; feeding compares against it next tick to see if food healed
execute store result score @s bs.hp run data get entity @s Health 10
