"""Tests for Înghețata: 25 (10 + 2 + 2 + 1 + 3 + 1 + 2 + 4)."""
from math import gcd

HC = 735134400  # 1344 divisors, the most below 1e9
CAP = 10**9 + 1


def divisors(n):
    out = []
    d = 1
    while d * d <= n:
        if n % d == 0:
            out += [d, n // d]
        d += 1
    return sorted(set(out))


DIV = divisors(HC)
DIV720 = divisors(720720)


def lcm(a, b):
    return min(CAP, a // gcd(a, b) * b) if a < CAP and b < CAP else CAP


def ends(A, rev=False):
    n = len(A)
    idx = range(n - 1, -1, -1) if rev else range(n)
    out = [0] * n
    st = []
    for i in idx:
        st.append([A[i], i])
        for e in st:
            e[0] = lcm(e[0], A[i])
        nst = []
        for e in st:
            if not nst or nst[-1][0] != e[0]:
                nst.append(e)
        st = nst
        out[i] = i
        for v, p in reversed(st):
            if A[i] % v:
                break
            out[i] = p
    return out


def groups(A):
    L, R = ends(A), ends(A, True)
    return [R[i] - L[i] + 1 for i in range(len(A))]


def c1(A):
    return f'1\n{len(A)}\n{" ".join(map(str, A))}\n'


def c2(A, qs):
    return f'2\n{len(A)}\n{" ".join(map(str, A))}\n{len(qs)}\n' + ''.join(f'{i} {a} {b}\n' for i, a, b in qs)


def blocky(r, n, pool, big=0.15, maxrun=60):
    """runs built around a value and its divisors, so groups have all sizes"""
    A = []
    while len(A) < n:
        x = r.choice(pool)
        ds = [d for d in pool if x % d == 0]
        run = [r.choice(ds) for _ in range(r.randint(1, maxrun))]
        if r.random() < big:
            run[r.randrange(len(run))] = x
        A += run
    return A[:n]


def unique_max(r, make):
    while True:
        A = make()
        g = groups(A)
        if g.count(max(g)) == 1:
            return A


def queries(r, A, q, kind='any'):
    g = groups(A)
    out = []
    for _ in range(q):
        i = r.randrange(len(A))
        G = g[i]
        if kind == 'small':
            a = r.randint(1, min(2, G)); b = r.randint(a, min(2, G))
        elif kind == 'top':
            lo = max(1, G - 1); a = r.randint(lo, G); b = r.randint(a, G)
        elif kind == 'same':
            a = b = r.randint(1, G)
        else:
            a = r.randint(1, G); b = min(G, a + r.randint(0, 60))
            if r.random() < 0.3:
                b = G; a = max(1, G - r.randint(0, 60))
        out.append((i + 1, a, b))
    return out


def teste(r):
    t = [(1, '1\n5\n1 9 3 3 1\n')]  # example 1
    for n in [1, 2, 7, 30, 100, 300, 600, 1000, 1000]:
        t.append((1, c1(unique_max(r, lambda: blocky(r, n, DIV720 if n < 500 else DIV)))))
    t.append((2, '2\n10\n1 2 2 4 4 8 8 3 1 3\n2\n10 1 2\n4 3 3\n'))  # example 2
    A = blocky(r, 500, DIV720); t.append((2, c2(A, queries(r, A, 500))))
    for n in [2000, 1500]:
        A = blocky(r, n, DIV); t.append((3, c2(A, queries(r, A, 2000, 'same'))))
    A = [r.choice(DIV)] * 30000; t.append((4, c2(A, queries(r, A, 5000))))
    for n, top in [(30000, 29), (30000, 3), (25000, 15)]:
        A = [2 ** r.randint(0, top) for _ in range(n)]; t.append((5, c2(A, queries(r, A, 5000))))
    A = blocky(r, 30000, DIV, 0.6, 12000); t.append((6, c2(A, queries(r, A, 5000, 'small'))))
    for n in [30000, 20000]:
        A = blocky(r, n, DIV, 0.6, 12000); t.append((7, c2(A, queries(r, A, 5000, 'top'))))
    for n, pool, run in [(30000, DIV, 15000), (30000, DIV720, 8000), (20000, DIV, 60), (5000, DIV, 3000)]:
        A = blocky(r, n, pool, 0.5, run); t.append((8, c2(A, queries(r, A, 6000))))
    return t
