"""High-detail studio for the pre-rendered items.

Adds to kit.py: an environment built from Blender's studio HDRI plus strip
lights, engraved gold with dark recesses, enamel, absorbing glass, true gem
cuts, and closed relief meshes with clean outlines.
"""
import colorsys
import random
from kit import *
from mathutils import Matrix, Vector

HD = 6  # pixels per point; finish.py scales down to three
BROWN, NIGHT = "#4A2208", "#170B31"
hf = lambda n: os.path.join(RAW, "hf", n + ".npz")


# ------------------------------------------------------------- Light
def _env(w=2048, h=1024, calm=False):
    import glob
    path = glob.glob(os.path.join(bpy.utils.resource_path("LOCAL"), "datafiles/studiolights/world/studio.exr"))[0]
    src = bpy.data.images.load(path)
    sw, sh = src.size
    px = np.empty(sw * sh * 4, np.float32)
    src.pixels.foreach_get(px)
    px = px.reshape(sh, sw, 4)[..., :3]
    u, v = np.meshgrid((np.arange(w) + .5) / w, (np.arange(h) + .5) / h)
    phi, th = -(u - .5) * 2 * np.pi, (v - .5) * np.pi
    d = np.stack([np.cos(th) * np.cos(phi), np.cos(th) * np.sin(phi), np.sin(th)], -1)
    # Studio HDRI turned so its ceiling points to the top of the screen.
    q = np.stack([d[..., 0], -d[..., 2], d[..., 1]], -1)
    hu = np.clip((-np.arctan2(q[..., 1], q[..., 0]) / (2 * np.pi) + .5) * sw, 0, sw - 1).astype(int)
    hv = np.clip((np.arctan2(q[..., 2], np.hypot(q[..., 0], q[..., 1])) / np.pi + .5) * sh, 0, sh - 1).astype(int)
    env = np.minimum(px[hv, hu], 6) * 0.30
    y = d[..., 1:2]
    env += np.clip(y, 0, 1) * np.array([.10, .11, .17]) + np.clip(-y, 0, 1) * np.array([.13, .11, .26] if calm else [.26, .12, .05]) + .012

    # Broad fill from the camera side, brighter to the upper left, so faces
    # that look straight at the viewer glow instead of going black.
    f = np.clip(d @ (np.array([-.30, .42, .86]) / 1.003), 0, 1)[..., None]
    env += (f ** 3) * np.array([.98, .90, .80]) * (.30 if calm else .95)

    def soft(c, hw, hh, color, power, up=(0, 1, 0.001), edge=0.06):
        c = np.array(c, float); c /= np.linalg.norm(c)
        a = np.cross(up, c); a /= np.linalg.norm(a)
        b = np.cross(c, a)
        k = d @ c
        s, t = (d @ a) / np.maximum(k, 1e-3), (d @ b) / np.maximum(k, 1e-3)
        m = np.clip((hw - np.abs(s)) / edge + .5, 0, 1) * np.clip((hh - np.abs(t)) / edge + .5, 0, 1) * (k > 0.05)
        env[:] = env + m[..., None] * np.array(color) * power

    warm, cool, white = (1, .90, .74), (.45, .66, 1.0), (1, .98, .95)
    soft((-.52, .62, .62), .22, .20, white, 15)         # key window
    soft((-.05, .92, .42), 1.1, .07, warm, 9)           # top strip
    soft((-.93, .02, .42), .06, .9, white, 8)           # left strip
    soft((.95, .12, .16), .13, 1.1, cool, 9)            # cool rim
    soft((.30, -.93, .26), .75, .16, (.62, .58, 1) if calm else (1, .56, .25), 4)  # warm bounce
    soft((.42, .50, .78), .05, .30, white, 5)           # slim fill
    if calm:                                            # nothing small to mirror
        return _image(env, w, h)
    # Behind the glass: bright panels with dark gaps for the refraction.
    soft((.35, -.45, -.82), .42, .24, warm, 5)
    soft((-.55, .1, -.80), .13, .8, white, 3.5)
    soft((.65, .55, -.6), .10, .7, cool, 4)
    soft((-.1, .8, -.6), .5, .07, white, 5)
    rng = np.random.default_rng(3)
    for _ in range(26):                                 # pin lights for sparkle
        c = rng.normal(size=3)
        soft(c, .035, .035, white, 34, edge=.03)
    return _image(env, w, h)


