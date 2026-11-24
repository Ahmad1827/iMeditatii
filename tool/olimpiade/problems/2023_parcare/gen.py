"""Tests for Parcare: 22. All 2M times are distinct."""


def cars(r, M, T, lo, hi, maxlen=None, one=False, tmax=200000):
    """M cars arriving in [1, T]; all arrival and departure times distinct"""
    used, out = set(), []
    while len(out) < M:
        s = r.randint(1, T)
        p = s + 1 if one else r.randint(s + 1, min(tmax, s + (maxlen or tmax)))
        if s in used or p in used:
            continue
        used.add(s); used.add(p); out.append((s, p))
    out.sort()
    return out


def text(N, T, cs):
    return f'{N} {len(cs)} {T}\n' + ''.join(f'{s} {p}\n' for s, p in cs)


def all_before(r, M, T):
    """every car arrives before any leaves"""
    s = sorted(r.sample(range(1, T + 1), M))
    p = r.sample(range(s[-1] + 1, 200001), M)
    return list(zip(s, p))


def teste(r):
    t = [(4, '2 4 6\n1 3\n2 10\n4 6\n5 8\n')]
    for N, M, T in [(200000, 60000, 199999), (1, 1, 1), (5, 1000, 3000), (100, 30000, 99999)]:
        t.append((1, text(N, T, cars(r, M, T, 1, T, one=True))))
    for N, M, T in [(200000, 50000, 100000), (100, 50000, 60000), (1, 3, 10), (5000, 5000, 100000)]:
        t.append((2, text(N, T, all_before(r, M, T))))
    for N, M, T, ml in [(1000, 50000, 100000, 3000), (1000, 50000, 100000, 100), (10, 30000, 70000, 50), (1000, 50000, 150000, 50000), (1, 1000, 5000, 10)]:
        t.append((3, text(N, T, cars(r, M, T, 1, T, ml))))
    for N, M, T, ml in [(200000, 80000, 200000, 10**5), (5000, 80000, 199999, 3000), (50000, 80000, 150000, 50000), (100, 60000, 190000, 300), (200000, 1, 1, 5), (30000, 80000, 200000, 20000), (2, 40000, 199000, 2), (70000, 50000, 120000, 200000)]:
        t.append((4, text(N, T, cars(r, M, T, 1, T, ml))))
    return t
