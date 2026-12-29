"""Paints every plate, button, pill, slot and round piece of the interface.

Writes the WebP files and their entries in slices.json. `pad` is what lies outside the solid piece:
shadow and glow. Round pieces are listed too, for their `pad`.
"""
from family_io import *

# ------------------------------------------------------------- Buttons
for name, body in (("gold", "gold"), ("dark", "onyx"), ("red", "red"), ("navy", "navy")):
    for pressed in (False, True):
        emit(f"button_{name}" + ("_down" if pressed else ""), 150, 60, (34, 28.5, 36, 30.5),
             lambda p, x, y: setting(p, x, y, 150, 60, 23, body, pressed=pressed, slab=6.6))
emit("button_play", 250, 77, (48, 38, 50, 38), lambda p, x, y: setting(p, x, y, 250, 77, 30, "green", lip=6.6, wall=5.6, hero=True, slab=8.8),
     pad=(10, 6, 12, 18), shadow=dict(dy=5.5, blur=4.2, alpha=.6))
emit("button_play_down", 250, 77, (48, 38, 50, 38), lambda p, x, y: setting(p, x, y, 250, 77, 30, "green", lip=6.6, wall=5.6, pressed=True, slab=8.8),
     pad=(10, 6, 12, 18), shadow=dict(dy=5.5, blur=4.2, alpha=.6))

# ------------------------------------------------------------- Plates
emit("title_plate", 120, 50, (38, 24, 40, 25), lambda p, x, y: setting(p, x, y, 120, 50, 20, "walnut", lip=4.8, wall=4.2, jelly=.6, spec=.42))
emit("pill", 80, 32, (26, 15, 28, 16), lambda p, x, y: setting(p, x, y, 80, 32, 16, "night", lip=3.1, wall=2.2, inset=True),
     pad=(6, 4, 8, 10), shadow=dict(dy=2.8, blur=2.3))
emit("slot_square", 64, 64, (20, 20, 21, 23), lambda p, x, y: setting(p, x, y, 64, 64, 15, "onyx", lip=3.3, wall=3.0, jelly=.42, metal=BRONZE, spec=.5),
     pad=(6, 4, 8, 11), shadow=dict(dy=3, blur=2.5))
emit("slot_square_on", 64, 64, (20, 20, 20, 23), lambda p, x, y: setting(p, x, y, 64, 64, 15, "walnut", lip=3.9, wall=3.0, jelly=.5, spec=.9),
     pad=(12, 12, 12, 13), shadow=dict(dy=3, blur=2.5, alpha=.4), glow=("#FFD88A", 4.2, 1.35))
emit("bar_track", 60, 22, (18, 10, 20, 11), lambda p, x, y: setting(p, x, y, 60, 22, 11, "night", lip=2.9, wall=1.8, inset=True),
     pad=(5, 3, 7, 8), shadow=dict(dy=2.2, blur=1.9))


def fill(p, x, y, w=40, h=14):
    b = BODIES["gold"]
    d, nx, ny = p.rrect(x, y, w, h, h / 2)
    p.over(ramp(np.clip((p.y - y) / h, 0, 1), ((0, "#FFF0C4"), (.3, "#F2CF7E"), (.62, "#DDB266"), (1, "#B98A3E"))), p.cover(d))
    p.over("#8A5E1E", np.exp(-(d / 1.0) ** 2) * np.clip(ny + .35, 0, 1) * p.cover(d) * .8)
    p.add("#FFE6A8", np.exp(-((d - 1.7) / .55) ** 2) * np.clip(ny, 0, 1) * .8)
    p.add("#FFFFF4", np.exp(-(np.abs(d - 2.3) / 1.0) ** 3) * np.clip(-ny, 0, 1) ** 1.5 * .95)


emit("bar_fill", 40, 14, (12, 6.5, 12, 6.5), fill, pad=(0, 0, 0, 0), shadow=None)

# ------------------------------------------------------------- Panels
emit("panel_onyx", 96, 96, (36, 36, 38, 40), lambda p, x, y: setting(p, x, y, 96, 96, 20, "night", lip=6.0, wall=4.8, inset=True))


def parchment(p, x, y, w=72, h=72, r=14, body="paper", rim="#8A6D45"):
    """A warm field sunk into its surroundings: no lip, only depth."""
    d, nx, ny = p.rrect(x, y, w, h, r)
    p.over(rim, p.cover(d))
    p.add("#FFF6DE", np.exp(-((d - .5) / .5) ** 2) * np.clip(ny, 0, 1) * .9)
    _inset(p, x + 1.1, y + 1.1, w - 2.2, h - 2.2, r - 1.1, BODIES[body], 1.0)


from paint import _inset  # noqa: E402
emit("panel_parchment", 72, 72, (27, 27, 27, 27), parchment, pad=(0, 0, 0, 0), shadow=None)
emit("panel_recess", 72, 60, (27, 27, 27, 27), lambda p, x, y: parchment(p, x, y, 72, 60, 16, "recess", "#A8946C"), pad=(0, 0, 0, 0), shadow=None)