def _image(env, w, h):
    im = bpy.data.images.new("env", w, h, float_buffer=True, is_data=True)
    im.pixels.foreach_set(np.concatenate([env, np.ones((h, w, 1))], -1).astype(np.float32).ravel())
    im.update()
    return im


def studio(samples=96, sun=1.5, strength=1.0, calm=False):
    scene = reset(samples)
    for o in [o for o in scene.collection.objects if o.type == "LIGHT"]:
        bpy.data.objects.remove(o)
    from kit import _sun
    _sun((-0.55, 0.68, 0.95), sun, 0.12, (1.0, 0.94, 0.84))
    nt = scene.world.node_tree
    nt.nodes.clear()
    out, bg, tex = (nt.nodes.new("ShaderNode" + n) for n in ("OutputWorld", "Background", "TexEnvironment"))
    tex.image = _env(calm=calm)
    bg.inputs["Strength"].default_value = strength
    nt.links.new(tex.outputs[0], bg.inputs[0])
    nt.links.new(bg.outputs[0], out.inputs[0])
    scene.world.cycles.sampling_method = "MANUAL"
    scene.world.cycles.sample_map_resolution = 2048
    scene.view_settings.view_transform = "Standard"
    c = scene.cycles
    c.max_bounces, c.transmission_bounces, c.glossy_bounces, c.diffuse_bounces, c.volume_bounces = 14, 14, 5, 3, 0
    c.caustics_reflective = c.caustics_refractive = False
    c.sample_clamp_indirect = 12
    c.adaptive_threshold = 0.02
    c.denoising_input_passes = "RGB_ALBEDO_NORMAL"
    return scene


def shot(name, w, h, cx=0, cy=0):
    render(name, w, h, cx, cy, scale=HD)
    clear_objects()
    for o in list(bpy.context.scene.collection.objects):
        if o.name.startswith("tmp_light"):
            bpy.data.objects.remove(o)


def lamp(x, y, z, power, color, radius=1.0):
    l = bpy.data.lights.new("tmp_light", "POINT")
    l.energy, l.color, l.shadow_soft_size = power, color, radius
    o = bpy.data.objects.new("tmp_light", l)
    o.location = (x * U, y * U, z * U)
    bpy.context.scene.collection.objects.link(o)


# ------------------------------------------------------------- Materials
class Nodes:
    def __init__(self, name):
        self.m = bpy.data.materials.new(name)
        self.m.use_nodes = True
        self.t = self.m.node_tree
        self.b = self.t.nodes["Principled BSDF"]

    def new(self, kind, **inputs):
        n = self.t.nodes.new("ShaderNode" + kind)
        for k, v in inputs.items():
            n.inputs[int(k[1:]) if k[0] == "_" and k[1:].isdigit() else k.replace("_", " ")].default_value = v
        return n

    def link(self, a, b):
        self.t.links.new(a, b)

    def grad(self, stops, axis="Y"):
        """Colour ramp along a world axis; stops are (points, hex)."""
        geo, sep = self.new("NewGeometry"), self.new("SeparateXYZ")
        self.link(geo.outputs["Position"], sep.inputs[0])
        mr = self.new("MapRange", From_Min=stops[0][0] * U, From_Max=stops[-1][0] * U)
        self.link(sep.outputs[axis], mr.inputs["Value"])
        r = self.new("ValToRGB")
        r.color_ramp.interpolation = "EASE"
        e = r.color_ramp.elements
        while len(e) < len(stops):
            e.new(.5)
        for el, (p, c) in zip(e, stops):
            el.position, el.color = (p - stops[0][0]) / (stops[-1][0] - stops[0][0]), lin(c)
        self.link(mr.outputs[0], r.inputs[0])
        return r.outputs[0]

    def mix(self, fac, a, b, mode="MIX"):
        n = self.new("Mix")
        n.data_type, n.blend_type = "RGBA", mode
        for i, v in ((0, fac), (6, a), (7, b)):
            if isinstance(v, bpy.types.NodeSocket):
                self.link(v, n.inputs[i])
            else:
                n.inputs[i].default_value = v
        return n.outputs[2]

    def noise(self, scale, detail=4, stretch=(1, 1, 1), space="Position"):
        geo = self.new("NewGeometry") if space == "Position" else self.new("TexCoord")
        mp = self.new("Mapping")
        mp.inputs["Scale"].default_value = stretch
        self.link(geo.outputs[space], mp.inputs[0])
        n = self.new("TexNoise", Scale=scale, Detail=detail)
        self.link(mp.outputs[0], n.inputs["Vector"])
        return n.outputs["Fac"]

    def ramp(self, sock, lo, hi, a=0.0, b=1.0):
        mr = self.new("MapRange", From_Min=lo, From_Max=hi, To_Min=a, To_Max=b)
        self.link(sock, mr.inputs[0])
        return mr.outputs[0]

    def set(self, **kw):
        for k, v in kw.items():
            s = self.b.inputs[k.replace("_", " ")]
            if isinstance(v, bpy.types.NodeSocket):
                self.link(v, s)
            else:
                s.default_value = v
        return self


