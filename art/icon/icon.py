"""The app icon in every size, from the knight of knight.py. Needs Pillow,
numpy and scipy. WORK is the folder with icon_knight.png."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ndi

HERE = os.path.dirname(os.path.abspath(__file__))
WORK = os.environ.get("WORK", os.path.join(HERE, "work"))
APP = os.path.join(HERE, "../../mrchesscoach_flutter")
S = 1024
rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32)


def board():
    """Four by four squares of dark wood, lit by a lamp behind the knight."""
    wood = np.asarray(Image.open(f"{APP}/assets/images/board.webp").convert("RGB"), np.float32)
    # A dark square of the board gives the grain.
    n = wood.shape[0]
    edge, sq = .055 * n, n * .89 / 8
    at = lambda i: int(edge + sq * i + 4)
    cell = lambda f, r: wood[at(r):at(r) + int(sq) - 8, at(f):at(f) + int(sq) - 8]
    out = np.zeros((S, S, 3), np.float32)
    q = S // 4
    for r in range(4):
        for f in range(4):
            grain = cell((r * 3 + f * 2) % 8 // 2 * 2 + 1, (f + r) % 4 * 2)
            grain = grain.mean(2) / grain.mean()
            grain = np.asarray(Image.fromarray(grain).resize((q, q), Image.LANCZOS))
            tone = rgb("#8A5140") if (r + f) % 2 else rgb("#5E3428")
            out[r * q:(r + 1) * q, f * q:(f + 1) * q] = tone * (1 + (grain[..., None] - 1) * .9)
    y, x = np.mgrid[0:S, 0:S] / S
    d = np.hypot(x - .5, y - .40)
    glow = np.exp(-(d / .34) ** 2)[..., None]
    out = out * (.50 + .75 * glow) + rgb("#FFC25E") * glow * .30
    # Soft shafts of light from above.
    a = np.arctan2(y + .25, x - .5)
    shafts = np.clip(np.sin(a * 17 + .6) * .5 + np.sin(a * 29) * .5, 0, 1) ** 2 * np.clip(1.1 - y, 0, 1)
    out += rgb("#FFE0A0") * shafts[..., None] * .13
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))


KNIGHT = Image.open(f"{WORK}/icon_knight.png").convert("RGBA")
KNIGHT = KNIGHT.crop(KNIGHT.getbbox())


def knight(height, line, at=(.5, .52)):
    """The knight on a clear square, [height] of it high, with a dark contour."""
    k = 2
    h = int(S * k * height)
    im = KNIGHT.resize((int(KNIGHT.width * h / KNIGHT.height), h), Image.LANCZOS)
    full = Image.new("RGBA", (S * k, S * k))
    full.paste(im, (int(S * k * at[0] - im.width / 2), int(S * k * at[1] - h / 2)))
    a = np.asarray(full.getchannel("A"), np.float32) / 255
    w = line * S * k
    rim = np.clip(w + .5 - ndi.distance_transform_edt(a < .5), 0, 1)
    shadow = Image.fromarray((rim * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(26 * k))
    out = Image.new("RGBA", full.size)
    dark = Image.new("RGBA", full.size, "#120806")
    out.paste(dark, (0, 22 * k), shadow.point(lambda v: int(v * .75)))
    layer = Image.new("RGBA", full.size, "#1C0E0A")
    layer.putalpha(Image.fromarray((rim * 255).astype(np.uint8)))
    out = Image.alpha_composite(Image.alpha_composite(out, layer), full)
    return out.resize((S, S), Image.LANCZOS)


def rounded(im, radius):
    mask = Image.new("L", (S * 2, S * 2), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, S * 2 - 1, S * 2 - 1), int(radius * S * 2), fill=255)
    out = im.convert("RGBA")
    out.putalpha(mask.resize((S, S), Image.LANCZOS))
    return out


BOARD = board()
on = lambda k: Image.alpha_composite(BOARD.convert("RGBA"), k).convert("RGB")
FULL = on(knight(.80, .012))                       # corners are cut by the system
SAFE = on(knight(.62, .010))                       # a circle may be cut out
TINY = on(knight(.94, .030, (.5, .5)))             # 32 px and less
TILE = rounded(FULL, .2237)


def mac():
    """The tile with the margin and the shadow that macOS expects."""
    out = Image.new("RGBA", (S, S))
    size = 824
    tile = rounded(FULL, .2237).resize((size, size), Image.LANCZOS)
    at = (S - size) // 2
    shade = Image.new("RGBA", (S, S))
    shade.paste(Image.new("RGBA", tile.size, (0, 0, 0, 90)), (at, at + 12), tile)
    out = Image.alpha_composite(out, shade.filter(ImageFilter.GaussianBlur(14)))
    out.alpha_composite(tile, (at, at))
    return out


def write(im, path, size):
    im.resize((size, size), Image.LANCZOS).save(os.path.join(APP, path), optimize=True)


if __name__ == "__main__":
    MAC = mac()
    m = "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_%d.png"
    for n in (16, 32):
        write(rounded(TINY, .2237), m % n, n)
    for n in (64, 128, 256, 512, 1024):
        write(MAC, m % n, n)
    i = "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-%sx%s@%dx.png"
    for pt, scales in {"20": (1, 2, 3), "29": (1, 2, 3), "40": (1, 2, 3), "60": (2, 3), "76": (1, 2), "83.5": (2,), "1024": (1,)}.items():
        for s in scales:
            n = int(float(pt) * s)
            write(TINY if n <= 29 else FULL, i % (pt, pt, s), n)
    r = "android/app/src/main/res/mipmap-%s/%s.png"
    front, small = knight(.50, .008), knight(.50, 0)
    mono = Image.new("RGBA", (S, S), "white")
    mono.putalpha(small.getchannel("A").point(lambda v: 255 if v > 200 else 0))
    for name, k in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
        write(TILE, r % (name, "ic_launcher"), int(48 * k))
        for layer, im in dict(foreground=front, background=BOARD, monochrome=mono).items():
            write(im, r % (name, "ic_launcher_" + layer), int(108 * k))
    for n in (192, 512):
        write(TILE, f"web/icons/Icon-{n}.png", n)
        write(SAFE, f"web/icons/Icon-maskable-{n}.png", n)
    write(FULL, "web/icons/apple-touch-icon.png", 180)
    write(rounded(TINY, .2), "web/favicon.png", 32)
    rounded(TINY, .2).save(f"{APP}/web/favicon.ico", sizes=[(16, 16), (32, 32), (48, 48)])
    write(TILE, "assets/images/app_icon.png", 256)
