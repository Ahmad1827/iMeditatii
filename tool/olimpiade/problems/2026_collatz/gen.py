"""Tests for Collatz: 20 (12 + 3 + 3 + 2)."""


def case(qs):
    return f'{len(qs)}\n' + ''.join(f'{s} {d}\n' for s, d in qs)


def q(r, lo, hi, n):
    out = []
    for _ in range(n):
        a, b = r.randint(lo, hi), r.randint(lo, hi)
        out.append((min(a, b), max(a, b)))
    return out


def teste(r):
    t = [(1, case([(2, 2), (4, 5), (1, 4)]))]  # the example
    t.append((1, case([(1, 1), (1, 1000), (1000, 1000), (999, 1000), (1, 2), (3, 3)])))
    for n in [5, 50, 200, 500, 800, 1000, 1000, 1000, 1000]:
        t.append((1, case(q(r, 1, 1000, n))))
    t.append((1, case([(1, 1000)] * 1000)))
    for hi in [10**6, 10**6, 10**6]:
        t.append((2, case(q(r, 1, hi, 1000)[:-1] + [(1, hi)])))
    for hi in [10**7, 10**7, 10**7]:
        t.append((3, case(q(r, 1, hi, 1000)[:-1] + [(1, hi)])))
    t.append((4, case(q(r, 1, 10**16, 1000)[:-2] + [(1, 10**16), (10**16, 10**16)])))
    t.append((4, case(q(r, 10**15, 10**16, 1000))))
    return t
