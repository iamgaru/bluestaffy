# Sleepy sigh at an unpredictable pitch (0.7–1.3), like a dozing dog
execute store result storage bluestaffy:tmp pitch float 0.01 run random value 70..130
function bluestaffy:sound/play_sigh with storage bluestaffy:tmp
