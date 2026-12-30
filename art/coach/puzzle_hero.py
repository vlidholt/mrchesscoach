"""The coach over a puzzle: the picture on the page of the checkmate puzzles.

  blender -b -P puzzle_hero.py -- workdir all|desk [size=1600] [samples=128]
  blender -b -P puzzle_hero.py -- workdir coach [step=1] [size=1000] [from=0] [to=72]
  python3 puzzle_hero_pack.py workdir

He sits at the table of opposite.py with his chin in his hand and looks at the
beaten king that lies in front of him. desk is the chair, the table and the
pieces; the frames of coach lie on top of it, cut out where a piece stands in
front of him."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import opposite as O
from opposite import *

POSE = dict(turn=4, nod=9, tilt=7, hx=-6, hy=-26, bturn=6, lean=2, smile=.62, smirk=.30, press=.2, look_x=.10, look_y=-.30, up_l=.34, up_r=.42, brow_l=1, brow_r=16, btilt_l=-3, btilt_r=4, barch=.3)
LOOP = 72


def thinking(i):
    """He looks at the king, then up at you with a raised eyebrow, and back."""
    t = i / LOOP
    a = 2 * PI * t
    s, c = math.sin(a), (1 - math.cos(a)) / 2
    q = float(smooth(.34, .44, t) * smooth(.86, .76, t))
    p = {**NEUTRAL, **POSE}
    for n, v in dict(breath=c, by=4 * c, tilt=1.3 * s, turn=1.0 * s + 2 * q, nod=1.2 * c - 5 * q, look_x=-.10 * q, look_y=.34 * q, up_l=.12 * q, up_r=.12 * q, brow_l=4 * q, brow_r=7 * q, smile=.22 * q).items():
        p[n] += v
    p["drum"] = math.exp(-((t - .12) / .02) ** 2) + math.exp(-((t - .20) / .02) ** 2)
    coach.lids(p, i, 23); coach.lids(p, i, 58)
    return coach.tidy(p)


ELBOW = (-318, TABLE + 66, 330)


def raised(p, C):
    """His right arm stands on the table and holds his chin."""
    suit, shirt, skin = mat("suit", .68, spec=.3, sheen=.12, ao=.45, dark="#050818"), mat("shirt", .6), mat("skin", .46)
    MH = C @ Matrix.Translation((0, -LIFT, 0)) @ coach.body_shift(p) @ coach.head_matrix(p)
    # The hand: its frame has y up the fingers, z out of the back, x along the knuckles.
    chin = MH @ Vector((-34, -322, 150))
    e = Vector(ELBOW)
    y = (chin - e).normalized()
    z = Vector((-.42, 0, .9)); z = (z - y * z.dot(y)).normalized()
    x = y.cross(z)
    R = Matrix((x, y, z)).transposed().to_4x4()
    M = Matrix.Translation(chin) @ R @ Matrix.Scale(1.06, 4)
    row = lambda xs, ys, top, low: ([(a, b, c) for a, b, c in zip(xs, ys, top)], [(a, b, low) for a, b in zip(xs, ys)])
    back = [row((-42, -22, 0, 22, 44), (-152,) * 5, (34, 44, 46, 42, 32), -18),
            row((-60, -30, 0, 30, 57), (-90, -88, -87, -89, -94), (38, 54, 56, 51, 36), -22),
            row((-68, -31, 1, 33, 63), (-26, -20, -20, -28, -42), (32, 47, 48, 42, 26), -18)]
    curl = lambda a, b, w, lift=0: ([(a, b + 32, 2), (a + 1, b + 34, -50), (a - 2, b - 16 + lift, -64)], (w, w - 2, w - 6), (38, 34, 28))
    # The forefinger lies along his cheek, the others are folded under the chin.
    glove(back, [([(-60, 38, 30), (-64, 92, 26), (-66, 142, 14)], (30, 27, 22), (33, 29, 23)), curl(-15, -20, 31), curl(17, -24, 31), curl(47, -38, 28, 6)], M, 40)
    loft(rings([(-26, -124, 0), (-78, -70, 0), (-98, -20, -8), (-100, 28, -20)], (1, .6, 0), (0, 0, 1), (56, 46, 36, 27), (46, 42, 34, 26)), M, 70)
    w = M @ Vector((0, -158, 8))
    t = (w - e).normalized()
    limb([w - t * 34, w + t * 14], [(62, 56), (60, 54)], shirt, SHIRT, Matrix.Identity(4), 3, 4, .02)
    return np.array(w - t * 24), np.array(e)


def torso(p, B, C):
    """As in opposite.py, but his right arm goes up."""
    src = O.torso
    real = O.sleeve
    wrist, elbow = raised(p, C)
    done = []

    def arm(path, sizes, material, colour, M, seed, sides=8):
        if seed != 39 or done:
            return real(path, sizes, material, colour, M, seed, sides)
        done.append(1)
        over = path[:3]
        up, fore = elbow - over[-1], wrist - elbow
        side = np.array((-34, 0, 26))
        return real(over + [over[-1] + up * .36, over[-1] + up * .78, elbow + side * .4, elbow + fore * .22, elbow + fore * .6, wrist],
                    [(112, 96), (112, 100), (116, 104), (106, 100), (96, 94), (98, 92), (94, 88), (80, 76), (68, 62)], material, colour, M, seed, sides)
    O.sleeve = arm
    cuffs = O.limb
    n = [0]

    def limb_(path, sizes, material, colour, M, seed, *a, **k):
        # The cuff of the arm that is not on the table any more.
        if colour == SHIRT and not n[0]:
            n[0] = 1
            return
        return cuffs(path, sizes, material, colour, M, seed, *a, **k)
    O.limb = limb_
    try:
        src(p, B, C)
    finally:
        O.sleeve, O.limb = real, cuffs


def left_hand(p, C):
    """The other one lies on the table; two fingers drum."""
    row = lambda xs, zs, top, low: ([(a, h, c) for a, c, h in zip(xs, zs, top)], [(a, low, c) for a, c in zip(xs, zs)])
    back = [row((-44, -24, 0, 24, 44), (0,) * 5, (44, 56, 59, 56, 44), -4),
            row((-68, -34, 0, 34, 64), (66, 70, 72, 70, 64), (38, 58, 62, 58, 40), -22),
            row((-80, -39, 0, 39, 77), (112, 126, 132, 128, 116), (20, 36, 39, 36, 22), -28)]
    t = p.get("drum", 0.0)
    fs = []
    for i, (dx, ln) in enumerate(((-60, 84), (-20, 104), (20, 112), (58, 100))):
        lift = (40, 24, 0, 0)[i] * t
        fs.append(([(dx * 1.12, 8 + lift * .6, 122 + ln * .70), (dx * 1.20, -4 + lift, 124 + ln * 1.22), (dx * 1.24, -18 + lift, 122 + ln * 1.72)], (35, 32, 27), (36, 32, 24)))
    glove(back, fs, C @ LEFT, 70)
    loft(rings([(34, 6, 24), (92, -2, 66), (126, -10, 112), (146, -18, 160)], (.8, 0, -.6), (0, 1, 0), (56, 46, 38, 28), (42, 38, 32, 24)), C @ LEFT, 100)


def him(p):
    p = {**NEUTRAL, **POSE, **p}
    B = figure(p, Matrix.Translation((0, -LIFT, 0)), jacket=False)
    torso(p, B, Matrix.Identity(4))
    left_hand(p, Matrix.Identity(4))


# What stands on the table: kind, side, where (x, z), size of a square, turn, lying.
PIECES = (("queen", "w", (560, 1290), 400, 20, False), ("rook", "w", (-640, 1200), 400, -14, False), ("straight_king", "b", (-120, 1330), 420, 0, True), ("pawn", "w", (345, 1590), 330, 0, False))


def big_pieces():
    looks = {"w": pieces_kit.ivory() + pieces_kit.cut_shade("w"), "b": pieces_kit.ebony() + pieces_kit.cut_shade("b")}
    for kind, side, (x, z), size, turn, lying in PIECES:
        m = looks[side]
        o = shapes.build(kind, m[:2] * 2 if kind == "straight_king" else m, False, .0085, 33)
        bpy.context.view_layer.update()
        k = Matrix.Scale(size * kit.S, 4)
        way = Matrix.Rotation(math.radians(turn), 4, "Z")
        if lying:
            # On the rims of foot and head, the face of the cross towards us.
            way = Matrix.Rotation(math.radians(-14), 4, "Z") @ Matrix.Rotation(math.radians(95.5), 4, "Y") @ Matrix.Rotation(math.radians(-12), 4, "Z")
        M = k @ way @ o.matrix_world
        low = min((M @ v.co).z for v in o.data.vertices)
        xs = [(M @ v.co).x for v in o.data.vertices]
        o.matrix_world = Matrix.Translation(Vector((x * kit.S - (min(xs) + max(xs)) / 2, -z * kit.S, TABLE * kit.S - low))) @ M


def look():
    """A little closer than on the first page, and lower."""
    O.SEAT, O.AIM, O.LENS = (0, 330, 4500), (0, -600, 640), 60
    O.eye()


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    work, what = a[0], a[1]
    o = dict(q.split("=") for q in a[2:])
    os.makedirs(work, exist_ok=True)
    reset()
    stage(int(o.get("size", 1000 if what == "coach" else 1600)), (0, 0, 0), 1000, int(o.get("samples", 64 if what == "coach" else 128)))
    light(); look()

    def take(name):
        bpy.context.scene.render.filepath = os.path.join(work, name + ".png")
        bpy.ops.render.render(write_still=True)

    chair(CHAIR); table(Matrix.Identity(4)); big_pieces()
    if what == "desk":
        return take("desk")
    if what == "all":
        him(thinking(int(o.get("frame", 0)))); return take("all")
    still = set(bpy.data.objects)
    for b in still: b.is_holdout = b.type == "MESH"
    for i in range(int(o.get("from", 0)), int(o.get("to", LOOP)), int(o.get("step", 1))):
        if os.path.exists(os.path.join(work, f"idle_{i:03}.png")):
            continue
        for b in [b for b in bpy.data.objects if b not in still]:
            me = b.data; bpy.data.objects.remove(b); bpy.data.meshes.remove(me)
        him(thinking(i)); take(f"idle_{i:03}")


if __name__ == "__main__":
    main()
