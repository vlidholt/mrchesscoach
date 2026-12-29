"""Finishes the renders of objects.py: a thin dark contour, the shadow all
pictures share, the final size. Also paints glow_soft. Writes images/ui/*.webp."""
import json, os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from family_io import OUT, INDEX, write
from paint import rgb, step

WORK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "work")


def load(name):
    a = np.asarray(Image.open(f"{WORK}/obj_{name}.png").convert("RGBA"), np.float32) / 255
    a[..., :3] *= a[..., 3:]
    return a


def bounds(ims):
    m = np.max([a[..., 3] for a in ims], 0) > .3
    r, c = np.nonzero(m)
    return c.min(), r.min(), c.max() + 1, r.max() + 1


def picture(a, box, size, fit, align="center", glow=None, line=1.0, shadow=1.0, name="", thread=0):
    """Puts the box of a render into a picture of `size`, `fit` = (w, h) for the
    solid thing, with lengths for contour and shadow measured in final pixels."""
    W, H = size
    x0, y0, x1, y1 = box
    k = min(fit[0] / (x1 - x0), fit[1] / (y1 - y0))
    q = 3
    ox = (W - (x1 - x0) * k) / 2 - (1.0 if shadow else 0)
    oy = (H - (y1 - y0) * k) / 2 - (1.5 if shadow else 0) if align == "center" else H - align - (y1 - y0) * k
    yy, xx = np.mgrid[0:H * q, 0:W * q].astype(np.float32)
    u, v = ((xx + .5) / q - ox) / k + x0 - .5, ((yy + .5) / q - oy) / k + y0 - .5
    pre = ndi.gaussian_filter(a, (.42 / (k * q), .42 / (k * q), 0)) if k * q < .9 else a
    im = np.stack([ndi.map_coordinates(pre[..., i], [v, u], order=1) for i in range(4)], -1)
    al = im[..., 3]
    d = ndi.distance_transform_edt(al < .5) / q
    rim = np.clip((line + .5 - d) * 1.0, 0, 1) * .85
    under = lambda im, c, al: im + np.concatenate([rgb(c) * al[..., None], al[..., None]], -1) * (1 - im[..., 3:])
    im = under(im, "#140C08", rim)
    if thread:                                       # light round dark things on dark ground
        im = under(im, "#A88C62", np.clip(line + thread + .5 - d, 0, 1) * .8)
    solid = im[..., 3].copy()
    if shadow:
        s = max(W, H) / 256 * shadow
        soft = ndi.shift(ndi.gaussian_filter(solid, 4.2 * s * q), (5.0 * s * q, 1.4 * s * q), order=1) * .50
        near = ndi.shift(ndi.gaussian_filter(solid, 1.4 * s * q), (1.8 * s * q, .5 * s * q), order=1) * .42
        im = under(im, "#0B0A09", np.clip(np.maximum(soft, near), 0, 1))
    if glow:
        c, r, p = glow
        im = under(im, c, np.clip(ndi.gaussian_filter(solid, r * q) * p, 0, 1))
    im = im.reshape(H, q, W, q, 4).mean((1, 3))
    # Nothing may be cut off at the sides of the picture.
    e = np.minimum.reduce([*np.mgrid[0:H, 0:W], H - 1 - np.mgrid[0:H, 0:W][0], W - 1 - np.mgrid[0:H, 0:W][1]])
    im = im * np.clip(e / 4, 0, 1)[..., None] if glow or shadow else im
    out = np.concatenate([im[..., :3] / np.maximum(im[..., 3:], 1e-4), im[..., 3:]], -1)
    write(name, Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)), 92)


def one(name, size, fit, **k):
    a = load(name)
    picture(a, bounds([a]), size, fit, name=name, **k)


on, off = load("star_on"), load("star_off")
box = bounds([on, off])
for a, end in ((on, "on"), (off, "off")):
    gl = lambda r: ("#FFC860", r, .85) if end == "on" else None
    picture(a, box, (148, 144), (118, 116), name=f"star_{end}", glow=gl(4.5), shadow=.7)
    picture(a, box, (312, 304), (256, 250), name=f"star_big_{end}", glow=gl(9), line=1.6, shadow=.7)
