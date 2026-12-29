"""Sheets to judge the 2D set by: the start position, and small and in grey."""
import os
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
A = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images")
board = Image.open(f"{A}/board.webp").convert("RGBA")
FEN = "r2q1rk1/ppp2ppp/2n1bn2/2bpp3/4P3/2PP1N2/PPB2PPP/RNBQR1K1"


def draw(size):
    im = board.resize((size, size), Image.LANCZOS)
    c = size * .89 / 8
    for r, row in enumerate(FEN.split("/")):
        f = 0
        for ch in row:
            if ch.isdigit():
                f += int(ch)
                continue
            p = Image.open(f"{A}/pieces/{'w' if ch.isupper() else 'b'}{ch.lower()}.webp").convert("RGBA")
            n = round(c * .96)
            p = p.resize((n, n), Image.LANCZOS)
            im.alpha_composite(p, (round(size * .055 + f * c + (c - n) / 2), round(size * .055 + r * c + (c - n) / 2 - c * .01)))
            f += 1
    return im


big = draw(1100)
small = draw(360)
sheet = Image.new("RGBA", (1100 + 380, 1100), "#15130F")
sheet.alpha_composite(big)
sheet.alpha_composite(small, (1110, 10))
sheet.alpha_composite(small.convert("L").convert("RGBA"), (1110, 380))
sheet.alpha_composite(big.crop((60, 60, 420, 400)), (1110, 750))
sheet.convert("RGB").save(os.path.join(HERE, "../previews/board_2d.png"))

if os.path.exists(f"{HERE}/work/scene.png"):
    im = Image.open(f"{HERE}/work/scene.png").convert("RGBA")
    out = Image.new("RGBA", (1200 + 400, 1100), "#15130F")
    out.alpha_composite(im)
    s = im.resize((390, 357), Image.LANCZOS)                 # the width of a phone
    out.alpha_composite(s, (1205, 60))
    g = Image.new("RGBA", s.size, "#15130F")
    g.alpha_composite(s)
    out.alpha_composite(g.convert("L").convert("RGBA"), (1205, 480))
    out.convert("RGB").save(os.path.join(HERE, "../previews/board_3d.png"))
