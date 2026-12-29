"""Looks at the finished files: python3 coach_preview.py

Writes art/previews/coach_moods.png (the reference heads beside the moods),
coach_films.png (every clip in steps), coach_clips.webp (all of them moving, as
the game plays them) and coach_armchair.png, and tells the largest jump between
two frames of each clip, where a pop would show."""
import json, os
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
IN = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/coach")
REF = os.path.join(HERE, "../../reference")
OUT = os.path.join(HERE, "../previews")
spec = json.load(open(os.path.join(IN, "coach.json")))
C, N, BACK = spec["cell"], spec["columns"], (30, 27, 22, 255)


def cells(name):
    im = Image.open(os.path.join(IN, name)).convert("RGBA")
    return lambda i: im.crop((i % N * C, i // N * C, i % N * C + C, i // N * C + C))


def on(im):
    b = Image.new("RGBA", im.size, BACK); b.alpha_composite(im); return b


run = lambda p: range(p["start"], p["start"] + p["count"])
n = spec["neutral"]; cell = cells(n["sheet"])
idle = [cell(i) for i in run(n["loop"])]
wink = list(idle)
for k, i in enumerate(run(n["blink"])):
    wink[n["blink"]["at"] + k] = cell(i)
clips, stills = {"neutral": idle + wink}, {"neutral": idle[0]}
for m, e in spec["expressions"].items():
    cell = cells(e["sheet"])
    stills[m] = cell(e["still"])
    clips[m] = idle[-6:] + [cell(i) for p in ("in", "loop", "out") for i in run(e[p])] + idle[:6]
cell = cells(spec["talk"]["sheet"])
clips["talk"] = idle[-6:] + [cell(i) for i in run(spec["talk"]["loop"])] + idle[:6]
stills["talk"] = clips["talk"][6 + 28]

for m, f in clips.items():
    a = [np.asarray(on(x).convert("RGB")).astype(float) for x in f]
    d = [np.abs(p - q).mean() for p, q in zip(a, a[1:])]
    print(f"{m:10} {len(f):3} frames, step mean {np.mean(d):.2f} largest {max(d):.2f} at {int(np.argmax(d))}")

ref = Image.open(os.path.join(REF, "coach_heads.webp")).convert("RGBA").resize((2 * C, 2 * C), Image.LANCZOS)
page = Image.new("RGBA", (6 * C, 2 * C), BACK)
page.alpha_composite(ref, (0, 0))
for k, (m, im) in enumerate(stills.items()):
    page.alpha_composite(im, ((2 + k % 4) * C, k // 4 * C))
page.convert("RGB").save(os.path.join(OUT, "coach_moods.png"))

w, per = 160, 12
page = Image.new("RGBA", (per * w, len(clips) * w), BACK)
for r, f in enumerate(clips.values()):
    for k in range(per):
        page.alpha_composite(f[round(k * (len(f) - 1) / (per - 1))].resize((w, w), Image.LANCZOS), (k * w, r * w))
page.convert("RGB").save(os.path.join(OUT, "coach_films.png"))

w, length = 220, 240
films = []
for t in range(0, length, 2):
    page = Image.new("RGBA", (4 * w, 2 * w), BACK)
    for k, f in enumerate(clips.values()):
        page.alpha_composite(f[t % len(f)].resize((w, w), Image.LANCZOS), (k % 4 * w, k // 4 * w))
    films.append(page.convert("RGB"))
films[0].save(os.path.join(OUT, "coach_clips.webp"), save_all=True, append_images=films[1:], duration=83, loop=0, quality=70, method=4)

chair = os.path.join(IN, "armchair.webp")
ref = Image.open(os.path.join(REF, "coach_armchair.webp")).convert("RGBA").resize((1000, 1000), Image.LANCZOS)
im = Image.open(chair).convert("RGBA"); im = im.resize((round(im.width * 1000 / im.height), 1000), Image.LANCZOS)
page = Image.new("RGBA", (1000 + im.width, 1000), BACK)
page.alpha_composite(ref, (0, 0)); page.alpha_composite(im, (1000, 0))
page.convert("RGB").save(os.path.join(OUT, "coach_armchair.png"))
