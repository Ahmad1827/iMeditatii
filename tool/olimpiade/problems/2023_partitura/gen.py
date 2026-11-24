"""Tests for Partitura: 22. Notes are made by splitting whole groups, so they always fit."""


def split(r, x, maxx):
    """the durations of one group of length 1: split 1/2^x into two of 1/2^(x+1) at random"""
    if x == maxx or (x >= 1 and r.random() < 0.45):
        return [x]
    return split(r, x + 1, maxx) + split(r, x + 1, maxx)


def notes(r, n, maxx, hi=10000, same=None):
    out = []
    while len(out) < n:
        if same:
            g = [same] * (2 ** same)
        else:
            g = split(r, 0, maxx)
        out += [(x, r.randint(1, hi)) for x in g]
    r.shuffle(out)
    return f'{len(out)}\n' + ''.join(f'{x} {y}\n' for x, y in out)


def teste(r):
    t = [(4, '5\n2 3\n3 2\n2 1\n2 2\n3 5\n'), (2, '6\n1 3\n2 2\n1 4\n2 2\n2 2\n2 2\n')]
    t[1] = (4, t[1][1])
    for n in [2, 4, 4, 4]:
        t.append((1, notes(r, n, 1, 10000, 1)))
    for n in [300000, 1000, 2, 299998]:
        t.append((2, notes(r, n, 1, 10000, 1)))
    for x, n in [(18, 262144), (3, 300000), (10, 100000), (2, 12)]:
        t.append((3, notes(r, n, x, 10000, x)))
    for n, mx in [(300000, 18), (300000, 5), (100000, 10), (50, 4), (300000, 2), (200000, 18), (1000, 7), (300000, 1)]:
        t.append((4, notes(r, n, mx)))
    return t
