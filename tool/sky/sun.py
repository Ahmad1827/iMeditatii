#!/usr/bin/env python3
"""Paints the sun of the day (lib/sky_life.dart): assets/images/sun.webp.

    uv run --with numpy --with pillow python3 tool/sky/sun.py

Two pieces: the corona with its faint rays, and the warm disc with the uneven washes of
the landscape. The evening colours them where they are drawn, so the sun is the same one
all day. Always the same picture (fixed seed).
"""
import os

import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'images', 'sun.webp')
SIZE = 480
REACH = 3.2     # how far the corona goes, in radii of the disc (sunReach in sky_life.dart)
SS = 2
DISC, DISC_REACH = 160, 160 / 480 * 3.2     # the disc by itself, next to the corona, at the same scale
rng = np.random.default_rng(12)


def noise(x, y, cell):
    n = int(2 * REACH / cell) + 5
    grid = rng.uniform(-1, 1, (n, n))
    gx, gy = (x + REACH) / cell, (y + REACH) / cell
    ix, iy = np.floor(gx).astype(int) % (n - 1), np.floor(gy).astype(int) % (n - 1)
    fx, fy = gx - np.floor(gx), gy - np.floor(gy)
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    top = grid[iy, ix] * (1 - fx) + grid[iy, ix + 1] * fx
    low = grid[iy + 1, ix] * (1 - fx) + grid[iy + 1, ix + 1] * fx
    return top * (1 - fy) + low * fy


def layers(x, y, cell, count):
    return sum(0.5 ** i * noise(x, y, cell / 2 ** i) for i in range(count))


def step(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return np.array(a, float) + (np.array(b, float) - np.array(a, float)) * t[..., None]


def save_cells(cells):
    """Side by side, each made smaller by SS, with straight alpha."""
    out = Image.new('RGBA', (sum(c.shape[1] // SS for c in cells), SIZE))
    x = 0
    for c in cells:
        h, w = c.shape[0] // SS, c.shape[1] // SS
        c = c.reshape(h, SS, w, SS, 4).mean(axis=(1, 3))
        k = np.maximum(c[..., 3:] / 255, 1e-4)
        c[..., :3] = np.clip(c[..., :3] / k, 0, 255)
        out.paste(Image.fromarray(c.round().astype(np.uint8), 'RGBA'), (x, 0))
        x += w
    out.save(OUT, quality=90, method=6)
    print(os.path.normpath(OUT), out.size, os.path.getsize(OUT) // 1024, 'KB')


def grid(size, reach):
    c = ((np.arange(size * SS) + 0.5) / (size * SS) * 2 - 1) * reach
    return np.meshgrid(c, c)


def main():
    # the corona: long and short rays, no two alike, all of them soft (drawn as light)
    x, y = grid(SIZE, REACH)
    r, a = np.hypot(x, y), np.arctan2(y, x)
    rays = sum(w * np.cos(a * f + p) for f, p, w in ((5, 0.4, 0.5), (8, 2.1, 0.7), (13, 4.4, 0.6), (21, 1.3, 0.35)))
    rays = np.clip(0.5 + 0.32 * rays + 0.18 * layers(x, y, 0.7, 3), 0, 1)
    far = np.clip(r - 0.96, 0, None)
    corona = 0.66 * np.exp(-far / 0.24) + (0.18 + 0.26 * rays) * np.exp(-far / 0.70)
    corona = np.clip(corona * (1 - step(REACH * 0.60, REACH * 0.985, r)), 0, 1)
    light = np.dstack([mix((255, 226, 138), (255, 238, 186), step(1.0, 2.4, r)) * corona[..., None], corona * 255])

    # the disc: warm all over, a little lighter in the middle, in washes, with a soft edge
    x, y = grid(DISC, DISC_REACH)
    r = np.hypot(x, y)
    wash = layers(x, y, 0.55, 4)
    solid = 1 - step(0.93, 1.05, r + 0.010 * layers(x, y, 0.30, 3))
    gold = mix((255, 243, 186), (255, 226, 132), step(0.0, 1.05, r + 0.16 * wash))
    disc = np.dstack([gold * solid[..., None], solid * 255])
    save_cells([light, disc])


main()
