"""The logo: "Mr. Chess Coach" in letters cut from ivory, with gold sides, on an
onyx slab; the coach's red bow tie is the one accent.

    python3 art/logo/make_logo.py [scale]     # 4 for the real thing, 2 to try

The skeleton is Playfair Display Black (OFL, beside this file). Its hairlines
are made stronger and every curve is cut into a few straight planes, so the
letters are ours and belong to the pieces. Light is worked out plane by plane.
Writes logo.webp and logo_glow.webp; run logo_trace.py after it.
"""
import os
import sys
import numpy as np
from PIL import Image, ImageDraw
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.recordingPen import DecomposingRecordingPen
from shapely.geometry import Polygon, MultiPolygon, box
from shapely.ops import unary_union
from shapely import affinity

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "ui"))
from paint import Paint, INK, ramp, rgb, step, ndi  # noqa: E402

OUT = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/ui")
SC = int(sys.argv[1]) if len(sys.argv) > 1 else 4
font = TTFont(os.path.join(HERE, "PlayfairDisplay.ttf"))
font = instantiateVariableFont(font, {"wght": 900})
GS, CMAP, EM = font.getGlyphSet(), font.getBestCmap(), font["head"].unitsPerEm


# ------------------------------------------------------------- Letters
def contours(ch):
    pen = DecomposingRecordingPen(GS)
    GS[CMAP[ord(ch)]].draw(pen)
    out, c = [], []
    for op, a in pen.value:
        if op == "moveTo":
            c = [a[0]]
        elif op == "lineTo":
            c.append(a[0])
        elif op == "qCurveTo":
            if a[-1] is None:
                m = ((a[-2][0] + a[0][0]) / 2, (a[-2][1] + a[0][1]) / 2)
                c, a = [m], list(a[:-1]) + [m]
            q = c[-1]
            for i, k in enumerate(a[:-1]):
                e = a[-1] if i == len(a) - 2 else ((k[0] + a[i + 1][0]) / 2, (k[1] + a[i + 1][1]) / 2)
                for t in np.linspace(0, 1, 13)[1:]:
                    c.append(tuple((1 - t) ** 2 * q[j] + 2 * t * (1 - t) * k[j] + t * t * e[j] for j in (0, 1)))
                q = e
        elif op in ("closePath", "endPath"):
            out.append(c)
    return out


def planes(ring, eps):
    """Cuts a smooth outline into straight planes (Douglas-Peucker on a loop)."""
    p = np.array(ring.coords)[:-1]
    i = np.argmax(((p - p.mean(0)) ** 2).sum(1))
    p = np.roll(p, -i, 0)
    j = np.argmax(((p - p[0]) ** 2).sum(1))

    def cut(a):
        if len(a) < 3:
            return a
        d = a[-1] - a[0]
        h = np.abs(d[0] * (a[:, 1] - a[0, 1]) - d[1] * (a[:, 0] - a[0, 0])) / (np.hypot(*d) + 1e-9)
        k = h.argmax()
        return np.vstack([cut(a[:k + 1])[:-1], cut(a[k:])]) if h[k] > eps else a[[0, -1]]
    return np.vstack([cut(p[:j + 1])[:-1], cut(np.vstack([p[j:], p[:1]]))[:-1]])


def parts(g):
    return [g] if isinstance(g, Polygon) else [q for q in g.geoms if isinstance(q, Polygon)]


def letter(ch, size, x, y, bold, eps=1.15, scale=1.0):
    """A letter as polygons in points, y down, its origin at (x, y)."""
    area = lambda c: sum(c[i - 1][0] * c[i][1] - c[i][0] * c[i - 1][1] for i in range(len(c)))
    cs = contours(ch)
    big = np.sign(area(max(cs, key=lambda c: abs(area(c)))))
    body = unary_union([Polygon(c).buffer(0) for c in cs if np.sign(area(c)) == big])
    for c in cs:
        if np.sign(area(c)) != big:
            body = body.difference(Polygon(c).buffer(0))
    k = size * scale / EM
    body = affinity.affine_transform(body, [k, 0, 0, -k, x, y])
    body = body.buffer(bold, join_style=1)
    out = []
    for q in parts(body):
        out.append(Polygon(planes(q.exterior, eps), [planes(r, eps * .75) for r in q.interiors if Polygon(r).area > 1.5]).buffer(0))
    return unary_union(out)


def width(ch, size):
    return GS[CMAP[ord(ch)]].width * size / EM


def word(text, size, cx, base, bold, arc=0.0, track=0.0, scales=None):
    sc = scales or [1.0] * len(text)
    w = [width(c, size) * s + track for c, s in zip(text, sc)]
    x, out = cx - (sum(w) - track) / 2, []
    for c, a, s in zip(text, w, sc):
        t = (x + a / 2 - cx) / (sum(w) / 2)
        g = letter(c, size, x, base, bold, scale=s)
        m = (x + a / 2, base)
        g = affinity.rotate(g, t * arc * .30, origin=m)
        out.append(affinity.translate(g, 0, arc * t * t))
        x += a
    return out