one("check", (140, 120), (118, 98), shadow=.8)
one("gear", (140, 140), (116, 116), shadow=.8)
one("badge_lock", (160, 160), (138, 138), shadow=.8)
one("coach_ring", (400, 400), (372, 372), shadow=.5, line=1.4)
one("flame", (425, 512), (363, 450), line=2.0, shadow=.6)
for n in ("daily", "tactics", "mistakes", "play_coach", "play_friend", "quick_match", "learn", "progress"):
    one(n, (256, 256), (222, 222), line=1.3, thread=1.3 if n == "play_friend" else 0)
part = (.70, .75, .76, .76, .82, .88, .95, 1.0)              # they grow, but the first is no dwarf
for i in range(1, 9):
    one(f"trophy_{i}", (300, 400), (276, 366 * part[i - 1]), align=22, line=1.4, shadow=.75)
ms = [load(f"mate_{i}") for i in range(1, 5)]
for i, a in enumerate(ms, 1):
    picture(a, bounds(ms), (320, 300), (290, 268), name=f"mate_{i}", line=1.4, shadow=.8)

y, x = np.mgrid[0:384, 0:384]
r = np.hypot(x - 191.5, y - 191.5) / 192
al = (np.exp(-(r / .34) ** 2) * .70 + np.exp(-(r / .62) ** 2) * .30) * (1 - step(r, .62, 1.0))
c = rgb("#FFF0C4") * np.exp(-(r / .30) ** 2)[..., None] + rgb("#FFD88A") * (1 - np.exp(-(r / .30) ** 2))[..., None]
write("glow_soft", Image.fromarray((np.clip(np.concatenate([c, al[..., None]], -1), 0, 1) * 255 + .5).astype(np.uint8)), 90)

old = json.load(open(INDEX))
old["flame"] = {"w": 425, "h": 512, "l": 212, "t": 255, "r": 212, "b": 256, "scale": 4, "min": [1, 1], "pad": [31, 31, 31, 31]}
json.dump(dict(sorted(old.items())), open(INDEX, "w"), indent=1)

# A sheet of everything, large and at the size of a phone.
names = [f"trophy_{i}" for i in range(1, 9)] + [f"mate_{i}" for i in range(1, 5)] + ["daily", "tactics", "mistakes", "play_coach", "play_friend", "quick_match", "learn", "progress"]
small = ["star_big_on", "star_big_off", "star_on", "star_off", "flame", "badge_lock", "gear", "check", "coach_ring", "glow_soft"]
s = Image.new("RGBA", (1640, 1500), "#1E1B16")
get = lambda n: Image.open(f"{OUT}/{n}.webp").convert("RGBA")


def place(n, x, y, w, h):
    im = get(n)
    k = min(w / im.width, h / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    s.alpha_composite(im, (round(x + (w - im.width) / 2), round(y + h - im.height)))


for i in range(8):
    place(names[i], 10 + i * 202, 10, 200, 266)
    place(names[i], 20 + i * 56, 1290, 50, 66)
    place(names[12 + i], 10 + i * 202, 560, 200, 200)
    place(names[12 + i], 490 + i * 54, 1300, 44, 44)
for i in range(4):
    place(names[8 + i], 60 + i * 390, 290, 300, 260)
    place(names[8 + i], 950 + i * 74, 1290, 64, 60)
for i, n in enumerate(small):
    place(n, 10 + i * 162, 800, 150, 170)
    place(n, 20 + i * 54, 1400, 36, 36)
s.paste(Image.new("RGBA", (1640, 280), "#EEE2CA"), (0, 1000))
for i in range(8):
    place(names[12 + i], 20 + i * 130, 1020, 110, 110)
    place(names[i], 20 + i * 90, 1150, 80, 110)
for i in range(4):
    place(names[8 + i], 1060 + i * 140, 1040, 130, 120)
s.convert("RGB").save(os.path.join(os.path.dirname(WORK), "../previews/emblems.png"))
