"""Tests for Birocrație: 22."""

EX = '5\n1 2 5 8 2\n1 3 -10 2 1\n0 9 1 -7 3\n-2 3 4 -1 2\n3 -4 2 3 1\n'


def text(B):
    return f'{len(B)}\n' + ''.join(' '.join(map(str, row)) + '\n' for row in B)


def mk(N, f):
    return [[f(i, j) for j in range(N)] for i in range(N)]


def teste(r):
    t = [(6, EX)]
    for N in [300, 5, 123]:
        t.append((1, text(mk(N, lambda i, j: r.randint(1, 1000)))))
    for N, v in [(300, -1000), (5, -1), (200, -7)]:
        t.append((2, text(mk(N, lambda i, j: v))))
    for N in [300, 6, 250]:
        dv = [r.randint(-1000, 1000) for _ in range(2 * N)]
        t.append((3, text(mk(N, lambda i, j: dv[i + j]))))
    for N in [300, 5, 77]:
        t.append((4, text(mk(N, lambda i, j: -r.randint(1, 1000) if i in (0, N - 1) or j in (0, N - 1) else r.randint(1, 1000)))))
    for N, v in [(300, 1000), (5, 3), (150, 1)]:
        t.append((5, text(mk(N, lambda i, j: v if i in (0, N - 1) or j in (0, N - 1) else -v))))
    for N, lo, hi in [(300, -1000, 1000), (300, -1000, 200), (299, -50, 1000), (10, -1000, 1000)]:
        t.append((6, text(mk(N, lambda i, j: r.randint(lo, hi)))))
    for N, lo, hi in [(1000, -1000, 1000), (1000, -1000, 100), (800, -200, 1000), (1000, -1000, -1)]:
        t.append((7, text(mk(N, lambda i, j: r.randint(lo, hi)))))
    return t
