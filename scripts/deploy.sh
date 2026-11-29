#!/usr/bin/env bash
# Deploy the Fabric build of Blue Staffy to a Minecraft instance over SSH:
# copies bluestaffy + Fabric API + Architectury API into the instance's mods folder.
#
# Config (env): DEPLOY_HOST (ssh host/alias), DEPLOY_MC_DIR (instance dir, relative to remote $HOME or absolute)
# Versions come from gradle.properties so the deployed deps always match what the mod was built against.
set -euo pipefail

cd "$(dirname "$0")/.."

HOST="${DEPLOY_HOST:-minemac}"
MC_DIR="${DEPLOY_MC_DIR:-Library/Application Support/ModrinthApp/profiles/Fabric 26.3}"
CACHE="build/deploy-cache"

prop() { grep -E "^$1=" gradle.properties | cut -d= -f2-; }
MC_VERSION="$(prop minecraft_version)"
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
cd "$HOME"; [ -d "$1" ] || { echo "error: no Minecraft instance at $1" >&2; exit 1; }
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
    echo "Deployed. (Re)launch the instance on ${HOST} to load the new build."
}

mods