# ------------------------------------------------------------- Light on planes
def facets(p, poly, margin):
    """Distance to the outline (positive inside) and the outward normal of the
    nearest plane; where two planes meet, each pixel belongs to one of them."""
    x0, y0, x1, y1 = poly.bounds
    k = p.k
    a, b = max(0, int((x0 - margin) * k)), min(p.x.shape[1], int((x1 + margin) * k) + 1)
    c, d = max(0, int((y0 - margin) * k)), min(p.x.shape[0], int((y1 + margin) * k) + 1)
    X, Y = p.x[c:d, a:b], p.y[c:d, a:b]
    mask = Image.new("1", (b - a, d - c), 0)
    dr = ImageDraw.Draw(mask)
    best = np.full(X.shape, 1e9, np.float32)
    nx, ny, idx = np.zeros_like(X), np.zeros_like(X), np.zeros(X.shape, np.int16)
    n = 0
    for q in parts(poly):
        for ring, fill in [(q.exterior, 1)] + [(r, 0) for r in q.interiors]:
            v = np.array(ring.coords)[:-1]
            dr.polygon([((s - X[0, 0]) * k, (t - Y[0, 0]) * k) for s, t in v], fill=fill)
            ccw = Polygon(v).exterior.is_ccw
            out = (1 if ccw else -1) * (1 if fill else -1)
            for i in range(len(v)):
                s, e = v[i], v[(i + 1) % len(v)]
                u = e - s
                L = np.hypot(*u)
                if L < 1e-6:
                    continue
                u = u / L
                m = np.array([u[1], -u[0]]) * out
                along = (X - s[0]) * u[0] + (Y - s[1]) * u[1]
                off = (X - s[0]) * m[0] + (Y - s[1]) * m[1]
                over = np.maximum(np.maximum(-along, along - L), 0)
                # At a corner both planes are equally near: the one it lies further across wins.
                r = np.hypot(over, off) - np.abs(off) * 1e-3
                w = r < best
                best = np.where(w, r, best)
                nx, ny, idx = np.where(w, m[0], nx), np.where(w, m[1], ny), np.where(w, n, idx)
                n += 1
    inside = np.asarray(mask)
    return (slice(c, d), slice(a, b)), np.where(inside, best, -best).astype(np.float32), nx, ny, idx


class Slab(Paint):
    def paste(self, at, color, alpha):
        color = rgb(color) if isinstance(color, str) else color
        al = np.clip(alpha, 0, 1).astype(np.float32)[..., None]
        self.c[at] = self.c[at] * (1 - al) + color * al
        self.a[at] = self.a[at] * (1 - al[..., 0]) + al[..., 0]

    def glow(self, at, color, alpha):
        color = rgb(color) if isinstance(color, str) else color
        t = np.clip(alpha, 0, 1)[..., None] * self.a[at][..., None]
        self.c[at] = self.c[at] + (np.maximum(color * self.a[at][..., None], self.c[at]) - self.c[at]) * t


LIGHT = np.array((-.46, -.66, .60)) / np.linalg.norm((-.46, -.66, .60))
IVORY = ((.0, "#8F6638"), (.22, "#C79F68"), (.42, "#E8D0A4"), (.60, "#F8ECD2"), (.80, "#FFFBF0"), (1, "#FFFFFF"))
SIDE = ((0, "#5A360C"), (.30, "#94601A"), (.55, "#CE963A"), (.80, "#F0C462"), (1, "#FFE9AE"))
RED = ((.0, "#3E0710"), (.25, "#6E0F1B"), (.50, "#A81E2C"), (.72, "#C93945"), (.92, "#EE7F84"), (1, "#FFC9C6"))


