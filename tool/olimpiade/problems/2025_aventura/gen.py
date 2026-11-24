"""Tests for Aventura: 22."""


def text(cases):
    s = f'{len(cases)}\n'
    for L in cases:
        s += f'{len(L)}\n' + ''.join(f'{len(l)}' + ''.join(f' {x}' for x in l) + '\n' for l in L)
    return s


def rnd(r, n, deg, back=0.0, cyc2=False):
    """lists mostly of earlier levels (a DAG); with `back` some later ones (cycles)"""
    L = [[] for _ in range(n)]
    for i in range(1, n):
        k = min(i, r.randint(0, deg))
        s = set(r.sample(range(1, i + 1), k)) if k else set()
        if back and r.random() < back and i + 2 <= n:
            s.add(r.randint(i + 2, n))
        s.discard(i + 1)
        L[i] = sorted(s)
    if cyc2:  # cycles of length exactly 2 only: pairs (a, b) that wait for each other, and nothing else goes back
        L = [[x for x in l if x <= i] for i, l in enumerate(L)]
        for _ in range(max(1, n // 50)):
            a, b = r.sample(range(2, n + 1), 2)
            if b not in L[a - 1]: L[a - 1].append(b)
            if a not in L[b - 1]: L[b - 1].append(a)
        # a later level waiting for an earlier one is fine; make sure no longer cycle appears:
        # every edge goes to a smaller index except the pair edges, so a cycle uses only pair edges.
    return L


def teste(r):
    t = [(1, '2\n5\n0\n1 1\n1 2\n2 3 5\n1 4\n6\n0\n2 4 6\n2 2 5\n1 3\n1 1\n1 5\n')]
    t.append((1, text([[[]]])))
    t.append((1, text([rnd(r, 10, 3, 0.3) for _ in range(5)])))
    t.append((1, text([rnd(r, 10, 2, 0.6) for _ in range(5)])))
    t.append((1, text([rnd(r, 9, 4, 0.1), rnd(r, 10, 1, 0.9)])))
    for n in [2000, 1500, 2000]:
        t.append((2, text([rnd(r, n, 3, cyc2=True)])))
    t.append((2, text([rnd(r, 2000, 2, cyc2=True) for _ in range(5)])))
    for n, d, b in [(2000, 4, 0.01), (2000, 1, 0.002), (2000, 6, 0.05), (1000, 3, 0.0)]:
        t.append((3, text([rnd(r, n, d, b)])))
    t.append((3, text([rnd(r, 2000, 3, 0.001) for _ in range(5)])))
    for n, d, b in [(100000, 3, 0.00002), (100000, 1, 0.0), (60000, 5, 0.0001), (100000, 2, 0.00001), (30000, 4, 0.0)]:
        t.append((4, text([rnd(r, n, d, b)])))
    t.append((4, text([rnd(r, 20000, 3, 0.0) for _ in range(5)])))
    return t
