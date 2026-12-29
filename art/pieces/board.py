"""The board: ./bl.sh board.py [samples]
Writes work/board.png (the 2D board from above), work/board_albedo.png (its
colours without light) and models/board.glb. Squares reach from 5.5 % to
94.5 % of the picture, so 8 units are 89 % of its side."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
import random

args = sys.argv[sys.argv.index("--") + 1:]
samples = int(args[0]) if args else 64
SPAN = 8 / .89
OUT = SPAN / 2                 # the outer edge of the frame
random.seed(7)
reset(samples)


def wood(name, dark, main, light, scale=1.0, rough=.42, coat=.35, along="Y", band=.5):
    """Grain that runs along one axis of an object, different on every object."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    N, L = nt.nodes.new, nt.links.new
    b = nt.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value, b.inputs["Coat Weight"].default_value, b.inputs["Coat Roughness"].default_value = rough, coat, .18
    tc, info, add, mp = N("ShaderNodeTexCoord"), N("ShaderNodeObjectInfo"), N("ShaderNodeVectorMath"), N("ShaderNodeMapping")
    mul = N("ShaderNodeMath")
    mul.operation, mul.inputs[1].default_value = "MULTIPLY", 37.0
    L(info.outputs["Random"], mul.inputs[0])
    L(tc.outputs["Object"], add.inputs[0])
    L(mul.outputs[0], add.inputs[1])
    L(add.outputs[0], mp.inputs[0])
    mp.inputs["Scale"].default_value = (scale * 9, scale * .9, scale * 3) if along == "Y" else (scale * .9, scale * 9, scale * 3)
    fine, wide = N("ShaderNodeTexNoise"), N("ShaderNodeTexNoise")
    fine.inputs["Scale"].default_value, fine.inputs["Detail"].default_value, fine.inputs["Distortion"].default_value = 2.2, 6, .4
    wide.inputs["Scale"].default_value, wide.inputs["Detail"].default_value, wide.inputs["Distortion"].default_value = .55, 2, .8
    L(mp.outputs[0], fine.inputs["Vector"]); L(mp.outputs[0], wide.inputs["Vector"])
    mix = N("ShaderNodeMix")
    mix.inputs[0].default_value = band
    L(fine.outputs["Fac"], mix.inputs[2]); L(wide.outputs["Fac"], mix.inputs[3])
    r = N("ShaderNodeValToRGB")
    r.color_ramp.elements.new(.5)
    for e, (p, c) in zip(r.color_ramp.elements, ((.30, dark), (.5, main), (.72, light))):
        e.position, e.color = p, lin(c)
    L(mix.outputs[0], r.inputs["Fac"])
    hsv = N("ShaderNodeHueSaturation")          # every tile a shade of its own
    mr = N("ShaderNodeMapRange")
    mr.inputs["To Min"].default_value, mr.inputs["To Max"].default_value = .95, 1.05
    L(info.outputs["Random"], mr.inputs["Value"]); L(mr.outputs["Result"], hsv.inputs["Value"]); L(r.outputs["Color"], hsv.inputs["Color"])
    L(hsv.outputs["Color"], b.inputs["Base Color"])
    return m


def plain(name, color, **k):
    return material(name, color, **k)


light = wood("light", "#EBDDC0", "#F5EAD3", "#FBF4E5", scale=.55, rough=.40, coat=.3)
dark = wood("dark", "#6E4332", "#835440", "#93624C", scale=.75, rough=.42, coat=.3)
frame_y = wood("frame", "#3C1D13", "#5A3021", "#75432E", scale=.55, rough=.38, coat=.5)
frame_x = wood("frame_x", "#3C1D13", "#5A3021", "#75432E", scale=.55, rough=.38, coat=.5, along="X")
inlay = material("inlay", "#EDC26A", rough=.3, metal=.8, emit=.22)
gap = plain("gap", "#1D110C", rough=.7)
light_edge = plain("light_edge", "#FFFAEE", rough=.35, coat=.3)
dark_edge = plain("dark_edge", "#A47660", rough=.35, coat=.3)


