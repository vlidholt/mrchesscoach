"""Toolkit for the chess pieces and other solid things (headless Blender).

Pieces are modelled in Blender's space: x right, y away, z up, one square is
1.0. The viewer is at -y, which glTF turns into +z. Faces are flat, and every
real edge gets a thin bevel that is a touch lighter: the rim of light that all
pictures of the game share.
"""
import bpy, bmesh, math, os, sys
import numpy as np
from mathutils import Vector, Matrix, geometry

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
ASSETS = os.path.join(ROOT, "mrchesscoach_flutter", "assets")
MODELS = os.path.join(ROOT, "art", "models")
WORK = os.environ.get("WORK", os.path.join(HERE, "work"))
os.makedirs(WORK, exist_ok=True)
PI = math.pi


def lin(h, a=1.0):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in c) + (a,)


# ------------------------------------------------------------------ Scene

def reset(samples=96, exposure=0.0):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "METAL"
    prefs.get_devices()
    for d in prefs.devices:
        d.use = d.type == "METAL"
    s.cycles.device = "GPU"
    s.cycles.samples = samples
    s.cycles.use_denoising = True
    s.cycles.max_bounces = 8
    s.render.film_transparent = True
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGBA"
    s.view_settings.view_transform = "Standard"
    s.view_settings.exposure = exposure
    return s


