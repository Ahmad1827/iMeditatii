#!/usr/bin/env python3
"""Paints the moon of the night sky (lib/sky_backdrop.dart): assets/images/moon.webp.

    uv run --with numpy --with pillow python3 tool/sky/moon.py

The seas and the big craters sit where they are on the real moon; their edges
are bent by noise, so they look painted, like the landscape. Lit from the upper
right, a few days before full moon. Always the same picture (fixed seed).
"""
import os

import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'images', 'moon.webp')
SIZE = 288      # the picture; it is shown at 36-84 px, up to 3 device pixels each
SS = 3          # painted this much larger, then reduced: smooth edges
rng = np.random.default_rng(27)


def noise(x, y, cell):
    """Smooth noise, -1..1, with bumps of about `cell` (the moon's radius is 1)."""
    n = int(4 / cell) + 4
    grid = rng.uniform(-1, 1, (n, n))
    gx, gy = (x + 1.6) / cell, (y + 1.6) / cell
    ix, iy = np.floor(gx).astype(int) % (n - 1), np.floor(gy).astype(int) % (n - 1)
    fx, fy = gx - np.floor(gx), gy - np.floor(gy)
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    top = grid[iy, ix] * (1 - fx) + grid[iy, ix + 1] * fx
    low = grid[iy + 1, ix] * (1 - fx) + grid[iy + 1, ix + 1] * fx
    return top * (1 - fy) + low * fy


def layers(x, y, cell, count):
    out, k = 0, 1.0
    for i in range(count):
        out = out + k * noise(x, y, cell / 2 ** i)
        k *= 0.5
    return out


