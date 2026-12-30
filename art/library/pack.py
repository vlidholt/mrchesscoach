"""The library behind the coach: fades the pictures of Magnific out at their
edges, so that the page can place them freely.  python3 art/library/pack.py"""
import os
import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../mrchesscoach_flutter/assets/images/opposite")
ramp = lambda v, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
for name, w, (left, right, top, low) in (("wide", 2048, (.10, .10, .10, .34)), ("tall", 1200, (.12, .12, .22, .34))):
    im = Image.open(f"{HERE}/{name}.png").convert("RGB")
    im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6))
    a = np.asarray(im, np.float32)
    y, x = np.mgrid[0:im.height, 0:im.width].astype(np.float32)
    x, y = (x + .5) / im.width, (y + .5) / im.height
    fade = ramp(x, 0, left) * ramp(1 - x, 0, right) * ramp(y, 0, top) * ramp(1 - y, .02, low)
    out = np.dstack([a * .92, fade * 255])
    path = f"{OUT}/library_{name}.webp"
    Image.fromarray((out + .5).clip(0, 255).astype(np.uint8)).save(path, quality=80, method=6, alpha_quality=80)
    print(name, im.size, os.path.getsize(path) // 1024, "KB")
