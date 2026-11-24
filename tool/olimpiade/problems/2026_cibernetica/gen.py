"""Tests for Cibernetica: 28, about one per 3–4 points of each subtask."""


def case(c, k, a):
    return f'{c}\n{len(a)} {k}\n{" ".join(map(str, a))}\n'


def rnd(r, n, hi):
    return [r.randint(1, hi) for _ in range(n)]


def runs(r, n, hi, mx):
    """values in runs (long stretches of the same address), so frequencies get high"""
    a = []
    while len(a) < n:
        a += [r.randint(1, hi)] * r.randint(1, mx)
    return a[:n]


def teste(r):
    t = []
    # 1: K = 1
    t.append((1, case(2, 1, [1, 2, 3, 4, 5])))  # example 5
    t.append((1, case(1, 1, [7])))
    t.append((1, case(1, 1, rnd(r, 100000, 9))))
    t.append((1, case(2, 1, rnd(r, 50000, 9))))
    t.append((1, case(2, 1, rnd(r, 1000, 1000000))))
    # 2: C = 1, N, K <= 100
    t.append((2, case(1, 2, [1, 1, 2, 3, 2])))  # example 1
    t.append((2, case(1, 3, [2, 2, 1, 2])))  # example 3
    t.append((2, case(1, 3, rnd(r, 100, 6))))
    t.append((2, case(1, 100, [5] * 100)))
    # 3: C = 1, N, K <= 1000
    t.append((3, case(1, 2, rnd(r, 1000, 1000000))))
    t.append((3, case(1, 7, rnd(r, 1000, 40))))
    t.append((3, case(1, 1000, runs(r, 1000, 3, 400))))
    # 4: C = 1, a_i in {1, 2}
    t.append((4, case(1, 3, rnd(r, 50000, 2))))
    t.append((4, case(1, 700, runs(r, 100000, 2, 900))))
    # 5: C = 1
    t.append((5, case(1, 2, rnd(r, 50000, 1000000))))
    t.append((5, case(1, 25, rnd(r, 50000, 1000))))
    t.append((5, case(1, 1000000, rnd(r, 50000, 5))))  # K > N: nothing is suspect
    # 6: C = 2, N, K <= 100
    t.append((6, case(2, 2, [1, 1, 2, 3, 2])))  # example 2
    t.append((6, case(2, 3, [2, 2, 1, 2])))  # example 4
    t.append((6, case(2, 4, rnd(r, 100, 8))))
    t.append((6, case(2, 100, list(range(1, 101)))))
    # 7: C = 2, N, K <= 1000
    t.append((7, case(2, 30, rnd(r, 1000, 60))))
    t.append((7, case(2, 300, rnd(r, 1000, 1000000))))
    t.append((7, case(2, 5, runs(r, 1000, 8, 50))))
    # 8: C = 2, a_i in {1, 2}
    t.append((8, case(2, 2, runs(r, 50000, 2, 3000))))
    t.append((8, case(2, 3, rnd(r, 50000, 2))))
    # 9: C = 2
    t.append((9, case(2, 400, rnd(r, 50000, 1000))))
    t.append((9, case(2, 3, runs(r, 50000, 1000000, 2000))))
    return t
