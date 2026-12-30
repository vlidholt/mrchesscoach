"""The emblem of the checkmate puzzles: the winning king, and the beaten one at
his feet. The same kings as in the 3D scenes. ../pieces/bl.sh checkmate.py [samples]"""
import os, sys
UI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(UI, "../pieces"))
from shapes import *
from kit import *

a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
reset(int(a[0]) if a else 96)
world(.62)
area((0, -5, 1.2), (0, 0, .5), 3.0, 45, "#FFF4E4")
area((-3.4, -4.0, 4.6), (0, 0, .4), 2.4, 190, "#FFF0D8")
area((4.0, .2, 2.0), (0, 0, .4), 1.8, 170, "#A9C4FF")
T, R = Matrix.Translation, Matrix.Rotation


def king(mats, M, at):
    o = build("straight_king", mats[:2] * 2, False, .0085, 33)
    bpy.context.view_layer.update()
    M = M @ o.matrix_world
    v = [M @ q.co for q in o.data.vertices]
    mid = [(min(q[i] for q in v) + max(q[i] for q in v)) / 2 for i in (0, 1)]
    o.matrix_world = T((at[0] - mid[0], at[1] - mid[1], -min(q.z for q in v))) @ M


rad = math.radians
king(ivory() + cut_shade("w"), R(rad(18), 4, "Z") @ Matrix.Scale(1.16, 4), (.40, .25))
king(ebony() + cut_shade("b"), R(rad(14), 4, "Z") @ R(rad(-90), 4, "Y") @ R(rad(22), 4, "Z") @ Matrix.Scale(1.10, 4), (-.16, -.62))
mid = Vector((.02, 0, .70))
camera(mid + Vector((0, -math.cos(rad(16)), math.sin(rad(16)))) * 12, mid, ortho=2.5)
shoot(os.path.join(UI, "work", "obj_checkmate.png"), 1024, 1024)
