"""The six pieces, twice: SOLID stands on the 3D board, FLAT is drawn for the 2D
board, seen straight from the side. A piece is one material from foot to head: no collars, no bands, no
gold. The flat ones have larger heads and a wider stance, to read at 40 px."""
from kit import *


def foot(s, r, h=1.0, n=8):
    s.lathe([(r, 0), (r, .075 * h), (r * .86, .135 * h)], n)
    return s


def merlons(s, z, r, inner, h, faces=(0, 2, 4, 6), grow=1.0):
    """Blocks on the rim of an eight-sided tower, one on every second face."""
    for i in faces:
        a0, a1 = PI / 8 + (i - 1) * PI / 4 + PI / 4 * 0, PI / 8 + i * PI / 4
        mid = (a0 + a1) / 2
        half = PI / 8 * grow
        p = [(q * math.cos(mid + t), q * math.sin(mid + t)) for q, t in ((r, -half), (r, half), (inner, half), (inner, -half))]
        v = [(x, y, z) for x, y in p] + [(x, y, z + h) for x, y in p]
        s._faces(v, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], 0)


def cross(s, z, h, w, t, slot=0):
    """One solid cross with a raised middle, so that its planes catch the light."""
    a, m, y = t / 2, z + h * .58, t * .52
    pts = [(-a, z), (a, z), (a * .86, m - a), (w / 2, m - a * 1.15), (w / 2, m + a * 1.15), (a * .86, m + a), (a * 1.15, z + h), (-a * 1.15, z + h),
           (-a * .86, m + a), (-w / 2, m + a * 1.15), (-w / 2, m - a * 1.15), (-a * .86, m - a)]
    s.sculpt([(p[0], p[1], y * .55) for p in pts], [(0, z + .01, y), (0, m, y * 1.2), (0, z + h - a * .7, y), (w / 2 - a * .7, m, y), (-w / 2 + a * .7, m, y)], y, slot=slot)


HORSE = [(-.20, .00), (.22, .00), (.265, .14), (.25, .30), (.20, .45), (.12, .57), (.035, .645), (.025, .735), (-.045, .675),
         (-.13, .635), (-.225, .52), (-.325, .425), (-.345, .345), (-.29, .30), (-.215, .325), (-.13, .345), (-.095, .31), (-.13, .22), (-.19, .12)]
# x, z, how far the side swells out
MUSCLE = [(.03, .06, .165), (.12, .20, .175), (.03, .30, .135), (.13, .39, .125), (.03, .46, .135), (-.055, .56, .105), (-.12, .47, .135),
          (-.22, .40, .095), (.045, .585, .085), (-.05, .16, .165)]


def horse(s, scale=1.0, z=0.0, edge=.055, dx=0.0, wide=1.0):
    thick = {0: .13, 1: .13, 2: .10, 3: .07, 4: .05, 5: .045, 6: .05, 7: .02, 8: .055, 9: .06, 10: .055, 11: .065, 12: .06, 13: .06, 17: .12, 18: .13}
    out = [((x + dx) * scale, y * scale + z, thick.get(i, edge) * scale * wide) for i, (x, y) in enumerate(HORSE)]
    s.sculpt(out, [((x + dx) * scale, y * scale + z, d * scale * wide) for x, y, d in MUSCLE], edge)
    # The mane: four thick locks down the back of the neck.
    P = lambda x, y: ((x + dx) * scale, y * scale + z)
    locks = [[(.03, .735), (.005, .60), (.115, .545), (.16, .60)], [(.115, .58), (.09, .47), (.185, .405), (.235, .475)],
             [(.185, .445), (.15, .33), (.235, .255), (.29, .335)], [(.235, .30), (.19, .18), (.265, .10), (.315, .185)]]
    for i, l in enumerate(locks):
        w = (.052 + .012 * i) * scale * wide
        s.prism([P(*p) for p in reversed(l)], -w, w)
    for side in (-1, 1):
        s.lathe([(.030, 0), (.017, .022), (0, .026)], n=6, at=(P(-.125, .555)[0], side * .094 * scale * wide, P(-.125, .555)[1]),
                tilt=Matrix.Rotation(-side * PI / 2, 4, "X") if side > 0 else Matrix.Rotation(PI / 2, 4, "X"))
    return s