def mesh(name, v, f, mats, idx=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata(v, [], f)
    for m in mats:
        me.materials.append(m)
    if idx:
        me.polygons.foreach_set("material_index", idx)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o


# Tiles: a flat top at z = 0 with a narrow bevel down to the joint.
for x in range(8):
    for y in range(8):
        is_dark = (x + y) % 2 == 0
        a, b, d = .4965, .478, .016
        v = [(sx * s, sy * s, z) for s, z in ((a, -d), (b, 0)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        f = [(4, 5, 6, 7)] + [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)]
        o = mesh("tile", v, f, [dark, dark_edge] if is_dark else [light, light_edge], [0, 1, 1, 1, 1])
        o.location = (x - 3.5, y - 3.5, 0)
mesh("bed", [(-4.02, -4.02, -.017), (4.02, -4.02, -.017), (4.02, 4.02, -.017), (-4.02, 4.02, -.017)], [(0, 1, 2, 3)], [gap])

# The frame is one profile, mitred at the corners. (distance from the squares, height, material)
W = OUT - 4
P = [(.006, -.03), (.018, .012, "g"), (.052, .012, "g"), (.064, -.004), (.074, .020), (.092, .034), (W * .5, .012), (W - .118, .034), (W - .098, .010, "g"), (W - .070, .010, "g"),
     (W - .058, .028), (W - .030, .006), (W, -.075), (W, -.34)]
for side in range(4):
    M = Matrix.Rotation(side * PI / 2, 4, "Z")
    v, f, idx = [], [], []
    for p in P:
        r = 4 + p[0]
        v += [M @ Vector((-r, -r, p[1])), M @ Vector((r, -r, p[1]))]
    for i in range(len(P) - 1):
        f.append((2 * i + 1, 2 * i, 2 * i + 2, 2 * i + 3))
        idx.append(1 if len(P[i]) > 2 and len(P[i + 1]) > 2 else 0)
    o = mesh("frame", v, f, [frame_x if side % 2 == 0 else frame_y, inlay], idx)
    mod = None
    # A cut gold stud in the corner.
    c = M @ Vector((-(4 + W * .485), -(4 + W * .485), .03))
    s = Solid().lathe([(.105, 0), (.098, .02), (.045, .05), (0, .052)], n=4, phase=0, slot=0, at=c)
    s.object([inlay], "stud", bevel=.006, edge=False)
mesh("under", [(-OUT, -OUT, -.34), (OUT, -OUT, -.34), (OUT, OUT, -.34), (-OUT, OUT, -.34)], [(3, 2, 1, 0)], [frame_x])

# Light that is the same everywhere: suns and sky.
world(.62, stops=[(0, "#181C28"), (.4, "#26221F"), (.6, "#6A5E50"), (.8, "#C9B89C"), (1, "#FFFFFF")], toward=(-.5, .6, .62))


def sun(d, power, color, angle):
    l = bpy.data.lights.new("sun", "SUN")
    l.energy, l.color, l.angle = power, lin(color)[:3], angle
    o = bpy.data.objects.new("sun", l)
    o.rotation_euler = Vector(d).to_track_quat("Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)


sun((-.62, .78, .95), 2.55, "#FFF2E0", .25)
sun((.8, -.5, .7), .35, "#B9CCFF", .5)
camera((0, 0, 20), (0, 0, 0), ortho=SPAN).rotation_euler = (0, 0, 0)
shoot(os.path.join(WORK, "board.png"), 2048, 2048)

# Colours only, for the model.
for m in bpy.data.materials:
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    e = nt.nodes.new("ShaderNodeEmission")
    if b.inputs["Base Color"].is_linked:
        nt.links.new(b.inputs["Base Color"].links[0].from_socket, e.inputs[0])
    else:
        e.inputs[0].default_value = b.inputs["Base Color"].default_value
    nt.links.new(e.outputs[0], nt.nodes["Material Output"].inputs["Surface"])
bpy.context.scene.cycles.samples = 16
shoot(os.path.join(WORK, "board_albedo.png"), 2048, 2048)

# The model: joined by material, one texture seen from above.
img = bpy.data.images.load(os.path.join(WORK, "board_albedo.png"))
img.scale(1536, 1536)
img.filepath_raw, img.file_format = os.path.join(WORK, "board_albedo.jpg"), "JPEG"
bpy.context.scene.render.image_settings.file_format = "JPEG"
bpy.context.scene.render.image_settings.quality = 90
img.save()
tex = bpy.data.images.load(os.path.join(WORK, "board_albedo.jpg"))


def baked(name, rough, metal):
    m = bpy.data.materials.new(name + "_glb")
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    t = m.node_tree.nodes.new("ShaderNodeTexImage")
    t.image = tex
    m.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value, b.inputs["Metallic"].default_value = rough, metal
    return m


FINAL = {"light": baked("light", .38, 0), "dark": baked("dark", .42, 0), "frame": baked("frame", .36, 0), "inlay": baked("inlay", .26, 1)}
KIND = dict(light="light", light_edge="light", dark="dark", dark_edge="dark", gap="frame", frame="frame", frame_x="frame", inlay="inlay")
parts = {k: bmesh.new() for k in FINAL}
for o in [o for o in bpy.context.scene.objects if o.type == "MESH"]:
    me = o.data
    for p in me.polygons:
        k = KIND[me.materials[p.material_index].name]
        bm = parts[k]
        bm.faces.new([bm.verts.new(o.matrix_world @ me.vertices[i].co) for i in p.vertices])
    bpy.data.objects.remove(o)
for m in list(bpy.data.materials):
    if not m.name.endswith("_glb"):
        bpy.data.materials.remove(m)
for k, bm in parts.items():
    uv = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        for l in f.loops:
            l[uv].uv = (l.vert.co.x / SPAN + .5, l.vert.co.y / SPAN + .5)
    me = bpy.data.meshes.new(k)
    bm.to_mesh(me)
    FINAL[k].name = k
    me.materials.append(FINAL[k])
    bpy.context.scene.collection.objects.link(bpy.data.objects.new(k, me))
bpy.ops.object.select_all(action="SELECT")
os.makedirs(os.path.join(ASSETS, "models"), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ASSETS, "models", "board.glb"), export_format="GLB", use_selection=True, export_apply=True,
                          export_image_format="AUTO", export_yup=True, export_cameras=False, export_lights=False)
print("TRIS", sum(len(o.data.loop_triangles) or sum(len(p.vertices) - 2 for p in o.data.polygons) for o in bpy.context.scene.objects if o.type == "MESH"))
