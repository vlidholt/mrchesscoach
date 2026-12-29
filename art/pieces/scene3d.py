"""How the models look on the 3D board: ./bl.sh scene3d.py [angle] [samples]"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
args = sys.argv[sys.argv.index("--") + 1:]
angle, samples = float(args[0]) if args else 62, int(args[1]) if len(args) > 1 else 48
reset(samples)
FEN = "r2q1rk1/ppp2ppp/2n1bn2/2bpp3/4P3/2PP1N2/PPB2PPP/RNBQR1K1"
bpy.ops.import_scene.gltf(filepath=os.path.join(ASSETS, "models", "board.glb"))
NAMES = dict(p="pawn", n="knight", b="bishop", r="rook", q="queen", k="king")
protos = {}
for k, n in NAMES.items():
    bpy.ops.import_scene.gltf(filepath=os.path.join(ASSETS, "models", n + ".glb"))
    protos[k] = bpy.context.selected_objects[0]
    protos[k].hide_render = True


def paint(o, color, rough, metal, coat):
    m = bpy.data.materials.new("p")
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    at, mix = nt.nodes.new("ShaderNodeVertexColor"), nt.nodes.new("ShaderNodeMix")
    at.layer_name = o.data.color_attributes[0].name if len(o.data.color_attributes) else ""
    mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
    mix.inputs[0].default_value, mix.inputs[7].default_value = 1, lin(color)
    nt.links.new(at.outputs[0], mix.inputs[6])
    nt.links.new(mix.outputs[2], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value, b.inputs["Metallic"].default_value, b.inputs["Coat Weight"].default_value = rough, metal, coat
    return m


for r, row in enumerate(FEN.split("/")):
    f = 0
    for ch in row:
        if ch.isdigit():
            f += int(ch)
            continue
        src = protos[ch.lower()]
        o = src.copy()
        o.data = src.data.copy()
        o.hide_render = False
        white = ch.isupper()
        o.data.materials[0] = paint(o, "#FBF1DC" if white else "#38302B", .36, 0, .3)
        o.data.materials[1] = paint(o, "#E8B95C", .24, 1, 0)
        o.location = (f - 3.5, 3.5 - r, 0)
        o.rotation_mode = "XYZ"
        o.rotation_euler = (0, 0, math.radians(20 if ch == "n" else 20 if ch == "N" else 0))
        bpy.context.scene.collection.objects.link(o)
        f += 1
world(.8, toward=(-.5, .3, .8))
area((-6, 5, 9), (0, 0, 0), 4, 800, "#FFF0D8")
area((7, 4, 5), (0, 0, 0), 4, 260, "#A9C4FF")
a = math.radians(angle)
camera((0, -math.cos(a) * 17.5, math.sin(a) * 17.5), (0, -.15, 0), lens=58)
bpy.context.scene.render.film_transparent = True
shoot(os.path.join(WORK, "scene.png"), 1200, 1100)
