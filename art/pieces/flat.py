"""Renders the 2D set. blender -b -P flat.py -- [samples] ; then finish_flat.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

samples = int(sys.argv[sys.argv.index("--") + 1]) if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else 96
SIZE, SPAN, PITCH = 640, 1.10, math.radians(11)
for side in "wb":
    reset(samples)
    world(.95 if side == "w" else 1.0)
    area((0, -4, .8), (0, 0, .5), 2.4, 40 if side == "w" else 30, "#FFF4E4")
    if side == "w":
        area((-2.2, -2.6, 3.2), (0, 0, .4), 1.6, 95, "#FFF0D8")
        area((2.6, .8, 1.6), (0, 0, .5), 1.0, 40, "#A9C4FF")
    else:
        area((-2.2, -2.6, 3.2), (0, 0, .4), 1.8, 210, "#FFEBD0")
        area((2.6, .5, 1.6), (0, 0, .5), 1.2, 170, "#A9C4FF")
        area((-2.4, 1.4, 1.8), (0, 0, .5), 1.0, 90, "#FFE2B8")
    mats = (ivory() if side == "w" else ebony()) + cut_shade(side)
    d = Vector((0, -math.cos(PITCH), math.sin(PITCH)))
    mid = Vector((0, 0, .505))
    camera(mid + d * 10, mid, ortho=SPAN)
    for k, make in FLAT.items():
        o = build(k, mats, True, .0075)
        if k == "n":
            o.rotation_euler.z = math.radians(-14)
        elif k == "p":
            o.scale = (1.12, 1.12, 1.10)
        shoot(os.path.join(WORK, f"flat_{side}{k}.png"), SIZE, SIZE)
        bpy.data.objects.remove(o)
