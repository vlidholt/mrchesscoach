"""Packs the frames of coach.py into one sheet for each clip.

  python3 coach_sheets.py workdir

Writes mrchesscoach_flutter/assets/images/coach/: <mood>.webp with the frames
of a mood coming (in), staying (loop) and leaving (out), neutral.webp with the
idle loop and a blink, talk.webp with the talking loop, and coach.json, which
tells them apart. Frame i of a sheet is at x = i % columns, y = i ~/ columns."""
import json, math, os, re, subprocess, sys
from PIL import Image

work = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/coach")
CELL, COLUMNS = 320, 8
MOODS = ["happy", "laughing", "thoughtful", "surprised", "proud", "wince"]


def of(clip):
    names = sorted(n for n in os.listdir(os.path.join(work, "png")) if re.fullmatch(clip + r"_\d+\.png", n))
    return [os.path.join(work, "png", n) for n in names]


def sheet(paths, name):
    im = Image.new("RGBA", (COLUMNS * CELL, math.ceil(len(paths) / COLUMNS) * CELL))
    for i, p in enumerate(paths):
        # A clear rim of one pixel keeps the cells apart when they are filtered.
        cell = Image.open(p).convert("RGBa").resize((CELL, CELL), Image.LANCZOS).convert("RGBA").crop((1, 1, CELL - 1, CELL - 1))
        im.paste(cell, (i % COLUMNS * CELL + 1, i // COLUMNS * CELL + 1))
    png = os.path.join(work, name + ".png")
    im.save(png)
    to = os.path.join(OUT, name + ".webp")
    subprocess.run(["cwebp", "-quiet", "-q", "84", "-alpha_q", "92", "-m", "6", "-sharp_yuv", png, "-o", to], check=True)
    print(f"{name:10} {im.size[0]}x{im.size[1]} {len(paths)} frames {os.path.getsize(to) // 1024} KB")


# As in coach.py.
source = open(os.path.join(HERE, "coach.py")).read()
table = lambda name: {k: int(v) for k, v in re.findall(r"(\w+)=(\d+)", re.search(rf"^{name} = dict\((.*?)\)", source, re.M).group(1))}
came, left, loops = table("IN"), table("OUT"), table("LOOPS")
at, count = map(int, re.search(r"^BLINK = \((\d+), (\d+)\)", source, re.M).groups())
part = lambda start, n: dict(start=start, count=n)

data = dict(fps=24, cell=CELL, columns=COLUMNS)
idle, wink = of("neutral"), of("blink")
assert (len(idle), len(wink)) == (loops["neutral"], count), (len(idle), len(wink))
sheet(idle + wink, "neutral")
# [at]: the frame of the loop that the first frame of the blink replaces.
data["neutral"] = dict(sheet="neutral.webp", still=0, loop=part(0, len(idle)), blink=dict(start=len(idle), count=count, at=at))
data["expressions"] = {}
for m in MOODS:
    a, b, c = came[m], loops[m], left[m]
    paths = of(m)
    assert len(paths) == a + b + c, (m, len(paths))
    sheet(paths, m)
    data["expressions"][m] = {"sheet": m + ".webp", "still": a, "in": part(0, a), "loop": part(a, b), "out": part(a + b, c)}
talk = of("talk")
assert len(talk) == loops["talk"], len(talk)
sheet(talk, "talk")
data["talk"] = dict(sheet="talk.webp", loop=part(0, len(talk)))
with open(os.path.join(OUT, "coach.json"), "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
