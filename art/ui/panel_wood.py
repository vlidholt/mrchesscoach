"""The walnut panel: a carved frame of the board's own wood with a gold inlay
round an onyx field. ../pieces/bl.sh panel_wood.py 128 ; then panel_compose.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "pieces"))
from kit import *
HERE = os.path.dirname(os.path.abspath(__file__))        # kit has its own

args = sys.argv[sys.argv.index("--") + 1:]
SIZE, VIEW = 20.0, 21.0                                  # ten points a unit
reset(int(args[0]) if args else 64)
oak = wood("rail", "#3C1D13", "#5E3324", "#7E4A34", scale=.42, rough=.50, coat=.0, along="X")
inlay = material("inlay", "#EDC26A", rough=.3, metal=.8, emit=.22)
field = material("field", "#1B1814", rough=.55)
# (distance from the outside, height, material of the band that follows)
P = [(0, -1.2), (0, -.35), (.22, .05), (.42, .12), (.95, -.08), (1.42, .12), (1.56, .02, 1), (1.60, .10, 1), (1.78, .10, 1), (1.82, -.02), (2.00, -.62), (2.0, -.62)]
H, CUT = SIZE / 2, 2.0
K = math.tan(PI / 8)


def ring(t):
    """The eight corners of the outline, moved inwards by t."""
    h, c = H - t, CUT - t * (2 - 2 ** .5)
    return [(h, -h + c), (h, h - c), (h - c, h), (-h + c, h), (-h, h - c), (-h, -h + c), (-h + c, -h), (h - c, -h)]


for i in range(8):
    a, b = Vector(ring(0)[i]), Vector(ring(0)[(i + 1) % 8])
    ang = math.atan2(*(b - a).yx)
    M = Matrix.Translation((*((a + b) / 2), 0)) @ Matrix.Rotation(ang, 4, "Z")
    inv = M.inverted()
    v, f, idx = [], [], []
    for p in P[:-1]:
        r = ring(p[0])
        v += [inv @ Vector((*r[i], p[1])), inv @ Vector((*r[(i + 1) % 8], p[1]))]
    for k in range(len(P) - 2):
        f.append((2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2))
        idx.append(1 if len(P[k]) > 2 and len(P[k + 1]) > 2 or len(P[k]) > 2 else 0)
    me = bpy.data.meshes.new("rail")
    me.from_pydata(v, [], f)
    me.materials.append(oak)
    me.materials.append(inlay)
    me.polygons.foreach_set("material_index", idx)
    o = bpy.data.objects.new("rail", me)
    o.matrix_world = M
    bpy.context.scene.collection.objects.link(o)
me = bpy.data.meshes.new("field")
me.from_pydata([(*p, -.62) for p in ring(1.95)], [], [tuple(range(8))])
me.materials.append(field)
bpy.context.scene.collection.objects.link(bpy.data.objects.new("field", me))
for sx in (-1, 1):                                       # a cut stud in the middle of each corner
    for sy in (-1, 1):
        c = H - (CUT / 2) - .95 * 2 ** -.5
        s = Solid().lathe([(.42, -.1), (.40, .10), (.16, .26), (0, .27)], n=4, phase=0, at=(sx * c, sy * c, 0), tilt=Matrix.Rotation(PI / 4, 4, "Z"))
        s.object([inlay], "stud", bevel=.03, edge=False)
world(.62, stops=[(0, "#181C28"), (.4, "#26221F"), (.6, "#6A5E50"), (.8, "#C9B89C"), (1, "#FFFFFF")], toward=(-.5, .6, .62))
sun((-.62, .78, .95), 2.9, "#FFF2E0", .5)
sun((.8, -.5, .7), .35, "#B9CCFF", .5)
camera((0, 0, 30), (0, 0, 0), ortho=VIEW).rotation_euler = (0, 0, 0)
shoot(os.path.join(HERE, "work", "panel_wood.png"), int(VIEW * 80), int(VIEW * 80))
