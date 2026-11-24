"""Tests for Summat: 24 (6 + 3 + 4 + 3 + 4 + 4)."""


def q(r, M, N, n, rows=None):
    out = []
    for _ in range(n):
        a, b = sorted((r.randint(1, M), r.randint(1, M)))
        if rows is not None:
            a = r.randint(1, M); b = min(M, a + r.randint(0, rows))
        c, d = sorted((r.randint(1, N), r.randint(1, N)))
        out.append((a, c, b, d))
    return out


def case(M, N, qs):
    return f'{M} {N} {len(qs)}\n' + ''.join(f'{a} {c} {b} {d}\n' for a, c, b, d in qs)


def teste(r):
    t = [(1, '5 8 3\n1 1 2 4\n2 3 5 7\n1 4 3 8\n')]  # the example
    t.append((1, case(1, 1, [(1, 1, 1, 1)])))
    for M, N in [(20, 20), (7, 13), (20, 1), (1, 20)]:
        t.append((1, case(M, N, q(r, M, N, 300) + [(1, 1, M, N)])))
    for N in [100000, 99999, 65536]:
        t.append((2, case(1, N, q(r, 1, N, 5000) + [(1, 1, 1, N)])))
    for M, N in [(1000, 1000), (1000, 1), (37, 1000), (999, 1000)]:
        t.append((3, case(M, N, q(r, M, N, 5000) + [(1, 1, M, N)])))
    for N in [100000000, 98765432, 2**26]:
        t.append((4, case(1, N, q(r, 1, N, 5000) + [(1, 1, 1, N)])))
    for M, N in [(100000000, 100000000), (100000000, 3), (5, 100000000), (12345678, 87654321)]:
        t.append((5, case(M, N, q(r, M, N, 1000, rows=100) + [(M - 100 if M > 100 else 1, 1, M, N)])))
    for M, N in [(100000000, 100000000), (100000000, 1), (3, 100000000), (54321, 99999999)]:
        t.append((6, case(M, N, q(r, M, N, 3000) + [(1, 1, M, N)])))
    return t
