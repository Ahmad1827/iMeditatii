"""Tests for Poseidon: 24. Islands are rectangles in a grid of blocks, with water between."""

EX1 = '8 6\n-1 -1 -1 -1 -1 -1\n-1 0 0 -1 -1 -1\n-1 9 1 0 -1 -1\n-1 3 4 0 -1 -1\n-1 0 0 -1 0 -1\n-1 -1 -1 5 10 -1\n-1 -1 0 6 7 -1\n-1 -1 -1 -1 -1 -1\n'
EX2 = '8 6\n-1 -1 -1 -1 -1 -1\n-1 0 0 -1 -1 -1\n-1 9 1 0 -1 -1\n-1 3 4 0 -1 -1\n-1 0 0 -1 0 -1\n-1 -1 -1 5 0 -1\n-1 -1 0 6 8 -1\n-1 -1 -1 -1 -1 -1\n'


def world(r, n, m, bh, bw, maxt, mint=0):
    """blocks of bh x bw; in each a land rectangle with at most maxt treasures"""
    g = [[-1] * m for _ in range(n)]
    land = []
    for bi in range(0, n, bh):
        for bj in range(0, m, bw):
            h, w = min(bh, n - bi), min(bw, m - bj)
            if h < 2 and n > 1 or w < 2:
                continue
            x1 = bi + r.randint(0, max(0, h - 2)); x2 = r.randint(x1, bi + h - 2) if h >= 2 else x1
            y1 = bj + r.randint(0, max(0, w - 2)); y2 = r.randint(y1, bj + w - 2)
            if n == 1:
                x1 = x2 = 0
            cells = [(i, j) for i in range(x1, x2 + 1) for j in range(y1, y2 + 1)]
            for i, j in cells:
                g[i][j] = 0
            k = min(len(cells), r.randint(mint, maxt))
            if k == 1 and mint > 1:
                k = 0
            land.append(r.sample(cells, k))
    vals = r.sample(range(1, n * m + 1), sum(len(c) for c in land))
    v = iter(vals)
    for cs in land:
        for i, j in cs:
            g[i][j] = next(v)
    return g


def text(c, g, pos=None):
    s = f'{c}\n{len(g)} {len(g[0])}\n' + ''.join(' '.join(map(str, row)) + '\n' for row in g)
    if c == 1:
        s += f'{pos[0] + 1} {pos[1] + 1}\n'
    return s


def land_cell(r, g):
    cs = [(i, j) for i in range(len(g)) for j in range(len(g[0])) if g[i][j] != -1]
    return r.choice(cs)


def teste(r):
    t = [(3, '1\n' + EX1 + '2 2\n'), (4, '2\n' + EX2)]
    for n, m in [(50, 50), (1000, 1000)]:
        g = world(r, n, m, n + 1, m + 1, n * m // 3); t.append((1, text(1, g, land_cell(r, g))))
    for m, bw in [(1000, 30), (10, 4), (1000, 1000)]:
        g = world(r, 1, m, 1, bw, 20); t.append((2, text(1, g, land_cell(r, g))))
    for n, m, b, mt in [(1000, 1000, 50, 500), (300, 700, 20, 100), (999, 2, 10, 5), (500, 500, 500, 100000)]:
        g = world(r, n, m, b, b, mt); t.append((3, text(1, g, land_cell(r, g))))
    for n, m, b in [(1000, 1000, 6), (100, 100, 4), (500, 300, 8)]:
        t.append((4, text(2, world(r, n, m, b, b, 4))))
    for n, m, b in [(1000, 1000, 8), (200, 200, 5), (600, 600, 12)]:
        t.append((5, text(2, world(r, n, m, b, b, 8, 2))))
    for n, m, b, mt in [(1000, 1000, 1000, 10**6), (1000, 1000, 100, 5000), (700, 900, 40, 1000), (300, 300, 30, 1), (1000, 1000, 250, 60000)]:
        t.append((6, text(2, world(r, n, m, b, b, mt, 2 if mt > 1 else 0))))
    return t
