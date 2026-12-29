"""Finishes the pictures of opposite.py.

  python3 opposite_pack.py workdir

chair.webp, table.webp and pieces.webp are 1600 px wide and lie on top of each
other. him.webp is his still and him_idle.webp the loop (24 fps) that starts in
the same pose, both cut to HIM. flight.webp holds the frames of the camera's
way up, COLUMNS in a row. The numbers are also in lib/widgets/opposite.dart."""
import os, subprocess, sys
import numpy as np
from PIL import Image

work = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../mrchesscoach_flutter/assets/images/opposite")
os.makedirs(OUT, exist_ok=True)
HIM = (.22, .08, .80, .62)             # left, top, right, bottom of the whole picture
COLUMNS, CELL = 5, 720


def load(name):
    return Image.open(os.path.join(work, name + ".png")).convert("RGBa")


def save(im, name, q):
    png = os.path.join(work, name + "_done.png")
    im.convert("RGBA").save(png)
    to = os.path.join(OUT, name + ".webp")
    subprocess.run(["cwebp", "-quiet", "-q", str(q), "-alpha_q", "95", "-m", "6", "-sharp_yuv", png, "-o", to], check=True)
    print(name, im.size, os.path.getsize(to) // 1024, "KB")


def sink(im, a, b):
    """Fades out downwards, from [a] to [b] of the height."""
    v = np.asarray(im).astype(float)
    y = np.linspace(0, 1, im.height)
    k = np.clip((b - y) / (b - a), 0, 1)
    k = k * k * (3 - 2 * k)
    return Image.fromarray((v * k[:, None, None]).round().astype(np.uint8), "RGBa")


save(sink(load("chair"), .78, .93), "chair", 86)
save(sink(load("table"), .90, .985), "table", 88)
save(load("board"), "pieces", 90)

frames = sorted(n[:-4] for n in os.listdir(work) if n.startswith("flight_") and n[7:9].isdigit())
sheet = Image.new("RGBa", (COLUMNS * CELL, -(-len(frames) // COLUMNS) * CELL))
for i, n in enumerate(frames):
    sheet.paste(load(n).resize((CELL, CELL), Image.LANCZOS), (i % COLUMNS * CELL, i // COLUMNS * CELL))
save(sheet, "flight", 82)

names = sorted(n[:-4] for n in os.listdir(work) if n.startswith("idle_"))
him = []
for n in names:
    im = load(n)
    box = tuple(round(v * im.width) for v in HIM)
    b = im.convert("RGBA").getbbox()
    # What is below are his legs, under the table.
    assert b[0] >= box[0] and b[1] >= box[1] and b[2] <= box[2], (n, b, box)
    him.append(im.crop(box).convert("RGBA"))
save(him[0].convert("RGBa"), "him", 90)
to = os.path.join(OUT, "him_idle.webp")
at = [round(1000 * (i + 1) / 24) - round(1000 * i / 24) for i in range(len(him))]
him[0].save(to, save_all=True, append_images=him[1:], duration=at, loop=0, quality=80, alpha_quality=90, method=6, minimize_size=False)
print("him_idle", him[0].size, len(him), "frames", os.path.getsize(to) // 1024, "KB")