def build(kind, mats, flat, bevel, angle=30):
    """The finished object of a piece; the bishop's mitre is cut on its own."""
    o = (straight_king if kind == "straight_king" else (FLAT if flat else SOLID)[kind])().object(mats, kind, bevel=bevel, angle=angle)
    if kind in ("b", "bishop"):
        m = Solid()
        if flat:
            m.lathe([(.125, .399), (.255, .53, True), (.24, .67, True), (.075, .865, True), (.05, .87)])
        else:
            m.lathe([(.115, .539), (.235, .67, True), (.215, .80, True), (.07, .965, True), (.05, .97)])
        m = m.object(mats, "mitre", bevel=bevel, angle=angle)
        carve(m, tool((.30, .9, .045 if flat else .06), (.155, 0, .69 if flat else .85), Matrix.Rotation(-.98, 4, "Y")))
        bpy.ops.object.select_all(action="DESELECT")
        m.select_set(True)
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.join()
    return o


# --------------------------------------------------------------- For the 3D board

def pawn():
    s = foot(Solid(), .33)
    s.lathe([(.255, .135), (.155, .28, True), (.115, .43, True), (.205, .54, True), (.215, .64, True), (.135, .745, True), (0, .775)])
    return s


def rook():
    s = foot(Solid(), .36)
    s.lathe([(.285, .135), (.205, .33, True), (.195, .56, True), (.33, .69), (.33, .79), (.215, .79), (.20, .72)])
    merlons(s, .789, .33, .20, .125)
    return s


def bishop():                                   # the mitre is added by build()
    s = foot(Solid(), .34)
    s.lathe([(.265, .135), (.155, .32, True), (.115, .54, True)])
    s.lathe([(.045, .965), (.088, 1.02), (.045, 1.075), (0, 1.08)], n=6)
    return s


def add(s, part, M):
    """Moves a finished part into place, with its materials."""
    part.bm.verts.index_update()
    for slot in (0, 1):
        s._faces([M @ v.co for v in part.bm.verts], [tuple(v.index for v in f.verts) for f in part.bm.faces if f.material_index == slot], slot)
    loose = [v for v in s.bm.verts if not v.link_faces]
    bmesh.ops.delete(s.bm, geom=loose, context="VERTS")


def knight():
    s = foot(Solid(), .35)
    s.lathe([(.30, .134), (.21, .25)])
    # The head leans back a little, so that its profile is seen from above.
    h = Solid()
    horse(h, 1.18, -.03, dx=.03, wide=1.10)
    add(s, h, Matrix.Translation((0, .0, .17)) @ Matrix.Rotation(-.30, 4, "X"))
    return s


def queen():
    s = foot(Solid(), .38)
    s.lathe([(.29, .135), (.175, .34, True), (.13, .58, True), (.25, .77, True), (.315, .86, True), (.20, .87)])
    for i in range(8):
        a = 2 * PI * i / 8
        d = Vector((math.cos(a), math.sin(a), 0))
        s.lathe([(.098, 0), (.072, .11), (0, .215)], n=4, at=d * .245 + Vector((0, 0, .835)), tilt=Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(.50, 4, "Y"))
    s.lathe([(.20, .85), (.13, .97, True), (.07, 1.01)])
    s.lathe([(.06, 1.0), (.125, 1.08), (.06, 1.16), (0, 1.17)], n=6)
    return s


def king(lean=.58):
    s = foot(Solid(), .40)
    s.lathe([(.31, .135), (.19, .36, True), (.145, .62, True), (.315, .87, True), (.315, .95), (.17, 1.03, True), (.10, 1.035), (0, 1.035)])
    # The cross leans back a little, so that its face is seen from above.
    c = Solid()
    cross(c, 0, .45, .43, .16, slot=1)          # slot 1: solid.py makes it a little lighter
    if lean:
        M = Matrix.Translation((0, .0, 1.01)) @ Matrix.Rotation(-lean, 4, "X")
    else:
        # A knob on the crown holds it.
        s.lathe([(.15, 1.0), (.135, 1.075), (.10, 1.11), (0, 1.11)])
        M = Matrix.Translation((0, 0, 1.04)) @ Matrix.Diagonal((1.12, 1.5, 1, 1))
    add(s, c, M)
    return s


