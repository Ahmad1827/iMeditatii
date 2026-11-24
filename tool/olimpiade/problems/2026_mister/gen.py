"""Tests for Mister: 26. Each B comes from running the algorithm on some A, so a solution exists."""


def algo(A, K):
    N = len(A)
    T = [0] * (N + 1)
    x, y, B = 0, -1, []
    for i in range(N):
        while x <= y and A[i] > T[y]:
            y -= 1
        if x <= y and i - K >= 0 and T[x] == A[i - K]:
            x += 1
        y += 1
        T[y] = A[i]
        B.append(y - x + 1)
    return B


def case(A, K):
    return f'{len(A)} {K}\n{" ".join(map(str, algo(A, K)))}\n'


def mixed(r, n):
    """decreasing runs (the queue grows) broken by big values (it empties)"""
    A = []
    while len(A) < n:
        top = r.randint(1, n)
        A += sorted((r.randint(1, top) for _ in range(r.randint(1, 50))), reverse=True)
    return A[:n]


def kind(r, n, k):
    return [lambda: [r.randint(1, n) for _ in range(n)], lambda: r.sample(range(1, n + 1), n), lambda: mixed(r, n)][k]()


def teste(r):
    t = []
    for K in [1, 2, 3, 4]:
        t.append((1, case(kind(r, 4, K % 3), K)))
    t.append((2, '5 3\n1 1 1 1 1\n'))  # example 1
    for n, K in [(1, 1), (2, 1), (10, 3), (100, 100), (1000, 7), (5000, 4999), (50000, 1), (50000, 300), (200000, 200000), (200000, 12345), (123456, 2)]:
        t.append((2, f'{n} {K}\n' + ' '.join(['1'] * n) + '\n'))
    for n, k in [(1000, 0), (30000, 2), (50000, 1)]:
        t.append((3, case(kind(r, n, k), 2)))
    for n, k in [(2000, 2), (30000, 1), (50000, 2)]:
        t.append((4, case(kind(r, n, k), n)))
    t.append((5, '5 3\n1 2 2 2 1\n'))  # example 2
    t.append((5, case(kind(r, 2000, 2), 37)))
    t.append((6, case(kind(r, 40000, 2), 100)))
    t.append((7, case(kind(r, 50000, 2), 2500)))
    t.append((7, case(kind(r, 50000, 1), 20000)))
    return t
