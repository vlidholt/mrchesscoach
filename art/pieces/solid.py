"""The pieces for the 3D board: ./bl.sh solid.py
Writes models/<piece>.glb: one material, `body`, in white, light and
shade in COLOR_0 (baked occlusion, the edges a little lighter than the planes)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from mathutils.bvhtree import BVHTree
import random

reset(1)
out = os.path.join(ASSETS, "models")
os.makedirs(out, exist_ok=True)
rnd = random.Random(3)
RAYS = []
while len(RAYS) < 96:
    v = Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, 1))).normalized()
    RAYS.append(v)
for kind in SOLID:
    mats = [bpy.data.materials.new(n) for n in ("m0", "m1", "m2", "m3")]
    o = build(kind, mats, False, .0085, 33)
    me = o.data
    bm = bmesh.new()
    bm.from_mesh(me)
    # What lies hidden inside other parts is only weight.
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.normal_update()
    bm.faces.ensure_lookup_table()
    tree = BVHTree.FromBMesh(bm)
    floor = lambda p, d: d.z < 0 and p.z + d.z * .5 < 0

    def open_sky(p, n):
        hit = tot = 0
        for r in RAYS:
            c = r.dot(n)
            if c < 0:
                r, c = -r, -c
            if c < .06:
                continue
            tot += c
            if tree.ray_cast(p + n * .003, r, .6)[0] is None and not (r.z < -.05 and p.z / -r.z < .35):
                hit += c
        return hit / tot

    dead = [f for f in bm.faces if all(open_sky(p, f.normal) <= 0 for p in [f.calc_center_median()] + [f.calc_center_median().lerp(v.co, t) for v in f.verts for t in (.5, .85, .97)])]
    bmesh.ops.delete(bm, geom=dead, context="FACES")
    col = bm.loops.layers.float_color.new("Color")
    for f in bm.faces:
        edge = f.material_index % 2 == 1
        for l in f.loops:
            p = l.vert.co.lerp(f.calc_center_median(), .12)
            a = open_sky(p, f.normal) ** .8
            v = .50 + .50 * a
            v *= 1.0 if edge else .93
            if kind == "king":                       # lifts the cross off the head behind it
                v = max(v, .97) if f.material_index >= 2 else v * .87
            elif f.material_index >= 2:              # the walls of the bishop's cut
                v = .30
            l[col] = (v, v, v, 1)
        f.material_index = 0
        f.smooth = False
    me2 = bpy.data.meshes.new(kind)
    bm.to_mesh(me2)
    for n, rough, metal in (("body", .38, 0),):
        m = bpy.data.materials.new(n)
        m.use_nodes = True
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (1, 1, 1, 1)
        b.inputs["Roughness"].default_value, b.inputs["Metallic"].default_value = rough, metal
        at = m.node_tree.nodes.new("ShaderNodeVertexColor")
        at.layer_name = "Color"
        mix = m.node_tree.nodes.new("ShaderNodeMix")
        mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
        mix.inputs[0].default_value, mix.inputs[7].default_value = 1, (1, 1, 1, 1)
        m.node_tree.links.new(at.outputs[0], mix.inputs[6])
        m.node_tree.links.new(mix.outputs[2], b.inputs["Base Color"])
        me2.materials.append(m)
    me2.color_attributes.active_color_index = me2.color_attributes.render_color_index = 0
    p = bpy.data.objects.new(kind, me2)
    bpy.context.scene.collection.objects.link(p)
    bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action="DESELECT")
    p.select_set(True)
    bpy.context.view_layer.objects.active = p
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, kind + ".glb"), export_format="GLB", use_selection=True, export_yup=True, export_vertex_color="NAME", export_vertex_color_name="Color",
                              export_all_vertex_colors=False, export_texcoords=False)
    print("PIECE", kind, len(me2.polygons), "triangles", [round(v, 2) for v in p.dimensions], os.path.getsize(os.path.join(out, kind + ".glb")) // 1024, "KB")
    bpy.data.objects.remove(p)
    for m in list(bpy.data.materials):
        bpy.data.materials.remove(m)
