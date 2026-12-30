"""Packs the frames of tumble.py, with the contour of the pieces on the board.

images/pieces/film/<side><kind>.webp: 16 frames in 4 x 4 cells of 176 px. A cell
is 1.5 squares of the model wide (1.76 for the king)."""
import glob, os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
WORK = os.environ.get("WORK", os.path.join(HERE, "work"))
OUT = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/pieces/film")
os.makedirs(OUT, exist_ok=True)
rgb = lambda h: np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)], np.float32)
LINE = {"w": (rgb("#2B1610"), .9), "b": (rgb("#080605"), .98)}


LIFT = {"w": (1, 0), "b": (1.2, .02)}                # as in finish_flat.py


def frame(path, side, cell, width):
    im = np.asarray(Image.open(path).convert("RGBA"), np.float32) / 255
    im = np.dstack([np.clip(im[..., :3] * LIFT[side][0] + LIFT[side][1], 0, 1), im[..., 3]])
    a = im[..., 3]
    colour, strength = LINE[side]
    line = np.clip(width + .5 - ndi.distance_transform_edt(a < .5), 0, 1) * strength * (1 - a)
    pre = np.dstack([im[..., :3] * a[..., None] + colour * line[..., None], a + line])
    out = Image.fromarray((np.clip(pre, 0, 1) * 255 + .5).astype(np.uint8), "RGBa")
    return out.resize((cell, cell), Image.LANCZOS)


def sheet(name, to, side, cell, columns, width):
    frames = sorted(glob.glob(f"{WORK}/{name}_[0-9][0-9].png"))
    im = Image.new("RGBa", (columns * cell, len(frames) // columns * cell))
    for i, f in enumerate(frames):
        im.paste(frame(f, side, cell, width), (i % columns * cell, i // columns * cell))
    im.convert("RGBA").save(f"{OUT}/{to}.webp", quality=86, method=6, alpha_quality=95)
    print(to, len(frames), im.size, os.path.getsize(f"{OUT}/{to}.webp") // 1024, "KB")


for s in "wb":
    for k in "kqrbnp":
        sheet(f"tumble_{s}{k}", f"{s}{k}", s, 176, 4, 1.8)
