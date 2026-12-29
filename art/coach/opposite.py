"""You sit opposite Mr. Chess Coach: the first page of the game.

  blender -b -P opposite.py -- workdir board|table|chair [size=1600] [samples=128]
  blender -b -P opposite.py -- workdir coach [step=1] [size=1000]   the frames of the idle loop
  blender -b -P opposite.py -- workdir flight [size=800]            the camera rises over the board
  python3 opposite_pack.py workdir                                  the finished files

All pictures are taken by one camera, so they lie on top of each other: the
chair, the table, the board with its pieces, and he on top, cut out where
something stands in front of him. Everything of his is in the space of the
head (x to the right, y up from his eyes, z towards us); the board and the
pieces come from ../pieces, where one square is 1."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "../pieces"))
import kit as pieces_kit
import shapes
for n in ("kit", "shapes", "solid"):
    sys.modules.pop(n, None)
sys.path.insert(0, HERE)
import coach
from coach import *

LEATHER, LEATHER_L, LEATHER_D = "#8E4A28", "#A65A32", "#6A331C"
WALNUT, WALNUT_L, WALNUT_D = "#543020", "#74452C", "#38200F"
IVORY, ONYX, GOLD = "#F3EAD7", "#23222A", "#D4AF6A"
FLOOR = -2450

TABLE = -985                                           # the height of the table's top
CELL = 150
BOARD = (0, TABLE + 58, 1150)                          # the middle of the squares
CHAIR = Matrix.Translation((0, -40, -40))
SIT = dict(turn=9, nod=2, tilt=-3, hy=-10, bturn=9, lean=0, smile=.66, smirk=.10, look_x=-.10, look_y=.02, up_l=.50, up_r=.50, brow_l=3, brow_r=5)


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
    """A turned button: rings of [sides] flat faces."""
    n = len(profile)
    v = [(at[0] + r * math.cos(2 * PI * k / sides + turn), at[1] + y, at[2] + r * math.sin(2 * PI * k / sides + turn)) for r, y in profile for k in range(sides)]
    f = [(i * sides + k, (i + 1) * sides + k, (i + 1) * sides + (k + 1) % sides, i * sides + (k + 1) % sides) for i in range(n - 1) for k in range(sides)]
    f += [tuple(range(sides)), tuple(reversed(range((n - 1) * sides, n * sides)))]
    return faces(v, f, material, colour, M, 2.0, .05, seed, "button", segments=1)


def square(i, j):
    """The middle of a square; row 0 is his side."""
    return (BOARD[0] + (i - 3.5) * CELL, BOARD[1], BOARD[2] + (j - 3.5) * CELL)


def table(M):
    w = mat("walnut", .38, coat=.3, spec=.4, ao=.5, dark="#120805")
    # Eight-sided, with a rounded edge.
    ring = lambda k, y: [(BOARD[0] + sx * x * k, y, BOARD[2] + sz * z * k) for x, z in ((1000, 330), (900, 640), (640, 850)) for sx in (-1, 1) for sz in (-1, 1)]
    hull(ring(1.0, TABLE - 20) + ring(.985, TABLE) + ring(.985, TABLE - 70), w, WALNUT_L, M, 9, .05, 3, "top")
    hull(ring(.90, TABLE - 66) + ring(.88, TABLE - 190), w, WALNUT, M, 6, .05, 4, "under")


def world_of_board():
    """From the space of ../pieces to the world of the scene."""
    x, y, z = BOARD
    return Matrix.Translation(Vector((x, -z, y)) * kit.S) @ Matrix.Scale(CELL * kit.S, 4)


def chess(standing=True):
    """The board of the game itself, and everyone where a game begins."""
    before = set(bpy.data.objects)
    src = open(os.path.join(HERE, "../pieces/board.py")).read().split("# Light that is the same everywhere")[0]
    argv, sys.argv = sys.argv, ["board.py", "--", "16"]
    sys.modules["kit"] = pieces_kit
    exec(compile(src.replace("reset(samples)", ""), "board.py", "exec"), {"__name__": "board", "__file__": os.path.join(HERE, "../pieces/board.py")})
    sys.modules["kit"] = kit
    sys.argv = argv
    if standing:
        looks = {"w": pieces_kit.ivory() + pieces_kit.cut_shade("w"), "b": pieces_kit.ebony() + pieces_kit.cut_shade("b")}
        # The cut in the bishop would look black from here.
        looks["w"][2].node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = .45
        for side in "wb":
            for i, k in enumerate("rnbqkbnr" + "p" * 8):
                kind = dict(k="king", q="queen", r="rook", b="bishop", n="knight", p="pawn")[k]
                m = looks[side]
                o = shapes.build(kind, m[:2] * 2 if k == "k" else m, False, .0085, 33)
                row = i // 8 if side == "w" else 7 - i // 8
                o.matrix_world = Matrix.Translation((i % 8 - 3.5, row - 3.5, 0)) @ Matrix.Rotation(PI if side == "b" else 0, 4, "Z") @ o.matrix_world
    bpy.context.view_layer.update()
    new = [o for o in bpy.data.objects if o not in before]
    for o in new:
        o.matrix_world = world_of_board() @ o.matrix_world
    return new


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
    # The right arm lies on the table; the left hand is on one of his pieces.
    for s, elbow, wrist in ((-1, (-640, TABLE + 60, 230), (-392, TABLE + 62, 392)), (1, (700, TABLE + 96, 250), tuple(LEFT @ Vector((0, 172, -168))))):
        sh = to @ Vector((s * 352, -676, -60))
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


RIGHT = Matrix.Translation((-392, TABLE + 34, 392)) @ rot(57, 0, 0)
LEFT = Matrix.Translation(Vector(square(6, 0)) + Vector((0, .84 * CELL, -6))) @ rot(-34, 0, 0)


def hands(p, C):
    # The right one lies on the table.
    row = lambda xs, zs, top, low: ([(a, h, c) for a, c, h in zip(xs, zs, top)], [(a, low, c) for a, c in zip(xs, zs)])
    back = [row((-44, -24, 0, 24, 44), (0,) * 5, (44, 56, 59, 56, 44), -4),
            row((-68, -34, 0, 34, 64), (66, 70, 72, 70, 64), (38, 58, 62, 58, 40), -22),
            row((-80, -39, 0, 39, 77), (112, 126, 132, 128, 116), (20, 36, 39, 36, 22), -28)]
    t = p.get("tap", 0.0)
    fs = []
    for i, (dx, ln) in enumerate(((-60, 84), (-20, 104), (20, 112), (58, 100))):
        lift = 40 * t if i == 2 else 22 * t if i == 1 else 0
        fs.append(([(dx * 1.12, 8 + lift * .6, 122 + ln * .70), (dx * 1.20, -4 + lift, 124 + ln * 1.22), (dx * 1.24, -18 + lift, 122 + ln * 1.72)], (35, 32, 27), (36, 32, 24)))
    glove(back, fs, C @ RIGHT, 30)
    loft(rings([(34, 6, 24), (92, -2, 66), (126, -10, 112), (146, -18, 160)], (.8, 0, -.6), (0, 1, 0), (56, 46, 38, 28), (42, 38, 32, 24)), C @ RIGHT, 60)
    # The left one comes down on a piece: a sloping back, fingers that drop from the knuckles, the thumb apart.
    q = lambda a, u, b: (b, u, a)
    line = lambda bs, a, top, a1, low: ([q(a, h, b) for b, h in zip(bs, top)], [q(a1, low, b) for b in bs])
    back = [line((-34, -18, 0, 18, 34), -166, (186, 198, 200, 198, 188), -160, 146),
            line((-54, -28, 0, 26, 50), -80, (186, 206, 209, 204, 184), -84, 142),
            line((-66, -33, 0, 32, 62), -4, (166, 182, 184, 178, 158), -34, 120),
            line((-64, -31, 1, 32, 60), 26, (134, 142, 142, 136, 124), -12, 104)]
    fs = []
    for b, b1, out, end in ((-48, -31, 0, -6), (-15, -9, 7, 0), (17, 12, 4, 2), (46, 31, -6, 14)):
        fs.append(([q(27 + out, 84, b * .5 + b1 * .5), q(24 + out, 38, b1 * 1.1), q(12 + out * .5, end, b1)], (30, 28, 23), (36, 32, 25)))
    glove(back, fs, C @ LEFT, 70)
    loft(rings([q(-140, 168, -18), q(-112, 124, -58), q(-84, 72, -70), q(-60, 24, -66)], (.2, 0, 1), (-1, 0, 0), (62, 50, 38, 26), (40, 38, 32, 24)), C @ LEFT, 90)


def him(p):
    p = {**NEUTRAL, **SIT, **p}
    B = figure(p, Matrix.Translation((0, -LIFT, 0)), jacket=False)
    torso(p, B, Matrix.Identity(4))
    hands(p, Matrix.Identity(4))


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
    k = 2.2
    world("#A9B4D8", .40)
    to = (0, -700, 700)
    at = lambda x, y, z: (to[0] + x * k, to[1] + y * k, to[2] + z * k)
    area("key", at(-900, 1500, 1300), to, 4.0, 150 * k * k, "#FFEFDC")
    F = area("fill", at(1500, 700, 1700), to, 5.5, 62 * k * k, "#FFDDB8")
    area("rim", at(1300, 900, -1300), to, 3.0, 120 * k * k, "#9CC4FF")
    area("rim2", at(-1500, 800, -1200), to, 3.5, 70 * k * k, "#C4D2F4")
    F.visible_glossy = False


SEAT, AIM, LENS = (0, 560, 4500), (0, -640, 640), 58


def eye(t=0.0):
    """The camera: at 0 where we sit, at 1 straight above the board, which then fills the picture."""
    w = lambda v: Vector((v[0], -v[2], v[1])) * kit.S
    cam = bpy.context.scene.camera
    a, b = Vector(SEAT), Vector(AIM)
    c = Vector(BOARD)
    e = t * t * (3 - 2 * t)
    # Around the middle of the board, and farther away with a longer lens.
    aim = b.lerp(c, e)
    d0 = a - b
    far = d0.length * (1 + 1.6 * e)
    high = math.atan2(d0.y, d0.z) * (1 - e) + PI / 2 * e
    at = aim + Vector((0, math.sin(high), math.cos(high))) * far
    wide0 = d0.length * 36 / LENS                      # what the picture spans at the aim
    wide = wide0 * (1 - e) + CELL * 8 / .89 * e
    cam.location = w(at)
    z = (w(at) - w(aim)).normalized()
    x = Vector((1, 0, 0)); y = z.cross(x)
    cam.rotation_euler = Matrix((x, y, z)).transposed().to_euler()
    cam.data.sensor_fit, cam.data.sensor_width, cam.data.lens = "HORIZONTAL", 36, 36 * far / wide
    cam.data.clip_end = 400
    bpy.context.view_layer.update()


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    work, what = a[0], a[1]
    o = dict(q.split("=") for q in a[2:])
    size = int(o.get("size", dict(coach=1000, flight=800).get(what, 1600)))
    os.makedirs(work, exist_ok=True)
    reset()
    stage(size, (0, 0, 0), 1000, int(o.get("samples", 64 if what in ("coach", "flight") else 128)))
    light(); eye()
    M = Matrix.Identity(4)

    def take(name):
        to = os.path.join(work, name + ".png")
        bpy.context.scene.render.filepath = to
        bpy.ops.render.render(write_still=True)

    if what == "chair":
        chair(CHAIR); take("chair")
    elif what == "table":
        # With the shadow of the board, but without the board.
        table(M)
        for b in chess(): b.visible_camera = False
        take("table")
    elif what == "board":
        chess(); take("board")
    elif what == "all":
        chair(CHAIR); table(M); chess(); him({}); take("all")
    elif what == "flight":
        chess()
        n = int(o.get("frames", 20))
        for i in range(n):
            eye(i / (n - 1)); take(f"flight_{i:02}")
    else:
        chair(CHAIR); table(M); chess()
        still = set(bpy.data.objects)
        for b in still: b.is_holdout = b.type == "MESH"
        for i in range(0, LOOP, int(o.get("step", 1))):
            if os.path.exists(os.path.join(work, f"idle_{i:03}.png")):
                continue
            for b in [b for b in bpy.data.objects if b not in still]:
                me = b.data; bpy.data.objects.remove(b); bpy.data.meshes.remove(me)
            him(idle(i)); take(f"idle_{i:03}")


if __name__ == "__main__":
    main()
