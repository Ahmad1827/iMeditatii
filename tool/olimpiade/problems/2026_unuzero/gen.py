"""Tests for Unuzero: 26. The sixth test of subtasks 8 and 9 is the case where the
editorial's formula A*K - (2A - B)(K - 1) is wrong."""

CE = ['##.###', '###..#', '#.##.#']  # 3 x 6: one group for K >= 2, the formula says 0 for K = 3


def case(M, N, K, cells):
    ps = sorted({(r - 1) * N + c for r, c in cells})
    return f'{M} {N} {K} {len(ps)}\n{" ".join(map(str, ps))}\n'


def rnd(r, M, N, p):
    return [(i, j) for i in range(1, M + 1) for j in range(1, N + 1) if r.random() < p]


def blobs(r, M, N, count, length, touch=False):
    out = set()
    for _ in range(count):
        x, y = r.randint(1, M), r.randint(1, N)
        if touch and r.random() < 0.5:
            x = r.choice([1, M])
        for _ in range(length):
            out.add((x, y))
            dx, dy = r.choice([(1, 0), (-1, 0), (0, 1), (0, -1)])
            x, y = min(M, max(1, x + dx)), min(N, max(1, y + dy))
    return out


def ce(N=6, col=1):
    return [(i + 1, col + j) for i, row in enumerate(CE) for j, ch in enumerate(row) if ch == '#']


def teste(r):
    t = []
    t.append((1, '1 5 1 2\n3 5\n'))  # example 1
    for n, a, b in [(2, 1, 2), (100, 1, 100), (100, 99, 100), (100, 50, 52), (10, 5, 6), (100, 1, 2), (7, 3, 7), (100, 37, 38)]:
        t.append((1, f'1 {n} 1 2\n{a} {b}\n'))
    t.append((2, case(1, 100000, 1, rnd(r, 1, 100000, 0.5))))
    t.append((2, case(1, 100000, 1, [(1, j) for j in range(1, 100001)])))
    t.append((3, case(1, 100000, 10**9, rnd(r, 1, 100000, 0.3))))
    t.append((4, '3 4 1 5\n2 5 7 8 11\n'))  # example 2
    t.append((4, case(300, 300, 1, rnd(r, 300, 300, 0.5))))
    t.append((4, case(1000, 1000, 1, rnd(r, 1000, 1000, 0.09))))
    t.append((5, case(1, 10**9, 7, blobs(r, 1, 10**9, 3000, 30))))
    t.append((6, '2 5 3 4\n1 4 7 9\n'))  # example 3
    t.append((6, case(10, 1000, 100, rnd(r, 10, 1000, 0.45))))
    t.append((7, case(10**9, 10**9, 1, blobs(r, 10**9, 10**9, 2000, 40))))
    t.append((7, case(100000, 3, 1, rnd(r, 100000, 3, 0.25))))
    t.append((8, case(3, 6, 10**9, ce())))
    t.append((8, case(200, 200, 10**9, rnd(r, 200, 200, 0.55))))
    t.append((8, case(1000, 1000, 123456, rnd(r, 1000, 1000, 0.08))))
    t.append((9, case(3, 10**9, 10**9, ce(col=500000000))))
    t.append((9, case(5, 10**9, 10**9, blobs(r, 5, 10**9, 1500, 25, touch=True))))
    t.append((9, case(50, 200000000, 999999999, blobs(r, 50, 200000000, 800, 60, touch=True))))
    return t
