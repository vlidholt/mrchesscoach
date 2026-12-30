"""Dresses the renders of flat.py: a thin dark contour round both colours, and a soft shadow. Ebony is
lifted a little, so that it stands out from its contour and from walnut. Writes the 2D set and a
sheet that shows it on the board, small and in grey."""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
WORK = os.environ.get("WORK", os.path.join(HERE, "work"))
OUT = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/pieces")
S = 320
rgb = lambda h: np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)], np.float32)
LINE = {"w": ("#2B1610", .96, 6.0), "b": ("#080605", .98, 5.0)}      # colour, strength, width at twice the size
LIFT = {"w": (1, 0), "b": (1.2, .02)}      # gain, base


def over(top, a, bottom, b):
    out = a + b * (1 - a)
    return (top * a[..., None] + bottom * (b * (1 - a))[..., None]) / np.maximum(out, 1e-5)[..., None], out


for side in os.environ.get("SIDES", "wb"):
    for k in "kqrbnp":
        im = np.asarray(Image.open(f"{WORK}/flat_{side}{k}.png").convert("RGBA"), np.float32) / 255
        c, a = im[..., :3], im[..., 3]
        gain, base = LIFT[side]
        c = np.clip(c * gain + base, 0, 1)
        color, alpha, width = LINE[side]
        d = ndi.distance_transform_edt(a < .5)
        line = np.clip(width + .5 - d, 0, 1) * alpha
        c, a2 = over(c, a, np.broadcast_to(rgb(color), c.shape), line)
        # Light from above on the left: a small shadow lifts the piece off the wood.
        sh = ndi.shift(ndi.gaussian_filter(a2, 7), (13, 7), order=1) * .60
        c, a2 = over(c, a2, np.broadcast_to(rgb("#0B0A09"), c.shape), np.clip(sh, 0, 1))
        pre = np.concatenate([c * a2[..., None], a2[..., None]], -1)
        n = pre.shape[0] // S
        pre = pre.reshape(S, n, S, n, 4).mean((1, 3))
        out = np.concatenate([pre[..., :3] / np.maximum(pre[..., 3:], 1e-4), pre[..., 3:]], -1)
        Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)).save(f"{OUT}/{side}{k}.webp", quality=92, method=6, alpha_quality=100)
