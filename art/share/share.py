"""The pictures that go with a link to the game in chats and on social media,
1200 x 630: the coach at his board, the logo, and one line.

    python3 art/share/share.py

Writes web/share.jpg and web/share_invite.jpg (for the links of invitations).
Everything that matters stays readable when it is shown 300 px wide."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
APP = os.path.join(ROOT, "mrchesscoach_flutter")
W, H, Q = 1200, 630, 2                              # drawn twice as large
SEAT, LEFT, TOP = 752, -66, -52                     # the scene: its size and corner
HIM = (.22, .08)                                    # as in lib/widgets/opposite.dart
FACE = (.5, .19)
COLUMN = 906                                        # the middle of logo and words
IVORY, GOLD, INK = "#FFF6E2", "#F2CF7E", "#0B0A09"

art = lambda name: Image.open(os.path.join(APP, "assets/images", name + ".webp")).convert("RGBA")
font = lambda name, size: ImageFont.truetype(os.path.join(APP, "assets/fonts", name + ".ttf"), size * Q)
fit = lambda im, w: im.resize((round(w * Q), round(w * Q * im.height / im.width)), Image.LANCZOS)


def shade(colour, alpha):
    c = Image.new("RGBA", (W * Q, H * Q), colour)
    c.putalpha(Image.fromarray((np.clip(alpha, 0, 1) * 255).astype(np.uint8)))
    return c


def picture(words, line):
    c = Image.new("RGBA", (W * Q, H * Q), INK)
    room = Image.open(os.path.join(ROOT, "art/library/wide.png")).convert("RGBA")
    room = fit(room, 1330).filter(ImageFilter.GaussianBlur(2.2 * Q))
    # The window is behind his head.
    fx, fy = LEFT + FACE[0] * SEAT, TOP + FACE[1] * SEAT
    c.alpha_composite(room.crop((round((665 - fx) * Q), 60 * Q, round((665 - fx + W) * Q), (60 + H) * Q)))
    y, x = np.mgrid[0:H * Q, 0:W * Q] / Q
    # Darker behind the words, warm light behind him.
    c.alpha_composite(shade("#0D0906", .72 * np.clip((x - 480) / 330, 0, 1)))
    c.alpha_composite(shade("#FFC873", .30 * np.exp(-((x - fx) ** 2 + (y - fy - 20) ** 2) / 210 ** 2)))
    c.alpha_composite(shade("#FFC873", .13 * np.exp(-(((x - COLUMN) / 330) ** 2 + ((y - 200) / 190) ** 2))))
    for name in ("chair", "him", "table", "pieces"):
        im = art("opposite/" + name)
        at = (LEFT + HIM[0] * SEAT, TOP + HIM[1] * SEAT) if name == "him" else (LEFT, TOP)
        im = fit(im, SEAT * (.58 if name == "him" else 1))
        x0, y0 = (round(v * Q) for v in at)
        c.alpha_composite(im, (max(x0, 0), max(y0, 0)), (max(-x0, 0), max(-y0, 0)))
    c.alpha_composite(shade(INK, .55 * np.clip((y - 540) / 90, 0, 1) ** 1.5))

    logo = fit(art("ui/logo"), 430)
    c.alpha_composite(logo, (round((COLUMN - 215) * Q), 26 * Q))
    ink = Image.new("RGBA", c.size)
    d = ImageDraw.Draw(ink)
    top = 26 + logo.height / Q + 14
    for text in words:
        d.text((COLUMN * Q, top * Q), text, font=font("Alegreya-Black", 62), fill=IVORY, anchor="ma")
        top += 62
    d.text((COLUMN * Q, (top + 36) * Q), line, font=font("Roboto-Bold", 29), fill=GOLD, anchor="ma")
    dark = Image.new("RGBA", c.size, INK)
    dark.putalpha(ink.getchannel("A").filter(ImageFilter.GaussianBlur(5 * Q)).point(lambda v: min(255, v * 2)))
    c.alpha_composite(dark, (0, 3 * Q)); c.alpha_composite(ink)
    return c.resize((W, H), Image.LANCZOS).convert("RGB")


for name, words, line in (
    ("share", ("Get better with", "every move"), "Play. Learn. Challenge your friends."),
    ("share_invite", ("You are invited", "to a game"), "Take a seat at the board."),
):
    im = picture(words, line)
    to = os.path.join(APP, "web", name + ".jpg")
    im.save(to, quality=88, optimize=True, progressive=True, subsampling=0)
    print(name, im.size, os.path.getsize(to) // 1024, "KB")
