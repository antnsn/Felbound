"""Felbound's Nightfall art: the maintainer's painted fel flame (fel_flame.png), brought to life the
way Stormbound's Maelstrom hammer was: the painting stays sharp and still, the life is laid on top.

  ~/.venvs/taichi/bin/python painted.py <out dir> [Media dir]     (any Python with numpy + pillow)

- a halo round the flame that breathes: a tight fel-green glow and a wide purple one;
- light that streams back through the flames, head to tail, catching the painting's bright ridges
  (yellow-white on the green, lilac on the purple) while its dark pockets stay dark;
- the crescent and the hottest paint glowing in time with the halo;
- wisps of flame peeling off the purple hooks and the green spikes and drifting back.
The painting has a black background; it is keyed out by brightness. Every motion repeats a whole
number of times per loop, so frame LOOP is frame 0. Writes NightfallLoop.tga (96 frames of 128 px,
16 x 8 grid, 2048 x 1024) and Nightfall.tga (the still) to [Media dir] (default <out dir>), and
loop.png (frames at 256 px) + preview.png to <out dir>.
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

N = 512
LOOP, FRAME, COLS, ROWS = 96, 128, 16, 8
TAU = 2 * math.pi
HERE = os.path.dirname(os.path.abspath(__file__))
HEAD = np.array([0.24, 0.40]) * N          # the green head, and the needle tip it trails toward
TIP = np.array([0.80, 0.86]) * N
AX = (TIP - HEAD) / np.linalg.norm(TIP - HEAD)
LEN = float(np.linalg.norm(TIP - HEAD))
RNG = np.random.default_rng(9)


def band(x, lo, hi):
    t = np.clip((x - lo) / (hi - lo), 0, 1)
    return t * t * (3 - 2 * t)


def blur(a, r):
    """About a Gaussian of radius r: three box blurs (cumulative sums), edges padded."""
    a = a.astype(np.float32)
    k = max(1, int(round(r * 0.9)))
    for _ in range(3):
        for axis in (0, 1):
            pad = [(k + 1, k) if i == axis else (0, 0) for i in range(2)]
            c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis)
            n = c.shape[axis]
            a = (np.take(c, range(2 * k + 1, n), axis=axis) - np.take(c, range(0, n - 2 * k - 1), axis=axis)) / (2 * k + 1)
    return a


def load():
    im = Image.open(os.path.join(HERE, "fel_flame.png")).convert("RGB").resize((N, N), Image.LANCZOS)
    c = np.array(im, np.float32)
    mx = c.max(2)
    a = band(mx, 8, 34)                                  # key out the black background
    col = np.clip(c / np.maximum(a, 1e-3)[..., None], 0, 255)
    col = np.where(a[..., None] > 0.02, col, 0)
    green = a * band(c[..., 1] - c[..., 2], 10, 40)          # green, yellow and white paint (blue low)
    purple = a * (1 - green / np.maximum(a, 1e-3))
    lum = (0.3 * col[..., 0] + 0.59 * col[..., 1] + 0.11 * col[..., 2]) / 255
    return col, a, green, purple, lum


COL, A, GREEN, PURPLE, LUM = load()
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
U = ((xx - HEAD[0]) * AX[0] + (yy - HEAD[1]) * AX[1]) / LEN     # 0 at the head, 1 at the tip
HOT = band(LUM, 0.62, 0.9) * A                                  # the crescent and the hottest paint
EDGE = np.clip(A - blur(A, 3), 0, 1) * 3                        # just inside the outline: spawn spots
HALO_G = blur(GREEN, 5)
HALO_P = blur(A, 16)


def breathe(ph):
    """The halo's pulse: two slow breaths per loop with a quick flicker riding on them."""
    x = TAU * ph
    return 0.62 + 0.25 * math.sin(2 * x) + 0.08 * math.sin(10 * x + 1.1) + 0.05 * math.sin(14 * x + 0.3)


def stream(ph):
    """Bands of light running back through the flame, head to tail; two per loop, a half loop apart."""
    out = np.zeros_like(U)
    for k in range(2):
        c = ((ph * 2 + k * 0.5) % 1.0) * 1.5 - 0.25          # from in front of the head to past the tip
        w = 0.10 + 0.05 * c
        out += np.exp(-((U - c) / w) ** 2)
    return out


# wisps: born on the outline, carried back along the flight, swaying; each lives part of the loop
# and its age wraps with the loop (seamless)
ys, xs = np.nonzero(EDGE > 0.5)
far = np.argsort(-(((xs - HEAD[0]) * AX[0] + (ys - HEAD[1]) * AX[1])))   # not only at the tail: pick evenly
picks = RNG.choice(len(xs), 22, replace=False)
WISPS = []
for k in picks:
    x0, y0 = float(xs[k]), float(ys[k])
    isg = GREEN[ys[k], xs[k]] > PURPLE[ys[k], xs[k]]
    out = np.array([x0, y0]) - (HEAD + AX * max(0.0, (x0 - HEAD[0]) * AX[0] + (y0 - HEAD[1]) * AX[1]))
    out = out / (np.linalg.norm(out) + 1e-6)
    WISPS.append(dict(p=np.array([x0, y0]), out=out, green=bool(isg), off=RNG.random(),
                      life=RNG.uniform(0.25, 0.4), speed=RNG.uniform(0.18, 0.30) * N,
                      size=RNG.uniform(6.0, 10.0), sway=RNG.uniform(0.01, 0.025) * N))


