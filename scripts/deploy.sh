#!/usr/bin/env bash
# Deploy the Fabric build of Blue Staffy to a Minecraft game dir over SSH.
#
#   scripts/deploy.sh setup   — one-time: install a Fabric Loader profile into the official Minecraft Launcher
#   scripts/deploy.sh mods    — copy bluestaffy + Fabric API + Architectury API into the game dir's mods folder
#   scripts/deploy.sh packs   — vanilla edition: resource pack, data pack into DEPLOY_WORLDS, demo world
#
# Config (env): DEPLOY_HOST (ssh host/alias), DEPLOY_MC_DIR (game dir, relative to remote $HOME or absolute),
#               DEPLOY_WORLDS (comma-separated save folder names that get the data pack)
# Versions come from gradle.properties so the deployed deps always match what the mod was built against.
set -euo pipefail

cd "$(dirname "$0")/.."

HOST="${DEPLOY_HOST:-minemac}"
MC_DIR="${DEPLOY_MC_DIR:-Library/Application Support/minecraft}"
INSTALLER_VERSION="1.1.2"
CACHE="build/deploy-cache"

prop() { grep -E "^$1=" gradle.properties | cut -d= -f2-; }
MC_VERSION="$(prop minecraft_version)"
LOADER_VERSION="$(prop fabric_loader_version)"
FABRIC_API_VERSION="$(prop fabric_api_version)"
ARCH_VERSION="$(prop architectury_api_version)"
MOD_VERSION="$(prop mod_version)"
MOD_JAR="fabric/build/libs/$(prop archives_base_name)-${MOD_VERSION}.jar"

# ssh joins its arguments into one remote command line, so shell-quote them to survive spaces in paths
ssh_run() { ssh -o BatchMode=yes "$HOST" "bash -s -- $(printf '%q ' "$@")"; }

die() { echo "error: $*" >&2; exit 1; }

# Download a Modrinth project's file for an exact version number into $CACHE, verifying its sha512.
# Sets FETCHED to the local path (not echoed: errors inside $(...) don't stop bash 3.2 under set -e).
fetch_modrinth() {
    local project="$1" version="$2" meta filename url sha512
    meta="$(curl -fsSL -A "iamgaru/bluestaffy-deploy" -G "https://api.modrinth.com/v2/project/$project/version" \
        --data-urlencode "game_versions=[\"$MC_VERSION\"]" --data-urlencode 'loaders=["fabric"]' |
        python3 -c '
import json, sys
match = [v for v in json.load(sys.stdin) if v["version_number"] == sys.argv[1]]
f = next(f for f in match[0]["files"] if f["primary"]) if match else None
print(" ".join([f["filename"], f["url"], f["hashes"]["sha512"]]) if f else "")
' "$version")" || die "could not query Modrinth for $project"
    [ -n "$meta" ] || die "$project $version not found on Modrinth for Minecraft $MC_VERSION"
    read -r filename url sha512 <<< "$meta"

    FETCHED="$CACHE/$filename"
    if [ ! -f "$FETCHED" ]; then
        curl -fsSL -A "iamgaru/bluestaffy-deploy" -o "$FETCHED.part" "$url" || die "download failed: $url"
        [ "$(shasum -a 512 "$FETCHED.part" | cut -d' ' -f1)" = "$sha512" ] || { rm -f "$FETCHED.part"; die "sha512 mismatch for $filename"; }
        mv "$FETCHED.part" "$FETCHED"
    fi
}

setup() {
    mkdir -p "$CACHE"
    local installer="$CACHE/fabric-installer-${INSTALLER_VERSION}.jar"
    [ -f "$installer" ] || curl -fsSL -o "$installer" \
        "https://maven.fabricmc.net/net/fabricmc/fabric-installer/${INSTALLER_VERSION}/fabric-installer-${INSTALLER_VERSION}.jar" ||
        die "could not download the Fabric installer"

    echo "Installing Fabric Loader ${LOADER_VERSION} for Minecraft ${MC_VERSION} into ${HOST}:${MC_DIR}"
    ssh -o BatchMode=yes "$HOST" 'cat > /tmp/fabric-installer.jar' < "$installer"
    ssh_run "$MC_DIR" "$MC_VERSION" "$LOADER_VERSION" <<'SH'
set -euo pipefail
cd "$HOME"; [ -d "$1" ] || { echo "error: no Minecraft game dir at $1" >&2; exit 1; }
mc="$(cd "$1" && pwd)"
# Use the Java runtime the Minecraft Launcher already downloaded
java="$(find "$mc/runtime" -path '*/Contents/Home/bin/java' -type f 2>/dev/null | sort | tail -1)"
[ -n "$java" ] || java="$(command -v java)"
"$java" -jar /tmp/fabric-installer.jar client -dir "$mc" -mcversion "$2" -loader "$3"
rm -f /tmp/fabric-installer.jar
SH
    echo "Done. In the Minecraft Launcher, choose the 'fabric-loader-${MC_VERSION}' installation and press Play."
}

