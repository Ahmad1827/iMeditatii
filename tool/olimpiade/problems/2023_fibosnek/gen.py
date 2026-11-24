"""Tests for Fibosnek: 22."""

F = [1, 1]
while F[-1] < 2**31:
    F.append(F[-1] + F[-2])
FS = sorted(set(x for x in F if x < 2**31))


def val(r, pf, hi):
    if r.random() < pf:
        return r.choice([x for x in FS if x <= hi] or [1])
    while True:
        x = r.randint(1, hi)
        if x not in FS:
            return x


def text(c, n, m, r, pf, hi):
    return f'{c} {n} {m}\n' + ''.join(' '.join(str(val(r, pf, hi)) for _ in range(m)) + '\n' for _ in range(n))


def teste(r):
    EX = '3 4\n1 5 3 11\n2 8 1 13\n4 2 9 8\n'
    t = [(1, '1 ' + EX), (2, '2 ' + EX), (2, '2 4 4\n2 4 7 1\n3 3 6 7\n5 5 8 4\n11 8 13 6\n')]
    for n, m, pf, hi in [(1000, 1000, 0.6, 2**31 - 1), (1, 1, 1, 10), (500, 700, 0.95, 100), (1000, 3, 0.1, 50)]:
        t.append((1, text(1, n, m, r, pf, hi)))
    for n, m, pf, hi in [(100, 100, 0.9, 1000), (100, 100, 0.5, 2**31 - 1), (1, 100, 1.0, 100), (100, 1, 0.0, 30), (37, 81, 0.8, 20)]:
        t.append((2, text(2, n, m, r, pf, hi)))
    for n, m, pf, hi in [(1000, 1000, 0.9, 1000), (1000, 1000, 0.97, 2**31 - 1), (1000, 1000, 0.3, 100), (700, 1000, 0.99, 50), (1000, 1, 0.9, 100)]:
        t.append((3, text(2, n, m, r, pf, hi)))
    for n, m, pf, hi in [(1500, 1500, 0.95, 2**31 - 1), (1500, 1500, 0.99, 100), (1500, 1200, 0.5, 1000), (1500, 1500, 1.0, 1000), (1500, 1500, 0.0, 10**6)]:
        t.append((4, text(2, n, m, r, pf, hi)))
    return t
