"""Tests for Arhitect: 15 (6 + 9)."""


def seg(r, dx, dy, hi=10**9):
    k = r.randint(1, max(1, min(1000, (hi - 1) // max(1, abs(dx), abs(dy)))))
    dx, dy = dx * k, dy * k
    x1 = r.randint(max(1, 1 - dx), min(hi, hi - dx)); y1 = r.randint(max(1, 1 - dy), min(hi, hi - dy))
    if r.random() < 0.5:
        return (x1 + dx, y1 + dy, x1, y1)
    return (x1, y1, x1 + dx, y1 + dy)


def text(S):
    return f'{len(S)}\n' + ''.join(f'{a} {b} {c} {d}\n' for a, b, c, d in S)


def teste(r):
    t = [(1, '3\n1 1 1 3\n4 1 1 4\n5 2 7 4\n'), (2, '6\n1 7 9 9\n4 5 8 6\n9 3 4 2\n2 7 3 2\n9 2 8 6\n5 2 4 6\n')]
    A = [(1, 0), (0, 1), (1, 1), (1, -1)]
    for n, w in [(100000, [1, 1, 1, 1]), (1, [0, 0, 1, 0]), (1000, [5, 1, 3, 3]), (100000, [1, 0, 0, 3]), (7, [1, 1, 1, 1])]:
        S = [seg(r, *r.choices(A, w)[0]) for _ in range(n)]
        t.append((1, text(S)))
    for n, k, hi in [(100000, 30, 1000), (100000, 100000, 10**9), (100000, 3, 10**9), (5000, 500, 50), (1, 1, 10), (100000, 1000, 10**6), (100000, 7, 3), (99999, 2, 10**9)]:
        dirs = []
        for _ in range(k):
            a, b = r.randint(-hi, hi), r.randint(-hi, hi)
            if a == 0 and b == 0: a = 1
            dirs.append((a, b))
        S = []
        for _ in range(n):
            a, b = r.choice(dirs)
            a, b = r.choice([(a, b), (-b, a), (b, -a), (-a, -b)])  # perpendicular / reversed copies of the same class
            S.append(seg(r, a, b))
        t.append((2, text(S)))
    return t
