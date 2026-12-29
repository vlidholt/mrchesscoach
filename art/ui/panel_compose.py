"""Finishes the walnut panel: side wall, dark edge, shadow and slices."""
import json, os
import numpy as np
from PIL import Image
from paint import Paint, INK, rgb, ndi
from family_io import OUT, write, entry

SC, W, H, WALL = 4, 200, 200, 6
PAD = (10, 6, 12, 19)
p = Paint(W + PAD[0] + PAD[2], H + WALL + PAD[1] + PAD[3], SC)
r = 20 / (2 - 2 ** .5)
x, y = PAD[0], PAD[1]
# The front edge below the frame: a thick board seen a little from above.
d = np.maximum(p.rrect(x, y, W, H, r)[0], p.rrect(x, y + WALL, W, H, r)[0])
mid = np.where((p.y > y + 30) & (p.y < y + H - 30), np.minimum(p.x - x, x + W - p.x), -9)
d = np.maximum(d, mid)
p.over(INK, p.cover(d + .9))
t = np.clip((p.y - (y + H - 18)) / 24, 0, 1)[..., None]
p.over(rgb("#4A281C") * (1 - t) + rgb("#22110B") * t, p.cover(d))
im = np.asarray(Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "work", "panel_wood.png")).convert("RGBA"), np.float32) / 255
n = im.shape[0]
u = (n - 1) / 2 + ((p.x - x - W / 2) / 210) * n
v = (n - 1) / 2 + ((p.y - y - H / 2) / 210) * n
im[..., :3] *= im[..., 3:] * np.float32((1.06, .96, .86))
layer = np.stack([ndi.map_coordinates(im[..., i], [v, u], order=1) for i in range(4)], -1)
dd, nx, ny = p.rrect(x, y, W, H, r)
a = p.cover(dd)
p.over(layer[..., :3] / np.maximum(layer[..., 3:], 1e-3), a)
lit = nx * -.42 + ny * -.91
p.add("#E8B490", np.exp(-((dd - .7) / .5) ** 2) * np.clip(np.abs(lit), 0, 1) * a * .55)
# The field: onyx, shaded under the frame and lifted towards the bottom.
q = 20.2
from paint import _inset, BODIES
BODIES["field"] = dict(face=((0, "#110E0B"), (.25, "#1A1612"), (1, "#28221B")), gap="#030202", edge="#7A6548")
_inset(p, x + q, y + q, W - 2 * q, H - 2 * q, r - q, BODIES["field"], 1.6)
p.shadow(dy=6, blur=4.6, alpha=.6)
write("panel_wood", p.image(), 92)
f = 21.5
entry("panel_wood", W, H + WALL, (58, 58, 58, 64), PAD, SC, (x + f, y + f, W - 2 * f, H - 2 * f))
