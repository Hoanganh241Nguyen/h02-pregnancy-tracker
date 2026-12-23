#!/usr/bin/env python3
"""Recolour the clay illustrations for each colour theme.

Only purple and pink clay is moved to the theme's hues; skin, wood, white,
food and red warning symbols stay as painted. Output goes to
assets/images/themes/<id>/icons/ with the same file names.
Usage: python3 design/theme_art/recolor.py [theme_id ...]
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

APP = Path(__file__).resolve().parents[2]
SRC = APP / 'assets/images/icons'
# hue for purple clay, hue for pink clay, saturation scale for each
THEMES = {
    'forest': (108, 48, .62, .78),
    'terracotta': (18, 30, .85, .92),
    'tide': (205, 176, .70, .82),
    'washi': (36, 44, .55, .72),
}
# Red/medical meaning must stay recognisable.
KEEP = {'bleeding', 'noAlcohol', 'noSmoking'}


def smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def rgb_to_hsv(rgb):
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mx = rgb.max(-1); mn = rgb.min(-1); d = mx - mn
    h = np.zeros_like(mx)
    m = d > 1e-6
    rc = np.where(m & (mx == r), ((g - b) / np.where(m, d, 1)) % 6, 0)
    gc = np.where(m & (mx == g) & (mx != r), (b - r) / np.where(m, d, 1) + 2, 0)
    bc = np.where(m & (mx == b) & (mx != r) & (mx != g), (r - g) / np.where(m, d, 1) + 4, 0)
    h = (rc + gc + bc) * 60
    s = np.where(mx > 1e-6, d / np.where(mx > 1e-6, mx, 1), 0)
    return h % 360, s, mx


def hsv_to_rgb(h, s, v):
    c = v * s; hp = (h % 360) / 60; x = c * (1 - np.abs(hp % 2 - 1))
    z = np.zeros_like(h)
    conds = [(hp < 1), (hp < 2), (hp < 3), (hp < 4), (hp < 5), (hp >= 5)]
    vals = [(c, x, z), (x, c, z), (z, c, x), (z, x, c), (x, z, c), (c, z, x)]
    r = np.select(conds, [v_[0] for v_ in vals]); g = np.select(conds, [v_[1] for v_ in vals]); b = np.select(conds, [v_[2] for v_ in vals])
    m = v - c
    return np.stack([r + m, g + m, b + m], -1)


def blur(x, r=3):
    k = np.exp(-0.5 * (np.arange(-3 * r, 3 * r + 1) / r) ** 2); k /= k.sum()
    pad = 3 * r
    y = np.pad(x, pad, mode='edge')
    y = np.apply_along_axis(lambda m: np.convolve(m, k, 'valid'), 0, y)
    y = np.apply_along_axis(lambda m: np.convolve(m, k, 'valid'), 1, y)
    return y


def recolor(img, main, second, sat_main, sat_second):
    a = np.asarray(img.convert('RGBA')).astype(np.float64) / 255
    h, s, v = rgb_to_hsv(a[..., :3])
    # One continuous map over purple..pink, so neighbouring pixels never
    # split towards two different hues (no speckle). Dark hair, greys and
    # near-whites are left alone.
    elig = smooth(h, 238, 254) * (1 - smooth(h, 349, 357))
    elig *= smooth(s, .03, .10) * smooth(v, .42, .62) * (a[..., 3] > 0)
    # Keep a margin around skin so rosy skin edges never pick up the hue.
    skin = ((h < 40) | (h > 357)) & (s > .18) & (v > .45)
    elig *= 1 - np.clip(blur(skin.astype(np.float64), 2) * 2.5, 0, 1)
    t = np.clip((h - 258) / (345 - 258), 0, 1)
    # Smooth the maps spatially so noisy clay texture never flips pixels
    # between shifted and unshifted (speckle), then keep the shift inside
    # eligible purple/pink pixels so skin and hair never pick it up.
    bw = blur(elig)
    t = blur(t * elig) / np.maximum(bw, 1e-4)
    w = np.minimum(bw, 1) * np.sqrt(elig)
    d = ((second - main + 180) % 360) - 180
    target = main + d * t
    shift = ((target - h + 180) % 360) - 180
    nh = h + shift * w
    sat = sat_main + (sat_second - sat_main) * t
    ns = s * (1 - w + w * sat)
    out = a.copy(); out[..., :3] = hsv_to_rgb(nh, ns, v)
    return Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--only=')]
    only = [a[7:].split(',') for a in sys.argv[1:] if a.startswith('--only=')]
    ids = args or list(THEMES)
    for tid in ids:
        out = APP / 'assets/images/themes' / tid / 'icons'
        out.mkdir(parents=True, exist_ok=True)
        stages = APP / 'assets/images/themes' / tid / 'baby_sizes'
        stages.mkdir(parents=True, exist_ok=True)
        for f in sorted((APP / 'assets/images/baby_sizes').glob('stage_*.webp')):
            if only and f.stem not in only[0]:
                continue
            recolor(Image.open(f), *THEMES[tid]).save(
                stages / f.name, 'WEBP', quality=88, method=4)
        for f in sorted(SRC.glob('*.webp')):
            if only and f.stem not in only[0]:
                continue
            im = Image.open(f)
            res = im if f.stem in KEEP else recolor(im, *THEMES[tid])
            res.save(out / f.name, 'WEBP', quality=88, method=4)
        # Splash icon (the launcher icon itself cannot follow the theme).
        icon = Image.open(APP / 'assets/images/app_icon.png').resize((512, 512), Image.LANCZOS)
        recolor(icon, *THEMES[tid]).save(
            APP / 'assets/images/themes' / tid / 'splash_icon.webp', 'WEBP', quality=90, method=4)
        print(tid, len(list(out.glob('*.webp'))))


if __name__ == '__main__':
    main()
