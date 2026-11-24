"""Tests for Natație: 26. For subtasks 5 and 6 every time 2d/v is a whole number:
the distances are multiples of L and the speeds divide 2L."""

L = 720720


def divs(n):
    return [d for d in range(1, int(n ** 0.5) + 1) if n % d == 0 for d in {d, n // d}]


DV = sorted(set(divs(2 * L)))
DV60 = sorted(set(divs(120)))


def case(v, r, d):
    return f'{len(v)} {len(d)}\n{" ".join(map(str, v))}\n{" ".join(map(str, r))}\n{" ".join(map(str, d))}\n'


def dist(r, M, hi=10**9, step=1):
    return sorted(x * step for x in r.sample(range(1, hi // step + 1), M))


def teste(r):
    t = []
    t.append((7, '3 2\n4 5 3\n5 2 2\n3 7\n'))  # example 1 (2.8)
    t.append((7, '4 4\n4 2 8 10\n1 8 8 15\n6 8 9 10\n'))  # example 2: resistances are not 1..N, but N <= 100
    for N, M in [(1, 1), (3000, 3000), (3000, 17), (500, 499)]:
        vv = r.randint(1, 10**9)
        t.append((1, case([vv] * N, [r.randint(1, 10**9) for _ in range(N)], dist(r, M))))
    for N, M in [(3000, 1500), (3000, 3000), (10, 3), (2999, 1)]:
        rr = r.randint(1, 10**9)
        t.append((2, case([r.randint(1, 10**9) for _ in range(N)], [rr] * N, dist(r, M))))
    for N, hv, hr in [(3000, 10**9, 10**9), (3000, 1000, 5), (2, 9, 3), (2000, 10**9, 3)]:
        t.append((3, case([r.randint(1, hv) for _ in range(N)], [r.randint(1, hr) for _ in range(N)], dist(r, N - 1))))
    for N, M in [(100, 50), (100, 100), (100, 1), (57, 30)]:
        t.append((4, case([r.randint(1, 10**9) for _ in range(N)], list(range(1, N + 1)), dist(r, M))))
    for N, M in [(3000, 40), (3000, 50), (1000, 10)]:
        t.append((5, case([r.choice(DV60) for _ in range(N)], [r.randint(1, 50) for _ in range(N)], dist(r, M, 3000, 60))))
    for N, M, hr in [(3000, 1000, 10**9), (3000, 1387, 20), (3000, 300, 3), (2500, 1200, 1000)]:
        t.append((6, case([r.choice(DV) for _ in range(N)], [r.randint(1, hr) for _ in range(N)], dist(r, M, 10**9, L))))
    for N, M, hr in [(3000, 1500, 10**9), (3000, 2900, 50), (3000, 10, 2), (3000, 2000, 3000)]:
        t.append((7, case([r.randint(1, 10**9) for _ in range(N)], [r.randint(1, hr) for _ in range(N)], dist(r, M))))
    return t
