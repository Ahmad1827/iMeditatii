"""Rotații: for C = 3 any rotations that take Gigel home are right; C = 1, 2 have one answer."""


def ok(inp, exp, got):
    t = inp.split()
    if t[0] != '3':
        return got.split() == exp.split()
    N, tr, a, b = int(t[1]), t[2], int(t[3]), int(t[4])
    g = got.split()
    if len(g) != N or any(v not in ('0', '90', '180', '270') for v in g):
        return False
    x = y = 0
    for c, r in zip(tr, g):
        x += (c == 'E') - (c == 'V')
        y += (c == 'N') - (c == 'S')
        x, y = {'0': (x, y), '90': (y, -x), '180': (-x, -y), '270': (-y, x)}[r]
    return (x, y) == (a, b)
