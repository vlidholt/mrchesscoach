"""Writes interface pictures and their entries in slices.json."""
import json
import math
import os
from paint import *

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(os.path.dirname(HERE)), "mrchesscoach_flutter", "assets", "images", "ui")
INDEX = os.path.join(OUT, "slices.json")
SC = 4
PAD = (8, 5, 10, 14)
os.makedirs(OUT, exist_ok=True)


def write(name, im, quality=94):
    path = os.path.join(OUT, name + ".webp")
    im.save(path, quality=quality, method=6, alpha_quality=100, exact=False)
    print(f"{name:20s} {im.width:5d}x{im.height:<5d} {os.path.getsize(path) / 1024:6.1f} kB")


def entry(name, w, h, corner, pad, scale=SC, face=None):
    """corner: slice margins (l, t, r, b) in points inside the solid piece."""
    l, t, r, b = pad
    px = [round(v * scale) for v in pad]
    e = {"w": round((w + l + r) * scale), "h": round((h + t + b) * scale)}
    for i, k in enumerate("ltrb"):
        e[k] = round(corner[i] * scale) + px[i] if corner[i] is not None else 0
    e["scale"] = scale
    e["min"] = [math.ceil(corner[0] + corner[2] + 1), math.ceil((corner[1] or 0) + (corner[3] or 0) + 1)]
    e["pad"] = px
    if face:                                         # where text and icons are centred
        x, y, fw, fh = face
        e["face"] = [round(v * scale) for v in (x, y, w + l + r - x - fw, h + t + b - y - fh)]
    old = json.load(open(INDEX)) if os.path.exists(INDEX) else {}
    old[name] = e
    with open(INDEX, "w") as f:
        json.dump(dict(sorted(old.items())), f, indent=1)
        f.write("\n")


def emit(name, w, h, corner, draw, pad=PAD, scale=SC, shadow={}, glow=None, quality=94):
    l, t, r, b = pad
    p = Paint(w + l + r, h + t + b, scale)
    face = draw(p, l, t)
    if shadow is not None:
        p.shadow(**shadow)
    if glow:
        color, blur, power = glow
        s = ndi.gaussian_filter((p.a > .9).astype(np.float32), blur * p.k)
        p.under(color, np.clip(s * power, 0, 1))
    write(name, p.image(), quality)
    entry(name, w, h, corner, pad, scale, face)
