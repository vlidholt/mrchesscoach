"""Draws the nine-slice pictures stretched, the way the app does, beside those of
Blocks & Spells. python3 stretch.py -> ../previews/interface.png"""
import json, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
A = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/ui")
B = os.path.join(HERE, "../../../blocks/blocks_flutter/assets/images/ui")
F = os.path.join(HERE, "../../../blocks/blocks_flutter/assets/fonts")


def nine(root, name, w, h, k=2):
    """w and h of the solid piece in points; returns the picture and its offset."""
    e = json.load(open(f"{root}/slices.json"))[name]
    im = Image.open(f"{root}/{name}.webp").convert("RGBA")
    s, pad = e["scale"], e["pad"]
    f = k / s
    W, H = round((w + (pad[0] + pad[2]) / s) * k), round((h + (pad[1] + pad[3]) / s) * k)
    cols = [0, e["l"], e["w"] - e["r"], e["w"]]
    rows = [0, e["t"], e["h"] - e["b"], e["h"]] if e["t"] or e["b"] else [0, 0, e["h"], e["h"]]
    X = [0, round(e["l"] * f), W - round(e["r"] * f), W]
    Y = [0, round(rows[1] * f), H - round((e["h"] - rows[2]) * f), H]
    out = Image.new("RGBA", (W, H))
    for i in range(3):
        for j in range(3):
            box = (cols[i], rows[j], cols[i + 1], rows[j + 1])
            sz = (X[i + 1] - X[i], Y[j + 1] - Y[j])
            if min(sz) > 0 and box[2] > box[0] and box[3] > box[1]:
                out.paste(im.crop(box).resize(sz, Image.LANCZOS), (X[i], Y[j]))
    return out, (round(pad[0] / s * k), round(pad[1] / s * k)), [v / s * k for v in e.get("face", pad)]


def put(sheet, root, name, x, y, w, h, text=None, size=22, fill="#FFF7E8", k=2):
    im, o, f = nine(root, name, w, h, k)
    sheet.alpha_composite(im, (round(x * k - o[0]), round(y * k - o[1])))
    if text:
        d = ImageDraw.Draw(sheet)
        font = ImageFont.truetype(FONT, round(size * k))
        cx = x * k - o[0] + (f[0] + im.width - f[2]) / 2
        cy = y * k - o[1] + (f[1] + im.height - f[3]) / 2
        cap = d.textbbox((0, 0), "H", font=font, anchor="ls")
        d.text((cx, cy - (cap[1] + cap[3]) / 2 + 1.2 * k), text, font=font, fill=(0, 0, 0, 130), anchor="ms")
        d.text((cx, cy - (cap[1] + cap[3]) / 2), text, font=font, fill=fill, anchor="ms")


FONT = next(os.path.join(F, n) for n in sorted(os.listdir(F)) if n.startswith("Alegreya") and ("ExtraBold" in n or "Bold" in n) and "Italic" not in n)


def page(root, bg, names, ink):
    s = Image.new("RGBA", (800, 1540), bg)
    P = lambda *a, **k: put(s, root, *a, **k)
    P(names["panel"], 20, 20, 360, 215)
    P(names["dialog"], 40, 262, 320, 250)
    P("panel_recess", 72, 330, 256, 64)
    P("title_plate", 95, 243, 210, 48, "Checkmate", 24)
    P("bar_track", 90, 350, 220, 24)
    e = nine(root, "bar_fill", 130, 16)[0]
    s.alpha_composite(e, (188, 708))
    P("button_gold", 70, 425, 125, 56, "Hint", 22, fill=ink)
    P("button_red", 205, 425, 125, 56, "Resign", 22)
    P("button_play", 75, 130, 250, 77, "Play", 36)
    P(names["dark"], 95, 60, 210, 56, "Puzzles", 24)
    P("slot_square", 40, 530, 72, 72)
    P("slot_square_on", 124, 530, 72, 72)
    P("round_button", 212, 536, 54, 57)
    P("close", 280, 538, 48, 51)
    P("badge_count", 340, 548, 28, 29, "3", 15, fill=ink)
    P("pill", 40, 620, 120, 34, "1,240", 18)
    P(names["dark"] + "_down", 180, 612, 90, 56, "Off", 20)
    P("button_play_down", 60, 685, 280, 77, "Play", 36)
    r = Image.open(f"{root}/ribbon.webp").convert("RGBA")
    r = r.resize((r.width // 2, r.height // 2), Image.LANCZOS)
    s.alpha_composite(r, (400 - r.width // 2, 30 if False else 0))
    return s


if __name__ == "__main__":
    a = page(B, "#39285f", dict(panel="panel_stone", dialog="panel_dialog", dark="button_purple"), "#5A2C08")
    b = page(A, "#1E1B16", dict(panel="panel_wood", dialog="panel_dialog", dark="button_dark"), "#3A2408")
    out = Image.new("RGBA", (1600, 1540))
    out.paste(a, (0, 0))
    out.paste(b, (800, 0))
    out.convert("RGB").save(os.path.join(HERE, "../previews/interface.png"))
