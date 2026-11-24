"""Tests for Cromatic: 31. The chromatic sequences are made by the same counting as the
full solution (here in Python, with exact big numbers)."""
from math import comb


def qth(s, q):
    n = len(s)
    k = 0
    while comb(n - 1, k) < q:
        q -= comb(n - 1, k); k += 1
    r = [s[k]]; lo, hi, m = k - 1, k + 1, k
    for i in range(1, n):
        cm = comb(n - 1 - i, m - 1) if m > 0 else 0
        if q <= cm:
            r.append(s[lo]); lo -= 1; m -= 1
        else:
            q -= cm; r.append(s[hi]); hi += 1
    return r


def vals(r, n, dup=False):
    v = r.sample(range(-10**9, 10**9 + 1), n)
    if dup:
        v[r.randrange(n)] = v[r.randrange(n)]
    return v


def c1(r, n, dup=False):
    v = vals(r, n, dup)
    return f'1\n{n}\n{" ".join(map(str, v))}\n'


def c2(r, n, q):
    s = sorted(vals(r, n))
    return f'2\n{n}\n{" ".join(map(str, qth(s, q)))}\n'


def c3(r, n, q):
    v = vals(r, n)
    return f'3\n{n} {q}\n{" ".join(map(str, v))}\n'


def teste(r):
    t = [(1, '1\n4\n1 5 3 8\n')]
    t += [(1, c1(r, 20)), (1, c1(r, 7, True))]
    t += [(2, c1(r, 300000)), (2, c1(r, 1000, True))]
    t.append((5, '2\n4\n5 3 1 8\n'))
    for n, p in [(300000, 1), (300000, 300000), (1000, 777)]:
        t.append((3, c2(r, n, p)))
    for n in [20, 25, 31]:
        N = 2 ** (n - 1); t.append((4, c2(r, n, N - r.randint(0, n))))
    for n in [20, 15, 18]:
        t.append((5, c2(r, n, r.randint(1, 2 ** (n - 1)))))
    for n, p in [(300000, 10**9), (300000, 123456789), (50, 999999999), (100000, 7777777)]:
        t.append((6, c2(r, n, p)))
    t.append((9, '3\n4 7\n5 3 1 8\n'))
    for n, q in [(300000, 1), (300000, 299999), (40, 33)]:
        t.append((7, c3(r, n, q)))
    for n in [20, 28, 31]:
        N = 2 ** (n - 1); t.append((8, c3(r, n, N - r.randint(0, n))))
    for n in [20, 17, 12]:
        t.append((9, c3(r, n, r.randint(1, 2 ** (n - 1)))))
    for n, q in [(300000, 10**9), (300000, 987654321), (64, 10**9), (200000, 55555)]:
        t.append((10, c3(r, n, q)))
    return t
