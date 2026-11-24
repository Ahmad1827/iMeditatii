"""Tests for Aprogressive: 21. Matrices for the third task mix blocks whose row sums form a
progression with random blocks, so the compression stops at various depths."""

EX = '3 4\n6 3 7 4\n3 1 4 2\n2 6 4 8\n'
EX3 = '3\n5 5\n2 1 1 3 2\n3 2 5 4 5\n1 4 2 1 6\n2 2 1 2 1\n1 3 1 2 3\n'


def text(c, T):
    return f'{c}\n{len(T)} {len(T[0])}\n' + ''.join(' '.join(map(str, row)) + '\n' for row in T)


def rnd(r, n, m, lo=-10**9, hi=10**9):
    return [[r.randint(lo, hi) for _ in range(m)] for _ in range(n)]


def ap_rows(r, n, m, share):
    T = []
    for i in range(n):
        if r.random() < share:
            a, d = r.randint(-10**6, 10**6), r.choice([-3, -1, 1, 2, 5, 1000])
            row = [a + d * k for k in range(m)]
            r.shuffle(row)
        else:
            row = [r.randint(-100, 100) for _ in range(m)]
        T.append(row)
    return T


def structured(r, n, m, noise):
    """T[i][j] = i * w[j] (row sums in progression) with random blocks pasted in"""
    w = [r.randint(1, 5) for _ in range(m)]
    T = [[(i + 1) * w[j] for j in range(m)] for i in range(n)]
    for _ in range(noise):
        a, b = r.randrange(n), r.randrange(m)
        h, l = r.randint(1, max(1, n // 8)), r.randint(1, max(1, m // 8))
        for i in range(a, min(n, a + h)):
            for j in range(b, min(m, b + l)):
                T[i][j] = r.randint(-9, 9)
    return T


def teste(r):
    t = [(1, '1\n' + EX)]
    for n, m, lo, hi in [(1, 1, -10**9, 10**9), (1024, 1024, -5, 5), (1000, 3, 0, 1), (7, 1024, -10**9, 10**9)]:
        t.append((1, text(1, rnd(r, n, m, lo, hi))))
    t.append((2, '2\n' + EX))
    for n, m, s in [(1024, 1024, 0.5), (500, 2, 0.1), (300, 1000, 0.9), (1, 1024, 1.0), (1024, 5, 0.0)]:
        t.append((2, text(2, ap_rows(r, n, m, s))))
    t.append((3, EX3))
    for n, m, k in [(512, 512, 20), (300, 512, 5), (512, 1, 0), (64, 64, 200), (2, 2, 0)]:
        t.append((3, text(3, structured(r, n, m, k))))
    for n, m, k in [(1024, 1024, 15), (1024, 700, 8), (1000, 1024, 25), (1024, 1024, 0), (513, 1024, 10)]:
        t.append((4, text(3, structured(r, n, m, k))))
    return t