def metal(name="gold", color="#FFC552", deep="#8A3A08", rough=0.15, wear=0.10, hi=None):
    """Polished metal; engraved recesses (the `cav` attribute) go dark and dull."""
    n = Nodes(name)
    ao = n.new("AmbientOcclusion", Distance=0.16)
    ao.samples = 6
    at = n.new("Attribute")
    at.attribute_name = "cav"
    shade = n.mix(n.ramp(ao.outputs["AO"], 0.25, 0.85), lin(deep), lin(color))
    col = n.mix(at.outputs["Fac"], shade, lin(deep))
    fine = n.noise(3.5, 5)
    r = n.new("MapRange", From_Min=.3, From_Max=.7, To_Min=rough, To_Max=rough + wear)
    n.link(fine, r.inputs[0])
    add = n.new("Math")
    add.operation = "MULTIPLY_ADD"
    n.link(at.outputs["Fac"], add.inputs[0])
    add.inputs[1].default_value = 0.35
    n.link(r.outputs[0], add.inputs[2])
    n.set(Base_Color=col, Metallic=1.0, Roughness=add.outputs[0], Specular_Tint=lin(hi or "#FFF2C8"),
          Emission_Color=col, Emission_Strength=0.10)
    return n.m


def enamel(name, lo, mid, hi, y0=-20, y1=20, rough=0.35, emit=0.10, rays=0, metalness=0.35):
    """Vitreous enamel: a glittering base under a clear, perfectly smooth coat."""
    n = Nodes(name)
    col = n.grad(((y0, lo), ((y0 + y1) / 2, mid), (y1, hi)))
    n.set(Base_Color=col, Metallic=metalness, Roughness=rough, Coat_Weight=1.0, Coat_Roughness=0.02, Coat_IOR=1.6,
          Emission_Color=col, Emission_Strength=emit)
    if rays:
        # Engine-turned sunburst under the coat.
        geo, sep = n.new("NewGeometry"), n.new("SeparateXYZ")
        n.link(geo.outputs["Position"], sep.inputs[0])
        at = n.new("Math"); at.operation = "ARCTAN2"
        n.link(sep.outputs["Y"], at.inputs[0]); n.link(sep.outputs["X"], at.inputs[1])
        mul = n.new("Math"); mul.operation = "MULTIPLY"; mul.inputs[1].default_value = rays
        n.link(at.outputs[0], mul.inputs[0])
        sn = n.new("Math"); sn.operation = "SINE"
        n.link(mul.outputs[0], sn.inputs[0])
        bp = n.new("Bump", Strength=0.55, Distance=0.12)
        n.link(sn.outputs[0], bp.inputs["Height"])
        n.link(bp.outputs[0], n.b.inputs["Normal"])
    return n.m


