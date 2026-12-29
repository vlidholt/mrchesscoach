"""Mr. Chess Coach in his leather armchair, beside a chess table.

  blender -b -P armchair.py -- workdir still [size=1400] [samples=128]
  blender -b -P armchair.py -- workdir film [step=1]        the frames of the idle loop
  python3 armchair_pack.py workdir                          the finished files

The head, collar and tie are those of coach.py. Everything stands in the space
of the chair (x to the right, y up from his eyes, z to where he looks), which
is turned to the side and seen a little from above."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import coach
from coach import *

LEATHER, LEATHER_L, LEATHER_D = "#8E4A28", "#A65A32", "#6A331C"
WALNUT, WALNUT_L, WALNUT_D = "#543020", "#74452C", "#38200F"
IVORY, ONYX, GOLD = "#F3EAD7", "#23222A", "#D4AF6A"
FLOOR = -2450

LOOK = rot(0, 15, 0)                                   # from a little above
CHAIR = LOOK @ about((0, 0, -60), rot(31, 0, 0))       # the chair stands turned
SIT = dict(turn=5, nod=-7, tilt=-2, hy=-26, bturn=25, smile=.72, smirk=.05, look_x=.03, look_y=.04, up_l=.50, up_r=.50, brow_l=3, brow_r=3)


def leather():
    if "leather" in kit.MAT:
        return kit.MAT["leather"]
    m = mat("leather", .40, coat=.12, spec=.42, ao=.62, dark="#1C0A08")
    t = m.node_tree; n = t.nodes
    # The grain: small cells, pressed in a little.
    v = n.new("ShaderNodeTexVoronoi"); v.inputs["Scale"].default_value = 26; v.feature = "SMOOTH_F1"
    c = n.new("ShaderNodeTexCoord"); b = n.new("ShaderNodeBump")
    b.inputs["Strength"].default_value = .10; b.inputs["Distance"].default_value = .02
    t.links.new(c.outputs["Object"], v.inputs["Vector"]); t.links.new(v.outputs["Distance"], b.inputs["Height"])
    t.links.new(b.outputs[0], n["Principled BSDF"].inputs["Normal"])
    return m


def box(x, y, z, material, colour, M, bevel=20, seed=1, taper=0.0, vary=.05, extra=()):
    """A block between two corners; [taper] draws its lower end in."""
    cx, cz = sum(x) / 2, sum(z) / 2
    p = []
    for X in x:
        for Z in z:
            p += [(X, y[1], Z), (cx + (X - cx) * (1 - taper), y[0], cz + (Z - cz) * (1 - taper))]
    return hull(p + list(extra), material, colour, M, bevel, vary, seed, "box")


def limb(path, sizes, material, colour, M, seed, bevel=7, vary=.07, sides=6):
    """An arm or a leg: faceted pieces from joint to joint. [sizes] are (width, depth) at every joint."""
    q = [np.array(v, float) for v in path]
    for i in range(len(q) - 1):
        a, b = q[i], q[i + 1]
        t = (b - a) / np.linalg.norm(b - a)
        side = np.cross(t, (0.02, .1, 1.0)); side /= np.linalg.norm(side)
        up = np.cross(side, t)
        pts = []
        for c, (w, d), out in ((a, sizes[i], -.16), (b, sizes[i + 1], .16)):
            for k in range(sides):
                an = 2 * PI * k / sides + PI / sides
                pts.append(c + side * math.cos(an) * w + up * math.sin(an) * d)
            pts.append(c + t * out * w * 2)
        hull(pts, material, colour, M, bevel, vary, seed + i, "limb")


def chair(M):
    m, w = leather(), mat("walnut", .38, coat=.3, spec=.4, ao=.5, dark="#120805")
    box((-690, 690), (-2330, -1900), (-660, 640), m, LEATHER, M, 22, 1)
    # The seat, and its cushion with a soft front.
    box((-405, 405), (-1905, -1610), (-420, 700), m, LEATHER, M, 46, 2, extra=[(0, -1585, 200), (0, -1750, 724)])
    # The back leans away; its cushion bulges.
    hull([(-610, -1650, -330), (610, -1650, -330), (-610, -1650, -700), (610, -1650, -700), (-600, -640, -560), (600, -640, -560), (-600, -640, -860), (600, -640, -860), (-440, -470, -590), (440, -470, -590), (-440, -470, -850), (440, -470, -850)],
         m, LEATHER, M, 40, .06, 3, "back")
    hull([(-420, -1640, -260), (420, -1640, -260), (-470, -700, -500), (470, -700, -500), (-340, -560, -530), (340, -560, -530), (0, -1050, -350), (-420, -1640, -420), (420, -1640, -420), (-470, -700, -640), (470, -700, -640), (-300, -1250, -300), (300, -1250, -300)],
         m, LEATHER_L, M, 30, .08, 4, "cushion")
    for s in (-1, 1):
        # The arms: a panel, and a roll on top.
        box(sorted((s * 430, s * 720)), (-2330, -1380), (-690, 690), m, LEATHER, M, 24, 5 + s)
        x0, x1 = 400, 790
        hull([(s * x0, -1440, z) for z in (-640, 750)] + [(s * x1, -1440, z) for z in (-640, 750)] + [(s * x0, -1270, z) for z in (-640, 750)] + [(s * x1, -1290, z) for z in (-640, 750)]
             + [(s * (x0 + 90), -1180, z) for z in (-640, 720)] + [(s * (x1 - 90), -1185, z) for z in (-640, 720)], m, LEATHER_L, M, 24, .05, 7 + s, "roll")
        box(sorted((s * 480, s * 672)), (-2270, -1500), (690, 722), m, LEATHER_D, M, 14, 9 + s)
        for z in ((-600, -440), (440, 600)):
            box(sorted((s * 520, s * 680)), (FLOOR, -2325), z, w, WALNUT_D, M, 9, 11, taper=.28)


def lathe(profile, at, material, colour, M, sides=8, turn=0.0, seed=1):
    """A turned chess piece: rings of [sides] flat faces."""
    n = len(profile)
    v = [(at[0] + r * math.cos(2 * PI * k / sides + turn), at[1] + y, at[2] + r * math.sin(2 * PI * k / sides + turn)) for r, y in profile for k in range(sides)]
    f = [(i * sides + k, (i + 1) * sides + k, (i + 1) * sides + (k + 1) % sides, i * sides + (k + 1) % sides) for i in range(n - 1) for k in range(sides)]
    f += [tuple(range(sides)), tuple(reversed(range((n - 1) * sides, n * sides)))]
    return faces(v, f, material, colour, M, 2.0, .05, seed, "piece", segments=1)


FOOT = [(38, 0), (38, 12), (31, 24), (22, 34)]
TOPS = dict(
    pawn=[(15, 62), (24, 68), (15, 74), (22, 86), (22, 98), (11, 110)],
    rook=[(18, 78), (28, 88), (28, 116), (20, 116), (20, 108)],
    bishop=[(14, 84), (25, 92), (15, 99), (24, 114), (19, 134), (9, 146), (9, 156)],
    queen=[(15, 104), (27, 114), (16, 122), (30, 152), (20, 154), (9, 166)],
    king=[(16, 110), (29, 120), (18, 128), (29, 158), (17, 168), (8, 170)])


def piece(kind, colour, at, M, turn=0.0):
    white = colour == "w"
    m = mat("ivory", .30, coat=.35, sss=.08, spec=.45, ao=.4, dark="#5A4A3A") if white else mat("onyx", .24, coat=.6, spec=.5, ao=.3)
    c = IVORY if white else ONYX
    if kind == "knight":
        lathe(FOOT + [(25, 44)], at, m, c, M, 8, turn)
        a = turn
        p = lambda u, y, t: (at[0] + u * math.cos(a) - t * math.sin(a), at[1] + y, at[2] + u * math.sin(a) + t * math.cos(a))
        hull([p(u, y, t * k) for u, y, k in ((-24, 40, 15), (20, 40, 15), (-28, 88, 12), (12, 80, 14), (-14, 130, 9), (8, 128, 10)) for t in (-1, 1)], m, c, M, 2.4, .06, 3)
        hull([p(u, y, t * k) for u, y, k in ((-6, 128, 11), (10, 134, 10), (42, 104, 8), (38, 88, 8), (6, 92, 13)) for t in (-1, 1)], m, c, M, 2.4, .06, 4)
        for t in (-1, 1):
            hull([p(-8, 124, t * 3), p(6, 126, t * 3), p(-8, 124, t * 11), p(6, 126, t * 11), p(-4, 144, t * 7)], m, c, M, 1.4, .06, 5)
        return
    lathe(FOOT + TOPS[kind], at, m, c, M, 8, PI / 8, seed=len(kind))
    if kind == "king":
        for b in ((-4, 4, 168, 200), (-13, 13, 180, 188)):
            box((at[0] + b[0], at[0] + b[1]), (at[1] + b[2], at[1] + b[3]), (at[2] - 4, at[2] + 4), m, c, M, 1.2)


TABLE = (290, -1330, 1420)  # the middle of the table's top
HALF, CELL = 500, 104
GAME = [("king", "b", 0, 0), ("rook", "b", 3, 0), ("pawn", "b", 1, 1), ("pawn", "b", 5, 1), ("bishop", "b", 2, 2), ("knight", "b", 5, 2), ("pawn", "b", 2, 3), ("queen", "b", 7, 1),
        ("pawn", "w", 3, 4), ("knight", "w", 5, 5), ("pawn", "w", 1, 5), ("pawn", "w", 6, 6), ("bishop", "w", 4, 5), ("queen", "w", 3, 6), ("king", "w", 6, 7), ("rook", "w", 4, 7), ("pawn", "w", 7, 6)]


def square(i, j):
    """The middle of a square; row 0 is his side."""
    return (TABLE[0] + (i - 3.5) * CELL, TABLE[1] + 52, TABLE[2] + (j - 3.5) * CELL)


def table(M):
    w = mat("walnut", .38, coat=.3, spec=.4, ao=.5, dark="#120805")
    g = mat("gold", .28, metal=1.0, ao=.2)
    x, y, z = TABLE
    box((x - HALF, x + HALF), (y - 46, y), (z - HALF, z + HALF), w, WALNUT_L, M, 10, 3)
    box((x - HALF + 50, x + HALF - 50), (y - 140, y - 40), (z - HALF + 50, z + HALF - 50), w, WALNUT, M, 6, 4)
    for sx in (-1, 1):
        for sz in (-1, 1):
            cx, cz = x + sx * (HALF - 86), z + sz * (HALF - 86)
            box((cx - 46, cx + 46), (FLOOR, y - 60), (cz - 46, cz + 46), w, WALNUT_L, M, 8, 6 + sx + sz, taper=.38)
            box((cx - 32, cx + 32), (FLOOR - 2, FLOOR + 62), (cz - 32, cz + 32), g, GOLD, M, 5, 2, taper=.06)
    # The board lies on it.
    b = 4 * CELL
    box((x - b - 44, x + b + 44), (y, y + 44), (z - b - 44, z + b + 44), w, WALNUT_D, M, 9, 5)
    for t in (-1, 1):
        box((x - b - 13, x + b + 13), (y + 40, y + 49), sorted((z + t * (b + 5), z + t * (b + 13))), g, GOLD, M, 1.5)
        box(sorted((x + t * (b + 5), x + t * (b + 13))), (y + 40, y + 49), (z - b - 13, z + b + 13), g, GOLD, M, 1.5)
    light, dark = mat("maple", .32, coat=.3, ao=.35, dark="#3A2119"), mat("tile", .32, coat=.3, ao=.35)
    for i in range(8):
        for j in range(8):
            cx, cy, cz = square(i, j)
            on = (i + j) % 2 == 0
            box((cx - 51, cx + 51), (cy - 16, cy), (cz - 51, cz + 51), light if on else dark, "#E3D2B0" if on else WALNUT_L, M, 2.5, i * 8 + j, vary=.09)
    for kind, c, i, j in GAME:
        piece(kind, c, square(i, j), M, .35 if c == "b" else PI - .1)


def torso(p, B, C):
    """The jacket down to the lap, in the space of the body [B]; arms and legs in that of the chair [C]."""
    suit = mat("suit", .68, spec=.3, sheen=.12, ao=.45, dark="#050818")
    skin, shirt, shoe = mat("skin", .46), mat("shirt", .6), mat("shoe", .22, coat=.6, spec=.5, ao=.3)
    gold = mat("gold", .28, metal=1.0, ao=.2)
    b = p["breath"] * 9
    for s in (-1, 1):
        hull([(s * 118, -428, -40), (s * 120, -430, -130), (s * 320, -508, -10), (s * 326, -512, -130), (s * 366, -590, -20), (s * 366, -590, -140), (s * 330, -800, 80 + b), (s * 330, -800, -200), (s * 268, -1130, 96), (s * 268, -1130, -190),
              (s * 6, -1130, 206 + b * .5), (s * 100, -800, 170 + b), (s * 150, -520, 90), (s * 285, -610, 112 + b), (s * 30, -500, -200), (s * 30, -1130, -220)], suit, SUIT, B, 8, .08, 13 + s, "chest")
        # The shoulder carries the sleeve.
        hull([(s * 230, -486, -20), (s * 235, -490, -130), (s * 345, -520, 0), (s * 350, -524, -140), (s * 432, -600, -12), (s * 434, -606, -138), (s * 426, -740, -26), (s * 426, -740, -134), (s * 300, -780, 30), (s * 300, -780, -170), (s * 340, -640, 66)], suit, SUIT, B, 9, .07, 33 + s, "shoulder")
        z = 14 if s > 0 else 0
        hull([(-s * 24, -1010, 196 + z), (s * 262, -1080, 98), (s * 268, -1100, -190), (0, -1080, -220), (s * 330, -1500, 150), (s * 335, -1500, -210), (0, -1500, -240), (-s * 14, -1440, 262 + z), (s * 90, -1530, 270 + z), (s * 250, -1520, 236)], suit, SUIT, B, 8, .08, 23 + s, "skirt")
        L = [(s * 134, -424, -30), (s * 190, -462, 40), (s * 262, -528, 126 + b), (s * 192, -552, 148 + b), (s * 256, -596, 152 + b), (s * 150, -820, 190 + b), (s * -8, -1040, 222 + b * .6 + z), (s * 30, -960, 214 + b * .6 + z), (s * 106, -640, 176 + b), (s * 134, -490, 104)]
        f = [(0, 1, 9), (1, 2, 3, 8, 9), (3, 4, 8), (4, 5, 7, 8), (5, 6, 7)]
        n = len(L)
        back = [(x, y, zz - 26) for x, y, zz in L]
        f = f + [((i + 1) % n, i, n + i, n + (i + 1) % n) for i in range(n)]
        if s > 0:
            f = [tuple(reversed(q)) for q in f]
        faces(L + back, f, suit, SUIT_L, B, 5, .07, 17 + s, "lapel")
        box(sorted((s * 150, s * 268)), (-1330, -1286), (150, 218), suit, SUIT_L, B, 5, 3)
    hull([(-140, -600, 70), (140, -600, 70), (-120, -600, 112), (120, -600, 112), (0, -600, 128), (-150, -800, 136), (150, -800, 136), (0, -800, 166), (-60, -1050, 180), (60, -1050, 180), (0, -1060, 210)], shirt, SHIRT, B, 2, .02, 3, "shirt")
    for y in (-690, -800, -910):
        lathe([(9, 0), (9, 4), (5, 6)], (0, 0, 0), gold, GOLD, B @ Matrix.Translation((0, y, 146 + (-y - 690) * .19)) @ Matrix.Rotation(PI / 2, 4, "X"), 8)
    # A folded cloth in the breast pocket, and the buttons.
    hull([(196, -700, 140 + b), (262, -690, 118 + b), (200, -652, 152 + b), (222, -634, 148 + b), (240, -650, 142 + b), (258, -630, 132 + b), (196, -700, 172 + b), (262, -690, 156 + b)], shirt, SHIRT, B, 3, .03, 5)
    for y in (-1096, -1210):
        lathe([(15, 0), (15, 7), (9, 9)], (0, 0, 0), gold, GOLD, B @ Matrix.Translation((22, y, 236 - (y + 1096) * .18)) @ Matrix.Rotation(PI / 2, 4, "X"), 8)

    to = C.inverted() @ B
    # The right arm rests on the chair; the left one is about to move a rook.
    for s, elbow, wrist in ((-1, (-600, -1085, 60), (-588, -1120, 470)), (1, (600, -1040, 380), REACH[0])):
        sh = to @ Vector((s * 352, -690, -74))
        e, w = np.array(elbow, float), np.array(wrist, float)
        limb([sh, e, w], [(108, 100), (90, 86), (66, 60)], suit, SUIT, C, 40 + s)
        t = (w - e) / np.linalg.norm(w - e)
        limb([w + t * 4, w + t * 40], [(56, 50), (54, 47)], shirt, SHIRT, C, 3, 4, .02)
    # Hips and legs.
    hull([(-300, -1430, 180), (300, -1430, 180), (-330, -1480, -240), (330, -1480, -240), (-320, -1620, 160), (320, -1620, 160), (-320, -1620, -220), (320, -1620, -220)], suit, SUIT_D, C, 12, .06, 4, "hips")
    for s in (-1, 1):
        k, a = (s * 205, -1500, 760), (s * 215 + (20 if s > 0 else -10), -2310, 800 + (90 if s > 0 else 0))
        limb([(s * 165, -1500, 40), k, a], [(150, 122), (118, 112), (84, 92)], suit, SUIT, C, 50 + s, 10)
        x, z = a[0], a[2]
        limb([(x, -2350, z), (x, -2392, z + 20)], [(52, 58), (50, 56)], suit, SUIT_D, C, 3, 4)
        hull([(x - 66, FLOOR, z - 86), (x + 66, FLOOR, z - 86), (x - 60, -2350, z - 70), (x + 60, -2350, z - 70), (x - 78, FLOOR, z + 160), (x + 78, FLOOR, z + 160), (x - 62, -2345, z + 60), (x + 62, -2345, z + 60), (x - 44, FLOOR, z + 262), (x + 44, FLOOR, z + 262), (x - 46, -2404, z + 236), (x + 46, -2404, z + 236)],
             shoe, "#141726", C, 9, .06, 8, "shoe")


REACH = ((462, -1062, 772), square(3, 0))  # his left wrist, and the rook he holds


def finger(path, w, M, seed):
    digit(path, w, w * .94, M, seed)


def hands(p, C):
    skin = mat("skin", .46)
    # The right one hangs over the end of the arm of the chair.
    x, y, z = -588, -1126, 520
    hull([(x - 44, y - 34, z), (x + 44, y - 34, z), (x - 42, y + 34, z), (x + 40, y + 34, z), (x - 76, y - 26, z + 130), (x + 76, y - 30, z + 130), (x - 74, y + 22, z + 126), (x + 74, y + 20, z + 126), (x, y + 46, z + 80)], skin, SKIN, C, 7, .04, 3, "palm")
    t = p.get("tap", 0.0)
    for i, (dx, ln) in enumerate(((-57, 82), (-19, 98), (19, 102), (57, 92))):
        lift = 26 * t if i == 2 else 12 * t if i == 1 else 0
        finger([(x + dx, y - 6, z + 118), (x + dx * 1.12, y - 26 + lift, z + 118 + ln * .82), (x + dx * 1.15, y - 26 - ln * .62 + lift * 1.6, z + 128 + ln * 1.10), (x + dx * 1.12, y - 40 - ln * 1.16 + lift * 1.4, z + 118 + ln * 1.02)], 40, C, 30 + 4 * i)
    finger([(x + 48, y - 14, z + 30), (x + 104, y - 26, z + 84), (x + 118, y - 44, z + 150)], 38, C, 60)
    # The left one holds the head of the rook between thumb and forefinger.
    w, r = np.array(REACH[0], float), np.array(REACH[1], float) + (0, 116, 0)
    a = w + (np.array((r[0], r[1] + 96, r[2])) - w) * .28
    d = np.array((r[0], r[1] + 94, r[2] - 44)) - a
    ln = np.linalg.norm(d); d /= ln
    side = np.cross((0, 1, 0), d); side /= np.linalg.norm(side)
    up = np.cross(d, side)
    q = lambda u, v, h: tuple(a + side * u + up * v + d * h)
    L = min(135, ln)
    hull([q(-42, -32, 0), q(42, -32, 0), q(-40, 32, 0), q(40, 32, 0), q(-72, -28, L), q(72, -28, L), q(-70, 24, L), q(70, 24, L), q(0, 46, L * .6)], skin, SKIN, C, 7, .04, 5, "palm")
    for i, u in enumerate((-54, -18, 18, 54)):
        # The forefinger is the one next to the thumb, towards his middle.
        b = np.array(q(u, 0, L - 8))
        tip = r + side * (u * .30 + 8) + d * (26 + 4 * i) + (0, -26 + 16 * (i > 1), 0)
        mid = (b + tip) / 2 + np.array((0, 30, 0)) + d * 36
        finger([b, mid, tip], 41, C, 70 + 3 * i)
    b = np.array(q(-52, -20, L * .35))
    tip = r - d * 30 + side * -8 + (0, -30, 0)
    finger([b, (b + tip) / 2 + side * -26 + (0, -4, 0), tip], 37, C, 90)


def shadow(M):
    """The floor takes nothing but his shadow."""
    o = faces([(-4000, FLOOR, -4000), (4000, FLOOR, -4000), (4000, FLOOR, 5000), (-4000, FLOOR, 5000)], [(3, 2, 1, 0)], mat("floor", .9, ao=0), "#808080", M, 0, 0)
    o.is_shadow_catcher = True


def scene(p, floor=False):
    p = {**NEUTRAL, **SIT, **p}
    B = figure(p, LOOK @ Matrix.Translation((0, -LIFT, 0)), jacket=False)
    torso(p, B, CHAIR)
    hands(p, CHAIR)
    chair(CHAIR); table(CHAIR)
    if floor:
        shadow(CHAIR)


LOOP = 72


def idle(i):
    """He breathes, looks at the board and back at you, taps a finger once and blinks."""
    t = i / LOOP
    a = 2 * PI * t
    s, c = math.sin(a), (1 - math.cos(a)) / 2
    q = float(smooth(.36, .42, t) * smooth(.80, .74, t))
    h = float(smooth(.35, .50, t) * smooth(.92, .74, t))
    p = {**NEUTRAL, **SIT}
    for n, v in dict(breath=c, by=5 * c, hy=2 * c, tilt=1.2 * s, turn=1.2 * s + 5 * h, nod=6 * h + .8 * c, look_x=.16 * q, look_y=-.34 * q, up_l=-.08 * q, up_r=-.08 * q, brow_l=3 * h, brow_r=3 * h).items():
        p[n] += v
    p["tap"] = math.exp(-((t - .16) / .022) ** 2) + math.exp(-((t - .25) / .022) ** 2)
    coach.lids(p, i, 25); coach.lids(p, i, 54)
    return coach.tidy(p)


def light():
    k = 2.5
    world("#A9B4D8", .50)
    to = (150, -1100, 300)
    at = lambda x, y, z: (to[0] + x * k, to[1] + y * k, to[2] + z * k)
    area("key", at(-620, 1500, 1900), to, 4.2, 235 * k * k, "#FFEFDC")
    F = area("fill", at(1900, 450, 1500), to, 5.5, 105 * k * k, "#FFDDB8")
    area("rim", at(1500, 1000, -1500), to, 3.0, 110 * k * k, "#9CC4FF")
    area("rim2", at(-1700, 800, -1200), to, 3.5, 45 * k * k, "#C4D2F4")
    F.visible_glossy = False


CENTRE, HEIGHT, ASPECT = (420, -1345, 0), 3560, .86


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    work, what = a[0], a[1]
    o = dict(q.split("=") for q in a[2:])
    size = int(o.get("size", 1400))
    reset()
    stage(size, CENTRE, HEIGHT, int(o.get("samples", 128)), 19.0, int(round(size * ASPECT / 2)) * 2)
    light()

    def take(name, p, floor=False):
        to = os.path.join(work, name + ".png")
        if what == "film" and os.path.exists(to):
            return
        clear_objects()
        scene(p, floor)
        bpy.context.scene.render.filepath = to
        bpy.ops.render.render(write_still=True)
    if what == "still":
        take("armchair", {})
        take("armchair_floor", {}, True)
    else:
        for i in range(0, LOOP, int(o.get("step", 1))):
            take(f"idle_{i:03}", idle(i))


if __name__ == "__main__":
    main()
