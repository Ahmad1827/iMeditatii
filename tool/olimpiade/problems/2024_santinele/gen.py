"""Tests for Santinele: 26."""


def case(C, K, h):
    return f'{C}\n{len(h)} {K}\n{" ".join(map(str, h))}\n'


def rnd(r, n, hi=10**6):
    return [r.randint(1, hi) for _ in range(n)]


def mountain(r, n):
    p = r.randint(2, n - 1)
    up = sorted(r.sample(range(1, 500000), p))
    down = sorted(r.sample(range(1, up[-1]), n - p), reverse=True)
    return up + down


def teste(r):
    t = [(1, '1\n8 2\n6 10 5 7 8 5 4 4\n')]
    for n, K in [(1, 0), (100000, 99999), (100000, 500), (1000, 0)]:
        t.append((1, case(1, K, rnd(r, n, 50))))
    for n in [100000, 10, 2]:
        h = rnd(r, n, 1000)
        t.append((2, case(2, n // 2, h)))
    h = rnd(r, 1000, 1000); h[499] = 5000; t.append((2, case(2, 500, h)))
    for n, K in [(100000, 3), (100000, 0), (99999, 99998), (777, 50)]:
        t.append((3, case(2, K, sorted(r.sample(range(1, 10**6), n)))))
    for n, K in [(100000, 7), (50000, 0), (3, 1)]:
        t.append((4, case(2, K, mountain(r, n))))
    t.append((5, '2\n10 2\n10 5 5 10 6 7 4 1 6 7\n'))
    t.append((5, '2\n15 3\n5 3 1 12 11 9 15 11 10 9 2 7 10 11 7\n'))
    for n, K in [(15, 2), (15, 0), (12, 5)]:
        t.append((5, case(2, K, rnd(r, n, 20))))
    t.append((6, '2\n20 5\n7 12 23 21 20 24 28 21 4 16 27 1 6 8 20 3 3 5 11 5\n'))
    for n, K, hi in [(100000, 50, 10**6), (100000, 1000, 100), (100000, 3, 5), (100000, 40000, 10**6), (5000, 100, 1000)]:
        t.append((6, case(2, K, rnd(r, n, hi))))
    return t