def lacquer(name, color, rough=0.3, coat=0.8, emit=0.0, **kw):
    n = Nodes(name)
    n.set(Base_Color=lin(color), Roughness=rough, Coat_Weight=coat, Coat_Roughness=0.04,
          Emission_Color=lin(color), Emission_Strength=emit, **kw)
    return n.m


def outline(name, color):
    """Matt dark edge that separates a piece from any background."""
    n = Nodes(name)
    n.set(Base_Color=lin(color), Roughness=.7, Specular_IOR_Level=.1)
    return n.m


def glass(name, color, ior=1.75, density=1.0, rough=0.0, glow=0.0, glow_color=None, leaf=0.0, leaf_color=None):
    """Clear gem material: colour comes from absorption inside the volume.

    `density` is the absorption per ten points of travel. Shadow rays pass
    tinted, so gems light up what lies beneath them. `glow` adds inner light.
    """
    n = Nodes(name)
    t, out = n.t, n.t.nodes["Material Output"]
    t.nodes.remove(n.b)
    g = n.new("BsdfGlass", IOR=ior, Roughness=rough)
    g.inputs["Color"].default_value = (1, 1, 1, 1)
    tr = n.new("BsdfTransparent")
    c = lin(color)
    tr.inputs[0].default_value = tuple(0.35 + 0.65 * v for v in c[:3]) + (1,)
    lp, mx = n.new("LightPath"), n.new("MixShader")
    n.link(lp.outputs["Is Shadow Ray"], mx.inputs[0])
    n.link(g.outputs[0], mx.inputs[1])
    n.link(tr.outputs[0], mx.inputs[2])
    surf = mx.outputs[0]
    if glow:
        # Light seen from inside the stone, stronger face-on than at the rim.
        em, add = n.new("Emission", Strength=glow), n.new("AddShader")
        em.inputs[0].default_value = lin(glow_color or color)
        n.link(surf, add.inputs[0]); n.link(em.outputs[0], add.inputs[1])
        surf = add.outputs[0]
    if leaf:
        # Part of the surface answers like polished metal, for crisp facets.
        mt, mm = n.new("BsdfMetallic", Roughness=.08), n.new("MixShader")
        mt.inputs["Base Color"].default_value = lin(leaf_color or color)
        mt.inputs["Edge Tint"].default_value = (1, 1, 1, 1)
        mm.inputs[0].default_value = leaf
        n.link(surf, mm.inputs[1]); n.link(mt.outputs[0], mm.inputs[2])
        surf = mm.outputs[0]
    n.link(surf, out.inputs["Surface"])
    ab = n.new("VolumeAbsorption", Density=density)
    ab.inputs["Color"].default_value = c
    n.link(ab.outputs[0], out.inputs["Volume"])
    return n.m


def foil(name, lo, mid, hi, y0, y1, rough=0.18, emit=0.25):
    """Metal leaf under a stone; keeps gems saturated at small sizes."""
    n = Nodes(name)
    col = n.grad(((y0, lo), ((y0 + y1) / 2, mid), (y1, hi)))
    n.set(Base_Color=col, Metallic=0.9, Roughness=rough, Emission_Color=col, Emission_Strength=emit)
    return n.m


# ------------------------------------------------------------- Meshes
def mesh(name, co, faces, mat, smooth=True, cav=None, bevel=0.0, seg=2):
    """Mesh from points (in points) and an index array or list of faces."""
    me = bpy.data.meshes.new(name)
    if isinstance(faces, np.ndarray):
        k = faces.shape[1]
        me.vertices.add(len(co))
        me.vertices.foreach_set("co", (np.asarray(co, np.float32) * U).ravel())
        me.loops.add(faces.size)
        me.loops.foreach_set("vertex_index", faces.astype(np.int32).ravel())
        me.polygons.add(len(faces))
        me.polygons.foreach_set("loop_start", np.arange(len(faces), dtype=np.int32) * k)
        me.update(calc_edges=True)
    else:
        me.from_pydata([tuple(float(c) * U for c in v) for v in co], [], faces)
    me.polygons.foreach_set("use_smooth", np.full(len(me.polygons), smooth))
    if cav is not None:
        me.attributes.new("cav", "FLOAT", "POINT").data.foreach_set("value", np.asarray(cav, np.float32).ravel())
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if bevel:
        b = ob.modifiers.new("b", "BEVEL")
        b.width, b.segments, b.limit_method, b.angle_limit = bevel * U, seg, "ANGLE", math.radians(9)
    return ob