def dialog(p, x, y, w=132, h=132, r=30):
    setting(p, x, y, w, h, r, "walnut", lip=5.6, wall=5.2, jelly=.45, spec=.55)
    q = 15.5
    X, Y, W, H, R = x + q, y + q, w - 2 * q, h - 5.2 - 2 * q, r - q * .8
    d, nx, ny = p.rrect(X - 2.4, Y - 2.4, W + 4.8, H + 4.8, R + 2.4)
    lit = nx * -.42 + ny * -.91
    p.over(INK, np.exp(-(np.clip(-d, 0, None) / 1.1) ** 2) * .6)
    s = np.clip(lit * .5 + .5, 0, 1)
    p.over(ramp(s, ((0, "#F6DC9A"), (.5, "#D4AF6A"), (1, "#8A5E1E"))), p.cover(d))
    p.add("#FFF8E0", np.exp(-((d - .5) / .45) ** 2) * np.clip(np.abs(lit), 0, 1) * .8)
    _inset(p, X, Y, W, H, R, BODIES["paper"], 1.25)


emit("panel_dialog", 132, 132, (50, 50, 52, 54), dialog, pad=(10, 6, 12, 18), shadow=dict(dy=6, blur=4.4, alpha=.6))


def tray(p, x, y, w=96, h=96, r=22):
    d, nx, ny = p.rrect(x, y, w, h, r)
    p.over("#0B0A09", p.cover(d) * .82)
    lit = nx * -.42 + ny * -.91
    p.over("#000000", np.exp(-(np.clip(d - 2, 0, None) / 4.5) ** 1.3) * np.clip(lit * .8 + .3, 0, 1) * p.cover(d) * .6)
    ring = np.clip(1 - np.abs(d - 1.25) / 1.25, 0, 1) ** .5
    p.over(ramp(lit * .5 + .5, ((0, "#8A6D4C"), (.5, "#5C4632"), (1, "#A88A60"))), ring * p.cover(d))
    p.add("#EAD0A0", np.exp(-((d - .7) / .5) ** 2) * np.clip(np.abs(lit), 0, 1) * .6)


emit("tray", 96, 96, (34, 34, 34, 34), tray, pad=(0, 0, 0, 0), shadow=None)


# ------------------------------------------------------------- Round pieces
def bars(p, cx, cy, icon, z=1.0):
    """Glyphs of straight bars with cut ends: a cross, a plus, an i."""
    def bar(half, thick, ang, ox=0, oy=0):
        a = np.radians(ang)
        X, Y = p.x - cx - ox * z, p.y - cy - oy * z
        u, v = np.abs(X * np.cos(a) + Y * np.sin(a)), np.abs(-X * np.sin(a) + Y * np.cos(a))
        q = 2 ** -.5
        return -np.maximum(np.maximum(u - half * z, v - thick * z), (u + v - (half + thick - 1.7) * z) * q)
    if icon == "cross":
        return np.maximum(bar(10.5, 3.1, 45), bar(10.5, 3.1, -45))
    if icon == "plus":
        return np.maximum(bar(10, 3.1, 0), bar(10, 3.1, 90))
    return np.maximum(bar(6.2, 3.1, 90, 0, 4.2), bar(3.2, 3.2, 90, 0, -7.6))


def round_piece(name, size, body, lip=4.6, wall=3.2, jelly=.6, spec=1.0, icon=None, line=INK, metal=GOLD, zoom=1.0, slab=None, pressed=False, pad=(7, 4, 9, 14)):
    def draw(p, x, y):
        face = setting(p, x, y, size, size + wall, size / 2, body, lip=lip, wall=wall, jelly=jelly, spec=spec, metal=metal, slab=slab, pressed=pressed)
        if icon:
            c, cy = size / 2, face[1] - y + face[3] / 2
            glyph(p, bars(p, x + c, y + cy, icon, zoom), y0=y + cy - 12 * zoom, y1=y + cy + 12 * zoom, line=line)
        return face
    h = size / 2 - 1
    emit(name, size, size, (h, h, h, h), draw, pad=pad, shadow=dict(dy=3.4, blur=2.6))


for down in (False, True):
    end = "_down" if down else ""
    round_piece("round_button" + end, 54, "onyx", lip=5.0, jelly=.62, spec=.55, slab=5.2, pressed=down)
    for name, body, icon in (("plus", "green", "plus"), ("close", "red", "cross"), ("info", "navy", "info")):
        round_piece(name + end, 48, body, icon=icon, zoom=.88, slab=4.8, pressed=down)
round_piece("badge_count", 26, "coin", lip=2.5, wall=2.0, jelly=.22, spec=.6, metal=COIN, pad=(4, 3, 5, 8))
