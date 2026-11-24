"""Tests for Bitsir: 26."""


def case(X, Y, M):
    return f'{len(M)} {X} {Y}\n{" ".join(map(str, M))}\n'


def sub(r, X, p=0.3):
    """a number using only bits of X"""
    return sum(1 << b for b in range(30) if (X >> b) & 1 and r.random() < p)


def good(r, N, X, p=0.3):
    """M from a real good sequence, so the answer is usually DA"""
    A = [sub(r, X, 0.5) for _ in range(N)]
    A[r.randrange(N)] |= X
    y = 0
    for a in A:
        y ^= a
    M = [a & sub(r, X, 1 - p) for a in A]
    return y, M


def teste(r):
    t = []
    for N in [1, 7, 100000]:
        t.append((1, case(0, 0, [0] * N)))
    for N in [1, 2, 99999]:
        t.append((2, case(1, 0, [0] * N)))
    t.append((3, '3 3 0\n0 0 0\n'))
    t.append((3, case(20, 4, [r.choice([0, 4, 16, 20]) for _ in range(1)])))
    t.append((3, case(2, 2, [0] * 10)))
    t.append((4, case(0, 5, [0] * 1000)))
    t.append((4, case(0, 0, [0] * 50000)))
    t.append((5, '3 11 10\n8 2 0\n'))  # example 1
    t.append((5, '3 7 5\n2 3 6\n'))  # example 2
    y, M = good(r, 4, 63); t.append((5, case(63, y, M)))
    for X in [2**23 - 1, 5592405, 2**22 + 12345]:
        y, M = good(r, 2, X, 0.2); t.append((6, case(X, y, M)))
    for N, X, Y, p in [(100000, 1, 1, 0.3), (100000, 1, 0, 0.0), (7, 1, 1, 1.0), (50000, 1, 0, 0.5)]:
        t.append((7, case(X, Y, [1 if r.random() < p else 0 for _ in range(N)])))
    t.append((8, '10 31 24\n5 17 1 6 0 30 12 15 8 23\n'))  # example 3
    for N, X in [(100000, 2**30 - 1), (100000, 0b101010101010101010101010101010), (1000, 2**30 - 1), (30, 123456789)]:
        y, M = good(r, N, X, 0.1); t.append((8, case(X, y, M)))
    t.append((8, case(2**30 - 1, 5, [r.randint(0, 2**30 - 1) for _ in range(50000)])))
    return t