def relief(name, mat, size=52, z=0.0, x=0.0, y=0.0, depth=None, smooth=True, scale=1.0):
    """Relief from an .npz with its outline snapped to the exact contour.

    `depth` closes the mesh with a mirrored underside of that relative height,
    which solid glass needs.
    """
    q = np.load(hf(name))
    h, d = q["h"].copy(), q["d"]
    rows, cols = h.shape
    step = size / (cols - 1)
    xs = (np.arange(cols) / (cols - 1) - .5) * size
    ys = -(np.arange(rows) / (rows - 1) - .5) * step * (rows - 1)
    gx, gy = np.meshgrid(xs, ys)
    dy, dx = np.gradient(d, step)
    dy = -dy
    g = np.maximum(dx * dx + dy * dy, .2)
    out = d < 0
    gx = np.where(out, gx - d * dx / g, gx)
    gy = np.where(out, gy - d * dy / g, gy)
    h = np.where(out, h - 1.5 * d, h)
    inside = ~out
    keep = inside[1:, :-1] | inside[1:, 1:] | inside[:-1, 1:] | inside[:-1, :-1]
    idx = np.arange(rows * cols).reshape(rows, cols)
    quads = np.stack([idx[1:, :-1], idx[1:, 1:], idx[:-1, 1:], idx[:-1, :-1]], -1)[keep]
    co = np.stack([gx * scale + x, gy * scale + y, h * scale + z], -1).reshape(-1, 3)
    cav = q["cav"].ravel() if "cav" in q.files else np.zeros(rows * cols)
    if depth:
        lo = q["low"] if "low" in q.files else h * depth
        co2 = np.stack([gx * scale + x, gy * scale + y, z - np.where(out, 0, lo) * scale], -1).reshape(-1, 3)
        n = rows * cols
        o = out.ravel()
        under = np.where(o, np.arange(n), np.arange(n) + n)  # share the rim
        quads = np.concatenate([quads, under[quads][:, ::-1]])
        co, cav = np.concatenate([co, co2]), np.concatenate([cav, cav])
    used, inv = np.unique(quads, return_inverse=True)
    return mesh(name, co[used], inv.reshape(quads.shape), mat, smooth, cav[used])


def surface(fn, nu, nv, mat, closed_u=False, disp=None, cav=None, name="surface"):
    """Grid mesh from fn(u, v) -> (N, 3) with optional displacement along normals."""
    u = np.linspace(0, 1, nu, endpoint=not closed_u)
    v = np.linspace(0, 1, nv)
    uu, vv = np.meshgrid(u, v)
    p = fn(uu, vv)
    if disp is not None:
        e = 1e-3
        du = fn(uu + e, vv) - fn(uu - e, vv)
        dv = fn(uu, np.clip(vv + e, 0, 1)) - fn(uu, np.clip(vv - e, 0, 1))
        n = np.cross(du, dv)
        n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
        p = p + n * disp(uu, vv)[..., None]
    idx = np.arange(nu * nv).reshape(nv, nu)
    r = np.roll(idx, -1, 1) if closed_u else idx[:, 1:]
    l = idx if closed_u else idx[:, :-1]
    quads = np.stack([l[:-1], r[:-1], r[1:], l[1:]], -1).reshape(-1, 4)
    return mesh(name, p.reshape(-1, 3), quads, mat, True, None if cav is None else cav(uu, vv).ravel())


_strips = {}


