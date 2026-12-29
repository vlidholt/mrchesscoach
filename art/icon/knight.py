"""Renders the knight of the app icon: ../pieces/bl.sh ../icon/knight.py [samples]
Then icon.py puts it on its board."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../pieces"))
from shapes import *

samples = int(sys.argv[sys.argv.index("--") + 1]) if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else 128
reset(samples)
world(.40)
area((-.6, -4, 1.2), (0, 0, .5), 2.2, 26, "#FFF4E4")
area((-2.6, -2.2, 3.2), (0, 0, .5), 1.1, 190, "#FFE6BC")
# A cool light from the right and a golden one from behind draw his edges.
area((2.6, .4, 1.4), (0, 0, .5), 1.0, 70, "#9DB8FF")
area((1.2, 2.4, 2.6), (0, 0, .6), 1.0, 160, "#FFC766")
bone = [material("ivory", "#FAF0DC", rough=.34, coat=.25, sss=.06, vary=("#EEE0C4", 5, .5)),
        material("ivory_edge", "#FFFDF6", rough=.3, coat=.3, emit=.05)]
o = build("knight", bone + cut_shade("w"), False, .0055, 33)
# At this size his eyes need a colour: small parts on their own are eyes.
import bmesh
b = bmesh.new()
b.from_mesh(o.data)
o.data.materials.append(material("eye", "#20140F", rough=.12, coat=.8))
left = set(b.faces)
while left:
    part, todo = [], [left.pop()]
    while todo:
        f = todo.pop()
        part.append(f)
        near = {g for v in f.verts for g in v.link_faces} & left
        left -= near
        todo += near
    zs = [v.co.z for f in part for v in f.verts]
    if max(zs) - min(zs) < .1:
        for f in part:
            f.material_index = len(o.data.materials) - 1
b.to_mesh(o.data)
o.rotation_euler.z = math.radians(float(os.environ.get("TURN", "20")))
high = max(v.co.z for v in o.data.vertices)
mid = Vector((0, 0, high * .5))
d = Vector((0, -math.cos(.16), math.sin(.16)))
camera(mid + d * 10, mid, ortho=high * 1.16)
shoot(os.path.join(WORK, "icon_knight.png"), 1400, 1400)