def solid(p, poly, colors=IVORY, sides=SIDE, depth=7.6, bevel=1.7, tall=None):
    """One body: sides, then the cut front with a bright steep edge."""
    at, d, nx, ny, idx = facets(p, poly, depth + 4)
    k = p.k
    wall = d.copy()
    for i in range(1, 13):
        wall = np.maximum(wall, ndi.shift(d, (depth * i / 12 * k, 0), order=1, mode="nearest"))
    cover = lambda v: np.clip(v * k + .5, 0, 1)
    p.paste(at, INK, cover(wall + .9) * .92)
    # The sides face down: bright where they turn to the left, dark to the right.
    # Their plane is the one of the outline straight above, so look it up there.
    sx = np.zeros_like(d)
    todo = np.ones(d.shape, bool)
    for i in range(0, 25):
        s = round(depth * i / 24 * k)
        hit = np.zeros_like(todo)
        hit[s:] = d[:d.shape[0] - s] > -1.2 / k
        hit &= todo
        up = np.zeros_like(sx)
        up[s:] = nx[:d.shape[0] - s]
        sx = np.where(hit, up, sx)
        todo &= ~hit
    fall = np.clip((wall - d) / depth, 0, 1)
    v = np.clip(.52 - .55 * sx - .10 * (sx > .05), 0, 1)
    c = ramp(v, sides)
    c = c * (1 - .28 * np.clip((p.y[at] - poly.bounds[1]) / (poly.bounds[3] - poly.bounds[1]), 0, 1))[..., None]
    p.paste(at, c, cover(wall))
    p.glow(at, "#FFF0C4", np.exp(-((wall - .7) / .45) ** 2) * (d < 0) * .75)       # a lit lower edge
    # The front.
    rng = np.random.default_rng(5)
    jit = rng.uniform(-.035, .035, int(idx.max()) + 1)[idx]
    ridge = d.max()
    steep = d < bevel
    sl, z = np.where(steep, .80, .40), np.where(steep, .60, .917)
    lit = nx * sl * LIGHT[0] + ny * sl * LIGHT[1] + z * LIGHT[2]
    t = np.clip(.54 + (lit - LIGHT[2] * .92) * (1.02 if colors is IVORY else 1.0) + jit, 0, 1)
    t = np.clip(t + np.where(steep, .02, .10 * np.clip((d - bevel) / 7, 0, 1) - .01), 0, 1)
    front = ramp(t, colors)
    h = np.clip((p.y[at] - poly.bounds[1]) / (poly.bounds[3] - poly.bounds[1]), 0, 1)[..., None]
    front = front * (1.03 - .10 * h)
    p.paste(at, np.clip(front, 0, 1), cover(d))
    # Threads of light: the outer edge towards the light, the step, and the ridges.
    edge = nx * LIGHT[0] + ny * LIGHT[1]
    p.glow(at, "#FFFFFF", np.exp(-((d - .35) / .30) ** 2) * np.clip(edge * 1.5, 0, 1) * .9 * cover(d))
    p.glow(at, colors[-1][1], np.exp(-((d - bevel) / .22) ** 2) * (.25 + .45 * np.clip(edge, 0, 1)))
    s = ndi.gaussian_filter(d, .16 * k)
    bend = np.clip(-(ndi.laplace(s)) * k * .40 - .10, 0, 1) * (d > bevel + .5)
    p.glow(at, "#FFFFFF" if colors is IVORY else colors[-1][1], bend * .62)
    return at, d


# ------------------------------------------------------------- Layout, in points around (0, 0)
chess = word("Chess", 134, 0, 4, .95, arc=-0.0, track=-1.6)
coach = word("Coach", 129, 0, 114, .95, track=-1.6)
mister = word("Mr.", 70, -53, -105, .75, track=.4)


def bow(cx, cy, s):
    """The bow tie: two wings of three planes each and a knot."""
    m = lambda pts, f=1: Polygon([(cx + f * x * s, cy + y * s) for x, y in pts])
    wing = [(5, -6), (17, -15), (35, -19), (40, -12), (40, 12), (35, 19), (17, 15), (5, 6)]
    knot = [(-6.5, -10), (6.5, -10), (9, -6), (9, 6), (6.5, 10), (-6.5, 10), (-9, 6), (-9, -6)]
    return [m(wing), m(wing, -1)], m(knot)


wings, knot = bow(61, -127, 1.14)
everything = unary_union(chess + coach + mister + wings + [knot])
x0, y0, x1, y1 = everything.bounds
print("letters", [round(v, 1) for v in (x0, y0, x1, y1)])
RIM = 8.5
back = everything.buffer(RIM + 21, join_style=2, mitre_limit=1.3).buffer(-21, join_style=2, mitre_limit=1.3)
back = unary_union([Polygon(q.exterior) for q in parts(back)])
back = back.simplify(5.0)
back = max(parts(back), key=lambda q: q.area)
DEEP = 9
bx0, by0, bx1, by1 = back.bounds
ML, MT, MR, MB = 9, 8, 12, 12 + DEEP + 6
W, H = round(bx1 - bx0 + ML + MR), round(by1 - by0 + MT + MB)
W, H = W + W % 2, H + H % 2
move = lambda g: affinity.translate(g, ML - bx0, MT - by0)
p = Slab(W, H, SC)

# ------------------------------------------------------------- The slab
B = move(back)
at, d, nx, ny, idx = facets(p, B, DEEP + 6)
cover = lambda v: np.clip(v * p.k + .5, 0, 1)
wall = d.copy()
for i in range(1, 13):
    wall = np.maximum(wall, ndi.shift(d, (DEEP * i / 12 * p.k, 0), order=1, mode="nearest"))
