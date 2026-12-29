"""Mr. Chess Coach: a low-poly man made of numbers.

  blender -b -P coach.py -- workdir still [mood...] [size=640]   one picture each
  blender -b -P coach.py -- workdir film [clip...] [step=1]      frames for the game

A mood is a pose (NEUTRAL and MOODS). Any two poses mix, which is how he moves
from one to the next: the eyes and brows go first, then the head, then the body."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import *

SKIN, SKIN_D, SKIN_L, SKIN_S = "#F6B984", "#B45A40", "#FAC48F", "#E08C5A"  # front, deep, light, side
HAIR, HAIR_L, HAIR_D = "#26335A", "#4B5A7C", "#101935"
HAIR_DD = "#080E22"                                    # the front of the quiff, in its own shade
BEARD, BEARD_L = "#474F6C", "#666B86"
SUIT, SUIT_L, SUIT_D = "#1A2648", "#223056", "#0F1730"
SHIRT, TIE = "#F3EDE2", "#B01E2C"
FRAME = "#10162C"
BROW = "#141C3A"

NEUTRAL = dict(
    turn=33.0, nod=0.0, tilt=0.0, hx=0.0, hy=0.0,                 # the head
    bturn=22.0, lean=0.0, by=0.0, breath=0.0, shrug=0.0,         # the body
    up_l=.46, up_r=.46, low_l=-.40, low_r=-.40, bend=.0,          # the lids: heights at their middle
    look_x=.44, look_y=.04, pupil=1.0,
    brow_l=0.0, brow_r=0.0, btilt_l=0.0, btilt_r=0.0, barch=0.0,  # height, inner end up, bow
    mw=1.10, smile=.22, smirk=.06, open=0.0, round_=0.0, teeth=1.0, tongue=0.0, press=0.0,
    jaw=0.0, cheek=0.0,
    hand=0.0)


def head_matrix(p):
    return about((0, -330, -40), Matrix.Translation((p["hx"], p["hy"], 0)) @ rot(p["turn"], p["nod"], p["tilt"]))


def body_matrix(p):
    return Matrix.Translation((0, p["by"], 0)) @ about((0, -900, -60), rot(p["bturn"], p["lean"] * .5, p["lean"]))


# The head is measured on the reference picture (coach_heads.webp, top left), in
# units of 1060 to its height. A point seen on both sides of the face gives its
# width and its depth; one seen on the near side needs one of the two.
EYE = 3500.0                                           # from the camera to z = 0


def flat(X, Y, d=120.0):
    """From the picture to the plane at the depth [d]: takes the perspective away."""
    k = (EYE - d) / EYE
    return (X + 28) * k - 28, (Y + 132) * k - 132


def pair(near, far, y):
    """x, y and z of a point of the right half that the picture shows at [near] and [far]."""
    t = math.radians(NEUTRAL["turn"])
    a, b = flat(near, y, 150)[0], flat(far, y, 90)[0]
    return ((b - a) / 2 / math.cos(t), flat(0, y)[1], (a + b) / 2 / math.sin(t) - 40)


def side(X, Y, x):
    """A point of the near side, mirrored to the right half, whose width [x] is known."""
    t = math.radians(NEUTRAL["turn"])
    X, Y = flat(X, Y, 60)
    return (x, Y, (X + x * math.cos(t)) / math.sin(t) - 40)


def ridge(X, Y, out=0.0):
    """A point on the middle of the face."""
    t = math.radians(NEUTRAL["turn"])
    X, Y = flat(X, Y, 150)
    return (0, Y, X / math.sin(t) - 40 + out)


def moved(q, x=0.0, y=0.0, z=0.0):
    return (q[0] + x, q[1] + y, q[2] + z)


def mirror(v):
    return [(-x, y, z) for x, y, z in v]


# ------------------------------------------------------------------ Skull and face

def face_points(p):
    """The right half (x >= 0) of the face, named."""
    j, c = p["jaw"] * 40, p["cheek"] * 9
    d = dict(
        c0=(0, 250, 92), c1=(0, 150, 136), c2=(0, 98, 154), d1=(74, 246, 88), d2=(76, 150, 130), c3=(0, 26, 156),
        c4=(0, -118, 170), c5=(0, -162, 180), c6=(0, -198 - j * .5, 168), c7=(0, -214 - j, 166), c8=(0, -318 - j, 150), c9=(0, -322 - j * .9, 60), c10=(0, -290, -40),
        i1=(66, 90, 150), i2=(50, 14, 128), i3=(50, -96 + c * .5, 154),
        f1=pair(-62, 193, 182), f2=pair(-40, 221, 98), b1=(140, 52, 116), e1=(146, -2, 108), eo=(94, -2, 92),
        k1=moved(pair(-43, 230, -86), y=c, z=c * .6), k2=(92, -76 + c, 140 + c * .5), m1=moved(pair(33, 170, -170), y=-j * .3, z=c * .3), j1=moved(pair(8, 187, -238), y=-j * .8), h1=moved(pair(60, 158, -256), y=-j, z=-4), h2=(58, -312 - j, 96),
        t1=side(-100, 215, 166), t2=side(-112, 100, 174), s1=side(-142, -8, 178), s2=moved(side(-128, -120, 174), y=-j * .3), s3=moved(side(-112, -205, 150), y=-j * .7, z=-14), s4=(88, -285 - j * .8, 40),
        r1=(176, 200, -130), r2=(186, 0, -130), r3=(152, -160, -120), r4=(105, -250, -100))
    return d


FACE = [("c0", "c1", "d2", "d1"), ("d1", "d2", "f2", "f1"), ("c1", "c2", "i1", "d2"), ("d2", "i1", "f2"), ("i1", "b1", "f2"), ("c2", "c3", "i2", "i1"), ("i1", "i2", "eo"), ("i2", "e1", "eo"), ("e1", "b1", "eo"), ("b1", "i1", "eo"),
        ("c3", "c4", "i3", "i2"), ("i2", "i3", "k2"), ("i2", "k2", "e1"), ("k2", "k1", "e1"),
        ("c4", "c5", "m1", "i3"), ("i3", "m1", "k2"), ("k2", "m1", "k1"), ("c5", "c6", "m1"), ("c6", "h1", "m1"), ("c6", "c7", "h1"), ("m1", "h1", "j1"), ("m1", "j1", "k1"),
        ("c7", "c8", "h2", "h1"), ("h1", "h2", "j1"), ("c8", "c9", "s4", "h2"), ("h2", "s4", "j1"), ("c9", "c10", "r4", "s4"),
        ("f1", "f2", "t2", "t1"), ("f2", "b1", "t2"), ("b1", "e1", "t2"), ("e1", "s1", "t2"), ("e1", "k1", "s1"), ("k1", "s2", "s1"), ("k1", "j1", "s2"), ("j1", "s3", "s2"), ("j1", "s4", "s3"),
        ("t1", "t2", "r1"), ("t2", "r2", "r1"), ("t2", "s1", "r2"), ("s1", "s2", "r3", "r2"), ("s2", "s3", "r4", "r3"), ("s3", "s4", "r4")]
FACE_TONE = {}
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
    skin = mat("skin", .62, sss=.12, spec=.18, ao=.28, dark="#8A3A26")
    v, fs = full(face_points(p), FACE)
    cols = [FACE_TONE.get(q) for q in FACE for _ in (0, 1)]
    faces(v, fs, skin, SKIN, M, bevel=2.4, vary=.035, seed=4, name="face", colours=cols)
    z = on_faces(v, fs)
    # The nose: a narrow ridge, two flanks and a darker underside.
    nose = [(-14, 80, 147), (14, 80, 147), (-17, 8, 166), (17, 8, 166), (-23, -84, 226), (23, -84, 226), (-22, -99, 222), (22, -99, 222),
            (-60, -101, 176), (60, -101, 176), (-46, -110, 160), (46, -110, 160), (0, -124, 184), (-34, 16, 126), (34, 16, 126), (-52, -84, 150), (52, -84, 150)]
    faces(nose, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 12), (6, 12, 8), (7, 9, 12), (8, 12, 10), (9, 11, 12), (4, 6, 8), (5, 9, 7),
                 (0, 2, 13), (1, 14, 3), (2, 4, 8, 13), (3, 14, 9, 5), (13, 8, 15), (14, 16, 9), (8, 10, 15), (9, 16, 11)],
          skin, SKIN, M, bevel=2.6, vary=.02, seed=2, name="nose",
          colours=[SKIN_L, SKIN_L, SKIN_L, SKIN_D, SKIN_D, SKIN_D, SKIN_D, SKIN_D] + [SKIN_S] * 10)
    # Ears.
    for s in (-1, 1):
        e = [side(-183, -22, 186), side(-217, 0, 210), side(-247, -17, 236), side(-270, -77, 246), side(-237, -130, 228), side(-186, -163, 198), side(-148, -150, 180), side(-166, -80, 184)]
        back = [(x - 16, y * .96 - 3, zz - 34) for x, y, zz in e]
        hull([(s * x, y, zz) for x, y, zz in e + back], skin, SKIN, M, bevel=3, vary=.02, seed=6, name="ear")
        inner = [side(X, Y, x) for X, Y, x in ((-223, -29, 218), (-236, -36, 226), (-246, -70, 234), (-227, -50, 223), (-208, -58, 211), (-220, -90, 220), (-207, -117, 212), (-173, -120, 193), (-194, -93, 204), (-184, -65, 194))]
        q = [(s * (x + 5), y, zz + 6) for x, y, zz in inner]
        faces(q, [list(range(len(q))) if s > 0 else list(range(len(q) - 1, -1, -1))], skin, SKIN_D, M, bevel=0, name="ear_in")
    neck(p, M)
    return z


def neck(p, M):
    pass


def eyes(p, M, z):
    white = mat("white", .30, coat=.15, spec=.3, ao=.12, dark="#4A4A78", emit=.22)
    skin = mat("lid", .62, sss=.12, spec=.18, ao=.12, dark="#7A2A1E")
    dark = mat("lash", .45, spec=.4, ao=0)
    shine = mat("shine", .5, emit=1.6, ao=0)
    for s, up, low in ((-1, p["up_l"], p["low_l"]), (1, p["up_r"], p["low_r"])):
        R = np.array((43, 43, 27))
        # A closed eye sinks into the face, and only the arc of its lashes is left.
        shut = float(smooth(.42, .12, up - low))
        c = np.array((s * 97, -3, 104 - 62 * shut))
        turn = np.array(Matrix.Rotation(math.radians(s * 9), 3, "Y"))
        put = lambda q: (q * R) @ turn.T + c
        rr, a = np.meshgrid(np.sin(np.linspace(.0005, PI / 2, 60)), np.linspace(0, 2 * PI, 96, endpoint=False), indexing="ij")
        x, y = rr * np.cos(a), rr * np.sin(a)
        lx, ly = p["look_x"], p["look_y"]
        d = np.hypot((x - lx) * 1.16, y - ly)
        I, Q = .58 * (.55 + .45 * p["pupil"]), .30 * p["pupil"]
        up_ = smooth(.45, -.45, y - ly)[..., None]
        col = np.ones(x.shape + (3,)) * np.array(rgb("#F8F4EE"))
        iris = np.array(rgb("#060A18")) * (1 - up_) + np.array(rgb("#0B1330")) * up_
        lay = lambda A, B, t: A * (1 - t[..., None]) + B * t[..., None]
        col = lay(col, iris, smooth(I + .02, I - .02, d))
        col = lay(col, np.array(rgb("#060914")), smooth(I - .10, I - .02, d) * smooth(I + .02, I - .01, d) * .95)
        col = lay(col, np.array(rgb("#03050C")), smooth(Q + .025, Q - .025, d))
        edge = up * (1 - .75 * np.abs(x) ** 2.4)
        col = lay(col, np.array(rgb("#5A5A80")), .55 * smooth(edge - .34, edge + .02, y))
        sheet(put(np.stack([x, y, np.sqrt(np.maximum(0, 1 - rr * rr))], -1)), white, col, M, True, "eye", flat=False)
        gap = up - low
        lit = float(smooth(.22, .62, gap))
        if lit > .05:
            for px, py, q in ((lx - .17, ly + .22, .050),):
                q *= lit
                py = min(py, up * (1 - .75 * abs(px) ** 2.4) - q * 1.25)
                u, w = np.meshgrid(np.linspace(0.01, 1, 5), np.linspace(0, 2 * PI, 20, endpoint=False), indexing="ij")
                hx, hy = px + q * u * np.cos(w), py + q * 1.15 * u * np.sin(w)
                sheet(put(np.stack([hx, hy, np.sqrt(np.maximum(0, 1 - hx * hx - hy * hy)) + .05], -1)), shine, "#8EA0CC", M, True, "shine")
        # The lids: sheets that slide over the ball.
        X = np.sin(np.linspace(-1, 1, 15) * 1.40)
        rho = np.sqrt(1 - X * X)
        inn = -s * X                                   # 1 at the nose
        for e, side, tone in ((up, 1, SKIN), (low, -1, SKIN)):
            mid = -.08 - .10 * inn
            if side > 0:
                line = mid + (e - mid) * (1 + .35 * shut) * (1 - np.abs(X) ** (2.6 - .6 * shut)) + p["bend"] * inn * .2
            else:
                line = mid + (e - mid) * (1 - np.abs(X) ** 2.2)
            ph = np.arcsin(np.clip(line / np.maximum(rho, .2), -1, 1))
            t = np.linspace(0, 1, 10)[:, None]
            g = ph + (side * PI * .62 - ph) * t
            k = 1.05 + .05 * (1 - t) if side > 0 else 1.05 + 0 * t
            L = np.stack([np.broadcast_to(X, g.shape) * k * 1.03, rho * np.sin(g) * k, rho * np.cos(g) * k], -1)
            c0 = np.array(rgb("#D9875C" if side > 0 else SKIN))
            sheet(put(L), skin, c0, M, name="lid")
            # Pointed at the temple; at the nose it ends with the eye.
            Lx = np.linspace(-.99, .90, 26) if s < 0 else np.linspace(-.90, .99, 26)
            Ly = np.interp(Lx, X, line)
            if side > 0:
                rh = np.sqrt(np.maximum(.02, 1 - Lx * Lx))
                pz = np.sqrt(np.maximum(.01, 1 - Lx ** 2 - Ly ** 2))
                P = put(np.stack([Lx * 1.08, Ly * 1.09 + .02, pz * 1.13], -1))
                if shut > .3:
                    # One even curve just above the planes of the face.
                    skin_z = np.array([z(a, b) for a, b in P[:, :2]])
                    fit = np.polyval(np.polyfit(Lx, skin_z, 2), Lx)
                    P[:, 2] = np.maximum(P[:, 2], fit + (skin_z - fit).max() + 3)
                w = (5.6 + 2.6 * shut) * (.40 * (1 - .8 * shut) + (.65 + .3 * shut) * np.sin(np.linspace(0, PI, 26)) ** (.5 + .3 * shut)) * ((np.linspace(.55, 1.15, 26) if s < 0 else np.linspace(1.15, .55, 26)) * (1 - shut) + shut)
                tube(P, w, dark, "#141A34", M, 6, name="lash")


def brows(p, M, z):
    m = mat("brow", .6, spec=.3, ao=.2)
    for s, y, t in ((-1, p["brow_l"], p["btilt_l"]), (1, p["brow_r"], p["btilt_r"])):
        a = math.radians(t)
        # From the nose outwards: thick, then tapering.
        up = [(-57, 16), (-10, 17), (34, 17), (71, -27)]
        lo = [(66, -32), (28, -21), (-14, -17), (-62, -15)]
        def at(u, v):
            v = v + p["barch"] * 12 * (1 - (u / 55) ** 2)
            u, v = u * math.cos(a) + v * math.sin(a), v * math.cos(a) - u * math.sin(a)
            return s * (102 + u), 67 + y + v
        ring = [at(*q) for q in up + lo]
        f = [(x, yy, z(np.clip(x, -140, 140), min(yy, 140), 15)) for x, yy in ring]
        b = [(x, yy, zz - 30) for x, yy, zz in f]
        n = len(f)
        polys = [(0, 7, 6, 1), (1, 6, 5, 2), (2, 5, 4, 3)] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
        if s > 0:
            polys = [tuple(reversed(q)) for q in polys]
        faces(f + b, [tuple(reversed(q)) for q in polys] , m, BROW, M, bevel=2.4, vary=.10, seed=8, name="brow")


def mouth(p, M, z):
    """As drawn on the reference: closed, a nearly straight line under a slim,
    pointed upper lip; open, a straight upper edge with a bowl hanging from it."""
    lip = mat("lip", .6, sss=.1, spec=.2, ao=.2, dark="#5A1420")
    ins = mat("inside", .6, spec=.2, ao=0)
    teeth = mat("teeth", .2, coat=.6, spec=.5, ao=.25, dark="#5A4A60")
    n = 17
    t = np.linspace(-1, 1, n)
    rd = p["round_"]
    w = 76 * p["mw"] * (1 - .35 * rd)
    y0 = -168 - p["jaw"] * 5
    o = 74 * p["open"]
    wide = float(smooth(.05, .45, p["open"]))                    # how much it is the open mouth
    # A smile lifts the corners when closed. The more it opens, the straighter it is on top.
    clench = float(smooth(1.35, 1.7, p["teeth"])) * wide
    curve = p["smile"] * (17 * (1 - wide) + (-2.0 if p["smile"] > 0 else 20 * (1 - clench)) * wide)
    edge = lambda q: y0 + curve * (np.abs(q) ** 1.7 - .4) + (15 * (1 - wide) + 4 * wide) * p["smirk"] * q
    bowl = lambda q: (1 - rd) * np.maximum(0, 1 - np.abs(q) ** (2.7 + 3 * clench)) + rd * np.sqrt(np.maximum(0, 1 - q * q))
    share = .02 + .34 * rd
    up = lambda q: edge(q) + o * share * bowl(q)
    dn = lambda q: edge(q) - o * (1 - share) * bowl(q)
    # The face bends at the middle, and would bend what is on it. So the mouth is drawn on
    # a flat plane, and put on the face along the view: a straight edge looks straight.
    bpy.context.view_layer.update()
    eye = bpy.context.scene.camera.matrix_world.translation / kit.S
    mid = M @ Vector((0, y0, 140))
    d = M.to_3x3().inverted() @ (mid - Vector((eye.x, eye.z, -eye.y)))
    ux, uy = d.x / d.z, d.y / d.z
    skin_z = lambda x: np.array([max(z(a, y0, 0), 122) for a in np.clip(x, -w, w)])
    z0 = float(skin_z(np.array([-w, w])).mean())

    def P(q, ys, k):
        x0 = w * np.asarray(q)
        dz = np.zeros(len(x0))
        for _ in range(8):
            dz = .5 * dz + .5 * (skin_z(x0 + ux * dz) + k - z0)
        return np.stack([x0 + ux * dz, ys + uy * dz, z0 + dz], -1)

    top, low = up(t), dn(t)
    if o > 2:
        rows = [P(t, top + (low - top) * k, 3.0) for k in np.linspace(0, 1, 6)]
        c = np.array([np.array(rgb("#3A0A14")) * (1 - k) + np.array(rgb("#7A1A24")) * k for k in np.linspace(0, 1, 6)])
        sheet(rows, ins, np.repeat(c[:, None], n, 1), M, name="inside")
        if p["teeth"] > .05:
            # One bright bar that narrows downwards and leaves the corners dark.
            q0, q1 = t * (.80 + .14 * clench), t * (.68 + .20 * clench)
            h = min(20 * p["teeth"], o * (.44 + .46 * clench))
            # The teeth end in a straight line, whatever the lips do.
            a, b = float(up(q0[0])), float(up(q0[-1]))
            low1 = (a + b) / 2 + (b - a) / 2 * t
            low1 = low1 - min(h, float((low1 - dn(q1)).min()) - 1.5)
            sheet([P(q0, np.maximum(up(q0), low1), 6.5), P(q1, low1, 7.5)], teeth, "#FBF6EA", M, name="teeth")
            if clench > .05:
                q = t * .84
                tube(P(q, (up(q) + low1) / 2, 8.5), 1.6 * clench * np.sin(np.linspace(.12, PI - .12, n)), ins, "#A88C84", M, 5, name="clench")
        if p["tongue"] > .05:
            q = t * .56 + .06
            h = np.maximum(0, (up(q) - dn(q)) * .30 * p["tongue"] * np.maximum(0, 1 - np.abs(t) ** 3))
            sheet([P(q, dn(q) + h, 5.0), P(q, dn(q) + h * .4, 7), P(q, dn(q), 5.0)], lip, "#B02C38", M, name="tongue")
    # The upper lip: two flat planes that rise from the corners to a small bow.
    dk = "#8E3626"
    high = np.interp(np.abs(t), [0, .16, .30, 1], [.62, 1, .80, .06]) * (9.5 - 3.0 * wide - 5.0 * p["press"] * (1 - wide)) * (1 - .4 * rd)
    sheet([P(t, top + high, 2.2), P(t, top - .5, 4.6)], lip, "#B8603F", M, name="upperlip")
    k = np.sin(np.linspace(.10, PI - .10, n)) ** .5
    r = (2.7 + 1.0 * p["press"]) * (.55 + .45 * k)
    if o > 2:
        tube(P(t, top, 4.2), r * .8, lip, dk, M, 6, name="lips")
        tube(P(t, low, 4.2), r * .8, lip, "#B4573C", M, 6, name="lips")
    else:
        tube(P(t, top, 3.4), r, lip, dk, M, 6, name="lips")
    X = np.array((-30, -20, 20, 30)) * (1 - .2 * rd) + 4 * p["smirk"]
    lo = float(dn(np.array(0.0)))
    zz = lambda a, b: max(z(a, b), 140) + 2.6
    q = [(X[0], lo - 21), (0, lo - 21), (X[3], lo - 21), (X[2], lo - 36), (0, lo - 36), (X[1], lo - 36)]
    faces([(a, b, zz(a, b) + (1.5 if a == 0 else 0)) for a, b in q], [(0, 5, 4, 1), (1, 4, 3, 2)], lip, "#C06A44", M, bevel=0, name="underlip")


def beard(p, M):
    m = mat("beard", .62, spec=.35, sheen=.25, ao=.4, dark="#0B1024")
    j = p["jaw"] * 46
    # A band from the ear along the jaw to the chin: outer edge, ridge, inner edge.
    f = face_points(p)
    o = [side(-166, -80, 184), moved(side(-150, -160, 176), y=-j * .3), moved(side(-131, -229, 162), y=-j * .6), moved(side(-45, -286, 124), y=-j * .8), moved(pair(48, 163, -338), y=-j)]
    q = [side(-152, -78, 185), moved(side(-134, -152, 180), y=-j * .3), moved(side(-108, -218, 164), y=-j * .6), moved(side(-28, -262, 122), y=-j * .85), moved(pair(55, 181, -304), y=-j)]
    e = [moved(side(-139, -76, 180), z=3), moved(side(-120, -132, 175), y=-j * .3, z=3), moved(side(-88, -202, 154), y=-j * .6, z=3), moved(f["j1"], x=1, z=5), moved(f["h1"], z=8)]
    for s in (-1, 1):
        v = [(s * x, y, z) for r in zip(o, q, e) for x, y, z in r]
        g = []
        for i in range(4):
            k = i * 3
            g += [(k, k + 3, k + 4, k + 1), (k + 1, k + 4, k + 5), (k + 1, k + 5, k + 2)]
        g.append((0, 1, 2))
        # Under the jaw it folds in to the neck.
        n = len(v)
        for x, y, z in o:
            v.append((s * x * .80, y + 8, z - 34))
        g += [(i * 3, n + i, n + i + 1, i * 3 + 3) for i in range(4)]
        if s > 0:
            g = [tuple(reversed(a)) for a in g]
        tone = [t for _ in range(4) for t in (HAIR_D, BEARD, BEARD_L)] + [BEARD] + [HAIR_D] * 4
        tone[0] = tone[1] = BEARD_L; tone[3] = tone[4] = BEARD_L
        faces(v, [tuple(reversed(a)) for a in g], m, BEARD, M, bevel=2.2, vary=.10, seed=11 + s, name="band", colours=tone)
    # The goatee: a point below the lip, and a ridge down its middle.
    t0, va, co, bo = moved(pair(97, 133, -214), y=-j * .8, z=7), moved(pair(60, 158, -257), y=-j, z=9), moved(pair(55, 181, -302), y=-j, z=2), moved(pair(60, 165, -337), y=-j)
    # A little over the ends of the band, so that no gap shows between them.
    co, bo = (co[0] + 8, co[1], co[2]), (bo[0] + 8, bo[1], bo[2])
    mi, dn = moved(ridge(128, -284), y=-j, z=4), moved(ridge(127, -340), y=-j, z=-14)
    up = moved(ridge(119, -213), y=-j * .8, z=8)
    ne = lambda a: (-a[0], a[1], a[2])
    g = [up, ne(t0), t0, ne(va), va, mi, ne(co), co, ne(bo), bo, dn, (0, dn[1] + 4, 60), (-bo[0], bo[1] + 4, 60), (bo[0], bo[1] + 4, 60)]
    f = [(0, 1, 5), (0, 5, 2), (1, 3, 5), (2, 5, 4), (3, 6, 5), (4, 5, 7), (6, 8, 10, 5), (7, 5, 10, 9), (8, 12, 11, 10), (9, 10, 11, 13)]
    faces(g, f, m, BEARD, M, bevel=2.2, vary=.06, seed=15, name="goatee", colours=[BEARD, BEARD_L, BEARD, BEARD_L, BEARD, BEARD_L, HAIR_D, HAIR, HAIR_D, HAIR_D])
    # A shadow of a moustache.
    z = on_faces(*full(face_points(p), FACE))
    rows = []
    for k in np.linspace(0, 1, 7):
        w, y = 46 + (24 - 46) * k, -106 - 33 * k
        rows.append([(x, y - (1 - abs(x) / 54) * 3, z(x, y) + 3.5) for x in np.linspace(-w, w, 13)])
    sheet(rows, mat("stubble", .8, spec=.1, ao=0, emit=.05), "#8A7270", M, name="stubble")


# The hair as it was drawn: where it is in the picture, and the depth.
HAIR_POINTS = dict(
    A=(-327, 128, -30), B=(-333, -52, -90), C=(-259, -140, -130), D=(-172, -227, -120), E=(-175, 297, 40), F=(99, 362, 10), G=(213, 310, -10), H=(243, 243, 0), I=(193, 186, 26),
    J=(145, 226, 70), K=(53, 200, 128), L=(-25, 220, 146), M=(-58, 177, 142), N=(-95, 178, 134), O=(-110, 152, 122), P=(-142, 26, 100),
    Q=(-205, 132, 118), R=(-146, 216, 140), S=(-93, 277, 128), T=(-3, 280, 150), U=(110, 293, 104), V=(178, 303, 40), W=(-218, 2, 0), X=(-308, 25, -40), Y=(-250, 214, 50), Z=(-232, 52, 60))
HAIR_FACES = [("E", "T", "F", HAIR_L), ("E", "S", "T", HAIR_L), ("S", "L", "T", HAIR), ("S", "M", "L", HAIR), ("R", "M", "S", HAIR), ("R", "N", "M", HAIR_DD), ("E", "R", "S", HAIR), ("T", "U", "F", HAIR),
              ("T", "K", "U", HAIR), ("T", "L", "K", HAIR_D), ("U", "V", "G", "F", HAIR_L), ("U", "J", "V", HAIR_DD), ("U", "K", "J", HAIR_DD), ("V", "I", "H", HAIR_DD), ("V", "H", "G", HAIR), ("V", "J", "I", HAIR_DD),
              ("Y", "R", "E", HAIR), ("A", "Q", "Y", HAIR), ("Y", "Q", "R", HAIR_L), ("R", "Q", "O", "N", HAIR), ("Q", "P", "O", HAIR_L), ("Q", "Z", "P", HAIR), ("A", "X", "Q", HAIR_D), ("X", "Z", "Q", HAIR), ("Z", "W", "P", HAIR_D),
              ("X", "B", "Z", HAIR), ("B", "W", "Z", HAIR), ("B", "C", "W", HAIR_D), ("C", "D", "W", HAIR_D)]


def drawn(X, Y, d):
    """From the picture, at the depth [d] towards the viewer, to the space of the head."""
    return tuple(head_matrix(NEUTRAL).inverted() @ Vector((*flat(X, Y, d), d)))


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
    hull([(-150, -40, -150), (160, -20, -150), (-132, -150, -140), (140, -150, -140), (-150, -30, -240), (150, -30, -270), (-110, -170, -200), (120, -170, -220), (0, -190, -170)], m, HAIR_D, M, 3, .1, 5, "nape")
    # The sideburn on the far side, where the picture shows none.
    hull([drawn(193, 186, 20), drawn(221, 207, -10), drawn(229, 182, -20), drawn(219, 108, -20), (178, 60, 20), (182, 10, -10), (186, 40, -60), (184, 190, -60), (170, 230, 0)], m, HAIR, M, 3, .1, 7, "far")
    # The volume on the far side, which only shows when he faces you.
    far = [(168, 262, 0), (204, 226, 4), (236, 150, -44), (241, 62, -66), (226, 6, -84), (186, 70, 22), (184, 170, 38), (190, -4, -40), (190, 220, -160), (226, 70, -170), (200, -20, -150)]
    hull(far, m, HAIR, M, 3, .16, 21, "far_side")
    for s in (-1, 1):
        hull([(s * x, y, z) for x, y, z in (side(-138, 34, 178), side(-141, -76, 180), side(-166, -80, 185), side(-186, -20, 190), side(-200, 30, 186), side(-150, -78, 187), side(-160, 20, 189), (168, -20, -20))], m, HAIR_D, M, 2.4, .1, 8, "burn")


def glasses(p, M):
    f = mat("frame", .60, spec=.16, ao=.15)
    a = np.linspace(0, 2 * PI, 16, endpoint=False) + PI / 16
    G = {}
    for s in (-1, 1):
        cx, cy, cz = s * 108, -10, 163
        r = 60
        def at(k, dz=0):
            x, y = np.cos(a), np.sin(a)
            # Wider than tall, and a little square.
            x, y = k * 67 * np.sign(x) * np.abs(x) ** .82, k * r * np.sign(y) * np.abs(y) ** .86
            return np.stack([cx + x, cy + y, cz + dz - np.abs(cx + x) ** 2 * .0003 + 8], -1)
        rows = [at(1.07, 7), at(.93, 7), at(.92, -7), at(1.08, -7), at(1.07, 7)]
        sheet(rows, f, FRAME, M, True, name="rim")
        q = at(.94, 1)
        faces([tuple(v) for v in q], [list(range(16))], lens_mat(), "#FFFFFF", M, bevel=0, name="lens").visible_shadow = False
        # The arm of the glasses runs to the ear.
        e = [(s * 176, 20, cz - 24), (s * 190, 16, 80), (s * 192, 8, -20), (s * 196, 0, -90)]
        tube(e, (12, 11, 11, 10), f, FRAME, M, 4, name="temple")
        hull([(s * 170, 34, cz + 4), (s * 174, 8, cz + 4), (s * 194, 30, cz - 8), (s * 194, 12, cz - 8), (s * 178, 30, cz - 30), (s * 178, 10, cz - 30)], f, FRAME, M, 2, .05, name="hinge")
    tube([(-39, 4, 168), (-22, 17, 178), (0, 21, 183), (22, 17, 178), (39, 4, 168)], 8, f, FRAME, M, 6, name="bridge")


# ------------------------------------------------------------------ Body

def body(p, M, MH, jacket=True):
    skin = mat("skin", .46)
    suit = mat("suit", .68, spec=.3, sheen=.12, ao=.45, dark="#050818")
    shirt = mat("shirt", .6, spec=.3, ao=.45, dark="#5A5A80")
    tie = mat("tie", .55, coat=.05, spec=.3, ao=.35, dark="#2A0410")
    b = p["breath"] * 5
    u = p["shrug"] * 26
    # The neck belongs to both: its top follows the head.
    up = [(-112, -262, -30), (112, -262, -30), (96, -300, 70), (-96, -300, 70), (-90, -240, -130), (90, -240, -130)]
    lo = [(-116, -520, -50), (116, -520, -50), (92, -520, 60), (-92, -520, 60), (-96, -520, -150), (96, -520, -150)]
    T = M.inverted() @ MH
    hull([tuple(T @ Vector(q)) for q in up] + lo, skin, SKIN_S, M, 3, .03, 3, "neck")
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
        hull([(s * 118, -428 + u * .5, -40), (s * 120, -430 + u * .5, -120), (s * 300, -530 + u, -20), (s * 306, -532 + u, -120), (s * 372, -610 + u, -10), (s * 372, -610 + u, -140), (s * 392, -1000, 40), (s * 392, -1000, -180),
              (s * 150, -520, 90), (s * 300, -600, 108 + b), (s * 60, -1000, 170 + b), (s * 250, -1000, 160 + b), (s * 100, -800, 160 + b), (s * 30, -500, -190), (s * 30, -1000, -220), (s * 300, -560 + u, -170)],
             suit, SUIT, M, 4, .09, 13 + s, "jacket")
        # The upper arm hangs from a round shoulder, wider than the chest.
        hull([(s * 262, -506 + u, -30), (s * 268, -508 + u, -124), (s * 356, -540 + u, 14), (s * 362, -544 + u, -146), (s * 428, -606 + u, -8), (s * 430, -610 + u, -132), (s * 458, -700 + u, -14), (s * 460, -704 + u, -130),
              (s * 470, -1000, -20), (s * 470, -1000, -130), (s * 404, -690 + u, 56), (s * 408, -1000, 66), (s * 330, -640 + u, 40), (s * 330, -1000, 40), (s * 330, -1000, -190), (s * 330, -640 + u, -180)],
             suit, SUIT, M, 5, .07, 33 + s, "arm")
        L = [(s * 134, -424 + u * .4, -30), (s * 190, -462 + u * .5, 40), (s * 262, -528, 122 + b), (s * 192, -552, 142 + b), (s * 256, -596, 146 + b), (s * 70, -1000, 206 + b), (s * 26, -1000, 200 + b), (s * 106, -640, 172 + b), (s * 134, -490, 104)]
        f = [(0, 1, 8), (1, 2, 3, 7, 8), (3, 4, 7), (4, 5, 6, 7)]
        n = len(L)
        back = [(x, y, z - 26) for x, y, z in L]
        f = f + [((i + 1) % n, i, n + i, n + (i + 1) % n) for i in range(n)]
        if s > 0:
            f = [tuple(reversed(q)) for q in f]
        faces(L + back, f, suit, SUIT_L, M, 3, .07, 17 + s, "lapel")


def rings(path, across, back, wide, deep):
    """Four corners around each joint of [path]: left and right on the back, right and left inside."""
    q = np.array(path, float)
    t = np.diff(q, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]
    out = []
    for i in range(len(q)):
        u, v = t[max(0, i - 1)], t[min(len(t) - 1, i)]
        d = (u + v) / np.linalg.norm(u + v)
        x = np.array(across, float); x -= d * (x @ d); x /= np.linalg.norm(x)
        n = np.cross(d, x)
        if i == 0:
            turn = 1 if n @ np.array(back, float) > 0 else -1
        n = n * turn * min(1.35, 1 / max(.3, float(u @ d)))
        w, h = wide[i] / 2, deep[i] / 2
        out.append([q[i] - x * w + n * h, q[i] + x * w + n * h, q[i] + x * w - n * h, q[i] - x * w - n * h])
    return out


def loft(r, M, seed, name="thumb"):
    """One closed form through the rings [r]."""
    v = [tuple(c) for ring in r for c in ring]
    f = [(4 * i + j, 4 * i + (j + 1) % 4, 4 * i + 4 + (j + 1) % 4, 4 * i + 4 + j) for i in range(len(r) - 1) for j in range(4)]
    n = len(v)
    faces(v, f + [(3, 2, 1, 0), (n - 4, n - 3, n - 2, n - 1)], mat("skin", .46), SKIN, M, 2.6, .035, seed, name, recalc=True)


def glove(rows, fingers, M, seed):
    """The back of a hand and its four fingers under one skin.

    [rows] go from the wrist to where the fingers part, each with five points on
    the back and five inside. A finger is its joints from there, with the widths."""
    v = [tuple(c) for top, low in rows for c in (*top, *low)]
    f = [(0, 1, 2, 3, 4, 9, 8, 7, 6, 5)]
    for i in range(len(rows) - 1):
        a, b = i * 10, i * 10 + 10
        for j in range(4):
            f += [(a + j, a + j + 1, b + j + 1, b + j), (a + 5 + j, a + 6 + j, b + 6 + j, b + 5 + j)]
        f += [(a, a + 5, b + 5, b), (a + 4, a + 9, b + 9, b + 4)]
    top, low = (np.array(x, float) for x in rows[-1])
    e = 10 * (len(rows) - 1)
    for j, (path, wide, deep) in enumerate(fingers):
        root = (top[j] + top[j + 1] + low[j] + low[j + 1]) / 4
        r = rings([root, *path], top[j + 1] - top[j], (top[j] + top[j + 1]) / 2 - root, (0, *wide), (0, *deep))[1:]
        last = (e + j, e + j + 1, e + 6 + j, e + 5 + j)
        for ring in r:
            now = tuple(range(len(v), len(v) + 4))
            v += [tuple(c) for c in ring]
            f += [(last[k], last[(k + 1) % 4], now[(k + 1) % 4], now[k]) for k in range(4)]
            last = now
        f.append(last)
    faces(v, f, mat("skin", .46), SKIN, M, 2.6, .03, seed, "hand", recalc=True)


def hand(p, MH):
    """His right hand at the chin, its back to us; [hand] brings it up from below.

    x runs along the knuckles, from the forefinger to the little finger, y up
    the fingers and z out of the back of the hand."""
    h = p["hand"]
    if h < .02:
        return
    follow = MH @ head_matrix(NEUTRAL).inverted()
    k = 1 - h
    M = follow @ Matrix.Translation((44 - 80 * k, 76 - 560 * k, 22)) @ about((0, -560, 180), rot(-26, -6, -13 - 30 * k) @ Matrix.Scale(1.36, 4))
    suit, shirt = mat("suit", .68), mat("shirt", .6)
    # The back of the hand widens from the wrist to the row of knuckles.
    row = lambda xs, ys, top, low: ([(x, y, z) for x, y, z in zip(xs, ys, top)], [(x, y, low) for x, y in zip(xs, ys)])
    back = [row((-38, -20, 0, 20, 40), (-536,) * 5, (208, 218, 220, 216, 206), 164),
            row((-56, -28, 0, 28, 53), (-478, -476, -475, -477, -482), (218, 234, 236, 231, 216), 162),
            row((-63, -28, 1, 30, 58), (-418, -412, -412, -420, -434), (216, 230, 230, 224, 208), 166)]
    # The forefinger rests along his cheek; the others fold away from us, towards the chin.
    curl = lambda x, y, w, d=-22: ([(x, y + 30, 176), (x + 1, y + 28, 130), (x - 3, y + d, 122)], (w, w - 2, w - 6), (38, 34, 28))
    glove(back, [([(-52, -356, 214), (-55, -308, 206), (-55, -262, 190)], (28, 25, 20), (32, 28, 22)),
                 curl(-13, -414, 28), curl(16, -418, 28), curl(43, -430, 25, 4)], M, 40)
    loft(rings([(-22, -512, 184), (-68, -462, 186), (-88, -414, 180), (-92, -368, 172)], (1, .6, 0), (0, 0, 1), (54, 44, 34, 25), (44, 40, 32, 24)), M, 70)
    hull([(-50, -600, 146), (52, -600, 146), (-50, -600, 232), (52, -600, 232), (-48, -526, 150), (50, -526, 150), (-48, -526, 228), (50, -526, 228)], shirt, SHIRT, M, 3, .02, 4, "cuff")
    hull([(-68, -582, 130), (68, -584, 130), (-68, -582, 248), (68, -584, 248), (-150, -1000, 60), (60, -1000, 60), (-150, -1000, 230), (60, -1000, 240), (0, -590, 258)], suit, SUIT_L, M, 4, .08, 5, "sleeve")


# ------------------------------------------------------------------ All of him

LIFT = 62                                              # the body, nearer to the head


def figure(p, W=Matrix.Identity(4), jacket=True):
    """Builds him in the pose [p], in the world [W]; gives the matrix of the body."""
    MH = W @ body_shift(p) @ head_matrix(p)
    MB = W @ Matrix.Translation((0, LIFT, 0)) @ body_matrix(p) @ Matrix.Diagonal((1.10, 1, 1, 1))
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
    K = area("key", (900, 1250, 2300), (40, -80, 60), 1.4, 270, "#FFEFD8")
    F = area("fill", (-1500, 500, 1900), (0, -80, 60), 2.4, 95, "#FFE2C4")
    area("rim", (1500, 900, -1500), (0, 0, 0), 1.2, 90, "#9CC4FF")
    area("rim2", (-1700, 700, -1200), (0, 0, 0), 1.4, 60, "#B4CCFF")
    F.visible_glossy = K.visible_glossy = False


def frame_size(size, samples):
    reset()
    stage(size, CENTRE, HEIGHT, samples)
    lights()


MOODS = dict(
    happy=dict(nod=-3, tilt=-3, turn=30, hy=6, up_l=.44, up_r=.44, low_l=.37, low_r=.37, brow_l=6, brow_r=6, btilt_l=3, btilt_r=3, barch=.4,
               mw=1.34, smile=.80, smirk=.0, open=.64, tongue=.6, teeth=1.2, jaw=.30, cheek=1.0, by=6),
    laughing=dict(nod=-13, tilt=-6, turn=27, hy=10, up_l=.42, up_r=.42, low_l=.36, low_r=.36, brow_l=12, brow_r=12, btilt_l=6, btilt_r=6, barch=.6,
                  mw=1.36, smile=.85, smirk=0, open=1.0, tongue=1.0, teeth=1.3, jaw=.75, cheek=1.3, by=8, lean=-2, shrug=.35),
    thoughtful=dict(nod=5, tilt=5, turn=36, up_l=.30, up_r=.40, low_l=-.50, low_r=-.50, look_x=.20, look_y=.30, brow_l=-9, brow_r=14, btilt_l=-9, btilt_r=5, barch=.1,
                    mw=.72, smile=-.10, smirk=.35, press=.8, hand=1.0, lean=2),
    surprised=dict(nod=-6, tilt=0, turn=31, hy=8, up_l=.86, up_r=.86, low_l=-.84, low_r=-.84, look_x=.08, look_y=.0, pupil=.80, brow_l=30, brow_r=30, btilt_l=5, btilt_r=5, barch=.9,
                   mw=1.0, smile=-.55, smirk=.9, open=.70, round_=.30, teeth=.45, tongue=.8, jaw=.5, by=8, shrug=.3),
    proud=dict(nod=-9, tilt=-4, turn=28, hy=6, up_l=.10, up_r=.10, low_l=-.40, low_r=-.40, look_x=.10, look_y=-.12, brow_l=12, brow_r=16, btilt_l=2, btilt_r=2, barch=.6,
               mw=1.12, smile=.72, smirk=.12, cheek=.6, by=10, lean=-1.5),
    wince=dict(nod=7, tilt=8, turn=26, hx=-12, hy=-10, up_l=-.14, up_r=.02, low_l=-.12, low_r=-.30, look_x=.16, look_y=-.12, brow_l=-13, brow_r=-10, btilt_l=-15, btilt_r=-9, barch=.3,
               mw=1.22, smile=-.34, smirk=.06, open=.42, teeth=1.75, jaw=.22, cheek=1.3, shrug=1.5, by=-6))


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
