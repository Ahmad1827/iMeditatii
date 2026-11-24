"""Tests for Trafalet: 20 (8 + 6 + 6)."""


def case(r, N, M, hi, bias=0.0):
    rows = []
    for i in range(N):
        row = []
        for j in range(M):
            v = r.randint(0, hi)
            if bias and (i + j) % 2 == 0 and r.random() < bias:
                v = r.randint(hi // 2, hi)  # one colour heavier in places
            row.append(v)
        rows.append(' '.join(map(str, row)))
    return f'{N} {M}\n' + '\n'.join(rows) + '\n'


def teste(r):
    t = [(1, '3 3\n1 2 1\n3 5 2\n1 2 4\n'), (1, '4 5\n6 2 8 1 5\n4 9 7 3 2\n1 5 3 6 8\n7 3 2 9 4\n')]
    for N, M, hi, b in [(1, 1, 999999999, 0), (50, 50, 999999999, 0), (50, 50, 10, 0.3), (1, 50, 100, 0), (50, 1, 999999999, 0.5), (37, 50, 1000, 0.2)]:
        t.append((1, case(r, N, M, hi, b)))
    for N, M, hi, b in [(150, 150, 999999999, 0), (150, 150, 100, 0.4), (150, 1, 999999999, 0), (100, 150, 999999999, 0.2), (150, 150, 0, 0), (150, 149, 5, 0.1)]:
        t.append((2, case(r, N, M, hi, b)))
    for N, M, hi, b in [(500, 500, 999999999, 0), (500, 500, 999999999, 0.3), (500, 1, 999999999, 0), (300, 500, 1000, 0.2), (500, 500, 999999999, 0.05), (499, 431, 50, 0)]:
        t.append((3, case(r, N, M, hi, b)))
    return t
