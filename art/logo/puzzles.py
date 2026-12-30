"""The logo of the puzzles: Viktor's drawing as it is, and under it PUZZLES, laid
from pieces of a jigsaw, in a colour of its own. The last piece is on its way in.

    python3 art/logo/puzzles.py

Writes ui/puzzles_tag.webp (six pieces), ui/puzzles_last.webp (the last one,
which the app drops into its place). Eczar is under the Open Font License."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
UI = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/ui")
K = 3                                            # drawn this much larger
CELL, HEIGHT, KNOB = 186, 214, 27                # a piece, in pixels of the finished picture
EDGE, DEEP, PAD = 11, 15, 34                      # dark outline, depth, room around it
LETTERS = "PUZZLES"
TOP, LOW, RIM, SIDE, SIDE_D, INK = "#46C9C4", "#1E9CA2", "#A6F3E6", "#0F6F7C", "#0A4754", "#2A120E"
FACE_T, FACE_B = "#FFFAEE", "#F1D9AE"
rgb = lambda h: np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)], np.float32)
font = ImageFont.truetype(os.path.join(HERE, "Eczar.ttf"), 218 * K)
font.set_variation_by_axes([800])

W, H = CELL * len(LETTERS) + PAD * 2, HEIGHT + PAD * 2 + 20


def piece(i):
    """The outline of a piece: a knob at the right, a hole for one at the left."""
    im = Image.new("L", (W * K, H * K), 0)
    d = ImageDraw.Draw(im)
    x, y = PAD + i * CELL, PAD
    # Neighbours do not stand in line: up and down a little.
    y += (-5, 4, -3, 5, -4, 3, -4)[i]
    r = lambda *v: [q * K for q in v]
    d.rounded_rectangle(r(x + 2, y, x + CELL - 2, y + HEIGHT), 20 * K, fill=255)
    def knob(cx, cy, s, fill):
        d.ellipse(r(cx - s, cy - s, cx + s, cy + s), fill=fill)
    cy = PAD + HEIGHT * .5
    if i:
        knob(x + KNOB * .55, cy, KNOB + 3, 0); d.rectangle(r(x - 30, cy - 15, x + 6, cy + 15), fill=0)
    if i < len(LETTERS) - 1:
        knob(x + CELL + KNOB * .55, cy, KNOB, 255); d.rectangle(r(x + CELL - 10, cy - 12, x + CELL + 6, cy + 12), fill=255)
    m = ndi.gaussian_filter(np.asarray(im, np.float32) / 255, 3.0 * K)
    return np.clip((m - .5) * 5 + .5, 0, 1), y


def letter(i, y):
    im = Image.new("L", (W * K, H * K), 0)
    d = ImageDraw.Draw(im)
    b = d.textbbox((0, 0), LETTERS[i], font=font)
    cx = (PAD + (i + .5) * CELL + (6 if i else -4) + (6 if i == len(LETTERS) - 1 else 0)) * K
    d.text((cx - (b[0] + b[2]) / 2, (y + HEIGHT / 2) * K - (b[1] + b[3]) / 2), LETTERS[i], font=font, fill=255)
    return np.asarray(im, np.float32) / 255


def grow(m, by):
    return np.clip(by * K + .5 - ndi.distance_transform_edt(m < .5), 0, 1)


def down(m, by):
    """The way the shape has when it is pulled down."""
    out = m.copy()
    for s in range(1, by * K + 1, 2):
        out = np.maximum(out, np.roll(m, s, 0))
    return out


def draw(which):
    pic = np.zeros((H * K, W * K, 4), np.float32)

    def put(colour, a):
        c = colour if isinstance(colour, np.ndarray) else np.broadcast_to(rgb(colour), pic.shape[:2] + (3,))
        pic[..., :3] = c * a[..., None] + pic[..., :3] * (1 - a[..., None])
        pic[..., 3] = a + pic[..., 3] * (1 - a)

    made = [(i, *piece(i)) for i in which]
    whole = np.max([m for _, m, _ in made], 0)
    put(INK, grow(down(whole, DEEP), EDGE))
    yy = np.arange(H * K, dtype=np.float32)[:, None]
    for i, m, y in made:
        put(SIDE_D, down(m, DEEP)); put(SIDE, down(m, DEEP - 6))
        put(RIM, m)
        inner = np.clip(ndi.distance_transform_edt(m > .5) - 5 * K, 0, 1)
        two = np.where((yy < (y + HEIGHT * .52) * K)[..., None], rgb(TOP), rgb(LOW)) * np.ones(pic.shape[:2] + (3,), np.float32)
        put(two, inner)
        t = letter(i, y - 3)
        put(SIDE_D, down(grow(t, 4), 9) * m)
        put(np.where((yy < (y + HEIGHT * .5) * K)[..., None], rgb(FACE_T), rgb(FACE_B)) * np.ones(pic.shape[:2] + (3,), np.float32), t)
    out = pic.copy(); out[..., :3] = pic[..., :3] * pic[..., 3:]
    out = out.reshape(H, K, W, K, 4).mean((1, 3))
    sh = ndi.gaussian_filter(np.roll(out[..., 3], 9, 0), 6) * .55
    a = out[..., 3] + sh * (1 - out[..., 3])
    return Image.fromarray((np.clip(np.concatenate([out[..., :3] / np.maximum(a, 1e-4)[..., None], a[..., None]], -1), 0, 1) * 255 + .5).astype(np.uint8))


n = len(LETTERS)
for name, which in (("puzzles_tag", range(n - 1)), ("puzzles_last", [n - 1])):
    im = draw(list(which))
    im.save(os.path.join(UI, name + ".webp"), quality=93, method=6, alpha_quality=100)
    print(name, im.size)
logo = Image.open(os.path.join(UI, "logo.webp")).convert("RGBA")
s = Image.new("RGBA", (1500, 1500), "#1E1B16")
s.alpha_composite(logo, ((1500 - logo.width) // 2, 20))
tag = Image.alpha_composite(Image.open(os.path.join(UI, "puzzles_tag.webp")).convert("RGBA"), Image.open(os.path.join(UI, "puzzles_last.webp")).convert("RGBA"))
k = 1.0
s.alpha_composite(tag.resize((round(tag.width * k), round(tag.height * k))), ((1500 - round(tag.width * k)) // 2, 20 + logo.height - 70))
s = s.convert("RGB"); s.paste(s.resize((260, 260), Image.LANCZOS), (0, 1240)); s.save(os.path.join(HERE, "../previews/puzzles_logo.png"))
