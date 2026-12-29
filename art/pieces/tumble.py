"""The 3D pieces in motion, for captures, promotions and transitions:
./bl.sh tumble.py [samples] ; then finish_tumble.py

tumble_<side><kind>_<i>: a piece that was knocked over turns once head over
heels. turn_wn_<i>: a large ivory knight turns once round its own axis."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

samples = int(sys.argv[sys.argv.index("--") + 1]) if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else 24
ONLY = os.environ.get("ONLY")                       # e.g. ONLY=k renders just the kings
KINDS = dict(k="king", q="queen", r="rook", b="bishop", n="knight", p="pawn")
FRAMES, TURN = 16, 24
for side in "wb":
    reset(samples)
    world(.95 if side == "w" else 1.1)
    area((0, -4, .8), (0, 0, .0), 2.4, 40, "#FFF4E4")
    area((-2.2, -2.6, 3.2), (0, 0, 0), 1.7, 95 if side == "w" else 210, "#FFEFD6")
    area((2.6, .6, 1.4), (0, 0, 0), 1.3, 40 if side == "w" else 110, "#A9C4FF")
    area((-2.4, 1.4, 1.2), (0, 0, 0), 1.0, 20 if side == "w" else 90, "#FFE2B8")
    mats = (ivory() if side == "w" else ebony()) + cut_shade(side)
    d = Vector((0, -math.cos(.2), math.sin(.2)))

    def film(name, o, n, size, span, pose):
        high = max(v.co.z for v in o.data.vertices)
        camera(d * 10, Vector((0, 0, 0)), ortho=span)
        for i in range(n):
            o.matrix_world = pose(2 * PI * i / n) @ Matrix.Translation((0, 0, -high / 2))
            shoot(os.path.join(WORK, f"{name}_{i:02}.png"), size, size)

    for k, kind in KINDS.items():
        if ONLY and k not in ONLY:
            continue
        # The king's cross is as light as he is.
        o = build(kind, mats[:2] * 2 if k == "k" else mats, False, .0085, 33)
        film(f"tumble_{side}{k}", o, FRAMES, 224, 1.76 if k == "k" else 1.50,
             lambda a: Matrix.Rotation(a, 4, "Y") @ Matrix.Rotation(.45 * math.sin(a), 4, "X") @ Matrix.Rotation(a, 4, "Z"))
        if k == "n" and side == "w":
            film(f"turn_{side}n", o, TURN, 512, 1.32, lambda a: Matrix.Rotation(-.12, 4, "X") @ Matrix.Rotation(a, 4, "Z"))
        bpy.data.objects.remove(o)
