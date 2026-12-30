"""Renders the 2D set, straight from the side. blender -b -P flat.py -- [samples] ; then finish_flat.py. SIDES=b renders one colour."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

samples = int(sys.argv[sys.argv.index("--") + 1]) if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else 96
SIZE, SPAN = 640, 1.18
for side in os.environ.get("SIDES", "wb"):
    reset(samples)
    world(.95 if side == "w" else 1.0)
    area((0, -4, .8), (0, 0, .5), 2.4, 40 if side == "w" else 30, "#FFF4E4")
    if side == "w":
        area((-2.2, -2.6, 3.2), (0, 0, .4), 1.6, 95, "#FFF0D8")
        area((2.6, .8, 1.6), (0, 0, .5), 1.0, 40, "#A9C4FF")
    else:
        area((-2.2, -2.6, 3.2), (0, 0, .4), 1.8, 210, "#FFEBD0")
        area((2.6, .5, 1.6), (0, 0, .5), 1.6, 70, "#A9C4FF")
        area((-2.4, 1.4, 1.8), (0, 0, .5), 1.0, 60, "#FFE2B8")
    mats = (ivory() if side == "w" else ebony()) + cut_shade(side)
    # Everyone stands on the same line, a little above the edge of the square.
    mid = Vector((0, 0, SPAN / 2 - .092))
    camera(mid + Vector((0, -10, 0)), mid, ortho=SPAN)
    for k, make in FLAT.items():
        o = build(k, mats, True, .0075)
        if k == "p":
            o.scale = (1.12, 1.12, 1.10)
        elif k == "b":
            o.scale = (1.07, 1.07, 1.02)
        shoot(os.path.join(WORK, f"flat_{side}{k}.png"), SIZE, SIZE)
        bpy.data.objects.remove(o)