def world(strength=1.0, stops=None, toward=(-.55, -.45, .70)):
    """A soft studio: one bright side at the upper left, warm floor, dark back."""
    s = bpy.context.scene
    w = bpy.data.worlds.new("w")
    s.world = w
    w.use_nodes = True
    nt = w.node_tree
    nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new
    out, bg, tc = N("ShaderNodeOutputWorld"), N("ShaderNodeBackground"), N("ShaderNodeTexCoord")
    dot = N("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    dot.inputs[1].default_value = Vector(toward).normalized()
    mr, ramp = N("ShaderNodeMapRange"), N("ShaderNodeValToRGB")
    mr.inputs["From Min"].default_value = -1
    L(tc.outputs["Generated"], dot.inputs[0])
    L(dot.outputs["Value"], mr.inputs["Value"])
    L(mr.outputs["Result"], ramp.inputs["Fac"])
    stops = stops or [(0, "#1A2238"), (.35, "#1C1A1E"), (.58, "#4A4038"), (.8, "#A89880"), (.92, "#FFF2DC"), (1, "#FFFFFF")]
    els = ramp.color_ramp.elements
    while len(els) < len(stops):
        els.new(.5)
    for e, (p, c) in zip(els, stops):
        e.position, e.color = p, lin(c)
    L(ramp.outputs["Color"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = strength
    L(bg.outputs[0], out.inputs[0])


def area(at, to, size, power, color="#FFFFFF"):
    d = bpy.data.lights.new("area", "AREA")
    d.energy, d.size, d.color = power, size, lin(color)[:3]
    o = bpy.data.objects.new("area", d)
    o.location = at
    o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)
    return o


def camera(at, to, ortho=None, lens=50):
    c = bpy.data.cameras.new("cam")
    if ortho:
        c.type, c.ortho_scale = "ORTHO", ortho
    c.lens = lens
    c.clip_end = 200
    o = bpy.data.objects.new("cam", c)
    o.location = at
    o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)
    bpy.context.scene.camera = o
    return o


def shoot(path, w, h):
    r = bpy.context.scene.render
    r.resolution_x, r.resolution_y, r.filepath = w, h, path
    bpy.ops.render.render(write_still=True)


# ------------------------------------------------------------------ Materials

def material(name, color, rough=.35, metal=0., coat=0., sss=0., spec=.5, vary=None, bump=0., emit=0.):
    """vary: (hex, scale, amount) mottles the colour a little."""
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = lin(color)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Coat Roughness"].default_value = .12
    b.inputs["Specular IOR Level"].default_value = spec
    b.inputs["Emission Color"].default_value = lin(color)
    b.inputs["Emission Strength"].default_value = emit
    if sss:
        b.inputs["Subsurface Weight"].default_value = sss
        b.inputs["Subsurface Radius"].default_value = (.10, .06, .03)
        b.inputs["Subsurface Scale"].default_value = 1.0
    if vary or bump:
        tc = nt.nodes.new("ShaderNodeTexCoord")
        n = nt.nodes.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value = vary[1] if vary else 8
        n.inputs["Detail"].default_value = 5
        nt.links.new(tc.outputs["Object"], n.inputs["Vector"])
        if vary:
            mr, mix = nt.nodes.new("ShaderNodeMapRange"), nt.nodes.new("ShaderNodeMix")
            mr.inputs["From Min"].default_value, mr.inputs["From Max"].default_value = .35, .7
            mr.inputs["To Max"].default_value = vary[2]
            mix.data_type = "RGBA"
            mix.inputs[6].default_value, mix.inputs[7].default_value = lin(color), lin(vary[0])
            nt.links.new(n.outputs["Fac"], mr.inputs["Value"])
            nt.links.new(mr.outputs["Result"], mix.inputs[0])
            nt.links.new(mix.outputs[2], b.inputs["Base Color"])
        if bump:
            bp = nt.nodes.new("ShaderNodeBump")
            bp.inputs["Strength"].default_value, bp.inputs["Distance"].default_value = bump, .02
            nt.links.new(n.outputs["Fac"], bp.inputs["Height"])
            nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
    return m


def gold(name="gold"):
    return material(name, "#E2B45C", rough=.24, metal=1.0, coat=.2, emit=.05)


def cut_shade(side):
    """The walls of a cut in a piece: its own material, deeper."""
    if side == "w":
        return [material("ivory_shade", "#8E7650", rough=.5), material("ivory_shade_edge", "#F6EBD0", rough=.3)]
    return [material("ebony_shade", "#0E0C0B", rough=.5), material("ebony_shade_edge", "#6E6154", rough=.3)]


def ivory():
    return [material("ivory", "#FAF2E2", rough=.34, coat=.25, sss=.10, vary=("#EEE0C4", 5, .5)),
            material("ivory_edge", "#FFFDF6", rough=.3, coat=.3, emit=.22)]


def ebony():
    return [material("ebony", "#2A2523", rough=.36, coat=.35, vary=("#1E1A19", 6, .7)),
            material("ebony_edge", "#6E6154", rough=.30, coat=.5, emit=.02)]


def carve(o, tool, mat=2):
    """Cuts a slot into an object; its walls take a material of the object."""
    for f in tool.data.polygons:
        f.material_index = 0
    tool.data.materials.clear()
    tool.data.materials.append(o.data.materials[mat])
    m = o.modifiers.new("cut", "BOOLEAN")
    m.operation, m.object, m.solver, m.material_mode = "DIFFERENCE", tool, "EXACT", "TRANSFER"
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    o.modifiers.clear()
    o.data = me
    bpy.data.objects.remove(tool)
    return o


def tool(size, at, rot):
    s = Solid().box((0, 0, 0), size)
    t = s.object([gold()], "tool", bevel=0)
    t.matrix_world = Matrix.Translation(at) @ rot
    bpy.context.view_layer.update()
    return t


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


def sun(d, power, color, angle):
    l = bpy.data.lights.new("sun", "SUN")
    l.energy, l.color, l.angle = power, lin(color)[:3], angle
    o = bpy.data.objects.new("sun", l)
    o.rotation_euler = Vector(d).to_track_quat("Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)


# ------------------------------------------------------------------ Shapes

class Solid:
    """Faces with a material slot each: 0 body, 1 trim."""

    def __init__(self):
        self.bm = bmesh.new()

    def _faces(self, verts, faces, slot):
        vs = [self.bm.verts.new(v) for v in verts]
        for f in faces:
            f = [vs[i] for i in dict.fromkeys(f)]
            if len(f) > 2:
                try:
                    self.bm.faces.new(f).material_index = slot
                except ValueError:
                    pass

    def lathe(self, prof, n=8, slot=0, phase=None, twist=False, at=(0, 0, 0), sx=1.0, sy=1.0, tilt=None):
        """prof: (radius, z[, 'cut']) from bottom to top. A `twist` ring is turned
        by half a step, so the band to it is made of triangles, as on a cut gem."""
        phase = PI / n if phase is None else phase
        rings, verts, faces = [], [], []
        ph = phase
        for p in prof:
            r, z = p[0], p[1]
            t = twist if len(p) < 3 else p[2]
            if t and rings:
                ph += PI / n
            ring = [len(verts) + i for i in range(1 if r < 1e-6 else n)]
            for i in range(len(ring)):
                a = ph + 2 * PI * i / n
                verts.append((r * sx * math.cos(a), r * sy * math.sin(a), z))
            rings.append((ring, bool(t)))
        for (a, _), (b, t) in zip(rings, rings[1:]):
            A, B = len(a), len(b)
            for i in range(max(A, B)):
                j = (i + 1) % n
                if A == 1:
                    faces.append((a[0], b[j], b[i]))
                elif B == 1:
                    faces.append((a[i], a[j], b[0]))
                elif t:
                    faces += [(a[i], a[j], b[i]), (a[j], b[j], b[i])]
                else:
                    faces.append((a[i], a[j], b[j], b[i]))
        if len(rings[0][0]) > 1:
            faces.append(tuple(reversed(rings[0][0])))
        if len(rings[-1][0]) > 1:
            faces.append(tuple(rings[-1][0]))
        M = Matrix.Translation(at) @ (tilt or Matrix())
        self._faces([M @ Vector(v) for v in verts], faces, slot)
        return self

    def box(self, c, size, slot=0, taper=1.0, rot=None):
        x, y, z = (s / 2 for s in size)
        v = [(sx * x * (taper if sz > 0 else 1), sy * y * (taper if sz > 0 else 1), sz * z) for sz in (-1, 1) for sy in (-1, 1) for sx in (-1, 1)]
        M = Matrix.Translation(c) @ (rot or Matrix())
        self._faces([M @ Vector(p) for p in v],
                    [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)], slot)
        return self

    def prism(self, pts, y0, y1, slot=0, M=None):
        """A polygon in x, z (counter-clockwise seen from the front) from y0 to y1."""
        n = len(pts)
        v = [(x, y0, z) for x, z in pts] + [(x, y1, z) for x, z in pts]
        f = [tuple(range(n)), tuple(reversed(range(n, 2 * n)))]
        f += [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]
        M = M or Matrix()
        self._faces([M @ Vector(p) for p in v], f, slot)
        return self

    def sculpt(self, outline, inner, edge, slot=0, M=None):
        """A flat-shaded relief on both sides of the plane y = 0: the outline
        lies at depth `edge`, inner points (x, z, depth) raise it."""
        pts = [Vector((p[0], p[1])) for p in outline] + [Vector((p[0], p[1])) for p in inner]
        depth = [p[2] if len(p) > 2 else edge for p in outline] + [p[2] for p in inner]
        n = len(outline)
        co, _, tris, orig, _, _ = geometry.delaunay_2d_cdt(pts, [], [list(range(n))], 1, 1e-6)
        dep = [depth[o[0]] for o in orig]
        m = len(co)
        v = [(p.x, -d, p.y) for p, d in zip(co, dep)] + [(p.x, d, p.y) for p, d in zip(co, dep)]
        f = [tuple(t) for t in tris] + [tuple(i + m for i in reversed(t)) for t in tris]
        back = {o[0]: i for i, o in enumerate(orig)}
        ring = [back[i] for i in range(n)]
        f += [(ring[i], ring[i] + m, ring[(i + 1) % n] + m, ring[(i + 1) % n]) for i in range(n)]
        M = M or Matrix()
        self._faces([M @ Vector(p) for p in v], f, slot)
        return self

    def object(self, mats, name="piece", bevel=.012, angle=24, edge=True, segments=1):
        """mats: body, body edge, trim, trim edge."""
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        for f in self.bm.faces:
            f.material_index = f.material_index * 2
        me = bpy.data.meshes.new(name)
        self.bm.to_mesh(me)
        for m in mats:
            me.materials.append(m)
        o = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(o)
        if bevel:
            # Each slot is bevelled on its own so that the rim keeps its material.
            bm = bmesh.new()
            bm.from_mesh(me)
            for slot in sorted({f.material_index for f in bm.faces}):
                es = [e for e in bm.edges if len(e.link_faces) == 2 and all(f.material_index == slot for f in e.link_faces)
                      and e.calc_face_angle(0) > math.radians(angle)]
                bmesh.ops.bevel(bm, geom=es, offset=bevel, segments=segments, affect="EDGES", profile=.6, clamp_overlap=True, material=slot + (1 if edge else 0), miter_outer="ARC" if segments > 1 else "SHARP")
            bm.to_mesh(me)
            bm.free()
        return o
