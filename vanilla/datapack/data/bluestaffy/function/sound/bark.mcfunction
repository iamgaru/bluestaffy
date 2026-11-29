# Wolf bark at a random pitch (0.85–1.15)
execute store result storage bluestaffy:tmp pitch float 0.01 run random value 85..115
function bluestaffy:sound/play_bark with storage bluestaffy:tmp
