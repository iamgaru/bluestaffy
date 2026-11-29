#!/usr/bin/env bash
# Build the vanilla (no mod loader) edition of Blue Staffy:
#   build/packs/bluestaffy-datapack-<version>.zip      → a world's datapacks/ folder (host only)
#   build/packs/bluestaffy-resourcepack-<version>.zip  → each player's resourcepacks/ folder
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="$(grep -E '^mod_version=' gradle.properties | cut -d= -f2-)"
OUT="build/packs"
mkdir -p "$OUT"

pack() {
    local src="$1" zip="$OUT/$2-$VERSION.zip"
    rm -f "$zip"
    # Pack contents must sit at the zip root; -X drops macOS extra attributes, exclude Finder litter
    (cd "$src" && zip -qrX "../../$zip" . -x '.DS_Store' '*/.DS_Store')
    echo "$zip"
}

python3 -c 'import json, pathlib
for p in [*pathlib.Path("vanilla").rglob("*.json"), *pathlib.Path("vanilla").rglob("*.mcmeta")]:
    json.loads(p.read_text())' || { echo "error: invalid JSON under vanilla/" >&2; exit 1; }

pack vanilla/datapack bluestaffy-datapack
pack vanilla/resourcepack bluestaffy-resourcepack