mods() {
    [ -f "$MOD_JAR" ] || die "missing $MOD_JAR — run 'make build-fabric' first"
    mkdir -p "$CACHE"
    local fabric_api arch staging
    fetch_modrinth fabric-api "$FABRIC_API_VERSION"; fabric_api="$FETCHED"
    fetch_modrinth architectury-api "${ARCH_VERSION}+fabric"; arch="$FETCHED"

    staging="$(mktemp -d)"
    trap 'rm -rf "$staging"' RETURN
    cp "$MOD_JAR" "$fabric_api" "$arch" "$staging/"

    echo "Deploying to ${HOST}:${MC_DIR}/mods"
    ls -1 "$staging" | sed 's/^/  + /'

    # Remove older copies of the three jars we manage, then unpack the new ones
    ssh_run "$MC_DIR" <<'SH'
set -euo pipefail
cd "$HOME"; [ -d "$1" ] || { echo "error: no Minecraft game dir at $1" >&2; exit 1; }
mkdir -p "$1/mods"; cd "$1/mods"
rm -f bluestaffy-*.jar fabric-api-*.jar architectury-*.jar
SH
    tar -C "$staging" -cf - . | ssh -o BatchMode=yes "$HOST" "cd \"\$HOME\" && cd \"$MC_DIR/mods\" && tar -xf -"

    # Fabric cannot load other loaders' mods; point them out rather than touching them
    ssh_run "$MC_DIR" <<'SH'
cd "$HOME"; cd "$1/mods"
for j in *.jar; do
    unzip -l "$j" fabric.mod.json >/dev/null 2>&1 || echo "  ! $j is not a Fabric mod and may stop the game loading"
done
SH
    echo "Deployed. Restart Minecraft on ${HOST} with the Fabric installation to load the new build."
}

packs() {
    local version rp dp demo staging
    version="$(prop mod_version)"
    rp="build/packs/bluestaffy-resourcepack-${version}.zip"
    dp="build/packs/bluestaffy-datapack-${version}.zip"
    demo="build/packs/bluestaffy-demo-world-${version}.zip"
    for f in "$rp" "$dp" "$demo"; do [ -f "$f" ] || die "missing $f — run 'make packs demo-world' first"; done

    staging="$(mktemp -d)"
    trap 'rm -rf "$staging"' RETURN
    cp "$rp" "$dp" "$demo" "$staging/"
    ssh_run <<'SH'
rm -rf /tmp/bluestaffy-deploy && mkdir -p /tmp/bluestaffy-deploy
SH
    tar -C "$staging" -cf - . | ssh -o BatchMode=yes "$HOST" "tar -C /tmp/bluestaffy-deploy -xf -"

    echo "Installing vanilla packs on ${HOST}:${MC_DIR}"
    ssh_run "$MC_DIR" "${DEPLOY_WORLDS:-}" "$(basename "$rp")" "$(basename "$dp")" "$(basename "$demo")" <<'SH'
set -euo pipefail
cd "$HOME"; [ -d "$1" ] || { echo "error: no Minecraft game dir at $1" >&2; exit 1; }
cd "$1"; IN=/tmp/bluestaffy-deploy; rp="$3"; dp="$4"; demo="$5"

mkdir -p resourcepacks
rm -f resourcepacks/bluestaffy-resourcepack-*.zip
cp "$IN/$rp" resourcepacks/
echo "  + resourcepacks/$rp"

IFS=',' read -r -a worlds <<< "$2"
for w in "${worlds[@]}"; do
    [ -n "$w" ] || continue
    if [ ! -d "saves/$w" ]; then echo "  ! no world named '$w' — skipped"; continue; fi
    # First install into a world: back it up, since the pack changes how its wolves behave
    if ! ls "saves/$w/datapacks"/bluestaffy-datapack-*.zip >/dev/null 2>&1; then
        mkdir -p backups
        backup="backups/${w}-before-bluestaffy-$(date +%Y%m%d-%H%M%S).tar.gz"
        tar -czf "$backup" -C saves "$w"
        echo "  = backed up '$w' to $backup"
    fi
    mkdir -p "saves/$w/datapacks"
    rm -f "saves/$w/datapacks"/bluestaffy-datapack-*.zip
    cp "$IN/$dp" "saves/$w/datapacks/"
    echo "  + saves/$w/datapacks/$dp"
done

# The demo world is meant to be played in, so never overwrite an existing copy
if [ -d "saves/Blue Staffy Demo" ]; then
    echo "  = saves/Blue Staffy Demo already exists — left as is"
else
    unzip -q "$IN/$demo" -d saves && echo "  + saves/Blue Staffy Demo"
fi

# Turn the resource pack on. The game rewrites options.txt on exit, so only edit it while closed.
if pgrep -f net.minecraft.client.main.Main >/dev/null || pgrep -f KnotClient >/dev/null; then
    echo "  ! Minecraft is running: enable 'bluestaffy-resourcepack' under Options > Resource Packs"
elif [ -f options.txt ]; then
    python3 - "$rp" <<'PY'
import json, re, sys
pack = "file/" + sys.argv[1]
lines = open("options.txt").read().splitlines()
for i, line in enumerate(lines):
    if line.startswith("resourcePacks:"):
        packs = [p for p in json.loads(line.split(":", 1)[1]) if not re.match(r"file/bluestaffy-resourcepack-", p)]
        lines[i] = "resourcePacks:" + json.dumps(packs + [pack], separators=(",", ":"))
        break
else:
    lines.append("resourcePacks:" + json.dumps(["vanilla", pack], separators=(",", ":")))
open("options.txt", "w").write("\n".join(lines) + "\n")
PY
    echo "  + enabled $rp in options.txt"
fi
rm -rf "$IN"
SH
    echo "Done. Open a world that has the data pack (or 'Blue Staffy Demo') to meet a Blue Staffy."
}

case "${1:-}" in
    setup) setup ;;
    mods)  mods ;;
    packs) packs ;;
    *) die "usage: $0 setup|mods|packs" ;;
esac
