"""Prepare the magic trails that draw the logo (from Blocks & Spells).

    python3 art/logo/logo_trace.py

Reads ui/logo.webp and writes next to it:
  logo_trace.webp  R: when each pixel is reached, 0..1.2 as 0..1
                   G: glow along the outline
                   B: which trail gets there, gold (0) or moon blue (1)
  logo_trace.json  the two paths, as fractions of the logo's width and height
Run it again whenever the logo changes.
"""
import json
import os

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.spatial import cKDTree
from skimage import measure

UI = os.path.join(os.path.dirname(__file__), '../../mrchesscoach_flutter/assets/images/ui')
SHRINK = 2          # the map is half the size of the logo
POINTS = 160        # per trail

logo = Image.open(os.path.join(UI, 'logo.webp')).convert('RGBA')
small = logo.resize((logo.width // SHRINK, logo.height // SHRINK), Image.LANCZOS)
rgba = np.asarray(small, float) / 255
h, w = rgba.shape[:2]

# The solid body, without the soft shadow baked in around it.
body = ndimage.binary_opening(rgba[..., 3] > 0.93, iterations=2)
labels, n = ndimage.label(body)
body = labels == 1 + np.argmax(ndimage.sum(body, labels, range(1, n + 1)))
outer = ndimage.gaussian_filter(ndimage.binary_fill_holes(body).astype(float), 2.0)
ring = max(measure.find_contours(np.pad(outer, 1), 0.5), key=len)[:-1, ::-1] - 1

# Start at the lower left, below the "C" of Coach; meet at the far end.
start = np.argmin(ring @ [1.0, -1.35])
ring = np.roll(ring, -start, axis=0)
step = np.linalg.norm(np.diff(np.vstack([ring, ring[:1]]), axis=0), axis=1)
along = np.concatenate([[0], np.cumsum(step)])
total = along[-1]


def resample(distances):
    closed = np.vstack([ring, ring[:1]])
    return np.stack([np.interp(distances % total, along, closed[:, k]) for k in (0, 1)], 1)


half = np.linspace(0, total / 2, POINTS)
trails = [resample(half), resample(total - half)]
print('outline', round(total), 'px, meets at', trails[0][-1].round())

# Every pixel is reached a moment after the outline near it.
yy, xx = np.mgrid[0:h:4, 0:w:4]
grid = np.stack([xx.ravel(), yy.ravel()], 1).astype(float)
knots = np.vstack([t[::2] for t in trails])
when = np.tile(np.linspace(0, 1, POINTS)[::2], 2)
side = np.repeat([0.0, 1.0], len(when) // 2)
d2 = ((grid[:, None] - knots[None]) ** 2).sum(-1) + 9
weight = 1 / d2 ** 1.7
weight /= weight.sum(1, keepdims=True)
near = np.sqrt(d2.min(1))
# On the outline itself that is the moment the trail comes by.
late = (weight @ when + 0.2 * np.clip((near - 4) / (0.16 * h), 0, 1)) / 1.2
shape = xx.shape


def enlarge(values):
    z = np.asarray(values, float).reshape(shape)
    out = ndimage.zoom(z, 4, order=1, grid_mode=True, mode='nearest')
    return np.pad(out, ((0, max(0, h - out.shape[0])), (0, max(0, w - out.shape[1]))), 'edge')[:h, :w]


arrive = ndimage.gaussian_filter(enlarge(late), 3)
which = ndimage.gaussian_filter(enlarge(weight @ side), 3)

# Light runs along the outline.
tree = cKDTree(ring)
far, _ = tree.query(np.stack(np.mgrid[0:h, 0:w][::-1], -1).reshape(-1, 2).astype(float))
far = far.reshape(h, w)
line = np.exp(-(far / 2.2) ** 2) + 0.38 * np.exp(-(far / 11) ** 1.4)
glow = np.clip(line, 0, 1)

out = np.stack([arrive, glow, which], -1)
img = Image.fromarray((np.clip(out, 0, 1) * 255).round().astype(np.uint8))
img.save(os.path.join(UI, 'logo_trace.webp'), lossless=True, method=6)
with open(os.path.join(UI, 'logo_trace.json'), 'w') as f:
    json.dump({'trails': [[[round(x / w, 4), round(y / h, 4)] for x, y in t] for t in trails]}, f,
              separators=(',', ':'))
print(img.size, os.path.getsize(os.path.join(UI, 'logo_trace.webp')) // 1024, 'KB')
