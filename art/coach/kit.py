"""Small toolkit for the coach: faceted meshes, materials, light and camera.

Coordinates are pixels of the reference picture, centred on the line of the
eyes: x to the right, y up, z towards the viewer. S turns them into metres."""
import bpy, bmesh, math, sys, os
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

S = 1 / 500
PI = math.pi


def rgb(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple((v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for v in c)


def smooth(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def rot(turn=0, nod=0, tilt=0):
    """turn to the viewer's right, nod down, tilt to the viewer's right."""
    return (Matrix.Rotation(math.radians(turn), 4, "Y") @ Matrix.Rotation(math.radians(nod), 4, "X")
            @ Matrix.Rotation(math.radians(-tilt), 4, "Z"))


def about(p, m):
    return Matrix.Translation(p) @ m @ Matrix.Translation(-Vector(p))


# ------------------------------------------------------------------ Materials

MAT = {}


def mat(name, rough=.55, coat=0.0, sss=0.0, metal=0.0, emit=0.0, spec=.4, sheen=0.0, ao=.5, dark="#0B0A14", rim=None):
    if name in MAT:
        return MAT[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree
    n = t.nodes
    b = n["Principled BSDF"]
    a = n.new("ShaderNodeAttribute"); a.attribute_name = "col"
    c = a.outputs["Color"]
    if ao:
        o = n.new("ShaderNodeAmbientOcclusion"); o.inputs["Distance"].default_value = .12; o.samples = 8
        r = n.new("ShaderNodeMapRange"); r.inputs[1].default_value = .25; r.inputs[2].default_value = .95
        r.inputs[3].default_value = ao; r.inputs[4].default_value = 0
        x = n.new("ShaderNodeMix"); x.data_type = "RGBA"; x.blend_type = "MULTIPLY"
        t.links.new(o.outputs["AO"], r.inputs[0]); t.links.new(r.outputs[0], x.inputs["Factor"])
        t.links.new(c, x.inputs["A"]); x.inputs["B"].default_value = (*rgb(dark), 1)
        c = x.outputs["Result"]
    t.links.new(c, b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Specular IOR Level"].default_value = spec
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Coat Roughness"].default_value = .12
    b.inputs["Sheen Weight"].default_value = sheen
    b.inputs["Sheen Roughness"].default_value = .4
    if sss:
        b.inputs["Subsurface Weight"].default_value = sss
        b.inputs["Subsurface Radius"].default_value = (1.0, .35, .2)
        b.inputs["Subsurface Scale"].default_value = .035
    if emit:
        t.links.new(c, b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = emit
    MAT[name] = m
    return m


def lens_mat():
    if "lens" in MAT:
        return MAT["lens"]
    m = bpy.data.materials.new("lens"); m.use_nodes = True
    t = m.node_tree; n = t.nodes; n.clear()
    out = n.new("ShaderNodeOutputMaterial")
    tr = n.new("ShaderNodeBsdfTransparent"); tr.inputs[0].default_value = (.97, .985, 1, 1)
    gl = n.new("ShaderNodeBsdfGlossy"); gl.inputs["Roughness"].default_value = .03
    gl.inputs[0].default_value = (.85, .93, 1, 1)
    f = n.new("ShaderNodeFresnel"); f.inputs[0].default_value = 1.35
    x = n.new("ShaderNodeMixShader")
    t.links.new(f.outputs[0], x.inputs[0]); t.links.new(tr.outputs[0], x.inputs[1]); t.links.new(gl.outputs[0], x.inputs[2])
    t.links.new(x.outputs[0], out.inputs[0])
    MAT["lens"] = m
    return m


# ------------------------------------------------------------------ Meshes

def _object(bm, material, M, name, flat=True):
    me = bpy.data.meshes.new(name)
    for v in bm.verts:
        p = M @ v.co
        v.co = (p.x * S, -p.z * S, p.y * S)
    bm.normal_update()
    bm.to_mesh(me); bm.free()
    if not flat:
        me.shade_smooth()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    me.materials.append(material)
    return o


def _tones(bm, colour, vary, seed):
    """One colour a face, [vary] lighter or darker by where the face looks and
    by chance, so that every plane reads."""
    lay = bm.loops.layers.float_color.new("col")
    rnd = np.random.RandomState(seed)
    c = np.array(rgb(colour) if isinstance(colour, str) else colour)
    big = [f for f in bm.faces]
    for f in big:
        k = 1 + vary * rnd.uniform(-1, 1)
        for l in f.loops:
            l[lay] = (*np.clip(c * k, 0, 1), 1)
    return lay


def faces(verts, polys, material, colour, M, bevel=2.2, vary=.06, seed=1, name="part", colours=None, segments=2, recalc=False):
    """A mesh from corners and polygons; [colours] may name one per polygon."""
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in verts]
    lay = bm.loops.layers.float_color.new("col")
    rnd = np.random.RandomState(seed)
    for i, p in enumerate(polys):
        f = bm.faces.new([vs[j] for j in p])
        c = colours[i] if colours and colours[i] else colour
        c = np.array(rgb(c) if isinstance(c, str) else c) * (1 + vary * rnd.uniform(-1, 1))
        for l in f.loops:
            l[lay] = (*np.clip(c, 0, 1), 1)
    if recalc:
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bevel:
        es = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > .06]
        bmesh.ops.bevel(bm, geom=es, offset=bevel, segments=segments, affect="EDGES", profile=.5, clamp_overlap=True, loop_slide=True)
    return _object(bm, material, M, name)


def hull(pts, material, colour, M, bevel=2.2, vary=.10, seed=1, name="hull", flat_angle=3.0, segments=2):
    bm = bmesh.new()
    for p in pts:
        bm.verts.new(p)
    r = bmesh.ops.convex_hull(bm, input=bm.verts)
    junk = [g for g in r["geom_interior"] + r["geom_unused"] if isinstance(g, bmesh.types.BMVert)]
    if junk:
        bmesh.ops.delete(bm, geom=list(set(junk)), context="VERTS")
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(flat_angle), verts=bm.verts, edges=bm.edges)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    _tones(bm, colour, vary, seed)
    if bevel:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=segments, affect="EDGES", profile=.5, clamp_overlap=True, loop_slide=True)
    return _object(bm, material, M, name)


def sheet(P, material, col, M, close=False, name="sheet", flat=True):
    """Rows and columns of points; [col] is one colour or one a point."""
    P = np.asarray(P, float)
    n, m = P.shape[:2]
    c = np.broadcast_to(np.array(rgb(col) if isinstance(col, str) else col, float), P.shape)
    bm = bmesh.new()
    lay = bm.loops.layers.float_color.new("col")
    v = [[bm.verts.new(P[i, j]) for j in range(m)] for i in range(n)]
    for i in range(n - 1):
        for j in range(m if close else m - 1):
            q = [(i, j), (i, (j + 1) % m), (i + 1, (j + 1) % m), (i + 1, j)]
            try:
                f = bm.faces.new([v[a][b] for a, b in q])
            except ValueError:
                continue
            for l, (a, b) in zip(f.loops, q):
                l[lay] = (*np.clip(c[a, b], 0, 1), 1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _object(bm, material, M, name, flat)


def tube(path, rad, material, col, M, sides=6, closed=False, flat=True, squash=1.0, name="tube"):
    p = np.asarray(path, float)
    t = (np.roll(p, -1, 0) - np.roll(p, 1, 0)) if closed else np.gradient(p, axis=0)
    t /= np.maximum(1e-9, np.linalg.norm(t, axis=1))[:, None]
    n = np.cross(t, np.array((.03, .05, 1.0))); n /= np.maximum(1e-9, np.linalg.norm(n, axis=1))[:, None]
    b = np.cross(n, t)
    a = np.linspace(0, 2 * PI, sides, endpoint=False) + PI / sides
    r = np.broadcast_to(rad, len(p))[:, None, None]
    P = p[:, None] + r * (n[:, None] * np.cos(a)[None, :, None] + b[:, None] * np.sin(a)[None, :, None] * squash)
    if closed:
        P = np.concatenate([P, P[:1]])
    return sheet(P, material, col, M, True, name, flat)


# ------------------------------------------------------------------ Scene

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MAT.clear()


def clear_objects():
    for o in list(bpy.data.objects):
        if o.type == "MESH":
            me = o.data
            bpy.data.objects.remove(o)
            bpy.data.meshes.remove(me)


def area(name, at, to, size, power, colour):
    l = bpy.data.lights.new(name, "AREA")
    l.shape = "DISK"; l.size = size; l.energy = power; l.color = rgb(colour)
    o = bpy.data.objects.new(name, l)
    a = Vector((at[0], -at[2], at[1])) * S; b = Vector((to[0], -to[2], to[1])) * S
    o.location = a
    o.rotation_euler = (b - a).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)
    return o


def stage(size, centre, height, samples=64, dist=7.0, width=None):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    pr = bpy.context.preferences.addons["cycles"].preferences
    pr.compute_device_type = "METAL"
    pr.get_devices()
    for d in pr.devices:
        d.use = d.type == "METAL"
    sc.cycles.device = "GPU"
    sc.cycles.samples = samples
    sc.cycles.use_adaptive_sampling = True
    sc.cycles.adaptive_threshold = .02
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 6
    sc.cycles.transparent_max_bounces = 12
    sc.cycles.seed = 3
    sc.render.use_persistent_data = False
    sc.render.film_transparent = True
    sc.render.resolution_y = size
    sc.render.resolution_x = width or size
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    cam = bpy.data.cameras.new("cam")
    o = bpy.data.objects.new("cam", cam)
    sc.collection.objects.link(o); sc.camera = o
    c = np.array(centre) * S
    o.location = (c[0], -dist, c[1]); o.rotation_euler = (PI / 2, 0, 0)
    cam.sensor_fit = "VERTICAL"; cam.sensor_height = 24
    cam.lens = 24 * dist / (height * S)
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    return sc


def world(colour, strength):
    b = bpy.context.scene.world.node_tree.nodes["Background"]
    b.inputs[0].default_value = (*rgb(colour), 1); b.inputs[1].default_value = strength
