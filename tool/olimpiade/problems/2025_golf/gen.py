"""Tests for Golf: 25 (7 + 2 + 4 + 4 + 2 + 6). The largest ones (Q = 600 000) only check the sources."""

EX = '7 11\n11110000000\n01101100000\n00000000000\n00000000000\n11100111011\n01000100001\n01000000000\n'


def rnd(r, n, m, p):
    return [''.join('1' if r.random() < p else '0' for _ in range(m)) for _ in range(n)]


def blobs(r, n, m, k, steps):
    g = [['0'] * m for _ in range(n)]
    for _ in range(k):
        x, y = r.randrange(n), r.randrange(m)
        for _ in range(steps):
            g[x][y] = '1'
            dx, dy = r.choice([(1, 0), (-1, 0), (0, 1), (0, -1)])
            x, y = min(n - 1, max(0, x + dx)), min(m - 1, max(0, y + dy))
    return [''.join(row) for row in g]


def checker(n, m):
    return [''.join('1' if (i + j) % 2 == 0 else '0' for j in range(m)) for i in range(n)]


def one_island(r, n, m):
    g = blobs(r, n, m, 1, n * m)
    return g


def text(T, g, qs=None):
    s = f'{T} {len(g)} {len(g[0])}\n' + ''.join(row + '\n' for row in g)
    if qs is not None:
        s += f'{len(qs)}\n' + ''.join(f'{c} {p}\n' for c, p in qs)
    return s


def qs(r, n, m, Q):
    return [('C', r.randint(1, m)) if r.random() < 0.5 else ('L', r.randint(1, n)) for _ in range(Q)]


def teste(r):
    t = [(1, '1 ' + EX)]
    for n, m, p in [(1, 1, 1), (1, 1, 0), (1000, 1000, 0.5), (1000, 1, 0.3), (300, 1000, 0.9), (999, 777, 0.02)]:
        t.append((1, text(1, rnd(r, n, m, p))))
    t.append((2, text(2, one_island(r, 200, 300))))
    t.append((2, text(2, ['1'])))
    t.append((3, '2 ' + EX))
    t.append((3, text(2, rnd(r, 1000, 1000, 0.45))))
    t.append((3, text(2, checker(500, 500))))
    t.append((3, text(2, ['0' * 50] * 3)))
    t.append((4, '3 ' + EX + '2\nC 7\nL 4\n'))
    for n, m, p in [(200, 200, 0.4), (150, 200, 0.6), (200, 1, 0.5)]:
        g = rnd(r, n, m, p); t.append((4, text(3, g, qs(r, n, m, 200))))
    g = checker(1000, 1000); t.append((5, text(3, g, qs(r, 1000, 1000, 2000))))
    g = blobs(r, 1000, 1000, 3000, 30); t.append((5, text(3, g, qs(r, 1000, 1000, 2000))))
    for n, m, Q, kind in [(1000, 1000, 600000, 'chk'), (1000, 1000, 600000, 'blob'), (300, 300, 20000, 'rnd'), (100, 1000, 20000, 'blob'), (1000, 50, 20000, 'rnd'), (200, 200, 20000, 'blob')]:
        g = checker(n, m) if kind == 'chk' else blobs(r, n, m, n * m // 300, 40) if kind == 'blob' else rnd(r, n, m, 0.4)
        t.append((6, text(3, g, qs(r, n, m, Q))))
    return t
