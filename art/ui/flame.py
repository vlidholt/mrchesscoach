"""The flame of the streak, painted: smooth and glossy, as fire has no facets.
Three tongues inside each other, each a soft curve with a pointed tip that
swells like glass, lit from the upper left. objects_finish.py gives it the
contour and the shadow of all pictures.   python3 flame.py"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
N, Q = 1024, 2                                       # pixels, drawn this much larger
SPAN, CZ = 2.2, .14                                  # what the picture shows
rgb = lambda h: np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)], np.float32)
step = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
yy, xx = np.mgrid[0:N * Q, 0:N * Q].astype(np.float32)
X, Z = (xx / (N * Q) - .5) * SPAN, CZ - (yy / (N * Q) - .5) * SPAN

# Cubic curves from tip to notch to tip: start, then (handle, handle, end) each.
RED = [(.02, 1.08), [(.06, .84), (.34, .66), (.33, .22)], [(.40, .26), (.45, .36), (.47, .50)], [(.60, .28), (.70, .02), (.66, -.26)],
       [(.62, -.60), (.34, -.80), (0, -.80)], [(-.36, -.80), (-.64, -.58), (-.66, -.24)], [(-.68, .06), (-.56, .30), (-.46, .58)], [(-.42, .44), (-.38, .36), (-.31, .30)],
       [(-.22, .60), (-.04, .80), (.02, 1.08)]]
AMBER = [(.03, .50), [(.05, .28), (.22, .14), (.34, -.04)], [(.44, -.20), (.45, -.42), (.33, -.58)], [(.22, -.72), (.10, -.74), (0, -.74)],
         [(-.12, -.74), (-.24, -.71), (-.34, -.57)], [(-.45, -.41), (-.42, -.18), (-.32, -.02)], [(-.20, .12), (-.03, .28), (.03, .50)]]
LIGHT = [(.02, .02), [(.04, -.12), (.14, -.20), (.19, -.31)], [(.25, -.45), (.19, -.66), (0, -.66)], [(-.19, -.66), (-.25, -.45), (-.19, -.31)], [(-.13, -.19), (0, -.12), (.02, .02)]]


def shape(curve):
    p, pts = np.array(curve[0]), []
    for a, b, c in curve[1:]:
        a, b, c = map(np.array, (a, b, c))
        for t in np.linspace(0, 1, 60, endpoint=False):
            pts.append((1 - t) ** 3 * p + 3 * (1 - t) ** 2 * t * a + 3 * (1 - t) * t * t * b + t ** 3 * c)
        p = c
    im = Image.new("L", (N * Q, N * Q), 0)
    ImageDraw.Draw(im).polygon([((x / SPAN + .5) * N * Q, (.5 - (z - CZ) / SPAN) * N * Q) for x, z in pts], fill=255)
    return ndi.gaussian_filter(np.asarray(im, np.float32) / 255, .8)


def swell(m, r, soft):
    """How high it stands when it swells from its outline, and which way it faces."""
    d = ndi.distance_transform_edt(m > .5) / (N * Q) * SPAN
    h = np.sqrt(np.clip(1 - (1 - np.clip(d / r, 0, 1)) ** 2, 0, 1)) * r
    h = ndi.gaussian_filter(h, soft * N * Q / SPAN)
    gy, gx = np.gradient(h, SPAN / (N * Q))
    n = np.stack([-gx, gy, np.ones_like(h)], -1)
    return d, n / np.linalg.norm(n, axis=-1, keepdims=True)


pic, alpha = np.zeros((N * Q, N * Q, 3), np.float32), np.zeros((N * Q, N * Q), np.float32)


def tongue(curve, low, mid, high, rim, r, soft, foot, top, glow=None, shade=1.0):
    global pic, alpha
    m = shape(curve)
    d, n = swell(m, r, soft)
    t = np.clip((Z - foot) / (top - foot), 0, 1)[..., None]
    c = np.where(t < .5, rgb(low) + (rgb(mid) - rgb(low)) * step(t, 0, .5), rgb(mid) + (rgb(high) - rgb(mid)) * step(t, .5, 1))
    key = np.array((-.50, .55, .67)); key /= np.linalg.norm(key)
    lit = (n * key).sum(-1)[..., None]
    c = c * (1 - shade * (.34 - .46 * np.clip(lit, -.3, 1)))
    # The gloss, a soft one only, and light along the edge.
    c = c + (1 - c) * (.42 * step(lit, .90, 1.0) * step(d, .02, .07)[..., None])
    c = c + (rgb(rim) - c) * (np.exp(-(d / .022) ** 2) * (.55 + .45 * step(lit[..., 0], .2, .9)) * .85)[..., None]
    if glow:                                         # it shines on what is behind it
        g = (ndi.gaussian_filter(m, .055 * N * Q / SPAN) * .75 * alpha)[..., None]
        pic = pic + (rgb(glow) - pic) * g
    pic = pic * (1 - m[..., None]) + c * m[..., None]
    alpha = np.maximum(alpha, m)


tongue(RED, "#A3142A", "#D42B3A", "#EE5A50", "#FF9C92", .34, .030, -.80, 1.0)
tongue(AMBER, "#F08A1E", "#FBA62C", "#FFC24A", "#FFE9A6", .24, .024, -.74, .45, "#FF7A2E")
tongue(LIGHT, "#FFF6BE", "#FFF3A6", "#FFE98A", "#FFFFF0", .16, .022, -.66, 0, "#FFD75E", .3)
out = np.concatenate([np.clip(pic, 0, 1) * alpha[..., None], alpha[..., None]], -1).reshape(N, Q, N, Q, 4).mean((1, 3))
out[..., :3] /= np.maximum(out[..., 3:], 1e-4)
Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)).save(os.path.join(HERE, "work", "obj_flame.png"))
