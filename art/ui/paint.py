"""Paints the button and plate family from exact distance fields.

From Blocks & Spells, with two changes: the colours of docs/art.md, and corners
that are cut instead of rounded, like the eight-sided chess pieces.

Every piece is the same construction, seen slightly from below the light:
soft shadow, dark outline, side wall, gold lip with two bright edges, shadow
gap, thick jelly wall, inset face and a specular strip. Lengths are points,
y points down. Straight edges come out perfectly uniform, so the pieces are
safe to stretch.
"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

SS = 3  # supersampling
INK = "#0B0A09"  # outlines and shadows, see docs/art.md
CUT = 2 - 2 ** .5  # a corner of radius r is cut at r * CUT, so nested shapes stay parallel
SOFT = 1.5         # how round the edges of the cut are, in points


def rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)


def step(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def ramp(t, stops):
    """Colour ramp; stops are (position, hex)."""
    pos = [s[0] for s in stops]
    col = np.stack([rgb(s[1]) for s in stops])
    return np.stack([np.interp(t, pos, col[:, i]) for i in range(3)], -1).astype(np.float32)


class Paint:
    def __init__(self, w, h, scale=4):
        self.w, self.h, self.scale = w, h, scale
        self.k = scale * SS
        n, m = round(w * self.k), round(h * self.k)
        self.y, self.x = np.meshgrid((np.arange(m) + .5) / self.k, (np.arange(n) + .5) / self.k, indexing="ij")
        self.x, self.y = self.x.astype(np.float32), self.y.astype(np.float32)
        self.c = np.zeros((m, n, 3), np.float32)  # premultiplied
        self.a = np.zeros((m, n), np.float32)

    # Shapes return the distance inside (positive) and the outward normal.
    def rrect(self, x, y, w, h, r):
        """A rectangle with cut corners. r = h / 2 gives half an octagon."""
        r = min(r, w / 2, h / 2)
        o = min(SOFT, r * .5)
        c = r * CUT - o * CUT                       # legs of the cut on the shrunk shape
        px, py = self.x - (x + w / 2), self.y - (y + h / 2)
        ax, ay = np.abs(px) - (w / 2 - o), np.abs(py) - (h / 2 - o)
        q = 2 ** -.5
        dg = (ax + ay + c) * q                      # distance to the line of the cut
        inner = np.maximum(np.maximum(ax, ay), dg)
        # Outside, the nearest point may be one of the two ends of the cut.
        e1, e2 = np.hypot(ax, ay + c), np.hypot(ax + c, ay)
        t = (ax - ay) * q                           # position along the cut
        half = c * q
        v1, v2 = (ay + c > 0) & (t > half) & (ax > 0), (ax + c > 0) & (t < -half) & (ay > 0)
        out = np.where(v1, e1, np.where(v2, e2, inner))
        d = o - out
        k = np.where(v1 | v2, 3, np.argmax(np.stack([ax, ay, dg]), 0))
        gx = np.where(v1, ax / np.maximum(e1, 1e-5), np.where(v2, (ax + c) / np.maximum(e2, 1e-5), np.choose(k % 3, (1.0, 0.0, q))))
        gy = np.where(v1, (ay + c) / np.maximum(e1, 1e-5), np.where(v2, ay / np.maximum(e2, 1e-5), np.choose(k % 3, (0.0, 1.0, q))))
        return d.astype(np.float32), (gx * np.sign(px)).astype(np.float32), (gy * np.sign(py)).astype(np.float32)

    def field(self, sdf):
        """Shape from any distance array (positive inside), with normals."""
        gy, gx = np.gradient(ndi.gaussian_filter(sdf, 1.2))
        g = np.maximum(np.hypot(gx, gy), 1e-6)
        return sdf, -gx / g, -gy / g

    def cover(self, d):
        return np.clip(d * self.k + .5, 0, 1)

    def over(self, color, alpha):
        color = rgb(color) if isinstance(color, str) else color
        alpha = np.clip(alpha, 0, 1).astype(np.float32)
        self.c = self.c * (1 - alpha[..., None]) + color * alpha[..., None]
        self.a = self.a * (1 - alpha) + alpha

    def add(self, color, alpha):
        """Light on top of what is there; never spills outside."""
        color = rgb(color) if isinstance(color, str) else color
        t = np.clip(alpha, 0, 1)[..., None] * self.a[..., None]
        self.c = self.c + (np.maximum(color * self.a[..., None], self.c) - self.c) * t

    def under(self, color, alpha):
        """Paint behind everything, for shadows and glows."""
        color = rgb(color) if isinstance(color, str) else color
        free = 1 - self.a
        alpha = np.clip(alpha, 0, 1) * free
        self.c = self.c + color * alpha[..., None]
        self.a = self.a + alpha

    def shadow(self, dx=1.2, dy=4.0, blur=3.2, alpha=.55, color=INK, contact=.45):
        base = (self.a > .5).astype(np.float32)
        s = ndi.shift(ndi.gaussian_filter(base, blur * self.k), (dy * self.k, dx * self.k), order=1)
        c = ndi.shift(ndi.gaussian_filter(base, .9 * self.k), (1.4 * self.k, .4 * self.k), order=1)
        self.under(color, np.maximum(s * alpha, c * contact))

    def image(self):
        m, n = self.a.shape
        f = lambda v: v.reshape(m // SS, SS, n // SS, SS, -1).mean((1, 3))
        a, c = f(self.a), f(self.c)
        out = np.concatenate([np.clip(c / np.maximum(a, 1e-4), 0, 1), a], -1)
        return Image.fromarray(np.round(out * 255).astype(np.uint8))


GOLD = dict(line=INK, wall=((0, "#A87A34"), (.25, "#8A5E1E"), (1, "#523510")), face=("#B4833A", "#DAB05C", "#F6D88E"),
            hot="#FFF8E0", inner="#8A5E1E", well=INK)
BRONZE = dict(line=INK, wall=((0, "#6A4B30"), (.3, "#4C3420"), (1, "#2A1B10")), face=("#76573A", "#9C7850", "#CBA878"),
              hot="#F6E3C0", inner="#533A24", well="#0B0A09")
COIN = dict(line=INK, wall=((0, "#B98A3E"), (.3, "#9A6C28"), (1, "#5E3E14")), face=("#D4AF6A", "#EACB84", "#FFF0C4"),
            hot="#FFFDF0", inner="#B58A44", well="#8A5E1E")
BODIES = {
    # top wall, face top..bottom, edge line, wall side/bottom, gap, specular
    "green": dict(top="#8FE8B4", face=((0, "#84E3AC"), (.14, "#4CC586"), (.5, "#1F9A5E"), (.84, "#0F6A42"), (1, "#15784C")),
                  edge="#6FDCA0", wall=("#0D5636", "#07301F"), gap="#06150E", spec="#F2FFF4", glow="#35B878"),
    "gold": dict(top="#FFF0C4", face=((0, "#FBE6AE"), (.16, "#F2CF7E"), (.5, "#DDB266"), (.84, "#BC8C40"), (1, "#C6964A")),
                 edge="#FFE6A8", wall=("#8A5E1E", "#5A3B12"), gap="#241708", spec="#FFFFF4", glow="#F2CF7E"),
    "red": dict(top="#F08A90", face=((0, "#EC767E"), (.16, "#D8444F"), (.5, "#B42431"), (.84, "#85131F"), (1, "#911926")),
                edge="#F0757E", wall=("#6A0F1A", "#3C0810"), gap="#1A0507", spec="#FFF0EE", glow="#E0525A"),
    "onyx": dict(top="#7C6C54", face=((0, "#6E5C4B"), (.16, "#4E4136"), (.5, "#342B25"), (.84, "#231D19"), (1, "#2A231E")),
                 edge="#8E7B5E", wall=("#1A1712", "#0D0B09"), gap="#060505", spec="#FFF2D8", glow="#5A4D3A"),
    "night": dict(top="#3A342A", face=((0, "#0D0B09"), (.2, "#15130F"), (.6, "#1E1B16"), (1, "#2A261F")),
                  edge="#6A5A42", wall=("#15130F", "#0B0A09"), gap="#050404", spec="#E8D4AC", glow="#3A342A"),
    "coin": dict(top="#FFF6DC", face=((0, "#FFF0C4"), (.5, "#F2CF7E"), (1, "#DDB266")), edge="#FFF0C4", wall=("#B98A3E", "#9A6C28"),
                 gap="#8A5E1E", spec="#FFFFF8", glow="#FFE8B0"),
    "walnut": dict(top="#A8745A", face=((0, "#93634C"), (.18, "#7A4E3A"), (.6, "#5C382A"), (1, "#45281D")), edge="#A9775C", wall=("#3A2119", "#21120D"),
                   gap="#100906", spec="#FFE6CC", glow="#7A4E3A"),
    "bright": dict(top="#FFF0C4", face=((0, "#FBE6AE"), (.2, "#EDC97C"), (.6, "#D4A85A"), (1, "#B4843A")), edge="#FFE9B4", wall=("#8A5E1E", "#5A3B12"),
                   gap="#241708", spec="#FFFFFF", glow="#F2CF7E"),
    "navy": dict(top="#8FA8D8", face=((0, "#7E98CC"), (.16, "#4A6396"), (.5, "#2E4270"), (.84, "#1C2742"), (1, "#22304F")), edge="#7F9AD0",
                 wall=("#152038", "#0C1322"), gap="#060A14", spec="#F0F5FF", glow="#4A6396"),
    "paper": dict(top="#FFFBF2", face=((0, "#DCCDAF"), (.20, "#EEE2CA"), (1, "#F8F0DF")), edge="#FFFDF6", wall=("#C2AE88", "#AC9870"),
                  gap="#7A6A50", spec="#FFFFFF", glow="#FBF4E4"),
    "recess": dict(top="#E8DCC0", face=((0, "#C6B692"), (.2, "#D3C4A2"), (1, "#DDD0B2")), edge="#FFF8E6", wall=("#B8A680", "#A8956E"),
                   gap="#85734F", spec="#FFFFFF", glow="#E6DABC"),
}


def down(color, k=.72, sat=1.0):
    c = rgb(color) * k
    return "#" + "".join(f"{int(np.clip(v, 0, 1) * 255):02x}" for v in c)


def setting(p, x, y, w, h, r, body, lip=5.4, wall=4.6, metal=GOLD, jelly=1.0, pressed=False, spec=1.0, hero=False, inset=False, slab=None):
    """One piece of the family. (x, y, w, h) is the whole solid incl. wall.

    `slab` is the height of the flat front edge below the face, as if the body
    were a thick tile seen slightly from above. Pressing sinks the face by most
    of it. Returns the face as (x, y, w, h).
    """
    L = (-.42, -.91)
    H = h - wall
    k = lip / 5.4
    # Side wall with its outline; the lip face floats on top of it.
    for grow, fill in ((0, "line"), (-.75 * k, "wall")):
        d = np.maximum(p.rrect(x - grow, y - grow, w + 2 * grow, H + 2 * grow, r)[0],
                       p.rrect(x - grow, y + wall - grow, w + 2 * grow, H + 2 * grow, r)[0])
        mid = np.where((p.y > y + min(r, H / 2)) & (p.y < y + H + wall - min(r, H / 2)),
                       np.minimum(p.x - (x - grow), x + w + grow - p.x), -9)
        d = np.maximum(d, mid)
        if fill == "line":
            p.over(metal["line"], p.cover(d))
        else:
            t = np.clip((p.y - (y + H - 1.2 * k)) / (wall + .5), 0, 1)
            p.over(ramp(t, metal["wall"]), p.cover(d))
    g = .75 * k
    d, nx, ny = p.rrect(x + g, y + g, w - 2 * g, H - 1.6 * g, r - g)
    lit = nx * L[0] + ny * L[1]                     # 1 towards the light
    lw = lip - g
    lo, mi, hi = (rgb(c) for c in metal["face"])
    s = (lit * .5 + .5)[..., None]
    v = np.clip((p.y - y) / H, 0, 1)[..., None]
    face = mi * (1 - np.abs(s - .5) * 2) + np.where(s > .5, hi, hi * .93 + mi * .07) * np.abs(s - .5) * 2
    face = face * (.98 + .02 * s) * (1 - .03 * v)
    side = np.abs(nx)[..., None] ** 3
    face = face * (1 - .35 * side) + (mi * .55 + lo * .45) * .35 * side
    p.over(face, p.cover(d))
    # Bright outer edge, strongest up left and along the bottom where the face turns down.
    e = np.exp(-((d - .75 * k) / (.50 * k)) ** 2)
    p.add(metal["hot"], e * (.12 + .88 * np.clip(np.maximum(lit, -lit * .92), 0, 1) ** 1.2) * p.cover(d))
    # Inner bevel: turned away at the top, catching light at the bottom.
    q = step(d, lw - 2.1 * k, lw - 1.2 * k)
    inner = rgb(metal["inner"]) * np.clip(lit * .8 + .5, 0, 1)[..., None] + rgb(metal["face"][2]) * np.clip(.5 - lit * .8, 0, 1)[..., None]
    p.over(inner, q * p.cover(d) * .92)
    p.add(metal["hot"], np.exp(-((d - (lw - 1.7 * k)) / (.34 * k)) ** 2) * np.clip(-lit, 0, 1) * .55)
    # Well.
    bx, by, bw, bh, br = x + lip, y + lip, w - 2 * lip, H - 2 * lip, r - lip
    dw, _, _ = p.rrect(bx, by, bw, bh, br)
    b = BODIES[body]
    p.over(metal["well"], p.cover(dw + .5 * k))
    p.over(b["gap"], p.cover(dw))
    if inset:
        _inset(p, bx, by, bw, bh, br, b, k)
        return bx, by, bw, bh
    # Jelly body: wall, then the inset face. Pressed ones sink and darken.
    thick = slab is not None
    slab = slab if thick else 5.2 * k * jelly
    drop = (slab * .76 if thick else 1.7) if pressed else 0
    ga = (.7 + (.9 if pressed and not thick else 0)) * k
    X, Y, W, Hh, R = bx + ga * .7, by + ga + drop, bw - ga * 1.4, bh - ga - .4 * k - drop, br - ga * .7
    d, nx, ny = p.rrect(X, Y, W, Hh, R)
    up = np.clip(-ny, 0, 1)
    lit = nx * L[0] + ny * L[1]
    ws, wb = rgb(b["wall"][0]), rgb(b["wall"][1])
    dn = np.clip(ny, 0, 1)[..., None]
    if thick:                                        # flat, with a slightly lighter shoulder
        wallc = np.broadcast_to(ws * .22 + wb * .78, d.shape + (3,)) * (1 - .10 * np.abs(nx)[..., None] ** 2)
    else:
        wallc = ws * (1 - dn) + wb * dn
    wallc = wallc * (1 - up[..., None] ** 1.5) + rgb(b["top"]) * up[..., None] ** 1.5
    dim = .66 if pressed else 1.0
    deep = lambda c: c ** 1.25 * .80 if pressed else c   # keeps the hue when darker
    p.over(deep(wallc), p.cover(d))
    if pressed and thick:                            # the rim shades the sunken body
        p.over(b["gap"], np.exp(-(np.clip(d, 0, None) / (2.6 * k)) ** 1.5) * up * .55 * p.cover(d))
    p.over(b["gap"], np.exp(-(d / ((.6 if thick else 1.1) * k)) ** 2) * (.25 + .5 * dn[..., 0]) * p.cover(d))
    ins, tp, bt = 4.0 * k * jelly, (2.1 if not pressed else 1.4) * k * jelly, slab if not pressed else 3.4 * k * jelly
    if thick:
        ins, tp, bt = .60 * slab, 1.5 * k * jelly, slab - drop
    FX, FY, FW, FH, FR = X + ins, Y + tp, W - 2 * ins, Hh - tp - bt, R - ins * .85
    d, nx, ny = p.rrect(FX, FY, FW, FH, min(FR, FH / 2))
    lit = nx * L[0] + ny * L[1]
    t = np.clip((p.y - FY) / FH, 0, 1)
    face = ramp(t, b["face"])
    # A wide band of bounced light low in the body.
    band = np.exp(-((t - .80) / .13) ** 2) * step(d, 0, 9 * k)
    if hero:
        cx = (p.x - (x + w / 2)) / (w * .34)
        band = band * (.35 + .9 * np.exp(-cx ** 2))
    face = face + (rgb(b["glow"]) - face) * (band * .42)[..., None]
    face = deep(face)
    p.over(face, p.cover(d))
    # Where the face rolls into the dark wall: a thin light edge.
    low = np.clip(-lit * 1.1 + .15, 0, 1) * (p.cover(d) if thick else 1)   # a thick front stays flat
    p.add(np.clip(rgb(b["edge"]) * (dim + (.0 if pressed else .06)), 0, 1), np.exp(-((d - .45 * k) / (.60 * k)) ** 2) * low * .95)
    p.add(b["edge"], np.exp(-np.abs(d / (3.2 * k)) ** 1.5) * low * .22 * dim)
    # Specular strip hugging the top edge, brightest at the upper left.
    m = np.clip(-ny, 0, 1) ** 1.6
    left = np.clip(-nx, 0, 1)
    power = spec * (.38 if pressed else 1)
    hot = np.exp(-(np.abs(d - 1.7 * k) / (1.15 * k)) ** 3) * m
    p.add(b["spec"], hot * (.92 + .25 * left) * power)
    p.add(b["spec"], np.exp(-(np.clip(d - 2.4 * k, 0, None) / (3.6 * k)) ** 1.3) * step(d, 1.5 * k, 2.6 * k) * m * .40 * power)
    # Broad sheen on the upper left shoulder, small answer at the right.
    corner = np.clip(lit, 0, 1) ** 5 * left ** .8
    p.add(b["spec"], np.exp(-((d - 3.6 * k) / (2.5 * k)) ** 2) * corner * .85 * power)
    right = np.clip(nx, 0, 1) * np.clip(-ny, 0, 1)
    p.add(b["spec"], np.exp(-((d - 2.2 * k) / (1.1 * k)) ** 2) * (right * 2) ** 3 * .55 * power)
    p.add(b["edge"], np.exp(-((d - 1.0 * k) / (.8 * k)) ** 2) * np.clip(np.abs(nx) - .6, 0, 1) * 1.1 * dim)
    if hero:
        _hero(p, FX, FY, FW, FH, min(FR, FH / 2), b, d)
    return FX, FY, FW, FH


def _inset(p, x, y, w, h, r, b, k):
    """A sunken field: shaded under the top edge, lit along the bottom."""
    d, nx, ny = p.rrect(x, y, w, h, r)
    t = np.clip((p.y - y) / h, 0, 1)
    p.over(ramp(t, b["face"]), p.cover(d))
    lit = nx * -.42 + ny * -.91
    p.over(b["gap"], np.exp(-(np.clip(d, 0, None) / (2.6 * k)) ** 1.4) * np.clip(lit * .75 + .30, 0, 1) * p.cover(d) * .95)
    p.add(b["edge"], np.exp(-((d - .7 * k) / (.7 * k)) ** 2) * np.clip(-lit, 0, 1) * .8)


def _hero(p, x, y, w, h, r, b, d):
    """Extra shine for the largest button: a clean glint along the upper left cut."""
    c = r * CUT
    q = 2 ** -.5
    along, across = ((p.x - x) - (p.y - y)) * q, ((p.x - x) + (p.y - y) - c) * q
    half = c * q
    m = np.clip(1.3 - np.abs(across - 4.6) / (1.5 * np.clip(1 - (along / (half * .82)) ** 2, .02, 1) ** .5), 0, 1) * (np.abs(along) < half * .82)
    p.add("#FFFFFF", m * .9)


def glyph(p, sdf, fill=((0, "#FFFFFF"), (.55, "#FBF4E4"), (1, "#EAD9B6")), y0=0, y1=1, line=INK, lw=1.1, low="#B8935A", drop=1.0):
    """Cream lettering style of the mockup: soft slab with a warm underside."""
    d, nx, ny = p.field(sdf)
    b = np.maximum(sdf, ndi.shift(sdf, (drop * p.k, 0), order=1, mode="nearest"))
    p.over(line, p.cover(b + lw) * .92)
    p.over(low, p.cover(b))
    p.over(ramp(np.clip((p.y - y0) / (y1 - y0), 0, 1), fill), p.cover(d))
    p.add("#FFFFFF", np.exp(-((d - .5) / .45) ** 2) * np.clip(-ny, 0, 1) * .9)
    p.over(low, np.exp(-(d / .8) ** 2) * np.clip(ny, 0, 1) * p.cover(d) * .55)
