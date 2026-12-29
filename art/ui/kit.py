"""Shared Blender helpers for the interface art.

Everything lies flat on the XY plane and is seen from straight above by an
orthographic camera. One Blender unit is ten on-screen points. Light is purely
directional (sun and sky) so straight panel edges are uniform and can be
stretched as nine-slice images.
"""
import math
import os
import bpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
RAW = os.path.join(HERE, "work")
FONTS = os.path.join(ROOT, "reference", "Fonts")
SCALE = 3  # pixels per point
U = 0.1  # Blender units per point
os.makedirs(RAW, exist_ok=True)


def lin(hexcolor, a=1.0):
    h = hexcolor.lstrip("#")
    out = []
    for i in (0, 2, 4):
        c = int(h[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return (*out, a)


def reset(samples=64):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "METAL"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = d.type == "METAL"
    scene.cycles.device = "GPU"
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 6
    scene.cycles.transparent_max_bounces = 24
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "16"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.render.use_persistent_data = False
    _world(scene)
    _sun((-0.55, 0.75, 1.0), 2.35, 0.5, (1.0, 0.95, 0.86))
    _sun((0.7, -0.7, 0.55), 0.35, 0.6, (1.0, 0.62, 0.45))
    cam = bpy.data.cameras.new("cam")
    cam.type = "ORTHO"
    ob = bpy.data.objects.new("cam", cam)
    ob.location = (0, 0, 50)
    scene.collection.objects.link(ob)
    scene.camera = ob
    return scene


def _world(scene):
    w = bpy.data.worlds.new("w")
    scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    dot = nt.nodes.new("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    v = np.array([-0.5, 0.72, 0.48])
    v /= np.linalg.norm(v)
    dot.inputs[1].default_value = v
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = -1
    nt.links.new(tc.outputs["Generated"], dot.inputs[0])
    nt.links.new(dot.outputs["Value"], mr.inputs["Value"])
    nt.links.new(mr.outputs["Result"], ramp.inputs["Fac"])
    cr = ramp.color_ramp
    stops = [(0.0, (0.34, 0.17, 0.13)), (0.25, (0.07, 0.035, 0.05)),
             (0.5, (0.16, 0.12, 0.16)), (0.76, (0.24, 0.21, 0.24)),
             (0.88, (0.85, 0.82, 0.78)), (1.0, (1.0, 1.0, 1.0))]
    while len(cr.elements) < len(stops):
        cr.elements.new(0.5)
    for e, (p, c) in zip(cr.elements, stops):
        e.position = p
        e.color = (*c, 1)
    # Boost only the brightest part, for crisp gold glints.
    boost = nt.nodes.new("ShaderNodeMapRange")
    boost.inputs["From Min"].default_value = 0.80
    boost.inputs["From Max"].default_value = 1.0
    boost.inputs["To Min"].default_value = 1.0
    boost.inputs["To Max"].default_value = 3.2
    nt.links.new(mr.outputs["Result"], boost.inputs["Value"])
    nt.links.new(ramp.outputs["Color"], bg.inputs["Color"])
    nt.links.new(boost.outputs["Result"], bg.inputs["Strength"])
    nt.links.new(bg.outputs[0], out.inputs[0])


def _sun(direction, strength, angle, color):
    from mathutils import Vector
    l = bpy.data.lights.new("sun", "SUN")
    l.energy = strength
    l.angle = angle
    l.color = color
    ob = bpy.data.objects.new("sun", l)
    ob.rotation_euler = Vector(direction).to_track_quat("Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(ob)


def material(name, color, rough=0.35, metal=0.0, coat=0.0, emit=0.0, spec=0.5,
             grad=None, noise=None, alpha=1.0, bump=0.0, bump_scale=3.0,
             subsurf=0.0, trans=0.0):
    """grad: ((y, hex), ...) vertical gradient in points, bottom to top.
    noise: (hex, scale, amount) mottled second colour."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Coat Roughness"].default_value = 0.08
    b.inputs["Specular IOR Level"].default_value = spec
    b.inputs["Alpha"].default_value = alpha
    b.inputs["Transmission Weight"].default_value = trans
    if subsurf:
        b.inputs["Subsurface Weight"].default_value = subsurf
        b.inputs["Subsurface Radius"].default_value = (1, 0.5, 0.3)
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    sock = None
    if grad:
        sep = nt.nodes.new("ShaderNodeSeparateXYZ")
        nt.links.new(geo.outputs["Position"], sep.inputs[0])
        mr = nt.nodes.new("ShaderNodeMapRange")
        y0, y1 = grad[0][0], grad[-1][0]
        mr.inputs["From Min"].default_value = y0 * U
        mr.inputs["From Max"].default_value = y1 * U
        ramp = nt.nodes.new("ShaderNodeValToRGB")
        ramp.color_ramp.interpolation = "EASE"
        els = ramp.color_ramp.elements
        while len(els) < len(grad):
            els.new(0.5)
        for e, (y, c) in zip(els, grad):
            e.position = (y - y0) / (y1 - y0)
            e.color = lin(c)
        nt.links.new(sep.outputs["Y"], mr.inputs["Value"])
        nt.links.new(mr.outputs["Result"], ramp.inputs["Fac"])
        sock = ramp.outputs["Color"]
    if noise:
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value = noise[1]
        n.inputs["Detail"].default_value = 5
        nt.links.new(geo.outputs["Position"], n.inputs["Vector"])
        r2 = nt.nodes.new("ShaderNodeMapRange")
        r2.inputs["From Min"].default_value = 0.35
        r2.inputs["From Max"].default_value = 0.68
        r2.inputs["To Max"].default_value = noise[2]
        nt.links.new(n.outputs["Fac"], r2.inputs["Value"])
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        nt.links.new(r2.outputs["Result"], mix.inputs[0])
        mix.inputs[6].default_value = lin(color)
        if sock:
            nt.links.new(sock, mix.inputs[6])
        mix.inputs[7].default_value = lin(noise[0])
        sock = mix.outputs[2]
    if bump:
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value = bump_scale
        n.inputs["Detail"].default_value = 4
        nt.links.new(geo.outputs["Position"], n.inputs["Vector"])
        bp = nt.nodes.new("ShaderNodeBump")
        bp.inputs["Strength"].default_value = bump
        bp.inputs["Distance"].default_value = 0.2
        nt.links.new(n.outputs["Fac"], bp.inputs["Height"])
        nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
    if sock:
        nt.links.new(sock, b.inputs["Base Color"])
        if emit:
            nt.links.new(sock, b.inputs["Emission Color"])
    else:
        b.inputs["Base Color"].default_value = lin(color)
        b.inputs["Emission Color"].default_value = lin(color)
    b.inputs["Emission Strength"].default_value = emit
    return m


def gold(name="gold", color="#FBB542", rough=0.25):
    return material(name, color, rough=rough, metal=0.85, emit=0.10, coat=0.3)


# ---------------------------------------------------------------- Geometry

def _outline(w, h, r, seg=28):
    """Rounded rectangle, counter-clockwise, with a fixed vertex count."""
    r = max(min(r, w / 2, h / 2), 1e-4)
    pts = []
    for cx, cy, a0 in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90),
                       (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for i in range(seg + 1):
            a = math.radians(a0 + 90 * i / seg)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def plate(w, h, r, profile, mats, x=0, y=0, z=0, name="plate", cap=True):
    """Sweeps a (inset, height[, material]) profile around a rounded rectangle.

    All lengths are points. The last profile ring is capped flat.
    """
    verts, faces, idx = [], [], []
    rings = []
    for p in profile:
        inset, height = p[0], p[1]
        ring = _outline(w - 2 * inset, h - 2 * inset, r - inset)
        rings.append([len(verts) + i for i in range(len(ring))])
        verts += [((px + x) * U, (py + y) * U, (height + z) * U) for px, py in ring]
    n = len(rings[0])
    for k in range(len(rings) - 1):
        mi = profile[k][2] if len(profile[k]) > 2 else 0
        for i in range(n):
            j = (i + 1) % n
            faces.append((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
            idx.append(mi)
    if cap:
        faces.append(tuple(rings[-1]))
        idx.append(profile[-1][2] if len(profile[-1]) > 2 else 0)
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    for m in (mats if isinstance(mats, (list, tuple)) else [mats]):
        me.materials.append(m)
    me.polygons.foreach_set("material_index", idx)
    me.polygons.foreach_set("use_smooth", [True] * len(faces))
    # Round shapes have zero-length straight edges; weld them.
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    mod = ob.modifiers.new("wn", "WEIGHTED_NORMAL")
    mod.weight = 80
    return ob


def bead(i0, i1, z0, mi=0, height=None, n=14, z1=None):
    """Half-round rim profile between two insets."""
    a = (i1 - i0) / 2
    height = a if height is None else height
    z1 = z0 if z1 is None else z1
    out = []
    for k in range(n + 1):
        t = math.pi * k / n
        f = (1 - math.cos(t)) / 2
        out.append((i0 + (i1 - i0) * f, z0 + (z1 - z0) * f + height * math.sin(t), mi))
    return out


def ease(i0, z0, i1, z1, mi=0, n=8, power=2.0):
    """Curved bevel leaving steeply from (i0, z0) and flattening at (i1, z1)."""
    out = []
    for k in range(n + 1):
        t = k / n
        out.append((i0 + (i1 - i0) * t, z0 + (z1 - z0) * (1 - (1 - t) ** power) ** (1 / power), mi))
    return out


def heightfield(path, mat, size, z=0.0, x=0.0, y=0.0, name="hf"):
    """Builds a relief from an .npz with `h` (points) and `d` (signed distance).

    `size` is the width in points that the square grid covers. Cells outside
    the shape are cut by the signed distance, which keeps edges smooth.
    """
    data = np.load(path)
    h, d = data["h"], data["d"]
    rows, cols = h.shape
    aspect = rows / cols
    xs = (np.arange(cols) / (cols - 1) - 0.5) * size
    ys = -(np.arange(rows) / (rows - 1) - 0.5) * size * aspect
    gx, gy = np.meshgrid(xs, ys)
    co = np.stack([(gx + x) * U, (gy + y) * U, (h + z) * U], -1).reshape(-1, 3)
    i = np.arange(rows * cols).reshape(rows, cols)
    quads = np.stack([i[1:, :-1], i[1:, 1:], i[:-1, 1:], i[:-1, :-1]], -1).reshape(-1, 4)
    dd = d.reshape(-1)
    keep = (dd[quads] > -1.5).any(axis=1)
    quads = quads[keep]
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(co))
    me.vertices.foreach_set("co", co.ravel())
    me.loops.add(quads.size)
    me.loops.foreach_set("vertex_index", quads.ravel())
    me.polygons.add(len(quads))
    me.polygons.foreach_set("loop_start", np.arange(len(quads)) * 4)
    me.polygons.foreach_set("use_smooth", np.ones(len(quads), bool))
    me.update(calc_edges=True)
    at = me.attributes.new("sdf", "FLOAT", "POINT")
    at.data.foreach_set("value", dd.astype(np.float32))
    me.materials.append(_cut(mat))
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def _cut(mat):
    """A copy of a material that is invisible where the `sdf` attribute is < 0."""
    key = mat.name + "_cut"
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = mat.copy()
    m.name = key
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    at = nt.nodes.new("ShaderNodeAttribute")
    at.attribute_name = "sdf"
    gt = nt.nodes.new("ShaderNodeMath")
    gt.operation = "GREATER_THAN"
    gt.inputs[1].default_value = 0
    mul = nt.nodes.new("ShaderNodeMath")
    mul.operation = "MULTIPLY"
    mul.inputs[1].default_value = b.inputs["Alpha"].default_value
    nt.links.new(at.outputs["Fac"], gt.inputs[0])
    nt.links.new(gt.outputs[0], mul.inputs[0])
    nt.links.new(mul.outputs[0], b.inputs["Alpha"])
    return m


def render(name, w, h, cx=0, cy=0, scale=SCALE):
    scene = bpy.context.scene
    cam = scene.camera
    cam.data.ortho_scale = max(w, h) * U
    cam.location = (cx * U, cy * U, 50)
    scene.render.resolution_x = round(w * scale)
    scene.render.resolution_y = round(h * scale)
    scene.render.filepath = os.path.join(RAW, name + ".png")
    bpy.ops.render.render(write_still=True)


def clear_objects():
    for ob in list(bpy.context.scene.collection.objects):
        if ob.type in {"MESH", "FONT", "CURVE"}:
            bpy.data.objects.remove(ob, do_unlink=True)
    for blocks in (bpy.data.meshes, bpy.data.curves, bpy.data.materials):
        for b in list(blocks):
            if b.users == 0:
                blocks.remove(b)
