#!/usr/bin/env python3
"""Paints the clouds of the sky (lib/home_ambient.dart): assets/images/clouds.webp.

    uv run --with numpy --with pillow python3 tool/sky/clouds.py

Three watercolour clouds, one under the other, each W x H: heaped puffs on a
flat base, edges bent by noise and fading out as wet paint does, lit from the
upper right like the moon, blue-grey underneath. Always the same (fixed seed).
"""
import os

import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'images', 'clouds.webp')
W, H = 480, 220
rng = np.random.default_rng(11)


def noise(x, y, cell):
    n = int(max(W, H) / cell) + 4
    grid = rng.uniform(-1, 1, (n, n))
    gx, gy = x / cell, y / cell
    ix, iy = np.floor(gx).astype(int) % (n - 1), np.floor(gy).astype(int) % (n - 1)
    fx, fy = gx - np.floor(gx), gy - np.floor(gy)
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    top = grid[iy, ix] * (1 - fx) + grid[iy, ix + 1] * fx
    low = grid[iy + 1, ix] * (1 - fx) + grid[iy + 1, ix + 1] * fx
    return top * (1 - fy) + low * fy


def layers(x, y, cell, count):
    out, k = 0, 1.0
    for i in range(count):
        out, k = out + k * noise(x, y, cell / 2 ** i), k * 0.55
    return out


def step(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def heap(left, right, tops, count, base=150):
    """A long low body, and puffs heaped on it up to the line `tops` (x, y)."""
    puffs = [((left + right) / 2, base - 8, (right - left) / 2, 17)]
    xs, ys = zip(*tops)
    for t in np.linspace(0.05, 0.95, count):
        x = left + (right - left) * t + rng.uniform(-7, 7)
        top = np.interp(x, xs, ys) + rng.uniform(-3, 7)
        r = max(13, (base - top) * rng.uniform(0.50, 0.64))
        puffs.append((x, top + r, r * rng.uniform(1.05, 1.35), r))
        if base - top > 44:                                   # fill what is under a tall one
            puffs.append((x + rng.uniform(-9, 9), base - 22, r * 1.25, 26))
    return puffs


CLOUDS = [
    heap(66, 420, [(66, 146), (130, 108), (205, 52), (262, 60), (330, 100), (420, 143)], 13),
    heap(58, 424, [(58, 147), (150, 120), (230, 108), (296, 62), (344, 82), (424, 142)], 13),
    heap(48, 436, [(48, 148), (140, 126), (210, 106), (270, 116), (350, 128), (436, 146)], 14),
]


def cloud(puffs):
    x, y = np.meshgrid(np.arange(W) + 0.5, np.arange(H) + 0.5)
    wx, wy = x + 15 * layers(x, y, 40, 5), y + 11 * layers(x, y, 40, 5)
    body, shade = np.zeros_like(x), np.zeros_like(x)
    for cx, cy, rx, r in puffs:
        d = np.hypot((wx - cx) / rx, (wy - cy) / r)
        inside = 1 - step(0.50, 1.22, d)
        # each puff is lit on its upper right
        light = np.clip(0.60 + 0.48 * ((wx - cx) / rx * 0.45 - (wy - cy) / r * 0.89), 0, 1)
        shade = shade * (1 - inside) + light * inside
        body = 1 - (1 - body) * (1 - inside)
    base = 1 - step(138, 176, y + 9 * layers(x, y, 52, 4))          # flat underneath
    alpha = np.clip(body * base, 0, 1) * (0.90 + 0.10 * layers(x, y, 60, 3))
    low = step(96, 160, y)
    tone = np.clip(shade * (1 - 0.55 * low) + 0.10 * layers(x, y, 36, 4), 0, 1)[..., None]
    rgb = np.array([190, 208, 228.0]) * (1 - tone) + np.array([255, 255, 253.0]) * tone
    return np.dstack([np.clip(rgb, 0, 255), np.clip(alpha, 0, 1) * 255])


sheet = np.vstack([cloud(p) for p in CLOUDS]).round().astype(np.uint8)
Image.fromarray(sheet, 'RGBA').save(OUT, quality=86, method=6)
print(os.path.normpath(OUT), os.path.getsize(OUT) // 1024, 'KB')
