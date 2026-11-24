"""Tests for Turcane: 24."""


def case(C, M, N, P, Q, R):
    return f'{C}\n{M} {N}\n{P} {Q} {R}\n'


def rnd(r, C, M, N):
    return case(C, M, N, r.randint(0, N - 1), r.randint(0, M - 1), r.randint(0, min(M, N) - 1))


def teste(r):
    t = [(4, '1\n4 3\n2 3 1\n'), (6, '2\n2 3\n2 1 1\n')]
    for N, P in [(1000, 7), (1, 0), (1000, 999), (999, 1)]:
        t.append((1, case(1, 1, N, P, 0, 0)))
    for N in [1000, 2, 777]:
        t.append((2, rnd(r, 1, 2, N)))
    t.append((2, case(1, 2, 1000, 0, 0, 0)))
    for N in [1000, 3]:
        t.append((3, rnd(r, 1, 3, N)))
    for M, N in [(200, 200), (150, 199)]:
        t.append((4, rnd(r, 1, M, N)))
    for M, N in [(1000, 1000), (999, 1000)]:
        t.append((5, rnd(r, 1, M, N)))
    t.append((5, case(1, 1000, 1000, 1, 1, 0)))
    for M, N in [(5, 5), (3, 4), (5, 1)]:
        t.append((6, rnd(r, 2, M, N)))
    for M, N in [(200, 200), (100, 200), (200, 1)]:
        t.append((7, rnd(r, 2, M, N)))
    for M, N in [(1000, 1000), (1000, 1000), (500, 1000)]:
        t.append((8, rnd(r, 2, M, N)))
    t.append((8, case(2, 1000, 1000, 999, 999, 999)))
    return t
