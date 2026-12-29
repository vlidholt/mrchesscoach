"""Stars, trophies, emblems and icons, modelled with the kit of the pieces.

    ../pieces/bl.sh objects.py 96 [name ...]     then objects_finish.py

Everything stands or hangs in the plane y = 0 and is seen from the front. Every
item is lit alike: key light from the upper left, a cool rim from the right.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "pieces"))
from shapes import *
HERE = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[sys.argv.index("--") + 1:]
SAMPLES, ONLY = int(args[0]) if args else 48, args[1:]
R, T = Matrix.Rotation, Matrix.Translation
rad = math.radians


# ------------------------------------------------------------- Materials
def mats(name):
    m = lambda n, c, **k: material(n, c, **k)
    if name == "gold":
        return [m("gold", "#E4B663", rough=.25, metal=1, coat=.2, emit=.07), m("gold_e", "#FFE9B4", rough=.2, metal=1, emit=.30)]
    if name == "deep":                                   # gold in the shade, for recesses
        return [m("deep", "#A8752A", rough=.35, metal=1, emit=.05), m("deep_e", "#F2CF7E", rough=.25, metal=1, emit=.2)]
    if name == "ivory":
        return ivory()
    if name == "ebony":
        return ebony()
    if name == "walnut":
        return [m("walnut", "#6E4130", rough=.4, coat=.3, vary=("#54301F", 4, .7)), m("walnut_e", "#C08A6A", rough=.35, coat=.3, emit=.06)]
    if name == "onyx":
        return [m("onyx", "#2B2520", rough=.32, coat=.5), m("onyx_e", "#8A7458", rough=.3, coat=.4, emit=.05)]
    if name == "bronze":
        return [m("bronze", "#7A5B3C", rough=.36, metal=.8), m("bronze_e", "#CBA878", rough=.3, metal=.8, emit=.08)]
    if name == "navy":
        return [m("navy", "#33497C", rough=.3, coat=.5, emit=.05), m("navy_e", "#9DB4E6", rough=.3, coat=.4, emit=.15)]
    if name == "red":
        return [m("red", "#B01F2E", rough=.28, coat=.6, emit=.10), m("red_e", "#F08A90", rough=.25, coat=.5, emit=.25)]
    if name == "green":
        return [m("green", "#22A768", rough=.26, coat=.6, emit=.12), m("green_e", "#A6F2C8", rough=.25, coat=.5, emit=.30)]
    if name == "amber":
        return [m("amber", "#F2A93C", rough=.26, coat=.6, emit=.30), m("amber_e", "#FFE9B4", rough=.25, coat=.4, emit=.5)]
    if name == "light":
        return [m("light", "#FFE9AE", rough=.3, coat=.5, emit=.55), m("light_e", "#FFFBEA", rough=.25, coat=.4, emit=.7)]
    if name == "shine":                                  # the bright star
        return [m("shine", "#F6C45C", rough=.20, metal=.55, coat=.7, emit=.22), m("shine_e", "#FFF3CE", rough=.2, metal=.3, emit=.55)]
    if name == "steel":
        return [m("steel", "#D9DEE8", rough=.26, metal=.9, emit=.16), m("steel_e", "#FFFFFF", rough=.2, metal=1, emit=.2)]
    raise KeyError(name)


def put(s, name, M=None, bevel=.012, angle=24):
    o = s.object(mats(name), name, bevel=bevel, angle=angle)
    if M is not None:
        o.matrix_world = M
    return o


def piece(kind, name, M=None, side=0):
    """A piece of the 2D set in one material."""
    o = build(kind, mats(name) + cut_shade("w" if name == "ivory" else "b"), True, .009)
    if name not in ("ivory", "ebony") and kind == "b":
        o.data.materials[2] = mats("deep")[0]
    if kind == "n":
        side += -14
    o.matrix_world = (M or Matrix()) @ R(rad(side), 4, "Z")
    return o


# ------------------------------------------------------------- Parts
def star_pts(r, inner=.50, n=5, cx=0, cz=0):
    return [(cx + (r if i % 2 == 0 else r * inner) * math.sin(PI * i / n), cz + (r if i % 2 == 0 else r * inner) * math.cos(PI * i / n)) for i in range(2 * n)][::-1]


def star(r, depth, inner=.50, cx=0, cz=0, edge=.03, y=0):
    """Ten planes that meet in one raised point."""
    s = Solid()
    p = star_pts(r, inner, cx=cx, cz=cz)
    n = len(p)
    v = [(x, y - edge, z) for x, z in p] + [(x, y + edge, z) for x, z in p] + [(cx, y - depth, cz), (cx, y + edge, cz)]
    f = [(i, (i + 1) % n, 2 * n) for i in range(n)] + [((i + 1) % n + n, i + n, 2 * n + 1) for i in range(n)]
    f += [(i + n, (i + 1) % n + n, (i + 1) % n, i) for i in range(n)]
    s._faces([Vector(q) for q in v], f, 0)
    return s


def frame(outer, inner, y0, y1, lip=.0):
    """A ring between two outlines with the same number of points."""
    s = Solid()
    n = len(outer)
    v = [(x, y0 + lip, z) for x, z in outer] + [(x, y0, z) for x, z in [((a[0] * .55 + b[0] * .45), (a[1] * .55 + b[1] * .45)) for a, b in zip(outer, inner)]]
    v += [(x, y0 + lip * 1.4, z) for x, z in inner] + [(x, y1, z) for x, z in inner] + [(x, y1, z) for x, z in outer]
    f = []
    for k in range(5):
        a, b = k * n, ((k + 1) % 5) * n
        f += [(a + i, a + (i + 1) % n, b + (i + 1) % n, b + i) for i in range(n)]
    s._faces([Vector(p) for p in v], f, 0)
    return s


def gem(r, h, at, n=8):
    """A cut stone seen from the front: table, crown, girdle."""
    s = Solid()
    s.lathe([(0, 0), (r, h * .15), (r, h * .3), (r * .62, h, True)], n=n)
    return s, T(at) @ R(PI / 2, 4, "X")


def octagon(r, cx=0, cz=0, n=8):
    return [(cx + r * math.cos(PI / n + 2 * PI * i / n), cz + r * math.sin(PI / n + 2 * PI * i / n)) for i in range(n)]


def plinth(steps):
    """[(radius, height, material)] from the ground; returns the height reached."""
    z = 0
    for r, h, m in steps:
        c = min(.035, h * .3)
        put(Solid().lathe([(r - c * .4, z), (r, z + c * .6), (r, z + h - c), (r - c, z + h)]), m, bevel=.010)
        z += h
    return z


def laurel(z0, r, n, name="gold", size=.15):
    """Two branches rising on both sides, their leaves in pairs."""
    for side in (-1, 1):
        for i in range(n):
            t = i / (n - 1)
            ang = rad(-78 + 122 * t)
            x, z = side * r * math.cos(ang), z0 + r * math.sin(ang)
            L = size * (1.05 - .25 * t)
            for k in (-1, 1):
                s = Solid()
                s.sculpt([(0, 0, .012), (L * .34, L * .45, .010), (0, L * 1.25, .008), (-L * .34, L * .45, .010)], [(0, L * .5, .034)], .01)
                put(s, name, T((x, .03 * k, z)) @ R(-side * ang + side * k * .55, 4, "Y"), bevel=.006)


# ------------------------------------------------------------- Items
def star_on():
    put(frame(star_pts(1.0), star_pts(.76), -.16, .1, .05), "gold", bevel=.018)
    put(star(.80, .20), "shine", T((0, .02, 0)), bevel=.014)


def star_off():
    put(frame(star_pts(1.0), star_pts(.76), -.16, .1, .05), "bronze", bevel=.018)
    put(star(.80, .06, edge=.02), "onyx", T((0, .06, 0)), bevel=.012)


def check():
    s = Solid()
    w = .20
    pts = [(-.62, .06), (-.42, .26), (-.14, -.02), (.50, .62), (.70, .42), (-.14, -.42)]
    s.sculpt([(*p, .06) for p in reversed(pts)], [(-.42, .06, .17), (-.14, -.22, .19), (.50, .42, .17)], .06)
    put(s, "green", bevel=.022)


def gear():
    out, n = [], 8
    for i in range(n):
        a = 2 * PI * i / n
        for da, r in ((-.24, .74), (-.17, 1.0), (.17, 1.0), (.24, .74)):
            out.append((r * math.sin(a + da), r * math.cos(a + da)))
    out = out[::-1]
    inner = [(.36 * math.sin(math.atan2(*p)), .36 * math.cos(math.atan2(*p))) for p in out]
    put(frame(out, inner, -.18, .12, .05), "ivory", bevel=.02)
    put(frame(octagon(.40, n=16), octagon(.29, n=16), -.24, .1, .03), "gold", bevel=.012)


def badge_lock():
    put(frame(octagon(1.0), octagon(.82), -.12, .1, .05), "gold", bevel=.02)
    put(Solid().prism(octagon(.86), .02, .1), "onyx", bevel=.01)
    s = Solid()
    s.sculpt([(x, z, .10) for x, z in [(-.40, -.50), (.40, -.50), (.46, -.42), (.46, .02), (.38, .10), (-.38, .10), (-.46, .02), (-.46, -.42)]], [(-.30, -.34, .17), (.30, -.34, .17), (.30, -.06, .17), (-.30, -.06, .17)], .1)
    put(s, "gold", T((0, -.10, 0)), bevel=.018)
    arc = lambda r: [(r, .06)] + [(r * math.cos(rad(a)), .28 + r * math.sin(rad(a))) for a in (0, 36, 72, 108, 144, 180)] + [(-r, .06)]
    o, i = arc(.32), arc(.19)
    put(Solid().prism(o + i[::-1], -.15, -.02), "steel", bevel=.03)
    put(Solid().prism([(-.035, -.32), (.035, -.32), (.025, -.20), (.075, -.15), (.045, -.09), (-.045, -.09), (-.075, -.15), (-.025, -.20)], -.32, -.2), "onyx", bevel=0)


def coach_ring():
    put(frame(octagon(1.0, n=24), octagon(.865, n=24), -.10, .06, .055), "gold", bevel=.012, angle=8)
    put(frame(octagon(.875, n=24), octagon(.84, n=24), -.03, .06, .0), "deep", bevel=.004, angle=8)


def flame():
    s = Solid()
    o = [(0, -.80), (.42, -.66), (.66, -.28), (.62, .12), (.47, .42), (.36, .12), (.27, .42), (.16, .72), (.0, 1.08), (-.12, .72), (-.36, .38), (-.44, .52), (-.60, .14), (-.66, -.28), (-.42, -.66)]
    s.sculpt([(*p, .05) for p in o], [(.0, .30, .27), (.36, -.24, .24), (-.36, -.24, .24), (0, -.38, .30), (.10, .62, .16), (-.47, .22, .12), (.48, .16, .12)], .05)
    put(s, "red", bevel=.016)
    s = Solid()
    o = [(0, -.72), (.30, -.60), (.44, -.28), (.34, .06), (.17, .30), (.04, .62), (-.10, .30), (-.32, .06), (-.44, -.28), (-.30, -.60)]
    s.sculpt([(*p, .05) for p in o], [(0, .06, .20), (.22, -.26, .18), (-.22, -.26, .18), (0, -.34, .22)], .05)
    put(s, "amber", T((0, -.20, 0)), bevel=.014)
    s = Solid()
    o = [(0, -.64), (.18, -.52), (.23, -.30), (.12, -.06), (.0, .18), (-.12, -.06), (-.23, -.30), (-.18, -.52)]
    s.sculpt([(*p, .04) for p in o], [(0, -.30, .13)], .04)
    put(s, "light", T((0, -.34, 0)), bevel=.010)


def trophy(n):
    G = "gold"
    if n == 1:
        z = plinth([(.44, .16, "walnut")])
        piece("p", G, T((0, 0, z)))
    elif n == 2:
        z = plinth([(.52, .11, "walnut"), (.45, .12, "walnut")])
        piece("n", G, T((0, 0, z)))
    elif n == 3:
        z = plinth([(.50, .10, "walnut"), (.43, .035, G), (.40, .18, "walnut")])
        piece("b", G, T((0, 0, z)) @ Matrix.Scale(1.05, 4))
    elif n == 4:
        z = plinth([(.58, .10, "walnut"), (.50, .035, G), (.47, .20, "walnut"), (.51, .04, G)])
        piece("r", G, T((0, 0, z)) @ Matrix.Scale(1.08, 4))
    elif n == 5:
        z = plinth([(.60, .09, "onyx"), (.52, .035, G), (.48, .25, "onyx"), (.52, .045, G)])
        put(*[gem(.085, .07, (0, -.445, .25))[0], "red"], gem(.085, .07, (0, -.445, .25))[1], bevel=.006)
        piece("q", G, T((0, 0, z)) @ Matrix.Scale(1.12, 4))
    elif n == 6:
        z = plinth([(.64, .09, "onyx"), (.56, .04, G), (.50, .34, "onyx"), (.56, .05, G), (.47, .05, "onyx")])
        for x in (-.26, 0, .26):
            s, M = gem(.075 if x else .095, .07, (x, -.465 if not x else -.40, .30))
            put(s, "red", M, bevel=.006)
        piece("k", G, T((0, 0, z)) @ Matrix.Scale(1.15, 4))
    elif n == 7:
        z = plinth([(.66, .09, "navy"), (.58, .04, G), (.51, .32, "navy"), (.58, .05, G), (.47, .05, "navy")])
        put(star(.13, .05, cz=.29, y=-.50), G, bevel=.006)
        piece("k", G, T((0, 0, z)) @ Matrix.Scale(1.10, 4))
        laurel(z + .62, .70, 8, size=.23)
    else:
        z = plinth([(.74, .09, "navy"), (.66, .04, G), (.58, .13, "navy"), (.62, .04, G), (.50, .30, "navy"), (.57, .05, G), (.47, .05, "navy")])
        put(star(.13, .05, cz=.47, y=-.49), G, bevel=.006)
        for x in (-.36, .36):
            s, M = gem(.06, .06, (x, -.50, .195))
            put(s, "red", M, bevel=.005)
        piece("k", G, T((0, 0, z)) @ Matrix.Scale(1.18, 4))
        for a, r in ((-68, .125), (-37, .16), (0, .21), (37, .16), (68, .125)):     # an arch of stars
            x, h = .84 * math.sin(rad(a)), z + .56 + .98 * math.cos(rad(a))
            put(star(r, r * .42, edge=.02), "shine", T((x, .05, h)) @ R(rad(a) * .6, 4, "Y"), bevel=.007)


def mate(n):
    """The beaten king on a round of the board, a gold stone for every move."""
    put(Solid().lathe([(1.02, -.24), (1.06, -.20), (1.06, -.12), (1.02, -.08)]), "gold", bevel=.02)
    put(Solid().lathe([(.96, -.09), (.96, -.03), (.90, 0)]), "walnut", bevel=.02)
    piece("k", "ivory", T((-.60, -.08, .335)) @ R(rad(84), 4, "Y") @ R(rad(16), 4, "Z") @ Matrix.Scale(1.34, 4))
    for i in range(n):
        u = i - (n - 1) / 2
        s, M = gem(.245, .19, (u * .56, -.1, 1.37 - .075 * u * u))
        put(s, "shine", M, bevel=.012)


def bow(at, s, name="red"):
    wing = [(.10, -.12), (.42, -.30), (.84, -.38), (.96, -.24), (.96, .24), (.84, .38), (.42, .30), (.10, .12)]
    for f in (1, -1):
        p = [(x * f, z) for x, z in wing]
        q = Solid()
        q.sculpt([(*v, .07) for v in (p if f > 0 else p[::-1])], [(f * .62, 0, .17), (f * .30, 0, .10), (f * .80, .14, .20), (f * .80, -.14, .20)], .07)
        put(q, name, T(at) @ Matrix.Scale(s, 4), bevel=.016)
    k = Solid()
    k.sculpt([(*v, .12) for v in [(-.12, -.22), (.12, -.22), (.18, -.14), (.18, .14), (.12, .22), (-.12, .22), (-.18, .14), (-.18, -.14)]], [(-.06, .0, .23), (.06, 0, .23)], .1)
    put(k, name, T(at) @ Matrix.Scale(s, 4), bevel=.016)


def daily():
    page = [(-.78, -.80), (.78, -.80), (.86, -.72), (.86, .62), (.78, .70), (-.78, .70), (-.86, .62), (-.86, -.72)]
    put(Solid().prism([(x * 1.03, z - .06) for x, z in page], .02, .2), "walnut", bevel=.02)
    put(Solid().prism(page, -.10, .1), "ivory", bevel=.03)
    put(Solid().prism([(-.86, .30), (.86, .30), (.86, .62), (.78, .70), (-.78, .70), (-.86, .62)], -.17, .1), "red", bevel=.03)
    for x in (-.42, .42):
        put(Solid().box((x, -.16, .72), (.15, .14, .40)), "gold", bevel=.03)
    put(star(.46, .16, cz=-.24, y=-.12, edge=.05), "shine", bevel=.014)


def tactics():
    for f in (1, -1):
        M = T((0, .1 * f, 0)) @ R(rad(42) * f, 4, "Y")
        b = Solid()
        b.sculpt([(*p, .025) for p in [(-.13, -.50), (.13, -.50), (.13, .86), (0, 1.12), (-.13, .86)]], [(0, -.48, .075), (0, .86, .075)], .025)
        put(b, "steel", M, bevel=.010)
        put(Solid().prism([(-.40, -.60), (.40, -.60), (.46, -.50), (.40, -.44), (-.40, -.44), (-.46, -.50)], -.12, .12), "gold", M, bevel=.02)
        put(Solid().box((0, 0, -.76), (.16, .16, .34)), "walnut", M, bevel=.03)
        s, G = gem(.14, .12, (0, -.02, -1.0))
        put(s, "red", M @ G, bevel=.008)
        put(Solid().box((0, .04, -1.0), (.22, .10, .22), rot=R(PI / 4, 4, "Y")), "gold", M, bevel=.02)


def mistakes():
    piece("p", "ivory", T((0, 0, -.62)) @ Matrix.Scale(1.38, 4))
    n, a0, a1 = 9, rad(52), rad(52 + 262)
    P = lambda a, r: (r * math.cos(a), r * math.sin(a))
    A = [a0 + (a1 - a0) * i / n for i in range(n + 1)]
    for i in range(n):
        s = Solid()
        s.sculpt([(*p, .06) for p in [P(A[i], .80), P(A[i], 1.02), P(A[i + 1], 1.02), P(A[i + 1], .80)]], [(*P((A[i] + A[i + 1]) / 2, .91), .12)], .06)
        put(s, "gold", T((0, .0, 0)), bevel=.012)
    t = Vector(P(a0, .91))
    d, e = Vector((math.sin(a0), -math.cos(a0))), Vector((math.cos(a0), math.sin(a0)))
    s = Solid()
    pts = [t - e * .34, t + d * .52, t + e * .34]
    if (pts[1] - pts[0]).cross(pts[2] - pts[0]) < 0:
        pts = pts[::-1]
    s.sculpt([(*p, .06) for p in pts], [(*(t + d * .16), .17)], .06)
    put(s, "gold", bevel=.014)


def play_coach():
    piece("k", "ivory", T((0, 0, -.98)) @ Matrix.Scale(1.95, 4))
    bow((0, -.62, -.36), .60)


def play_friend():
    piece("n", "ebony", T((.44, .30, -.70)) @ Matrix.Scale(1.62, 4) @ R(rad(28) , 4, "Z") @ Matrix.Scale(-1, 4, (1, 0, 0)))
    piece("n", "ivory", T((-.42, -.30, -.80)) @ Matrix.Scale(1.62, 4) @ R(rad(0), 4, "Z"))


def quick_match():
    s = Solid()
    o = [(.24, 1.05), (-.58, -.10), (-.10, -.10), (-.30, -1.05), (.60, .22), (.10, .22), (.52, 1.05)]
    s.sculpt([(*p, .07) for p in o], [(-.12, .06, .20), (.12, .06, .20), (.20, .62, .17), (-.08, -.42, .15)], .07)
    put(s, "shine", bevel=.022)


def learn():
    for f in (1, -1):
        M = R(rad(9) * f, 4, "Z")
        L = lambda p: [(f * x, z) for x, z in (p if f > 0 else p[::-1])]
        put(Solid().prism(L([(0, -.72), (1.06, -.58), (1.06, .70), (0, .56)]), .10, .20), "walnut", bevel=.02)
        s = Solid()
        s.sculpt([(*p, d) for p, d in zip(L([(0, -.62), (.40, -.50), (.97, -.50), (.97, .72), (.40, .72), (0, .60)]), ((.03, .16, .06, .06, .16, .03) if f > 0 else (.03, .16, .06, .06, .16, .03)[::-1]))], [], .1)
        put(s, "ivory", bevel=.014, angle=10)
    k = Solid().prism([(.50, .10), (.62, .20), (.74, .10), (.74, .84), (.50, .84)], -.22, -.10)
    put(k, "red", bevel=.012)
    piece("p", "ebony", T((-.50, -.22, -.30)) @ Matrix.Scale(.86, 4))


def progress():
    for x, h, m in ((-.66, .62, "walnut"), (0, 1.02, "navy"), (.66, 1.44, "green")):
        put(Solid().box((x, 0, -.90 + h / 2), (.50, .42, h)), m, bevel=.035)
    put(Solid().box((0, 0, -.97), (2.12, .60, .14)), "gold", bevel=.03)
    put(star(.34, .14, cz=.92, edge=.04), "shine", T((.66, -.05, 0)), bevel=.012)


# name: (function, centre z, span, pitch in degrees)
ITEMS = {
    "star_on": (star_on, 0, 2.3, 0), "star_off": (star_off, 0, 2.3, 0), "check": (check, .1, 1.9, 0), "gear": (gear, 0, 2.3, 0),
    "badge_lock": (badge_lock, 0, 2.3, 0), "coach_ring": (coach_ring, 0, 2.15, 0), "flame": (flame, .14, 2.2, 0),
    "daily": (daily, 0, 2.3, 8), "tactics": (tactics, 0, 2.5, 0), "mistakes": (mistakes, 0, 2.5, 6), "play_coach": (play_coach, 0, 2.5, 9),
    "play_friend": (play_friend, .05, 2.7, 9), "quick_match": (quick_match, 0, 2.4, 0), "learn": (learn, 0, 2.6, 14), "progress": (progress, .05, 2.8, 10),
}
TALL = (1.30, 1.45, 1.50, 1.55, 1.75, 2.05, 2.35, 2.75)
ITEMS.update({f"trophy_{i}": (lambda i=i: trophy(i), TALL[i - 1] / 2 - .12, TALL[i - 1], 9) for i in range(1, 9)})
ITEMS.update({f"mate_{i}": (lambda i=i: mate(i), .55, 2.4, 16) for i in range(1, 5)})

if __name__ == "__main__":
    for name, (make, cz, span, pitch) in ITEMS.items():
        if ONLY and not any(name == o or (o.endswith("*") and name.startswith(o[:-1])) for o in ONLY):
            continue
        reset(SAMPLES)
        world(1.05)
        area((0, -5, 1.2), (0, 0, .2), 3.0, 90, "#FFF4E4")
        area((-3.4, -4.0, 4.6), (0, 0, .2), 2.4, 330, "#FFF0D8")
        area((4.0, .2, 2.0), (0, 0, .2), 1.8, 170, "#A9C4FF")
        make()
        d = Vector((0, -math.cos(rad(pitch)), math.sin(rad(pitch))))
        camera(Vector((0, 0, cz)) + d * 12, Vector((0, 0, cz)), ortho=span)
        shoot(os.path.join(HERE, "work", f"obj_{name}.png"), 1024, 1024)
