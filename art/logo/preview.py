"""The logo on its aura, small, and three moments of the reveal."""
import json, os
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
U = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/ui")
L, G = (Image.open(f"{U}/{n}.webp").convert("RGBA") for n in ("logo", "logo_glow"))
T = np.asarray(Image.open(f"{U}/logo_trace.webp").convert("RGB"), np.float32) / 255
trails = json.load(open(f"{U}/logo_trace.json"))["trails"]
s = Image.new("RGBA", (1600, 1500), "#15130F")
w = 940
k = w / L.width
l = L.resize((w, round(L.height * k)), Image.LANCZOS)
cx, cy = 560, 430
g = G.resize((round(G.width / 2 * w / PT), round(G.height / 2 * w / PT)), Image.LANCZOS) if (PT := (G.width / 2 - 124)) else None
s.alpha_composite(g, (max(0, cx - g.width // 2), max(0, cy - g.height // 2)), (max(0, g.width // 2 - cx), max(0, g.height // 2 - cy)))
s.alpha_composite(l, (cx - w // 2, cy - l.height // 2))
for i, width in enumerate((300, 160, 90)):
    q = L.resize((width, round(L.height * width / L.width)), Image.LANCZOS)
    s.alpha_composite(q, (1200 + (300 - width) // 2, (60, 340, 500)[i]))
small = np.asarray(L.resize((T.shape[1], T.shape[0]), Image.LANCZOS), np.float32) / 255
for i, now in enumerate((.3, .65, 1.0)):
    seen = np.clip((now * 1.0 - T[..., 0] * 1.2) / .05, 0, 1)
    pic = np.zeros(small.shape, np.float32) + (.082, .075, .059, 1)
    a = (small[..., 3] * seen)[..., None]
    pic[..., :3] = pic[..., :3] * (1 - a) + small[..., :3] * a
    head = np.exp(-((now - T[..., 0] * 1.2) / .10) ** 2) * T[..., 1]
    c = np.array((1, .85, .54)) * (1 - T[..., 2:]) + np.array((.61, .77, 1)) * T[..., 2:]
    pic[..., :3] = 1 - (1 - pic[..., :3]) * (1 - c * head[..., None])
    im = Image.fromarray((np.clip(pic, 0, 1) * 255).astype(np.uint8)).resize((520, round(520 * T.shape[0] / T.shape[1])), Image.LANCZOS)
    s.alpha_composite(im, (10 + i * 530, 960))
s.convert("RGB").save(os.path.join(HERE, "../previews/logo.png"))
