"""Tests for Poșta: 20 in all, as the points (13 + 2 + 5)."""


def case(vals):
    vals = sorted(set(vals))
    return f'{len(vals)}\n{" ".join(map(str, vals))}\n'


def planted(r, n, lo, hi, x):
    """n houses in [lo, hi], all of the form 1 + x*m."""
    ms = set()
    a, b = max(0, (lo - 1 + x - 1) // x), (hi - 1) // x
    n = min(n, b - a + 1)
    while len(ms) < n:
        ms.add(r.randint(a, b))
    return [1 + x * m for m in ms]


def teste(r):
    t = []
    # subtask 1: n <= 200, a <= 5000 (the three examples first)
    t += [(1, '5\n5 9 17 29 101\n'), (1, '2\n7 16\n'), (1, '3\n1 5 6\n')]
    t.append((1, '2\n1 5000\n'))  # a1 = 1: the answer is a2 - 1
    t.append((1, '2\n4999 5000\n'))  # neighbours: only x = 1
    t.append((1, case([1] + planted(r, 199, 2, 5000, 1))))
    for x, n, lo in [(2, 150, 1), (3, 200, 2000), (7, 120, 3000), (12, 60, 1000), (37, 40, 2500), (125, 20, 1), (999, 5, 1)]:
        t.append((1, case(planted(r, n, lo, 5000, x))))
    t.append((1, case(planted(r, 200, 4000, 5000, 1))))
    # subtask 2: n <= 1e4, a <= 1e9, the houses high so that counting down from k is slow
    for x, n in [(3, 10000), (40000, 8000)]:
        t.append((2, case(planted(r, n, 600_000_000, 1_000_000_000, x))))
    # subtask 3: a up to 1e18
    t.append((3, '2\n999999999999999999 1000000000000000000\n'))
    for x, n in [(1, 2000), (998_244_353, 15000), (123_456_789_012, 30000), (7, 60000)]:
        t.append((3, case(planted(r, n, 10**17, 10**18, x))))
    return t
