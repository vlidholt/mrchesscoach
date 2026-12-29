"""Finishes the pictures of armchair.py.

  python3 armchair_pack.py workdir

armchair.webp is the still, 1400 px high; armchair_idle.webp an animated WebP
of 900 px (24 fps, it loops for ever) that starts in the same pose. Both have
the same soft shadow on the floor, which fades out before the edges."""
import os, subprocess, sys
import numpy as np
from PIL import Image

work = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../mrchesscoach_flutter/assets/images/coach")
INK = (11, 10, 9)


def load(name, height):
    im = Image.open(os.path.join(work, name + ".png")).convert("RGBa")
    return np.asarray(im.resize((round(im.width * height / im.height), height), Image.LANCZOS)).astype(float) / 255


def shade(height):
    """The shadow on the floor, premultiplied: what the floor adds to the clean picture."""
    a = load("armchair_floor", height)[..., 3]
    h, w = a.shape
    y, x = np.mgrid[0:h, 0:w]
    s = lambda e: np.clip(e, 0, 1) ** 2 * (3 - 2 * np.clip(e, 0, 1))
    fade = s(x / w / .16) * s((1 - x / w) / .16) * s((1 - y / h) / .12)
    a = np.clip(a * fade * .8, 0, 1)
    return np.dstack([a * c / 255 for c in INK] + [a])


def finish(name, height, floor):
    im = load(name, height)
    im = im + floor * (1 - im[..., 3:])
    return Image.fromarray((np.clip(im, 0, 1) * 255).round().astype(np.uint8), "RGBa").convert("RGBA")


png = os.path.join(work, "armchair_done.png")
finish("armchair", 1400, shade(1400)).save(png)
to = os.path.join(OUT, "armchair.webp")
subprocess.run(["cwebp", "-quiet", "-q", "90", "-alpha_q", "95", "-m", "6", "-sharp_yuv", png, "-o", to], check=True)
print("armchair", Image.open(png).size, os.path.getsize(to) // 1024, "KB")
names = sorted(n[:-4] for n in os.listdir(work) if n.startswith("idle_"))
if names:
    floor = shade(900)
    frames = [finish(n, 900, floor) for n in names]
    to = os.path.join(OUT, "armchair_idle.webp")
    at = [round(1000 * (i + 1) / 24) - round(1000 * i / 24) for i in range(len(frames))]
    frames[0].save(to, save_all=True, append_images=frames[1:], duration=at, loop=0, quality=80, alpha_quality=90, method=6, minimize_size=False)
    print("armchair_idle", frames[0].size, len(frames), "frames", os.path.getsize(to) // 1024, "KB")