def step(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# x, y (up is minus), width, height, depth
SEAS = [
    (-0.34, -0.46, 0.34, 0.29, 1.00),   # Imbrium
    (0.20, -0.40, 0.22, 0.20, 0.95),    # Serenitatis
    (0.38, -0.13, 0.27, 0.21, 1.00),    # Tranquillitatis
    (0.74, -0.29, 0.095, 0.115, 0.90),    # Crisium
    (0.64, 0.10, 0.12, 0.20, 0.72),     # Fecunditatis
    (0.42, 0.22, 0.10, 0.11, 0.62),     # Nectaris
    (-0.66, -0.12, 0.24, 0.42, 0.85),   # Procellarum
    (-0.32, 0.04, 0.20, 0.14, 0.70),    # Insularum
    (-0.22, 0.36, 0.24, 0.17, 0.80),    # Nubium
    (-0.56, 0.42, 0.13, 0.14, 0.85),    # Humorum
    (0.02, -0.80, 0.46, 0.055, 0.55),   # Frigoris
]
# x, y, radius, how far its bright rays reach
CRATERS = [
    (-0.10, 0.70, 0.050, 0.62),   # Tycho
    (-0.33, -0.16, 0.047, 0.26),  # Copernicus
    (-0.58, -0.14, 0.028, 0.17),  # Kepler
    (-0.68, -0.38, 0.026, 0.13),  # Aristarchus
    (-0.14, -0.76, 0.050, 0),     # Plato
    (0.16, 0.86, 0.060, 0), (-0.06, 0.16, 0.052, 0), (-0.05, 0.27, 0.040, 0), (0.30, 0.52, 0.046, 0),
    (0.44, 0.66, 0.055, 0), (0.12, 0.50, 0.038, 0), (0.62, 0.46, 0.042, 0), (-0.38, 0.72, 0.044, 0),
    (0.24, 0.04, 0.030, 0), (0.50, -0.66, 0.040, 0), (0.10, 0.34, 0.030, 0), (-0.22, 0.90, 0.036, 0),
]


def main():
    n = SIZE * SS
    c = (np.arange(n) + 0.5) / n * 2 - 1
    x, y = np.meshgrid(c * 1.02, c * 1.02)      # a hair of room around the disc
    r = np.sqrt(x * x + y * y)
    z = np.sqrt(np.clip(1 - r * r, 0, 1))

    # the ground: light highlands, dark seas with uneven edges
    bx, by = x + 0.10 * layers(x, y, 0.36, 5), y + 0.10 * layers(x, y, 0.36, 5)
    sea = np.zeros_like(x)
    for sx, sy, w, h, deep in SEAS:
        d = np.sqrt(((bx - sx) / w) ** 2 + ((by - sy) / h) ** 2)
        sea = 1 - (1 - sea) * (1 - deep * (1 - step(0.62, 1.34, d)))      # they run into each other
    sea *= 0.88 + 0.26 * layers(x, y, 0.26, 4)
    ground = 0.93 + 0.045 * layers(x, y, 0.30, 5)
    height = 0.0065 * layers(x, y, 0.16, 4) * (1 - 0.7 * np.clip(sea, 0, 1))

    # craters: a raised rim around a floor, and rays for the young ones
    rays = np.zeros_like(x)
    small = [(*p, rng.uniform(0.008, 0.020), 0) for p in rng.uniform(-0.95, 0.95, (230, 2))]
    for cx, cy, cr, reach in CRATERS + small:
        d = np.hypot(x - cx, y - cy)
        k = d / cr
        height += cr * 0.115 * (np.exp(-((k - 1) / 0.28) ** 2) - 0.85 * np.exp(-(k / 0.72) ** 4))
        if reach:
            a = np.arctan2(y - cy, x - cx)
            lines = sum(np.cos(a * f + p) for f, p in ((7, 1.0), (11, 2.4), (17, 0.3), (23, 4.0))) / 4
            ray = np.clip(0.42 + lines, 0, 1) ** 1.5 * np.exp(-d / (reach * 0.42)) * (1 - step(reach * 0.7, reach, d))
            rays = np.maximum(rays, np.maximum(0.62 * ray, 0.75 * np.exp(-(k / 1.9) ** 2)))
    plato = np.hypot(x + 0.14, y + 0.76) / 0.05
    sea = np.maximum(sea, 0.9 * (1 - step(0.7, 1.0, plato)))
    albedo = ground * (1 - 0.43 * np.clip(sea, 0, 1.1)) + 0.24 * rays

    # light on a sphere, bent by the relief
    px = 2.04 / n
    dy, dx = np.gradient(height, px)
    nx, ny, nz = x - dx, y - dy, z
    long = np.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
    light = np.array([0.60, -0.36, 0.72])
    light /= np.linalg.norm(light)
    lit = (nx * light[0] + ny * light[1] + nz * light[2]) / long
    shade = np.clip(step(-0.06, 0.62, lit), 0, 1) ** 0.85
    limb = 0.80 + 0.20 * np.clip(z, 0, 1) ** 0.55

    warm, cool, dark = np.array([255, 250, 236.0]), np.array([196, 198, 232.0]), np.array([38, 38, 76.0])
    tone = np.clip(albedo * limb, 0, 1.06)[..., None]
    day = (cool + (warm - cool) * np.clip(tone * 1.7 - 0.72, 0, 1)) * tone
    night = dark * (0.80 + 0.35 * tone)          # the side in shadow, just seen
    rgb = night + (day - night) * shade[..., None]
    alpha = 1 - step(0.988, 1.004, r)

    out = np.dstack([np.clip(rgb, 0, 255), alpha * 255])
    out[..., :3] *= alpha[..., None]
    out = out.reshape(SIZE, SS, SIZE, SS, 4).mean(axis=(1, 3))
    a = np.maximum(out[..., 3:] / 255, 1e-4)
    out[..., :3] = np.clip(out[..., :3] / a, 0, 255)
    Image.fromarray(out.round().astype(np.uint8), 'RGBA').save(OUT, quality=90, method=6)
    print(os.path.normpath(OUT), os.path.getsize(OUT) // 1024, 'KB')


main()
