"""Tests for Acoperire: 21."""

EX = '5\n0 2\n1 4\n1 2\n3 5\n3 6\n3\n1\n2\n3\n'


def text(iv, Ks):
    return f'{len(iv)}\n' + ''.join(f'{s} {d}\n' for s, d in iv) + f'{len(Ks)}\n' + ''.join(f'{k}\n' for k in Ks)


def rnd(r, n, hi, maxlen):
    out = []
    for _ in range(n):
        s = r.randint(0, hi - 1); d = min(hi, s + r.randint(1, maxlen)); out.append((s, d))
    return out


def disjoint(r, n, hi):
    cuts = sorted(r.sample(range(0, hi + 1), 2 * n))
    return [(cuts[2 * i], cuts[2 * i + 1]) for i in range(n)]


def ks(r, n, q, total=100000):
    q = min(q, 20)
    return [r.randint(1, min(n, total // q)) for _ in range(q)]


def teste(r):
    t = [(5, EX)]
    for s, d in [(0, 1), (0, 100000000), (37, 41), (5, 6)]:
        t.append((1, text([(s, d)], [1])))
    for hi in [10, 100000000, 1000]:
        iv = disjoint(r, 2, hi); t.append((2, text(iv, [1, 2, 1, 2])))
    for n, hi, ml in [(100000, 100000000, 1000), (1000, 10**8, 10**8), (5, 20, 5), (100000, 1000, 3)]:
        t.append((3, text(rnd(r, n, hi, ml), [1])))
    for n, hi in [(100000, 100000000), (50000, 10**8), (1000, 3000)]:
        iv = disjoint(r, n, hi); r.shuffle(iv); t.append((4, text(iv, ks(r, n, 20))))
    for n, hi, ml in [(100000, 100000000, 2000), (100000, 1000000, 10), (100000, 100000000, 10**7), (20000, 500, 30), (100000, 10**8, 50)]:
        t.append((5, text(rnd(r, n, hi, ml), ks(r, n, 20))))
    return t