def wisps(ph):
    """Each wisp is a little teardrop of flame: a bright head and a tail that thins behind it."""
    layer = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    side = np.array([-AX[1], AX[0]])
    for w in WISPS:
        age = (ph - w["off"]) % 1.0
        if age >= w["life"]:
            continue
        t = age / w["life"]
        b = min(1.0, t * 6) * (1 - t) ** 1.4

        def pos(tt):
            return (w["p"] + (AX * 0.8 + w["out"] * 0.45) * w["speed"] * tt
                    + side * w["sway"] * math.sin(TAU * (1.5 * tt + w["off"])))
        col = (190, 255, 80) if w["green"] else (215, 95, 255)
        for q in range(20):
            tt = max(0.0, t - q * 0.012)
            x, y = pos(tt)
            r = w["size"] * (1 - q / 21) * (1 - 0.55 * t)
            d.ellipse([x - r, y - r, x + r, y + r], fill=col + (int(150 * b * (1 - q / 20)),))
        x, y = pos(t)
        r = w["size"] * 0.4 * (1 - 0.5 * t)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 220, int(230 * b)) if w["green"] else (255, 200, 255, int(230 * b)))
    out = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    g = layer.filter(ImageFilter.GaussianBlur(5))
    out.alpha_composite(g); out.alpha_composite(g)
    out.alpha_composite(layer.filter(ImageFilter.GaussianBlur(1.0)))
    return out


def rgba(col, a):
    return Image.fromarray(np.dstack([np.clip(col, 0, 255), np.clip(a, 0, 1) * 255]).astype(np.uint8), "RGBA")


def frame(ph, still=False):
    k = 0.55 if still else breathe(ph)
    out = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    # halo, under the painting
    hp = np.clip(HALO_P * 1.3, 0, 1) * (0.25 + 0.45 * k)
    out.alpha_composite(rgba(np.broadcast_to(np.array([150, 40, 230], np.float32), (N, N, 3)), hp))
    hg = np.clip(HALO_G * 1.6, 0, 1) * (0.20 + 0.55 * k)
    out.alpha_composite(rgba(np.broadcast_to(np.array([120, 255, 60], np.float32), (N, N, 3)), hg))
    # the painting, lit: streaming light catches the bright ridges, the hottest paint glows with the halo
    lit = np.zeros_like(U) if still else stream(ph) * band(LUM, 0.2, 0.7) * 0.85
    hot = HOT * (0.15 + 0.35 * k)
    gain = lit + hot
    tint = np.where((GREEN > PURPLE)[..., None], np.array([250, 255, 190], np.float32), np.array([250, 190, 255], np.float32))
    col = COL + (tint - COL) * np.clip(gain, 0, 1)[..., None]
    out.alpha_composite(rgba(col, A))
    # a soft bloom of the lit parts over the painting's edge
    bl = blur(np.clip(gain, 0, 1) * A, 6)
    out.alpha_composite(rgba(tint, bl * 0.5))
    if not still:
        out.alpha_composite(wisps(ph))
    return out


def main():
    out = sys.argv[1]
    media = sys.argv[2] if len(sys.argv) > 2 else out
    os.makedirs(out, exist_ok=True)
    sheet = Image.new("RGBA", (FRAME * COLS, FRAME * ROWS), (0, 0, 0, 0))
    big = Image.new("RGBA", (256 * COLS, 256 * ROWS), (0, 0, 0, 0))
    picks = (0, 16, 32, 48, 64, 80)
    strip = Image.new("RGBA", (256 * len(picks), 256), (20, 22, 28, 255))
    frame(0, still=True).resize((FRAME, FRAME), Image.LANCZOS).save(os.path.join(media, "Nightfall.tga"))
    for i in range(LOOP):
        f = frame(i / LOOP)
        sheet.paste(f.resize((FRAME, FRAME), Image.LANCZOS), ((i % COLS) * FRAME, (i // COLS) * FRAME))
        b = f.resize((256, 256), Image.LANCZOS)
        big.paste(b, ((i % COLS) * 256, (i // COLS) * 256))
        if i in picks:
            strip.alpha_composite(b, (picks.index(i) * 256, 0))
    sheet.save(os.path.join(media, "NightfallLoop.tga"))
    big.save(os.path.join(out, "loop.png"))
    strip.save(os.path.join(out, "preview.png"))
    print("done")


if __name__ == "__main__":
    main()
