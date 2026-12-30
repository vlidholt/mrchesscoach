"""Finishes the pictures of puzzle_hero.py.  python3 puzzle_hero_pack.py workdir

puzzle_desk.webp is the chair, the table and the pieces, 1600 px wide;
puzzle_him.webp and puzzle_him_idle.webp (24 fps) lie on top of it, cut to HIM.
The numbers are also in lib/widgets/puzzle_hero.dart."""
import os, subprocess, sys
import numpy as np
from PIL import Image

work = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../mrchesscoach_flutter/assets/images/opposite")
HIM = (.29, .12, .80, .66)             # left, top, right, bottom of the whole picture
load = lambda name: Image.open(os.path.join(work, name + ".png"))

desk = np.asarray(load("desk").convert("RGBa"), float)
y = np.linspace(0, 1, len(desk))
k = np.clip((.985 - y) / .085, 0, 1)
desk = Image.fromarray((desk * (k * k * (3 - 2 * k))[:, None, None]).round().astype(np.uint8), "RGBa").convert("RGBA")
png = os.path.join(work, "done.png"); desk.save(png)
to = os.path.join(OUT, "puzzle_desk.webp")
subprocess.run(["cwebp", "-quiet", "-q", "88", "-alpha_q", "95", "-m", "6", "-sharp_yuv", png, "-o", to], check=True)
print("puzzle_desk", desk.size, os.path.getsize(to) // 1024, "KB")
him = []
low = [1, 1, 0, 0]
for n in sorted(n[:-4] for n in os.listdir(work) if n.startswith("idle_") and n.endswith(".png")):
    im = load(n).convert("RGBA")
    b = [v / im.width for v in im.getbbox()]
    low = [min(low[0], b[0]), min(low[1], b[1]), max(low[2], b[2]), max(low[3], b[3])]
    assert b[0] >= HIM[0] and b[1] >= HIM[1] and b[2] <= HIM[2], (n, b)
    him.append(im.crop(tuple(round(v * im.width) for v in HIM)))
print("he is in", [round(v, 3) for v in low])
him[0].save(os.path.join(OUT, "puzzle_him.webp"), quality=90, method=6, alpha_quality=95)
to = os.path.join(OUT, "puzzle_him_idle.webp")
at = [round(1000 * (i + 1) / 24) - round(1000 * i / 24) for i in range(len(him))]
him[0].save(to, save_all=True, append_images=him[1:], duration=at, loop=0, quality=80, alpha_quality=90, method=4, minimize_size=False)
print("puzzle_him_idle", him[0].size, len(him), "frames", os.path.getsize(to) // 1024, "KB")
