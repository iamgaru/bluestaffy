#!/usr/bin/env bash
# Build a ready-to-play "Blue Staffy Demo" world (vanilla 26.x, no mods):
#   build/packs/bluestaffy-demo-world-<version>.zip — unzip into .minecraft/saves/
# The world embeds the data pack and the resource pack (as resources.zip, which singleplayer
# offers to apply), has cheats on, and starts with Staffies and a chest of supplies at spawn.
#
# Needs: scripts/build_packs.sh output, the Minecraft server jar Loom caches, and Java 25.
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$PWD"
VERSION="$(grep -E '^mod_version=' gradle.properties | cut -d= -f2-)"
MC="$(grep -E '^minecraft_version=' gradle.properties | cut -d= -f2-)"
PACKS="build/packs"
WORK="build/demo-world"
SERVER_JAR="$HOME/.gradle/caches/fabric-loom/$MC/minecraft-server.jar"
JAVA="${JAVA_HOME:-$HOME/.gradle/jdks/temurin-25/Contents/Home}/bin/java"
NAME="Blue Staffy Demo"

[ -f "$SERVER_JAR" ] || { echo "error: $SERVER_JAR not found — run a Gradle build first" >&2; exit 1; }
scripts/build_packs.sh >/dev/null

rm -rf "$WORK" && mkdir -p "$WORK/world/datapacks"
cp "$SERVER_JAR" "$WORK/server.jar"
cp "$PACKS/bluestaffy-datapack-$VERSION.zip" "$WORK/world/datapacks/"
echo "eula=true" > "$WORK/eula.txt"
printf 'online-mode=false\ngamemode=creative\ndifficulty=easy\nlevel-seed=bluestaffy\npause-when-empty-seconds=-1\n' > "$WORK/server.properties"

# Spawn is at 0,0 for this seed; 26.x doesn't keep spawn chunks loaded, so force-load them
EGG='{id:"minecraft:wolf_spawn_egg",count:16,Slot:4b,components:{"minecraft:wolf/variant":"bluestaffy:blue_staffy","minecraft:wolf/sound_variant":"bluestaffy:blue_staffy","minecraft:item_model":"bluestaffy:blue_staffy_spawn_egg","minecraft:item_name":{"translate":"item.bluestaffy.blue_staffy_spawn_egg","fallback":"Blue Staffy Spawn Egg"}}}'
cat > "$WORK/setup.txt" <<EOF
forceload add -16 -16 16 16
execute positioned 3 0 1 positioned over motion_blocking_no_leaves run function bluestaffy:summon
execute positioned -3 0 2 positioned over motion_blocking_no_leaves run function bluestaffy:summon
execute positioned 1 0 4 positioned over motion_blocking_no_leaves run summon minecraft:wolf ~ ~ ~ {variant:"bluestaffy:blue_staffy",sound_variant:"bluestaffy:blue_staffy",Age:-24000}
execute positioned -1 0 -2 positioned over motion_blocking_no_leaves run setblock ~ ~ ~ minecraft:chest{Items:[{Slot:0b,id:"minecraft:bone",count:32},{Slot:1b,id:"minecraft:cooked_beef",count:32},{Slot:2b,id:"minecraft:porkchop",count:16},{Slot:3b,id:"minecraft:name_tag",count:4},$EGG,{Slot:5b,id:"minecraft:anvil",count:1}]}
forceload remove all
save-all flush
stop
EOF

echo "Generating world (takes a minute)..."
(
    cd "$WORK"
    # Feed commands only once the server reports it is up; give up if it never does
    for _ in $(seq 1 150); do grep -q "Done (" logs/latest.log 2>/dev/null && break; sleep 2; done
    sleep 3
    while IFS= read -r line; do echo "$line"; sleep 2; done < setup.txt
) | (cd "$WORK" && "$JAVA" -Xmx2G -jar server.jar nogui > server.log 2>&1)
grep -q "Changed the block" "$WORK/server.log" || { echo "error: world setup failed, see $WORK/server.log" >&2; exit 1; }

# Singleplayer niceties the dedicated server doesn't set: cheats on, a proper name
python3 -m venv "$WORK/venv" >/dev/null && "$WORK/venv/bin/pip" -q install nbtlib
"$WORK/venv/bin/python" - "$WORK/world/level.dat" "$NAME" <<'PY'
import sys, nbtlib
f = nbtlib.load(sys.argv[1])
f["Data"]["allowCommands"] = nbtlib.Byte(1)
f["Data"]["LevelName"] = nbtlib.String(sys.argv[2])
f.save()
PY

cp "$PACKS/bluestaffy-resourcepack-$VERSION.zip" "$WORK/world/resources.zip"
rm -f "$WORK/world/session.lock"
rm -rf "$WORK/$NAME" && mv "$WORK/world" "$WORK/$NAME"
ZIP="$ROOT/$PACKS/bluestaffy-demo-world-$VERSION.zip"
rm -f "$ZIP" && (cd "$WORK" && zip -qrX "$ZIP" "$NAME" -x '*.DS_Store')
echo "$PACKS/bluestaffy-demo-world-$VERSION.zip"
