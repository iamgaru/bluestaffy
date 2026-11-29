#!/usr/bin/env python3
"""Generate the Blue Staffy wolf-variant textures from vanilla's Ashen wolf.

Usage: gen_textures.py <minecraft-26.3-client.jar> <resourcepack dir>

Ashen is already a grey wolf with a white chest, so we recolour rather than paint:
  - grey fur        -> Staffy slate blue, keeping the original shading
  - white markings  -> kept on chest/belly and toes; blue elsewhere (face, legs, tail),
                       with a lighter blue muzzle
  - dark pixels (eyes, nose, mouth) and coloured pixels (angry eyes) are left alone
The outputs are committed, so this only needs re-running to tweak the look.
"""
import io
import sys
import zipfile

from PIL import Image

SRC = "assets/minecraft/textures/entity/wolf/wolf_ashen{}.png"
EGG_SRC = "assets/minecraft/textures/item/wolf_spawn_egg.png"
OUT = "assets/bluestaffy/textures/entity/wolf/blue_staffy{}.png"
EGG_OUT = "assets/bluestaffy/textures/item/blue_staffy_spawn_egg.png"
SUFFIXES = ["", "_tame", "_angry"]

FUR_DARK = (44, 56, 78)
FUR_LIGHT = (118, 138, 168)
MUZZLE = (140, 156, 180)
WHITE = (236, 238, 240)

# Adult wolf UV regions (64x32) where Ashen's white should become blue instead
HEAD = (0, 0, 20, 10)        # head box
EARS = (16, 14, 22, 17)
SNOUT = (0, 10, 14, 17)      # becomes the lighter muzzle
LEGS = (0, 18, 8, 26)        # leg sides; rows 26-27 (toes) stay white
TAIL = (9, 18, 17, 28)

# The mane box's "top" face (UV 28..36 x 0..7) is rotated to face forwards: the chest under the chin.
# Paint the Staffy's white chest blaze there, narrow at the neck (row 0) and widening downwards.
BLAZE_X = 28
BLAZE_ROWS = [(3, 5), (3, 5), (2, 6), (2, 6), (2, 6), (1, 7), (1, 7)]  # (from, to) columns per row


def inside(x, y, box):
    x0, y0, x1, y1 = box
    return x0 <= x < x1 and y0 <= y < y1


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def classify(r, g, b):
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    sat = (max(r, g, b) - min(r, g, b)) / max(max(r, g, b), 1)
    if lum < 60:
        return "dark", lum
    if sat > 0.25:
        return "colour", lum
    if lum > 200:
        return "white", lum
    return "fur", lum


def fur(lum):
    return lerp(FUR_DARK, FUR_LIGHT, min(max((lum - 80) / 120, 0), 1))


def recolour(im, adult):
    im = im.convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            kind, lum = classify(r, g, b)
            if kind in ("dark", "colour"):
                continue
            if kind == "fur":
                px[x, y] = (*fur(lum), a)
            elif adult and inside(x, y, SNOUT):
                px[x, y] = (*MUZZLE, a)
            elif adult and any(inside(x, y, box) for box in (HEAD, EARS, LEGS, TAIL)):
                px[x, y] = (*lerp(FUR_LIGHT, MUZZLE, 0.5), a)
            else:
                px[x, y] = (*WHITE, a)
    if adult:
        for row, (c0, c1) in enumerate(BLAZE_ROWS):
            for c in range(c0, c1):
                px[BLAZE_X + c, row] = (*WHITE, 255)
    return im


def recolour_egg(im):
    # The 26.x wolf egg is a pale wolf-head icon with a tan muzzle:
    # stretch its greys across the blue fur range, and make the muzzle the white blaze
    im = im.convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            kind, lum = classify(r, g, b)
            if kind == "dark":
                continue
            if kind == "colour":
                px[x, y] = (*WHITE, a)
            else:
                px[x, y] = (*lerp(FUR_DARK, FUR_LIGHT, min(max((lum - 90) / 140, 0), 1)), a)
    return im


def main(jar_path, out_dir):
    with zipfile.ZipFile(jar_path) as jar:
        def load(name):
            return Image.open(io.BytesIO(jar.read(name)))

        for suffix in SUFFIXES:
            for baby in ("", "_baby"):
                src = SRC.format(suffix + baby)
                dst = f"{out_dir}/{OUT.format(suffix + baby)}"
                recolour(load(src), adult=not baby).save(dst)
                print("wrote", dst)
        recolour_egg(load(EGG_SRC)).save(f"{out_dir}/{EGG_OUT}")
        print("wrote", f"{out_dir}/{EGG_OUT}")


if __name__ == "__main__":
    main(*sys.argv[1:3])
