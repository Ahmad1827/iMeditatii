"""Tests for Fotbal: 22."""


def text(K, iv):
    return f'{len(iv)} {K}\n' + ''.join(f'{a} {b} {c}\n' for a, b, c in iv)


def rnd(r, n, hi, maxlen, p1=0.5, lefties=None):
    out = []
    for i in range(n):
        a = r.randint(0, hi); b = min(10**9, a + r.randint(0, maxlen))
        out.append([a, b, 1 if r.random() < p1 else 0])
    if lefties is not None:
        for x in out: x[2] = 1
        for i in r.sample(range(n), lefties): out[i][2] = 0
    return [tuple(x) for x in out]


def teste(r):
    t = [(1, '5 2\n1 8 0\n2 5 1\n3 7 0\n0 9 1\n6 12 0\n')]
    for n, hi, ml in [(1000, 10**9, 10**8), (1000, 100, 30), (2, 5, 5), (999, 10**6, 10**3)]:
        t.append((1, text(2, rnd(r, n, hi, ml))))
    for n, hi, ml, L in [(100000, 10**9, 10**7, 5), (100000, 1000, 500, 1), (50000, 10**6, 10**6, 3), (100000, 10**9, 10**9, 5)]:
        t.append((2, text(2, rnd(r, n, hi, ml, lefties=L))))
    for n, K, hi, ml in [(1000, 3, 1000, 300), (1000, 10, 10**6, 10**6), (1000, 500, 100, 100), (1000, 1000, 10, 10), (7, 4, 20, 15), (1000, 50, 10**9, 10**9)]:
        t.append((3, text(K, rnd(r, n, hi, ml))))
    for n, K, hi, ml, p in [(100000, 1000, 10**9, 10**8, 0.5), (100000, 2, 10**6, 10**4, 0.3), (100000, 50000, 1000, 1000, 0.5), (100000, 7, 10**9, 10**7, 0.9), (80000, 300, 10**5, 10**4, 0.5), (100000, 100000, 10, 10, 0.5), (100000, 20, 10**9, 10**9, 0.01)]:
        t.append((4, text(K, rnd(r, n, hi, ml, p))))
    return t
