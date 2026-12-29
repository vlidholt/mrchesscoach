"""Mr. Chess Coach: a low-poly man made of numbers.

  blender -b -P coach.py -- workdir still [mood...] [size=640]   one picture each
  blender -b -P coach.py -- workdir film [clip...] [step=1]      frames for the game

A mood is a pose (NEUTRAL and MOODS). Any two poses mix, which is how he moves
from one to the next: the eyes and brows go first, then the head, then the body."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import *

SKIN, SKIN_D, SKIN_L, SKIN_S = "#EDA675", "#BF6A42", "#F4B788", "#D98B5C"  # front, deep, light, side
HAIR, HAIR_L, HAIR_D = "#293250", "#46506F", "#171E38"
BEARD = "#3A4562"
SUIT, SUIT_L, SUIT_D = "#1A2648", "#223056", "#0F1730"
SHIRT, TIE = "#F3EDE2", "#B01E2C"
FRAME = "#10162C"
BROW = "#1D2440"

NEUTRAL = dict(
    turn=33.0, nod=0.0, tilt=0.0, hx=0.0, hy=0.0,                 # the head
    bturn=22.0, lean=0.0, by=0.0, breath=0.0, shrug=0.0,         # the body
    up_l=.32, up_r=.32, low_l=-.62, low_r=-.62, bend=.0,          # the lids: heights at their middle
    look_x=.18, look_y=-.02, pupil=1.0,
    brow_l=0.0, brow_r=0.0, btilt_l=0.0, btilt_r=0.0, barch=0.0,  # height, inner end up, bow
    mw=1.0, smile=.34, smirk=.07, open=0.0, round_=0.0, teeth=1.0, tongue=0.0, press=0.0,
    jaw=0.0, cheek=0.0,
    hand=0.0)


def head_matrix(p):
    return about((0, -330, -40), Matrix.Translation((p["hx"], p["hy"], 0)) @ rot(p["turn"], p["nod"], p["tilt"])) @ Matrix.Diagonal((1.05, 1, 1, 1))


def body_matrix(p):
    return Matrix.Translation((0, p["by"], 0)) @ about((0, -900, -60), rot(p["bturn"], p["lean"] * .5, p["lean"]))


def mirror(v):
    return [(-x, y, z) for x, y, z in v]


# ------------------------------------------------------------------ Skull and face

def face_points(p):
    """The right half (x >= 0) of the face, named."""
    j, c = p["jaw"] * 46, p["cheek"] * 10
    d = dict(
        c0=(0, 235, 128), c1=(0, 150, 178), c2=(0, 78, 192), c3=(0, 18, 176),
        c4=(0, -120, 188), c5=(0, -160, 196), c6=(0, -205 - j * .5, 192), c7=(0, -262 - j, 196), c8=(0, -345 - j, 176), c9=(0, -352 - j * .9, 80), c10=(0, -320, -30),
        i1=(62, 84, 184), i2=(52, 6, 158), i3=(50, -108 + c * .5, 176),
        f1=(112, 232, 92), f2=(138, 146, 138), b1=(150, 78, 146), e1=(152, 0, 128),
        k1=(150, -66 + c, 142 + c * .6), k2=(92, -88 + c, 172 + c * .5), m1=(84, -168 - j * .3, 170 + c * .3), j1=(108, -240 - j * .8, 142), h1=(62, -262 - j, 184), h2=(66, -338 - j, 158),
        t1=(180, 205, 0), t2=(192, 74, 40), s1=(194, -50, 26), s2=(176, -190 - j * .3, 6), s3=(150, -268 - j * .7, 10), s4=(104, -330 - j * .8, 60),
        r1=(182, 200, -130), r2=(190, 0, -120), r3=(150, -170, -110), r4=(105, -270, -90))
    return d


FACE = [("c0", "c1", "f2", "f1"), ("c1", "c2", "i1", "f2"), ("i1", "b1", "f2"), ("c2", "c3", "i2", "i1"), ("i1", "i2", "e1", "b1"),
        ("c3", "c4", "i3", "i2"), ("i2", "i3", "k2"), ("i2", "k2", "e1"), ("k2", "k1", "e1"),
        ("c4", "c5", "m1", "i3"), ("i3", "m1", "k2"), ("k2", "m1", "k1"), ("c5", "c6", "m1"), ("c6", "h1", "m1"), ("c6", "c7", "h1"), ("m1", "h1", "j1"), ("m1", "j1", "k1"),
        ("c7", "c8", "h2", "h1"), ("h1", "h2", "j1"), ("c8", "c9", "s4", "h2"), ("h2", "s4", "j1"), ("c9", "c10", "r4", "s4"),
        ("f1", "f2", "t2", "t1"), ("f2", "b1", "t2"), ("b1", "e1", "t2"), ("e1", "s1", "t2"), ("e1", "k1", "s1"), ("k1", "s2", "s1"), ("k1", "j1", "s2"), ("j1", "s3", "s2"), ("j1", "s4", "s3"),
        ("t1", "t2", "r1"), ("t2", "r2", "r1"), ("t2", "s1", "r2"), ("s1", "s2", "r3", "r2"), ("s2", "s3", "r4", "r3"), ("s3", "s4", "r4")]
FACE_TONE = {("c1", "c2", "i1", "f2"): SKIN_L, ("c0", "c1", "f2", "f1"): SKIN_L}
# The planes that turn away to the side are a shade deeper: the face has a front and a side.
FACE_TONE.update({q: SKIN_S for q in FACE if {"t1", "t2", "s1", "s2", "s3", "s4"} & set(q)})


def full(points, polys):
    names = list(points)
    v, at = [], {}
    for n in names:
        at[n] = len(v); v.append(points[n])
        if abs(points[n][0]) > 1e-6:
            at["-" + n] = len(v); v.append((-points[n][0],) + tuple(points[n][1:]))
        else:
            at["-" + n] = at[n]
    fs = []
    for q in polys:
        fs.append([at[n] for n in q])
        fs.append([at["-" + n] for n in reversed(q)])
    return v, fs


def on_faces(v, fs):
    t = BVHTree.FromPolygons([Vector(q) for q in v], fs)

    def z(x, y, out=0.0):
        h = t.ray_cast(Vector((x, y, 1000)), Vector((0, 0, -1)))
        return (h[0].z if h[0] else 100.0) + out
    return z


def head(p, M):
    skin = mat("skin", .46, coat=.10, sss=.22, spec=.35, ao=.45, dark="#7A2A1E")
    v, fs = full(face_points(p), FACE)
    cols = [FACE_TONE.get(q) for q in FACE for _ in (0, 1)]
    faces(v, fs, skin, SKIN, M, bevel=2.4, vary=.035, seed=4, name="face", colours=cols)
    z = on_faces(v, fs)
    # The nose: a narrow ridge, two flanks and a darker underside.
    nose = [(-15, 52, 182), (15, 52, 182), (-20, 0, 202), (20, 0, 202), (-26, -80, 262), (26, -80, 262), (-18, -107, 254), (18, -107, 254),
            (-46, -104, 206), (46, -104, 206), (-40, -122, 190), (40, -122, 190), (0, -124, 206), (-40, 10, 158), (40, 10, 158), (-42, -90, 180), (42, -90, 180)]
    faces(nose, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 12), (6, 12, 8), (7, 9, 12), (8, 12, 10), (9, 11, 12), (4, 6, 8), (5, 9, 7),
                 (0, 2, 13), (1, 14, 3), (2, 4, 8, 13), (3, 14, 9, 5), (13, 8, 15), (14, 16, 9), (8, 10, 15), (9, 16, 11)],
          skin, SKIN, M, bevel=2.6, vary=.02, seed=2, name="nose",
          colours=[SKIN_L, SKIN_L, SKIN_L, SKIN_D, SKIN_D, SKIN_D, SKIN_D, SKIN_D] + [None] * 10)
    # Ears.
    for s in (-1, 1):
        e = [(190, 6, -4), (222, 22, -32), (252, -6, -60), (250, -74, -64), (222, -146, -40), (190, -142, -6), (184, -60, 8)]
        back = [(178, 0, -40), (190, 10, -70), (212, -14, -92), (210, -76, -92), (190, -134, -66), (170, -124, -40)]
        pts = [(s * x, y, zz) for x, y, zz in e + back]
        hull(pts, skin, SKIN, M, bevel=3, vary=.02, seed=6, name="ear")
        inner = [(202, -22, -4), (220, -6, -24), (238, -26, -44), (230, -62, -42), (216, -70, -22), (221, -106, -30), (204, -108, -10), (198, -64, 1)]
        q = [(s * (x - 1), y, zz + 4) for x, y, zz in inner]
        faces(q, [list(range(8)) if s > 0 else list(range(7, -1, -1))], skin, SKIN_D, M, bevel=0, name="ear_in")
    neck(p, M)
    return z


def neck(p, M):
    pass


def eyes(p, M, z):
    white = mat("white", .12, coat=.8, spec=.5, ao=.12, dark="#4A4A78", emit=.22)
    skin = mat("lid", .5, sss=.18, spec=.3, ao=.4, dark="#7A2A1E")
    dark = mat("lash", .45, spec=.4, ao=0)
    shine = mat("shine", .5, emit=1.6, ao=0)
    for s, up, low in ((-1, p["up_l"], p["low_l"]), (1, p["up_r"], p["low_r"])):
        R = np.array((61, 54, 40))
        c = np.array((s * 97, -8, 130))
        turn = np.array(Matrix.Rotation(math.radians(s * 9), 3, "Y"))
        put = lambda q: (q * R) @ turn.T + c
        rr, a = np.meshgrid(np.sin(np.linspace(.0005, PI / 2, 60)), np.linspace(0, 2 * PI, 96, endpoint=False), indexing="ij")
        x, y = rr * np.cos(a), rr * np.sin(a)
        lx, ly = p["look_x"], p["look_y"]
        d = np.hypot((x - lx) * 1.16, y - ly)
        I, Q = .53, .335 * p["pupil"]
        up_ = smooth(.45, -.45, y - ly)[..., None]
        col = np.ones(x.shape + (3,)) * np.array(rgb("#F8F4EE"))
        iris = np.array(rgb("#16234E")) * (1 - up_) + np.array(rgb("#4A6EB4")) * up_
        lay = lambda A, B, t: A * (1 - t[..., None]) + B * t[..., None]
        col = lay(col, iris, smooth(I + .02, I - .02, d))
        col = lay(col, np.array(rgb("#0E1530")), smooth(I - .10, I - .02, d) * smooth(I + .02, I - .01, d) * .95)
        col = lay(col, np.array(rgb("#080B18")), smooth(Q + .025, Q - .025, d))
        edge = up * (1 - .75 * np.abs(x) ** 2.4)
        col = lay(col, np.array(rgb("#5A5A80")), .55 * smooth(edge - .34, edge + .02, y))
        sheet(put(np.stack([x, y, np.sqrt(np.maximum(0, 1 - rr * rr))], -1)), white, col, M, True, "eye", flat=False)
        gap = up - low
        lit = float(smooth(.22, .62, gap))
        if lit > .05:
            for px, py, q in ((lx - .17, ly + .20, .125), (lx + .20, ly - .20, .055)):
                q *= lit
                py = min(py, up * (1 - .75 * abs(px) ** 2.4) - q * 1.25)
                u, w = np.meshgrid(np.linspace(0.01, 1, 5), np.linspace(0, 2 * PI, 20, endpoint=False), indexing="ij")
                hx, hy = px + q * u * np.cos(w), py + q * 1.15 * u * np.sin(w)
                sheet(put(np.stack([hx, hy, np.sqrt(np.maximum(0, 1 - hx * hx - hy * hy)) + .05], -1)), shine, "#FFFFFF", M, True, "shine")
        # The lids: sheets that slide over the ball.
        X = np.array((-.985, -.82, -.55, -.22, .15, .5, .8, .985))
        rho = np.sqrt(1 - X * X)
        inn = -s * X                                   # 1 at the nose
        for e, side, tone in ((up, 1, SKIN), (low, -1, SKIN)):
            mid = -.08 - .10 * inn
            if side > 0:
                line = mid + (e - mid) * (1 - np.abs(X) ** 2.6) + p["bend"] * inn * .2
            else:
                line = mid + (e - mid) * (1 - np.abs(X) ** 2.2)
            ph = np.arcsin(np.clip(line / np.maximum(rho, .2), -1, 1))
            t = np.linspace(0, 1, 5)[:, None]
            g = ph + (side * PI * .62 - ph) * t
            k = 1.05 + .05 * (1 - t)
            L = np.stack([np.broadcast_to(X, g.shape) * k * 1.03, rho * np.sin(g) * k, rho * np.cos(g) * k], -1)
            c0 = np.array(rgb(SKIN)) * (.93 if side > 0 else 1.0)
            sheet(put(L), skin, c0, M, name="lid")
            Lx = np.linspace(-.99, .99, 26)
            Ly = np.interp(Lx, X, line)
            shut = float(smooth(.5, .15, gap))
            if side > 0 or shut > .05:
                rh = np.sqrt(np.maximum(.02, 1 - Lx * Lx))
                pz = np.sqrt(np.maximum(.01, 1 - Lx ** 2 - Ly ** 2))
                P = put(np.stack([Lx * 1.08, Ly * 1.09 + .02, pz * 1.13], -1))
                w = (6.8 + 2.4 * shut) * (1 if side > 0 else shut) * (.40 + .65 * np.sin(np.linspace(0, PI, 26)) ** .5) * (.85 + .25 * np.linspace(1, 0, 26) if s < 0 else .85 + .25 * np.linspace(0, 1, 26))
                tube(P, w, dark, "#141A34", M, 6, name="lash")


def brows(p, M, z):
    m = mat("brow", .6, spec=.3, ao=.2)
    for s, y, t in ((-1, p["brow_l"], p["btilt_l"]), (1, p["brow_r"], p["btilt_r"])):
        a = math.radians(t)
        # From the nose outwards: thick, then tapering.
        up = [(-56, 17), (-18, 22), (34, 18), (74, -14)]
        lo = [(70, -21), (30, -9), (-18, -14), (-60, -18)]
        def at(u, v):
            v = v + p["barch"] * 12 * (1 - (u / 55) ** 2)
            u, v = u * math.cos(a) + v * math.sin(a), v * math.cos(a) - u * math.sin(a)
            return s * (100 + u), 80 + y + v
        ring = [at(*q) for q in up + lo]
        f = [(x, yy, z(np.clip(x, -148, 148), min(yy, 140), 21)) for x, yy in ring]
        b = [(x, yy, zz - 30) for x, yy, zz in f]
        n = len(f)
        polys = [(0, 7, 6, 1), (1, 6, 5, 2), (2, 5, 4, 3)] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        if s > 0:
            polys = [tuple(reversed(q)) for q in polys]
        faces(f + b, [tuple(reversed(q)) for q in polys] , m, BROW, M, bevel=2.4, vary=.10, seed=8, name="brow")


def mouth(p, M, z):
    lip = mat("lip", .42, sss=.15, spec=.4, ao=.2, dark="#5A1420")
    ins = mat("inside", .6, spec=.2, ao=0)
    teeth = mat("teeth", .2, coat=.6, spec=.5, ao=.25, dark="#5A4A60")
    n = 13
    t = np.linspace(-1, 1, n)
    w = 62 * p["mw"] * (1 - .35 * p["round_"])
    x = 4 + w * t
    y0 = -172 - p["jaw"] * 8
    line = y0 + 34 * p["smile"] * (np.abs(t) ** 1.8 - .4) + 16 * p["smirk"] * t
    line = line + (1 - abs(p["round_"])) * 1.8 * (np.exp(-((np.abs(t) - .22) / .16) ** 2) - np.exp(-(t / .10) ** 2) * .6)
    o = 74 * p["open"]
    shape = np.maximum(0, 1 - np.abs(t) ** (2.4 + .8 * p["smile"]))
    if p["round_"] > .01:
        shape = shape * (1 - p["round_"]) + p["round_"] * np.sqrt(np.maximum(0, 1 - t * t))
    share = .10 + .30 * p["round_"]
    top, low = line + o * share * shape, line - o * (1 - share) * shape
    Z = lambda xs, ys, k: np.array([z(a, b, k) for a, b in zip(xs, ys)])
    # The surface bends at the middle, so take it smooth across.
    zt = np.maximum(Z(x, np.full(n, y0), 0), 160)
    P = lambda ys, k: np.stack([x, ys, zt + k], -1)
    if o > 2:
        rows = [P(top + (low - top) * k, 3.0) for k in np.linspace(0, 1, 6)]
        c = np.array([np.array(rgb("#3A0A14")) * (1 - k) + np.array(rgb("#7A1A24")) * k for k in np.linspace(0, 1, 6)])
        sheet(rows, ins, np.repeat(c[:, None], n, 1), M, name="inside")
        if p["teeth"] > .05:
            h = np.minimum(19 * p["teeth"], (top - low) * min(.96, .55 * p["teeth"]))
            sheet([P(top, 6.5), P(top - h, 7.5)], teeth, "#FBF6EA", M, name="teeth")
        clench = float(smooth(1.35, 1.7, p["teeth"]))
        if clench > .05:
            my = (top + low) / 2
            tube(P(my, 8.0), 1.7 * clench * np.sin(np.linspace(.12, PI - .12, n)), ins, "#A88C84", M, 5, name="clench")
        if p["tongue"] > .05:
            h = np.maximum(0, (top - low) * .42 * p["tongue"] * np.maximum(0, 1 - np.abs(t * 1.35) ** 3))
            sheet([P(low + h, 5.0), P(low + h * .4, 8), P(low, 5.0)], lip, "#D8505A", M, name="tongue")
    # Lips: a slim faceted band above, a fuller plane below.
    dk = "#9A3E2C"
    k = np.sin(np.linspace(0, PI, n)) ** .6
    r = (4.2 + 1.5 * p["press"]) * (.4 + .6 * k)
    if o > 2:
        ring = np.concatenate([P(top, 5), P(low, 5)[-2:0:-1]])
        tube(ring, np.concatenate([r, r[-2:0:-1]]), lip, "#B4573C", M, 6, True, name="lips")
    else:
        tube(P(line, 3), r, lip, dk, M, 6, name="lips")
    yb = low - 24 - 6 * p["open"]
    X = np.array((-30, -20, 20, 30)) * (1 - .2 * p["round_"]) + 4 + 14 * p["smirk"] * .3
    lo = float(np.interp(4, x, low))
    zz = lambda a, b: max(z(a, b), 150) + 2.6
    q = [(X[0], lo - 21), (0, lo - 21), (X[3], lo - 21), (X[2], lo - 36), (0, lo - 36), (X[1], lo - 36)]
    faces([(a, b, zz(a, b) + (1.5 if a == 0 else 0)) for a, b in q], [(0, 5, 4, 1), (1, 4, 3, 2)], lip, "#C06A44", M, bevel=0, name="underlip")


def beard(p, M):
    m = mat("beard", .62, spec=.35, sheen=.25, ao=.4, dark="#0B1024")
    j = p["jaw"] * 46
    # A band from the ear along the jaw to the chin.
    for s in (-1, 1):
        a = [(192, -70, -4), (196, -110, 0), (187, -196 - j * .3, 14), (160, -278 - j * .7, 20), (108, -346 - j * .85, 66)]  # outer lower edge
        b = [(188, -70, 52), (178, -112, 66), (166, -190 - j * .3, 74), (128, -254 - j * .8, 132), (66, -276 - j, 192)]      # inner upper edge
        c = [(200, -72, 26), (199, -116, 34), (190, -204 - j * .3, 48), (154, -280 - j * .75, 84), (84, -350 - j * .95, 162)]  # ridge between
        v = [(s * x, y, z) for q in zip(a, c, b) for x, y, z in q]
        f = []
        for i in range(4):
            k = i * 3
            f += [(k, k + 3, k + 4, k + 1), (k + 1, k + 4, k + 5), (k + 1, k + 5, k + 2)]
        f.append((0, 1, 2))
        if s > 0:
            f = [tuple(reversed(q)) for q in f]
        faces(v, [tuple(reversed(q)) for q in f], m, BEARD, M, bevel=2.6, vary=.14, seed=11 + s, name="band")
    # The goatee, with its point below the lip.
    g = [(0, -224 - j * .8, 208), (-22, -230 - j * .8, 205), (22, -230 - j * .8, 205), (-40, -272 - j, 206), (40, -272 - j, 206), (0, -286 - j, 228), (-74, -284 - j, 186), (74, -284 - j, 186),
         (-56, -350 - j, 196), (56, -350 - j, 196), (0, -368 - j, 206), (-88, -346 - j, 150), (88, -346 - j, 150), (0, -366 - j, 90), (-80, -350 - j, 90), (80, -350 - j, 90)]
    f = [(0, 1, 5), (0, 5, 2), (1, 3, 5), (2, 5, 4), (3, 8, 5), (4, 5, 9), (5, 8, 10), (5, 10, 9), (3, 6, 8), (4, 9, 7), (6, 11, 8), (7, 9, 12), (8, 11, 14, 13, 10), (9, 10, 13, 15, 12)]
    faces(g, f, m, BEARD, M, bevel=2.6, vary=.13, seed=15, name="goatee")
    # A shadow of a moustache.
    q = [(-40, -132, 196), (40, -132, 196), (24, -146, 204), (0, -154, 207), (-24, -146, 204)]
    faces([(x, y, z + 2) for x, y, z in q], [(0, 4, 3, 2, 1)], m, "#80747C", M, bevel=0, name="stubble")


# The hair as it was drawn: x and y in the reference picture and the depth.
HAIR_POINTS = dict(
    A=(238, 280, -30), B=(230, 470, -60), C=(306, 584, -30), D=(404, 655, -20), E=(396, 100, 50), F=(682, 26, 20), G=(806, 86, 0), H=(838, 158, 20), I=(790, 222, 62),
    J=(731, 180, 122), K=(636, 208, 204), L=(552, 184, 200), M=(516, 230, 186), N=(474, 230, 172), O=(464, 312, 166), P=(436, 380, 158),
    Q=(362, 276, 158), R=(420, 204, 178), S=(480, 122, 172), T=(576, 122, 204), U=(694, 108, 150), V=(766, 98, 78), W=(352, 424, 66), X=(262, 384, 0), Y=(322, 200, 70), Z=(330, 340, 120))
HAIR_FACES = [("E", "T", "F", HAIR_L), ("E", "S", "T", HAIR_L), ("S", "L", "T", HAIR), ("S", "M", "L", HAIR), ("R", "M", "S", HAIR), ("R", "N", "M", HAIR_D), ("E", "R", "S", HAIR), ("T", "U", "F", HAIR_L),
              ("T", "K", "U", HAIR), ("T", "L", "K", HAIR_D), ("U", "V", "G", "F", HAIR_L), ("U", "J", "V", HAIR), ("U", "K", "J", HAIR_D), ("V", "I", "H", HAIR_D), ("V", "H", "G", HAIR), ("V", "J", "I", HAIR_D),
              ("Y", "R", "E", HAIR), ("A", "Q", "Y", HAIR_L), ("Y", "Q", "R", HAIR), ("R", "Q", "O", "N", HAIR), ("Q", "P", "O", HAIR_L), ("Q", "Z", "P", HAIR), ("A", "X", "Q", HAIR), ("X", "Z", "Q", HAIR_L), ("Z", "W", "P", HAIR_D),
              ("X", "B", "Z", HAIR), ("B", "W", "Z", HAIR_L), ("B", "C", "W", HAIR), ("C", "D", "W", HAIR_D)]


def drawn(u, v, d):
    """From the reference picture to the space of the head."""
    x, y = u - 578, 408 - v
    k = .955
    q = head_matrix(NEUTRAL).inverted() @ Vector(((x + 20) * k - 20, y * (k if y > 0 else 1), d))
    return (q.x, q.y, q.z)


def hair(p, M):
    m = mat("hair", .55, coat=0, spec=.32, sheen=.08, ao=.45, dark="#070A1A")
    names = list(HAIR_POINTS)
    v = [drawn(*HAIR_POINTS[n]) for n in names]
    f = [[names.index(c) for c in q[:-1]] for q in HAIR_FACES]
    cols = [q[-1] for q in HAIR_FACES]
    # The rim folds inwards, so that the hair has a thickness.
    rim = [names.index(c) for c in "FGHIJKLMNOPWDCBXAYE"]
    n = len(v)
    for i in rim:
        q = np.array(v[i]); c = np.array((0, 110, -70))
        v.append(tuple(q + (c - q) * .30))
    for a in range(len(rim)):
        b = (a + 1) % len(rim)
        f.append([rim[a], rim[b], n + b, n + a]); cols.append(HAIR_D)
    faces(v, [list(reversed(q)) for q in f], m, HAIR, M, bevel=3.0, vary=.10, seed=3, name="hair", colours=cols)
    # What is behind it closes the head.
    hull([(-196, 180, 0), (190, 215, 60), (-196, 40, -70), (205, 60, -60), (200, 90, 10), (150, 262, 60), (-120, 262, 40), (-120, 290, -120), (120, 290, -140),
          (212, 150, -150), (-196, 0, -230), (190, -20, -250), (-120, 200, -290), (120, 200, -300), (-120, -60, -290), (120, -60, -300), (0, 90, -320), (190, -30, -110)], m, HAIR_D, M, 3, .1, 3, "cap")
    hull([(-160, -40, -120), (172, -20, -120), (-140, -150, -120), (150, -150, -130), (-150, -30, -240), (150, -30, -270), (-110, -170, -200), (120, -170, -220), (0, -190, -170)], m, HAIR_D, M, 3, .1, 5, "nape")
    # The sideburn on the far side, where the picture shows none.
    hull([(180, 215, 60), (196, 60, 40), (206, 100, -30), (196, 10, 30), (212, 160, -20), (204, 20, -20), (176, 230, 20)], m, HAIR, M, 3, .1, 7, "far")
    for s in (-1, 1):
        hull([(s * 188, 66, 44), (s * 187, -78, 56), (s * 200, -76, 26), (s * 202, 40, 24), (s * 194, -76, -4), (s * 196, 50, -10), (s * 180, 0, 10)], m, HAIR_D, M, 2.4, .1, 8, "burn")


def streak():
    if "streak" not in kit.MAT:
        m = bpy.data.materials.new("streak"); m.use_nodes = True
        t = m.node_tree; n = t.nodes; n.clear()
        o, e, tr, x = (n.new("ShaderNode" + k) for k in ("OutputMaterial", "Emission", "BsdfTransparent", "MixShader"))
        e.inputs[0].default_value = (.80, .90, 1, 1); x.inputs[0].default_value = .10
        t.links.new(tr.outputs[0], x.inputs[1]); t.links.new(e.outputs[0], x.inputs[2]); t.links.new(x.outputs[0], o.inputs[0])
        kit.MAT["streak"] = m
    return kit.MAT["streak"]


def glasses(p, M):
    f = mat("frame", .38, coat=.25, spec=.4, ao=.15)
    a = np.linspace(0, 2 * PI, 14, endpoint=False) + PI / 14
    G = {}
    for s in (-1, 1):
        cx, cy, cz = s * 111, -14, 215
        r = 79
        def at(k, dz=0):
            x, y = k * r * np.cos(a) * 1.02, k * r * np.sin(a) * .98
            return np.stack([cx + x, cy + y, cz + dz - np.abs(cx + x) ** 2 * .0009 + 8], -1)
        rows = [at(1.07, 7), at(.93, 7), at(.92, -7), at(1.08, -7), at(1.07, 7)]
        sheet(rows, f, FRAME, M, True, name="rim")
        q = at(.94, 1)
        faces([tuple(v) for v in q], [list(range(14))], lens_mat(), "#FFFFFF", M, bevel=0, name="lens").visible_shadow = False
        # A soft streak of light on the glass.
        for w0, w1 in ((26, 44), (52, 59)):
            u = np.array([(w0 - 34, -52), (w1 - 34, -52), (w1 + 34, 52), (w0 + 34, 52)], float) if s > 0 else np.array([(-w1 - 34, -52), (-w0 - 34, -52), (-w0 + 34, 52), (-w1 + 34, 52)], float)
            d = np.hypot(u[:, 0], u[:, 1]); u *= np.minimum(1, 62 / d)[:, None]
            v = [(cx + x, cy + y, cz + 10.5 - (cx + x) ** 2 * .0009) for x, y in u]
            o = faces(v, [(0, 1, 2, 3)], streak(), "#FFFFFF", M, bevel=0, name="streak")
            o.visible_shadow = False
        # The arm of the glasses runs to the ear.
        e = [(s * 180, 6, cz - 18), (s * 198, 10, 150), (s * 206, 14, 40), (s * 212, 22, -30)]
        tube(e, (8.5, 8, 7.5, 7), f, FRAME, M, 4, name="temple")
        hull([(s * 172, 22, cz - 8), (s * 172, -12, cz - 8), (s * 192, 22, cz - 22), (s * 192, -10, cz - 22), (s * 176, 20, cz - 30), (s * 176, -10, cz - 30)], f, FRAME, M, 2, .05, name="hinge")
    tube([(-36, 2, 222), (-20, 12, 229), (0, 15, 231), (20, 12, 229), (36, 2, 222)], 7, f, FRAME, M, 6, name="bridge")


# ------------------------------------------------------------------ Body

def body(p, M, MH, jacket=True):
    skin = mat("skin", .46)
    suit = mat("suit", .68, spec=.3, sheen=.12, ao=.45, dark="#050818")
    shirt = mat("shirt", .6, spec=.3, ao=.45, dark="#5A5A80")
    tie = mat("tie", .34, coat=.25, spec=.4, ao=.35, dark="#2A0410")
    b = p["breath"] * 5
    u = p["shrug"] * 26
    # The neck belongs to both: its top follows the head.
    up = [(-112, -262, -30), (112, -262, -30), (96, -300, 70), (-96, -300, 70), (-90, -240, -130), (90, -240, -130)]
    lo = [(-116, -520, -50), (116, -520, -50), (92, -520, 60), (-92, -520, 60), (-96, -520, -150), (96, -520, -150)]
    T = M.inverted() @ MH
    hull([tuple(T @ Vector(q)) for q in up] + lo, skin, SKIN, M, 3, .03, 3, "neck")
    # The shirt with its open collar points.
    hull([(-150, -480, 60), (150, -480, 60), (-130, -470, -40), (130, -470, -40), (-150, -800, 128), (150, -800, 128), (0, -480, 90), (0, -800, 150)], shirt, SHIRT, M, 2, .02, 3, "shirt")
    for s in (-1, 1):
        c = [(s * 126, -392, -40), (s * 132, -396, 34), (s * 78, -452, 112), (s * 6, -508, 140), (s * 44, -546, 150), (s * 120, -500, 116), (s * 150, -462, 40), (s * 142, -450, -50)]
        f = [(0, 1, 6, 7), (1, 2, 5, 6), (2, 3, 4, 5)]
        back = [(x * .95, y - 6, z - 14) for x, y, z in c]
        n = 8
        f = f + [tuple(n + i for i in reversed(q)) for q in f] + [((i + 1) % n, i, n + i, n + (i + 1) % n) for i in range(n)]
        if s > 0:
            f = [tuple(reversed(q)) for q in f]
        faces(c + back, f, shirt, SHIRT, M, 2.4, .02, 5, "collar")
    hull([(-124, -396, -40), (124, -396, -40), (-140, -460, -50), (140, -460, -50), (-90, -390, -150), (90, -390, -150), (-100, -470, -170), (100, -470, -170)], shirt, SHIRT, M, 3, .02, 6, "collar_back")
    # The bow tie.
    for s in (-1, 1):
        hull([(s * 18, -506, 168), (s * 18, -550, 170), (s * 112, -470, 146), (s * 120, -588, 150), (s * 70, -500, 182), (s * 70, -562, 184), (s * 104, -480, 122), (s * 110, -580, 126), (s * 20, -510, 140), (s * 20, -550, 140)],
             tie, TIE, M, 3, .10, 9 + s, "bow")
    hull([(x, y, z) for x in (-25, 25) for y, z in ((-502, 176), (-556, 178), (-508, 194), (-550, 196), (-506, 140), (-552, 140))], tie, "#C42836", M, 3, .05, 2, "knot")
    if not jacket:
        return
    # The jacket: shoulders, chest and the two lapels.
    for s in (-1, 1):
        hull([(s * 118, -428 + u * .5, -40), (s * 120, -430 + u * .5, -120), (s * 330, -520 + u, -20), (s * 336, -524 + u, -120), (s * 392, -600 + u, -30), (s * 392, -600 + u, -130), (s * 420, -1000, 20), (s * 420, -1000, -160),
              (s * 150, -520, 90), (s * 300, -600, 108 + b), (s * 60, -1000, 170 + b), (s * 250, -1000, 160 + b), (s * 100, -800, 160 + b), (s * 30, -500, -190), (s * 30, -1000, -220), (s * 300, -560 + u, -170)],
             suit, SUIT, M, 4, .09, 13 + s, "jacket")
        L = [(s * 134, -424 + u * .4, -30), (s * 190, -462 + u * .5, 40), (s * 262, -528, 122 + b), (s * 192, -552, 142 + b), (s * 256, -596, 146 + b), (s * 70, -1000, 206 + b), (s * 26, -1000, 200 + b), (s * 106, -640, 172 + b), (s * 134, -490, 104)]
        f = [(0, 1, 8), (1, 2, 3, 7, 8), (3, 4, 7), (4, 5, 6, 7)]
        n = len(L)
        back = [(x, y, z - 26) for x, y, z in L]
        f = f + [((i + 1) % n, i, n + i, n + (i + 1) % n) for i in range(n)]
        if s > 0:
            f = [tuple(reversed(q)) for q in f]
        faces(L + back, f, suit, SUIT_L, M, 3, .07, 17 + s, "lapel")


def digit(path, w, d, M, seed, tip=True):
    """A finger: blocks from joint to joint, narrower at the end."""
    skin = mat("skin", .46)
    q = [np.array(v, float) for v in path]
    for i in range(len(q) - 1):
        a, b = q[i], q[i + 1]
        t = (b - a) / np.linalg.norm(b - a)
        side = np.cross(t, (0, 0, 1)); side /= max(1e-6, np.linalg.norm(side))
        up = np.cross(side, t)
        k0, k1 = 1 - .10 * i, 1 - .10 * (i + 1) - (.08 if tip and i == len(q) - 2 else 0)
        pts = [a - t * w * .18 + side * sx * w * k0 / 2 + up * sz * d * k0 / 2 for sx in (-1, 1) for sz in (-1, 1)]
        pts += [b + t * w * .10 + side * sx * w * k1 / 2 + up * sz * d * k1 / 2 for sx in (-1, 1) for sz in (-1, 1)]
        pts += [(a + b) / 2 + up * d * .56 + side * w * .1]
        hull(pts, skin, SKIN, M, 3.2, .035, seed + i, "finger")


def hand(p, MH):
    """His right hand at the chin; [hand] brings it up from below."""
    h = p["hand"]
    if h < .02:
        return
    follow = MH @ head_matrix(NEUTRAL).inverted()
    k = h
    M = follow @ Matrix.Translation((22 - 80 * (1 - k), 62 - 500 * (1 - k), 14)) @ about((10, -560, 170), rot(-8, 0, 7 - 34 * (1 - k)) @ Matrix.Scale(1.2, 4))
    skin, suit, shirt = mat("skin", .46), mat("suit", .68), mat("shirt", .6)
    hull([(-46, -520, 150), (44, -530, 150), (-46, -520, 214), (44, -530, 220), (-34, -418, 160), (74, -424, 176), (-30, -416, 232), (70, -426, 250), (20, -470, 256)], skin, SKIN, M, 4, .03, 3, "palm")
    # Three fingers curl in front of the chin, the first one lies along the cheek.
    for i in range(3):
        y = -414 - 33 * i
        digit([(56 - 4 * i, y, 238 - 3 * i), (112 - 8 * i, y + 5, 252 - 4 * i), (134 - 8 * i, y + 6, 214 - 4 * i)], 34, 34, M, 40 + 3 * i)
    digit([(-6, -430, 226), (-22, -374, 240), (-36, -318, 226), (-44, -274, 200)], 38, 34, M, 60)
    digit([(-30, -480, 200), (-60, -440, 206), (-70, -398, 192)], 39, 36, M, 70)
    hull([(-54, -590, 140), (50, -602, 140), (-54, -590, 220), (50, -602, 226), (-52, -520, 144), (50, -532, 144), (-52, -520, 220), (50, -532, 226)], shirt, SHIRT, M, 3, .02, 4, "cuff")
    hull([(-72, -572, 126), (66, -588, 126), (-72, -572, 236), (66, -588, 242), (-150, -1000, 60), (60, -1000, 60), (-150, -1000, 230), (60, -1000, 240), (-10, -590, 252)], suit, SUIT_L, M, 4, .08, 5, "sleeve")


# ------------------------------------------------------------------ All of him

def figure(p, W=Matrix.Identity(4), jacket=True):
    """Builds him in the pose [p], in the world [W]; gives the matrix of the body."""
    MH = W @ body_shift(p) @ Matrix.Translation((0, -34, 0)) @ head_matrix(p)
    MB = W @ body_matrix(p)
    z = head(p, MH)
    eyes(p, MH, z); brows(p, MH, z); mouth(p, MH, z); beard(p, MH); hair(p, MH); glasses(p, MH)
    body(p, MB, MH, jacket)
    hand(p, MH)
    return MB


def body_shift(p):
    """What the body does to the place of the head."""
    base = Vector((0, -430, -40))
    still = about((0, -900, -60), rot(p["bturn"], 0, 0)) @ base
    return Matrix.Translation(body_matrix(p) @ base - still)


CENTRE, HEIGHT = (-28, -132, 0), 1060


def lights():
    world("#A9B4D8", .55)
    area("key", (-500, 1500, 2100), (60, -100, 60), 1.5, 285, "#FFEBD2")
    F = area("fill", (1900, 350, 1500), (40, -80, 60), 2.2, 120, "#FFDDB8")
    area("rim", (1500, 900, -1500), (0, 0, 0), 1.2, 90, "#9CC4FF")
    area("rim2", (-1700, 700, -1200), (0, 0, 0), 1.4, 60, "#B4CCFF")
    F.visible_glossy = False


def frame_size(size, samples):
    reset()
    stage(size, CENTRE, HEIGHT, samples)
    lights()


MOODS = dict(
    happy=dict(nod=-3, tilt=-3, turn=30, hy=6, up_l=.44, up_r=.44, low_l=.37, low_r=.37, brow_l=16, brow_r=16, btilt_l=4, btilt_r=4, barch=.6,
               mw=1.22, smile=.80, smirk=.04, open=.62, tongue=.6, teeth=1.2, jaw=.30, cheek=1.0, by=6),
    laughing=dict(nod=-13, tilt=-6, turn=27, hy=10, up_l=.42, up_r=.42, low_l=.36, low_r=.36, brow_l=22, brow_r=22, btilt_l=8, btilt_r=8, barch=.8,
                  mw=1.28, smile=.85, smirk=0, open=1.05, tongue=1.0, teeth=1.3, jaw=.75, cheek=1.3, by=8, lean=-2, shrug=.35),
    thoughtful=dict(nod=5, tilt=5, turn=36, up_l=.30, up_r=.40, low_l=-.50, low_r=-.50, look_x=.20, look_y=.30, brow_l=-9, brow_r=14, btilt_l=-9, btilt_r=5, barch=.1,
                    mw=.72, smile=-.10, smirk=.35, press=.8, hand=1.0, lean=2),
    surprised=dict(nod=-6, tilt=0, turn=31, hy=8, up_l=.86, up_r=.86, low_l=-.84, low_r=-.84, look_x=.08, look_y=.0, pupil=.80, brow_l=36, brow_r=36, btilt_l=5, btilt_r=5, barch=.9,
                   mw=.95, smile=-.05, smirk=0, open=.98, round_=1.0, teeth=.35, tongue=.7, jaw=.85, by=8, shrug=.3),
    proud=dict(nod=-9, tilt=-4, turn=28, hy=6, up_l=.10, up_r=.10, low_l=-.40, low_r=-.40, look_x=.10, look_y=-.12, brow_l=12, brow_r=16, btilt_l=2, btilt_r=2, barch=.6,
               mw=1.12, smile=.72, smirk=.12, cheek=.6, by=10, lean=-1.5),
    wince=dict(nod=7, tilt=8, turn=26, hx=-12, hy=-10, up_l=-.14, up_r=.02, low_l=-.12, low_r=-.30, look_x=.16, look_y=-.12, brow_l=-13, brow_r=-10, btilt_l=-15, btilt_r=-9, barch=.3,
               mw=1.28, smile=-.30, smirk=.06, open=.50, teeth=1.75, jaw=.22, cheek=1.3, shrug=1.5, by=-6))


# ------------------------------------------------------------------ Motion

FPS = 24
TAU = 2 * PI
EYES = {"up_l", "up_r", "low_l", "low_r", "bend", "look_x", "look_y", "pupil", "brow_l", "brow_r", "btilt_l", "btilt_r", "barch", "cheek"}
MOUTH = {"mw", "smile", "smirk", "open", "round_", "teeth", "tongue", "press", "jaw"}
BODY = {"bturn", "lean", "by", "breath", "shrug"}
IN = dict(happy=12, laughing=12, thoughtful=16, surprised=8, proud=14, wince=8)
OUT = dict(happy=12, laughing=12, thoughtful=15, surprised=12, proud=12, wince=13)
LOOPS = dict(neutral=72, happy=48, laughing=24, thoughtful=64, surprised=48, proud=56, wince=48, talk=56)
BLINK = (34, 7)  # the frames of the idle loop in which he may blink


def ease(t, back=1.5):
    """0 to 1 with a wind-up before and a bounce after."""
    t = min(1.0, max(0.0, t))
    s = back * 1.2
    if t < .5:
        q = 2 * t
        return (q * q * ((s + 1) * q - s)) / 2
    q = 2 * t - 2
    return (q * q * ((s + 1) * q + s) + 2) / 2


def tidy(p):
    for n in ("open", "tongue", "teeth", "press", "hand", "round_"):
        p[n] = max(0.0, p[n])
    p["round_"] = min(1.0, p["round_"])
    for a, b in (("up_l", "low_l"), ("up_r", "low_r")):
        if p[a] - p[b] < .06:
            m = (p[a] + p[b]) / 2
            p[a], p[b] = m + .03, m - .03
    return p


def between(a, b, t, back=1.3, wink=.85):
    """The way from [a] to [b]: eyes first, then mouth, head and body."""
    def part(lag, bk):
        return ease((t - (lag + .10)) / .74, bk)
    p = {}
    for n in a:
        lag, bk = (-.10, .25) if n in EYES else (-.03, .45) if n in MOUTH else (.14, back * .8) if n in BODY else (.04, back)
        p[n] = a[n] + (b[n] - a[n]) * part(lag, bk)
    # The hand has a long way: it starts at once and takes all the time there is.
    p["hand"] = a["hand"] + (b["hand"] - a["hand"]) * ease((t - .04) / .92, .5)
    if wink:
        blink(p, wink * math.exp(-((t - .30) / .12) ** 2))
    return tidy(p)


def blink(p, k):
    for u, l in (("up_l", "low_l"), ("up_r", "low_r")):
        mid = p[l] + (p[u] - p[l]) * .22
        p[u] += (mid + .03 - p[u]) * k
        p[l] += (mid - .03 - p[l]) * k
    p["brow_l"] -= 3 * k; p["brow_r"] -= 3 * k


LIDS = (.35, .88, 1.0, .94, .64, .30, .08)


def lids(p, i, at, k=1.0):
    """A blink that starts in frame [at], for frame [i]."""
    if 0 <= i - at < len(LIDS):
        blink(p, LIDS[int(i - at)] * k)


def living(mood, t):
    """The pose of [mood] at [t] of its loop, 0 to 1. It starts and ends at the mood itself."""
    p = {**NEUTRAL, **MOODS.get(mood, {})}
    a = TAU * t
    s, c = math.sin(a), (1 - math.cos(a)) / 2
    i = round(t * LOOPS[mood])

    def move(**k):
        for n, v in k.items():
            p[n] += v
    # Away from [x] to [y] of the loop, with quick turns.
    there = lambda x, y, w=.035: float(smooth(x, x + w, t) * smooth(y + w, y, t))
    if mood == "neutral":
        move(breath=c, by=3.5 * c, hy=2.0 * c, turn=2.2 * s, tilt=1.1 * math.sin(a - .7) + 1.1 * math.sin(.7), nod=1.2 * c)
        q = there(.50, .84)
        move(look_x=-.22 * q, look_y=-.10 * q, smile=.10 * q, brow_l=2.5 * q, brow_r=2.5 * q)
    elif mood == "happy":
        b = (1 - math.cos(2 * a)) / 2
        q = there(.30, .80, .07)
        move(by=5 * b, hy=4 * b, nod=2.0 * b, tilt=2.6 * s, open=.06 * b, breath=b, brow_l=3 * b, brow_r=3 * b)
        # The laughing eyes open for a while and look at you.
        move(up_l=(.42 - p["up_l"]) * q, up_r=(.42 - p["up_r"]) * q, low_l=(-.40 - p["low_l"]) * q, low_r=(-.40 - p["low_r"]) * q, look_x=-.10 * q)
    elif mood == "laughing":
        b = (1 - math.cos(4 * a)) / 2
        move(nod=5.5 * b, by=-7 * b, hy=-4 * b, open=-.22 * b, jaw=-.14 * b, shrug=.45 * b, tilt=3.0 * s, lean=1.0 * s, turn=2.0 * s, brow_l=-3 * b, brow_r=-3 * b)
    elif mood == "thoughtful":
        q = there(.34, .74, .04)
        move(breath=c, by=3 * c, nod=2.4 * c, tilt=1.8 * s, turn=-2.0 * c, look_x=-.40 * q, look_y=-.10 * q, brow_l=5 * q, brow_r=-6 * q, btilt_l=3 * q, smirk=-.15 * q, press=.5 * q)
        lids(p, i, 20); lids(p, i, 47)
    elif mood == "surprised":
        # A tremble that dies down, then he blinks: did that happen?
        q = math.exp(-5 * t)
        r = float(smooth(.0, .35, t) * smooth(1, .78, t))
        move(hx=2.6 * math.sin(9 * a) * q * smooth(0, .03, t), breath=c, by=-4 * c, open=-.22 * r, jaw=-.15 * r, brow_l=-5 * r, brow_r=-5 * r, nod=2.5 * r, tilt=2.0 * r, up_l=-.08 * r, up_r=-.08 * r)
        lids(p, i, 24, .97); lids(p, i, 32, .97)
    elif mood == "proud":
        # One slow nod with the eyes closed at its lowest.
        q = float(smooth(.06, .42, t) * smooth(.94, .54, t))
        k = float(smooth(.16, .32, t) * smooth(.80, .62, t))
        move(nod=17 * q, by=-5 * q, hy=-3 * q, breath=1.2 * (1 - q) - 1.2, smile=.10 * q, tilt=1.6 * s, brow_l=-3 * q, brow_r=-3 * q)
        blink(p, k)
    elif mood == "wince":
        # It still hurts; then he dares to look with one eye.
        q = math.exp(-4 * t)
        r = there(.40, .80, .08)
        move(hx=2.2 * math.sin(8 * a) * q * smooth(0, .03, t), breath=c, shrug=-.35 * r, nod=-2.5 * r, turn=2.5 * r, up_r=.34 * r, low_r=-.18 * r, brow_r=15 * r, btilt_r=6 * r, open=-.08 * r, look_x=.06 * r)
    elif mood == "talk":
        e = float(smooth(0, .05, t) * smooth(1, .93, t))
        # Syllables of uneven length and size: (middle, width, how open, how round, how wide).
        o = rd = wd = 0.0
        for m, w, k, u, v in ((.07, .036, .50, 0, .05), (.15, .040, .72, .1, .10), (.235, .034, .34, .7, 0), (.31, .040, .62, 0, .12), (.42, .034, .42, .8, 0), (.50, .044, .80, .05, .10),
                              (.59, .032, .36, 0, .16), (.665, .036, .56, .5, 0), (.77, .044, .74, 0, .10), (.86, .036, .40, .3, .04)):
            g = math.exp(-((t - m) / w) ** 2)
            o = max(o, k * g); rd += u * g; wd += v * g
        o *= e
        p["open"] = max(0, 1.2 * o - .02); p["round_"] = min(1, rd) * e * .75; p["jaw"] = o * .55; p["tongue"] = .8; p["teeth"] = .7
        n = math.exp(-((t - .15) / .07) ** 2) + .8 * math.exp(-((t - .50) / .08) ** 2) + .6 * math.exp(-((t - .77) / .07) ** 2)
        move(mw=wd * e, smile=.18 * e, nod=3.2 * n * e, turn=-3.0 * math.sin(a), tilt=1.8 * math.sin(2 * a), brow_l=7 * n * e, brow_r=7 * n * e, by=2.5 * n * e, look_x=-.10 * e)
        lids(p, i, 18)
    return tidy(p)


def poses(clip):
    if clip == "blink":
        out = []
        for i in range(BLINK[1]):
            p = living("neutral", (BLINK[0] + i) / LOOPS["neutral"])
            blink(p, LIDS[i])
            out.append(tidy(p))
        return out
    n = LOOPS[clip]
    loop = [living(clip, i / n) for i in range(n)]
    if clip not in IN:
        return loop
    rest, there = living("neutral", 0), living(clip, 0)
    a, b = IN[clip], OUT[clip]
    quick = clip in ("surprised", "wince")
    return ([between(rest, there, (i + 1) / (a + 1), 1.5, 0 if quick else .85) for i in range(a)] + loop
            + [between(there, rest, (i + 1) / (b + 1), .8) for i in range(b)])


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    work, what = a[0], a[1]
    size, samples = 640, 64
    names, step = [], 1
    for q in a[2:]:
        if q.startswith("size="): size = int(q[5:])
        elif q.startswith("step="): step = int(q[5:])
        elif q.startswith("samples="): samples = int(q[8:])
        else: names.append(q)
    os.makedirs(work, exist_ok=True)
    frame_size(size, samples)
    if what == "still":
        for n in names or ["neutral", *MOODS]:
            clear_objects()
            figure({**NEUTRAL, **MOODS.get(n, {})})
            bpy.context.scene.render.filepath = os.path.join(work, f"still_{n}.png")
            bpy.ops.render.render(write_still=True)
    if what == "film":
        png = os.path.join(work, "png")
        os.makedirs(png, exist_ok=True)
        for clip in names or ["neutral", "blink", *MOODS, "talk"]:
            for i, p in enumerate(poses(clip)):
                to = os.path.join(png, f"{clip}_{i:03}.png")
                if os.path.exists(to) or i % step:
                    continue
                clear_objects()
                figure(p)
                bpy.context.scene.render.filepath = to
                bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    main()
