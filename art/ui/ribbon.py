"""The arched ribbon, from Blocks & Spells: one folded strip of cloth, in the
red of the coach's bow tie. ../pieces/bl.sh ribbon.py 96 ribbon"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hd import *

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
samples = int(args[0]) if args else 64
only = args[1:]
W, H = 312, 84
BAND, FRONT, INNER, TIP = 42, 114, 88, 147          # height, and half widths
R1, R2, ARCH, SLANT, NOTCH = 3.8, 3.6, 8.5, .84, 15


def path(s):
    """(x, z, part) along half of the strip; part runs 0 front, 1 turned, 2 tail."""
    a, b, c, d = FRONT, np.pi * R1, FRONT - INNER, np.pi * R2
    x, z = np.where(s < a, s, 0.0), np.zeros_like(s)
    t = np.clip((s - a) / R1, 0, np.pi)
    x = np.where(s >= a, FRONT + R1 * np.sin(t), x); z = np.where(s >= a, -R1 * (1 - np.cos(t)), z)
    q = s - a - b
    x = np.where(q > 0, FRONT - np.minimum(q, c), x)
    q = q - c
    t = np.clip(q / R2, 0, np.pi)
    x = np.where(q > 0, INNER - R2 * np.sin(t), x); z = np.where(q > 0, -2 * R1 - R2 * (1 - np.cos(t)), z)
    q = q - d
    x = np.where(q > 0, INNER + q, x)
    return x, z, np.clip(q / (TIP - INNER), 0, 1)


FULL = FRONT + np.pi * R1 + (FRONT - INNER) + np.pi * R2 + (TIP - INNER)


def cloth(u, v):
    side = np.sign(u - .5)
    s = np.abs(u - .5) * 2 * (FULL - NOTCH * (1 - np.abs(2 * v - 1)))
    x, z, tail = path(s)
    front = np.clip(s / FRONT, 0, 1)
    y = BAND * (.5 - v) - ARCH * front ** 2 + 3.5 * tail ** 1.4
    bulge = 5.0 * (1 - front ** 2) + 1.6 * np.sin(np.pi * v) * (s < FRONT) * np.clip((FRONT - s) / 12, 0, 1)
    wave = 1.5 * np.sin(tail * 4.4) * (tail > 0)
    deep = z + wave
    return np.stack([side * x, y + SLANT * deep, z * 1.6 + bulge + wave], -1)


def thread(v0, v1, lift):
    """A cord sewn along the strip between two heights."""
    def fn(u, v):
        w = v0 + (v1 - v0) * v
        e = 1e-3
        n = np.cross(cloth(u + e, w) - cloth(u - e, w), cloth(u, w - e) - cloth(u, w + e))
        n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
        return cloth(u, w) + n * (lift * np.sin(np.pi * v))[..., None]
    return fn


def fabric(name, back, fold, mid, hi, sheen):
    n = Nodes(name)
    base = n.grad(((-26, back), (-9, fold), (-2, mid), (6, hi)), axis="Z")
    weave = n.noise(1.2, 5, (1, 7, 1))
    col = n.mix(n.ramp(weave, .3, .7, 0, .16), base, lin(back))
    at = n.new("Attribute")                         # runs 0 to 1 from top to bottom
    at.attribute_name = "cav"
    col = n.mix(n.ramp(at.outputs["Fac"], .50, .12, 0, .55), col, n.mix(1.0, col, lin("#FFFFFF"), "SOFT_LIGHT"))
    col = n.mix(n.ramp(at.outputs["Fac"], .45, 1.0, 0, .75), col, n.mix(1.0, col, lin(fold), "MULTIPLY"))
    ao = n.new("AmbientOcclusion", Distance=1.1)
    ao.samples = 8
    col = n.mix(n.ramp(ao.outputs["AO"], .30, .92), n.mix(1.0, col, lin(mid), "MULTIPLY"), col)
    n.set(Base_Color=col, Roughness=.42, Emission_Color=col, Emission_Strength=.10)
    b = n.b.inputs
    b["Sheen Weight"].default_value, b["Sheen Tint"].default_value = .35, lin(sheen)
    b["Specular IOR Level"].default_value = .4
    return n.m


KINDS = {                                              # back, fold, middle, high, sheen; then the threads
    "ribbon": (("#3E0810", "#5A0C16", "#8C1421", "#A21C2A", "#C86A66"), ("#E8C070", "#7A5218")),
}
studio(samples, sun=1.75, strength=.42)
for name, (c, trim) in KINDS.items():
    if only and name not in only:
        continue
    ob = surface(cloth, 900, 48, fabric(name, *c), cav=lambda u, v: v)
    m = ob.modifiers.new("s", "SOLIDIFY")
    m.thickness, m.offset = 1.1 * U, 0
    gold = metal("trim", trim[0], trim[1], .16)
    gold.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = .30
    for a in (.080, .872):
        surface(thread(a, a + .048, 1.7), 900, 9, gold)
    render(name, W, H, 0, -8, scale=8)
    clear_objects()
