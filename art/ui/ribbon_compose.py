"""Finishes the ribbons: outline, edge light, glow, drop shadow and slices."""
import json
import os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from paint import INK, rgb

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(os.path.dirname(HERE)), "mrchesscoach_flutter", "assets", "images", "ui")
RAW = os.path.join(HERE, "work")
SC, PAD = 4, (9, 6, 12, 17)
sp = os.path.join(OUT, "slices.json")
slices = json.load(open(sp))
lay = lambda c, a: np.concatenate([(rgb(c) if isinstance(c, str) else c) * a[..., None], a[..., None]], -1)

for name in ("ribbon",):
    im = np.asarray(Image.open(os.path.join(RAW, name + ".png")).convert("RGBA")).astype(np.float32) / 255
    im[..., :3] = im[..., :3] ** 1.22 * (1.0, .92, .92)   # deeper, towards the bow tie
    im[..., :3] *= im[..., 3:]
    k = 8                                            # render pixels per point
    solid = im[..., 3] > .5
    r, c = np.nonzero(solid)
    x0, x1, y0, y1 = c.min(), c.max() + 1, r.min(), r.max() + 1
    glow = name == "ribbon_superhard"
    pad = tuple(v + (8 if glow else 0) for v in PAD)
    # Outline is part of the solid piece: grow the box by one point.
    w, h = round((x1 - x0) / k / 2 + .5) * 2 + 2, round((y1 - y0) / k + .5) + 2
    big = np.zeros(((h + pad[1] + pad[3]) * k, (w + pad[0] + pad[2]) * k, 4), np.float32)
    ox = (pad[0] * k + (w * k - (x1 - x0)) // 2, (pad[1] + 1) * k)
    big[ox[1]: ox[1] + y1 - y0, ox[0]: ox[0] + x1 - x0] = im[y0:y1, x0:x1]
    a = big[..., 3]
    inside, outside = ndi.distance_transform_edt(a > .5) / k, ndi.distance_transform_edt(a <= .5) / k
    d = inside - outside
    gy, gx = np.gradient(ndi.gaussian_filter(d, 3), 1 / k)
    lit = gx * .42 + gy * .91
    rim = np.exp(-((d - .8) / .5) ** 2) * np.clip(lit, 0, 1) * a
    big[..., :3] = 1 - (1 - big[..., :3]) * (1 - rgb("#FFF8E4") * (rim * .75)[..., None])
    dark = np.exp(-((d - .3) / 1.0) ** 2) * np.clip(-lit, 0, 1) * a * .5
    big[..., :3] = big[..., :3] * (1 - dark[..., None]) + rgb(INK) * dark[..., None]
    line = np.clip((d + 1.0) * k + .5, 0, 1)
    out = big + lay(INK, line * .96) * (1 - a[..., None])
    n, m = out.shape[0] // 2, out.shape[1] // 2      # down to four pixels per point
    out = out.reshape(n, 2, m, 2, 4).mean((1, 3))
    s = (out[..., 3] > .5).astype(np.float32)
    blur = lambda v: ndi.gaussian_filter(s, v * SC)
    shade = np.maximum(ndi.shift(blur(3.8), (5.2 * SC, 1.4 * SC), order=1) * .58, ndi.shift(blur(1.2), (2 * SC, .5 * SC), order=1) * .5)
    if glow:                                         # a smoulder round the hardest levels
        near, far = blur(2.2), blur(5.5)
        g = np.clip(near * .75 + far * .55, 0, 1)
        t = np.clip(near, 0, 1)[..., None]
        halo = lay(rgb("#C8481A") * (1 - t) + rgb("#FFB648") * t, g * .9)
        rng = np.random.default_rng(12)
        yy, xx = np.mgrid[: s.shape[0], : s.shape[1]] / SC
        for _ in range(46):
            ex, ey = rng.uniform(pad[0], pad[0] + w), pad[1] + rng.uniform(-9, 14) + 9 * ((rng.uniform(-1, 1)) ** 2)
            q, rad = np.hypot(xx - ex, (yy - ey) * .7), rng.uniform(.5, 1.2)
            e = np.exp(-(q / rad) ** 2) + .35 * np.exp(-(q / (rad * 2.6)) ** 2)
            out = out + lay("#FFD27A", np.clip(e, 0, 1)) * (1 - out[..., 3:])     # behind the cloth
        out = out + halo * (1 - out[..., 3:])
        shade = shade * .6
    out = out + lay(INK, shade) * (1 - out[..., 3:])
    rgbx = np.clip(out[..., :3] / np.maximum(out[..., 3:], 1e-4), 0, 1)
    pic = Image.fromarray(np.round(np.concatenate([rgbx, np.clip(out[..., 3:], 0, 1)], -1) * 255).astype(np.uint8))
    path = os.path.join(OUT, name + ".webp")
    pic.save(path, quality=92, method=6, alpha_quality=95)
    mid = (pad[0] + w / 2) * SC
    slices[name] = {"w": pic.width, "h": pic.height, "l": round(mid - 8), "t": 0, "r": round(pic.width - mid - 8), "b": 0,
                    "scale": SC, "min": [w - 3, 1], "pad": [v * SC for v in pad]}
    # A point below the middle between the gold threads, where the band is highest:
    # tall letters rise above capitals. Text goes here and follows the arch.
    side, up = pad[0] + w / 2 - 104, pad[1] + 4.25
    slices[name]["face"] = [round(v * SC) for v in (side, up, pic.width / SC - side - 208, pic.height / SC - up - 38)]
    print(name, pic.size, "solid", (w, h), round(os.path.getsize(path) / 1024), "kB")
json.dump(dict(sorted(slices.items())), open(sp, "w"), indent=1)