def strip(name):
    """An engraving tile made by make_hd.py; returns a sampler for (u, v)."""
    if name not in _strips:
        _strips[name] = np.load(hf(name))["h"]
    a = _strips[name]

    def sample(u, v):
        y = np.clip(v, 0, 1) * (a.shape[0] - 1)
        x = np.mod(u, 1) * a.shape[1]
        x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
        fx, fy = x - x0, y - y0
        x0 %= a.shape[1]
        x1, y1 = (x0 + 1) % a.shape[1], np.minimum(y0 + 1, a.shape[0] - 1)
        return (a[y0, x0] * (1 - fx) + a[y0, x1] * fx) * (1 - fy) + (a[y1, x0] * (1 - fx) + a[y1, x1] * fx) * fy
    return sample


# ------------------------------------------------------------- Gems
def outline_round(n):
    a = np.arange(n) * 2 * np.pi / n
    return np.stack([np.cos(a), np.sin(a)], 1)


def outline_square(n, corner=0.28):
    """Cut-corner square walked in n even steps."""
    c = 1 - corner
    p = np.array([(1, -c), (1, c), (c, 1), (-c, 1), (-1, c), (-1, -c), (-c, -1), (c, -1)], float)
    return walk(p, n)


def outline_heart(n):
    t = np.linspace(0, 2 * np.pi, 400, endpoint=False)
    p = np.stack([-16 * np.sin(t) ** 3, 13 * np.cos(t) - 5 * np.cos(2 * t) - 2 * np.cos(3 * t) - np.cos(4 * t) + 2.5], 1) / 16
    return walk(p, n)


def walk(p, n):
    q = np.vstack([p, p[:1]])
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    t = np.arange(n) / n * s[-1]
    return np.stack([np.interp(t, s, q[:, 0]), np.interp(t, s, q[:, 1])], 1)


BRILLIANT = (((.56, .34, 0), (.80, .22, .5), (1.0, .05, 0), (1.0, -.04, 0), (.55, -.40, .5)), -.72)
STEP = (((.52, .36, 0), (.74, .28, 0), (.90, .16, 0), (1.0, .02, 0), (1.0, -.06, 0), (.72, -.34, 0), (.40, -.56, 0)), -.66)


def cut_gem(outline, n, size, mat, cut=BRILLIANT, x=0, y=0, z=0, rot=(0, 0, 0), stretch=(1, 1, 1), bevel=0.12, name="gem"):
    """A faceted stone. Cuts are rings of (scale, height, half-step phase)."""
    rings, culet = cut
    base = outline(n * 2)
    v = []
    for s, h, ph in rings:
        pts = base[(1 if ph else 0)::2] * s
        v += [(px * size, py * size, h * size) for px, py in pts]
    f = [tuple(range(n))]
    for k in range(len(rings) - 1):
        a, b = k * n, (k + 1) * n
        pa, pb = rings[k][2], rings[k + 1][2]
        for i in range(n):
            j = (i + 1) % n
            if pa == pb:
                f.append((a + i, b + i, b + j, a + j))
            elif not pa:      # next ring is turned forward by half a step
                f += [(a + i, b + i, a + j), (b + i, b + j, a + j)]
            else:
                f += [(a + i, b + j, a + j), (a + i, b + i, b + j)]
    c = len(v)
    v.append((0, 0, culet * size))
    a = (len(rings) - 1) * n
    f += [(a + (i + 1) % n, a + i, c) for i in range(n)]
    ob = mesh(name, v, f, mat, smooth=False, bevel=bevel, seg=1)
    ob.matrix_world = (Matrix.Translation(Vector((x, y, z)) * U)
                       @ Matrix.Rotation(math.radians(rot[2]), 4, "Z") @ Matrix.Rotation(math.radians(rot[1]), 4, "Y")
                       @ Matrix.Rotation(math.radians(rot[0]), 4, "X") @ Matrix.Diagonal((*stretch, 1)))
    return ob


def ball(x, y, z, r, mat, seg=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, radius=r * U, location=(x * U, y * U, z * U))
    o = bpy.context.object
    o.data.materials.append(mat)
    o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons))
    return o
