"""The logo from Viktor's drawing (logo.svg), ready for the game.

    python3 art/logo/make_logo.py

Writes ui/logo.webp: the drawing as it is, with a soft shadow under it. Run
logo_trace.py after it. The letters are adjusted by hand, so never set the
name in Eczar and Molle again; change the drawing instead.
"""
import io
import os

import numpy as np
import resvg_py
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
UI = os.path.join(HERE, '../../mrchesscoach_flutter/assets/images/ui')
WIDTH = 1400        # of the letters
SIDE, TOP, BOTTOM = 24, 14, 46   # room for the shadow

png = resvg_py.svg_to_bytes(svg_path=os.path.join(HERE, 'logo.svg'), width=WIDTH * 2)
art = Image.open(io.BytesIO(bytes(png))).convert('RGBA')
# Reduced with the colors weighted by their alpha, so that the edge stays clean.
a = np.asarray(art, np.float32) / 255
a[..., :3] *= a[..., 3:]
half = tuple(v // 2 for v in art.size)
a = np.stack([np.asarray(Image.fromarray(a[..., k]).resize(half, Image.BOX)) for k in range(4)], -1)
h, w = a.shape[:2]

full = np.zeros((h + TOP + BOTTOM, w + 2 * SIDE, 4), np.float32)
full[TOP:TOP + h, SIDE:SIDE + w] = a
shadow = np.roll(full[..., 3], 18, axis=0)
shadow = ndimage.gaussian_filter(shadow, 11) * 0.6
alpha = full[..., 3] + shadow * (1 - full[..., 3])
rgb = full[..., :3] / np.maximum(alpha, 1e-4)[..., None]
out = np.concatenate([rgb, alpha[..., None]], -1)
image = Image.fromarray((np.clip(out, 0, 1) * 255).round().astype(np.uint8))
path = os.path.join(UI, 'logo.webp')
image.save(path, quality=94, method=6, alpha_quality=100)
print('logo', image.size, os.path.getsize(path) // 1024, 'KB')
