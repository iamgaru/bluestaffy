#!/usr/bin/env python3
"""Render a quick 3/4 preview of an adult wolf-layout texture, to check the coat without launching the game.

Usage: preview.py <64x32 wolf texture> <out.png> [scale] [yaw degrees]

Draws vanilla's adult wolf boxes (head, ears, snout, mane, body, legs, tail) with an
orthographic camera and painter's sort. Good enough to see where markings land.
"""
import math
import sys

from PIL import Image

# (uv_u, uv_v, (x, y, z) box origin, (w, h, d) size, pivot, x_rotation) in model units (y down)
PARTS = [
    (0, 0, (-2, -3, -2), (6, 6, 4), (-1, 13.5, -7), 0),            # head
    (16, 14, (-2, -5, 0), (2, 2, 1), (-1, 13.5, -7), 0),           # right ear
    (16, 14, (2, -5, 0), (2, 2, 1), (-1, 13.5, -7), 0),            # left ear
    (0, 10, (-0.5, -0.001, -5), (3, 3, 4), (-1, 13.5, -7), 0),     # snout
    (21, 0, (-3, -3, -3), (8, 6, 7), (-1, 14, -3), math.pi / 2),   # mane
    (18, 14, (-3, -2, -3), (6, 9, 6), (0, 14, 2), math.pi / 2),    # body
    (0, 18, (0, 0, -1), (2, 8, 2), (-2.5, 16, 7), 0),              # legs
    (0, 18, (0, 0, -1), (2, 8, 2), (0.5, 16, 7), 0),
    (0, 18, (0, 0, -1), (2, 8, 2), (-2.5, 16, -4), 0),
    (0, 18, (0, 0, -1), (2, 8, 2), (0.5, 16, -4), 0),
    (9, 18, (0, 0, -1), (2, 8, 2), (-1, 12, 8), 1.1),              # tail
]


def box_faces(u, v, o, s):
    """Minecraft cube UV layout → list of (corner points, uv rect) per face."""
    x0, y0, z0 = o
    w, h, d = s
    x1, y1, z1 = x0 + w, y0 + h, z0 + d
    P = lambda x, y, z: (x, y, z)
    return [
        # corners listed as top-left, top-right, bottom-left of the texture rect
        ((P(x1, y0, z0), P(x0, y0, z0), P(x1, y0, z1)), (u + d, v, w, d), "top"),
        ((P(x1, y1, z1), P(x0, y1, z1), P(x1, y1, z0)), (u + d + w, v, w, d), "bottom"),
        ((P(x0, y0, z0), P(x0, y0, z1), P(x0, y1, z0)), (u + d + w, v + d, d, h), "left"),
        ((P(x1, y0, z1), P(x1, y0, z0), P(x1, y1, z1)), (u, v + d, d, h), "right"),
        ((P(x1, y0, z0), P(x0, y0, z0), P(x1, y1, z0)), (u + d, v + d, w, h), "front"),
        ((P(x0, y0, z1), P(x1, y0, z1), P(x0, y1, z1)), (u + 2 * d + w, v + d, w, h), "back"),
    ]


def rot_x(p, a):
    x, y, z = p
    return (x, y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a))


def camera(p, yaw=math.radians(-35), pitch=math.radians(22)):
    x, y, z = p
    x, z = x * math.cos(yaw) - z * math.sin(yaw), x * math.sin(yaw) + z * math.cos(yaw)
    y, z = y * math.cos(pitch) - z * math.sin(pitch), y * math.sin(pitch) + z * math.cos(pitch)
    return (x, y, z)


def render(tex_path, out_path, k=24, yaw=-35):
    tex = Image.open(tex_path).convert("RGBA")
    faces = []
    for u, v, o, s, pivot, xr in PARTS:
        for corners, (fu, fv, fw, fh), _ in box_faces(u, v, o, s):
            pts = [camera(tuple(a + b for a, b in zip(rot_x(c, xr), pivot)), math.radians(yaw)) for c in corners]
            # Back-face cull via the projected winding
            (ax, ay, _), (bx, by, _), (cx, cy, _) = pts
            if (bx - ax) * (cy - ay) - (by - ay) * (cx - ax) > 0:
                continue
            depth = sum(p[2] for p in pts) / 3
            faces.append((depth, pts, (fu, fv, fw, fh)))

    W, H = 30 * k, 26 * k
    img = Image.new("RGBA", (W, H), (126, 172, 98, 255))
    ox, oy = W / 2, H / 2 - 13 * k
    for depth, pts, (fu, fv, fw, fh) in sorted(faces, key=lambda f: -f[0]):
        if fw <= 0 or fh <= 0:
            continue
        face = tex.crop((int(fu), int(fv), int(fu + fw), int(fv + fh))).resize((int(fw * 8), int(fh * 8)), Image.NEAREST)
        (ax, ay, _), (bx, by, _), (cx, cy, _) = [(p[0] * k + ox, p[1] * k + oy, p[2]) for p in pts]
        # Affine map: face pixel (s, t) → screen A + s*(B-A)/fw' + t*(C-A)/fh'; PIL wants the inverse
        sw, sh = face.size
        m = [(bx - ax) / sw, (cx - ax) / sh, ax, (by - ay) / sw, (cy - ay) / sh, ay]
        det = m[0] * m[4] - m[1] * m[3]
        if abs(det) < 1e-9:
            continue
        inv = [m[4] / det, -m[1] / det, 0, -m[3] / det, m[0] / det, 0]
        inv[2] = -(inv[0] * m[2] + inv[1] * m[5])
        inv[5] = -(inv[3] * m[2] + inv[4] * m[5])
        layer = face.transform((W, H), Image.AFFINE, inv, resample=Image.NEAREST)
        mask = Image.new("L", face.size, 255).transform((W, H), Image.AFFINE, inv, resample=Image.NEAREST)
        layer.putalpha(Image.composite(layer.getchannel("A"), Image.new("L", (W, H), 0), mask))
        img.alpha_composite(layer)
    img.save(out_path)


if __name__ == "__main__":
    render(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 24,
           float(sys.argv[4]) if len(sys.argv) > 4 else -35)