p.paste(at, INK, cover(wall + 1.1))
fall = np.clip((wall - d) / DEEP, 0, 1)
low = np.clip(ny, 0, 1)
p.paste(at, ramp(np.clip(.62 - .5 * nx - .25 * (d < -DEEP * .5), 0, 1), ((0, "#24140E"), (.5, "#4A2A1E"), (1, "#7A4E3A"))), cover(wall))
p.glow(at, "#C89468", np.exp(-((wall - .8) / .5) ** 2) * (d < 0) * .7)
lit = nx * -.55 + ny * -.83
face = ramp(np.clip((p.y[at] - MT) / (H - MT - MB), 0, 1), ((0, "#2E2720"), (.5, "#1E1A15"), (1, "#14110E")))
p.paste(at, face, cover(d))
gold = np.clip(d * p.k + .5, 0, 1) * np.clip((2.3 - d) * p.k + .5, 0, 1)
p.paste(at, ramp(np.clip(.5 + .5 * lit, 0, 1), SIDE), gold)
p.glow(at, "#FFF6DA", np.exp(-((d - .6) / .35) ** 2) * np.abs(lit) * .85)
p.paste(at, "#050403", np.exp(-(np.clip(d - 2.3, 0, None) / 1.6) ** 1.4) * np.clip(lit * .7 + .45, 0, 1) * (d > 2.3) * .75)
# The letters rest on it: a soft contact shadow below them.
E = move(everything)
at2, d2, *_ = facets(p, E, 14)
sh = ndi.shift(ndi.gaussian_filter((d2 > 0).astype(np.float32), 2.6 * p.k), (6.5 * p.k, 1.0 * p.k), order=1)
p.paste(at2, "#000000", np.clip(sh * .85, 0, 1) * (p.a[at2] > .5))

# ------------------------------------------------------------- Bodies
for g in coach + chess + mister:
    solid(p, move(g))
DARK = ((0, "#24040A"), (.5, "#5A0C16"), (1, "#A83A42"))
for g in wings:
    solid(p, move(g), RED, DARK, depth=4.5, bevel=1.5)
solid(p, move(knot), RED, DARK, depth=5, bevel=1.5)

p.shadow(dx=1.4, dy=6.5, blur=4.6, alpha=.62, contact=.5)
im = p.image()
al = im.getchannel("A").point(lambda v: 0 if v < 4 else v)
im.putalpha(al)
if SC == 4:
    im = im.resize((1430, round(im.height * 1430 / im.width)), Image.LANCZOS)
path = os.path.join(OUT if SC == 4 else os.path.join(HERE, "work"), "logo.webp")
os.makedirs(os.path.dirname(path), exist_ok=True)
im.save(path, quality=92, method=6, alpha_quality=95)
print("logo", im.size, os.path.getsize(path) // 1024, "kB")

# ------------------------------------------------------------- Aura
# Shares the logo's centre on a frame larger by an even margin: gold close by,
# moon blue further out. Soft light only, no rays.
M, q = 62, 2
gw, gh = W + 2 * M, H + 2 * M
hard = np.asarray(al.resize((round(W * q), round(H * q)), Image.BILINEAR), np.float32) / 255 > .8
mask = np.zeros((round(gh * q), round(gw * q)), np.float32)
mask[M * q:M * q + hard.shape[0], M * q:M * q + hard.shape[1]] = hard
b1, b2, b3 = (ndi.gaussian_filter(mask, v * q) for v in (5, 13, 27))
yy, xx = np.mgrid[0:mask.shape[0], 0:mask.shape[1]] / q
a = np.clip(b1 * .50 + b2 * .70 + b3 * .75, 0, 1)
a = a * step(np.minimum.reduce([yy, gh - yy, xx, gw - xx]), 0, 40) * .92
t = np.clip(b1 * .9 + b2 * .45, 0, 1)[..., None]
m = np.clip(.18 + .9 * (1 - np.clip(b2 * 1.6, 0, 1)) + .15 * np.sin(np.arctan2(yy - gh / 2, xx - gw / 2) * 2 + .6), 0, 1)[..., None]
col = (rgb("#FFC868") * (1 - m) + rgb("#7FA8F0") * m) * (1 - t) + rgb("#FFE6B4") * t
g = Image.fromarray(np.round(np.clip(np.concatenate([col, a[..., None]], -1), 0, 1) * 255).astype(np.uint8))
path = os.path.join(os.path.dirname(path), "logo_glow.webp")
g.save(path, quality=84, alpha_quality=88, method=6)
print("logo_glow", g.size, os.path.getsize(path) // 1024, "kB; centred, at", round(gw / W, 4), "x", round(gh / H, 4), "times the logo")