def straight_king():
    """For kings that are seen from the side or lie down: a leaning cross would
    look broken off."""
    return king(0)


SOLID = dict(pawn=pawn, knight=knight, bishop=bishop, rook=rook, queen=queen, king=king)


# --------------------------------------------------------------- For the 2D board

def base2(s, r=.40, w2=.30):
    s.lathe([(r, 0), (r, .085), (r * .90, .125)])
    s.lathe([(r * .80, .125), (w2, .21)])
    return s


def f_pawn():
    s = base2(Solid(), .33, .25)
    s.lathe([(.235, .21), (.12, .425, True), (.205, .53, True), (.215, .63, True), (.135, .74, True), (0, .765)])
    return s


def f_rook():
    s = base2(Solid(), .38, .30)
    s.lathe([(.285, .21), (.215, .35, True), (.205, .485, True), (.355, .60), (.355, .70), (0, .70)])
    # Three teeth and two gaps, all equally wide from the side.
    w = .355 * math.cos(PI / 8) * 2 / 5
    for i in (-2, 0, 2):
        s.prism([((i - .5) * w, .699), ((i + .5) * w, .699), ((i + .5) * w, .85), ((i - .5) * w, .85)], -.21, .21)
    return s


def f_bishop():                                 # the mitre is added by build()
    s = base2(Solid(), .36, .27)
    s.lathe([(.25, .21), (.165, .315, True), (.125, .40, True)])
    s.lathe([(.05, .86), (.078, .91), (.05, .96), (0, .965)], n=6)
    return s


def f_knight():
    s = base2(Solid(), .37, .30)
    horse(s, 1.06, .205, dx=.035, wide=1.0)
    return s


def f_queen():
    s = base2(Solid(), .37, .28)
    s.lathe([(.26, .209), (.205, .32)])
    # A fan of five tall points, a crown at any size.
    tips = [(-.44, .73), (-.235, .86), (0, .90), (.235, .86), (.44, .73)]
    lows = [(-.265, .52), (-.09, .53), (.09, .53), (.265, .52)]
    out = [(-.195, .275, .15), (.195, .275, .15), (.34, .45, .14)]
    for i in range(4, -1, -1):
        out.append((*tips[i], .025))
        if i:
            out.append((*lows[i - 1], .10))
    out.append((-.34, .45, .14))
    s.sculpt(out, [(0, .36, .26), (-.15, .37, .24), (.15, .37, .24), (0, .52, .19), (-.18, .50, .17), (.18, .50, .17)], .05)
    for x, z in tips:
        s.lathe([(.03, -.05), (.062, 0), (.03, .05), (0, .052)], n=6, at=(x * 1.02, 0, z + .025))
    return s


def f_king():
    s = base2(Solid(), .37, .28)
    s.lathe([(.26, .209), (.205, .32)])
    # Two broad wings rising from a narrow waist.
    out = [(-.195, .275, .15), (.195, .275, .15), (.37, .43, .15), (.43, .56, .12), (.39, .68, .10), (.26, .735, .11), (.12, .70, .13), (.055, .755, .11),
           (-.055, .755, .11), (-.12, .70, .13), (-.26, .735, .11), (-.39, .68, .10), (-.43, .56, .12), (-.37, .43, .15)]
    s.sculpt(out, [(0, .36, .26), (-.17, .40, .25), (.17, .40, .25), (0, .58, .24), (-.25, .58, .23), (.25, .58, .23)], .1)
    cross(s, .74, .285, .27, .10)
    return s


FLAT = dict(p=f_pawn, n=f_knight, b=f_bishop, r=f_rook, q=f_queen, k=f_king)
