"""Tests for Experimente: 25. The arcs are chosen first and then encoded with the answers,
which this file computes with its own set of intervals."""
from bisect import bisect_left


class Iv:
    def __init__(self, N):
        self.l, self.r, self.tot = [0], [N - 1], N

    def cut(self, a, b):
        if a > b:
            return
        i = bisect_left(self.r, a)  # first interval ending at a or later
        j = i
        keep_l, keep_r = [], []
        while j < len(self.l) and self.l[j] <= b:
            l, r = self.l[j], self.r[j]
            self.tot -= r - l + 1
            if l < a: keep_l.append(l); keep_r.append(a - 1); self.tot += a - l
            if r > b: keep_l.append(b + 1); keep_r.append(r); self.tot += r - b
            j += 1
        self.l[i:j] = keep_l
        self.r[i:j] = keep_r


def make(r, N, arcs):
    iv = Iv(N)
    out, R = [], 0
    for k, (S, F) in enumerate(arcs):
        A, B = (S, F) if k == 0 else ((S - R) % N, (F - R) % N)
        out.append(f'{A} {B}')
        if S <= F:
            iv.cut(0, S - 1); iv.cut(F + 1, N - 1)
        else:
            iv.cut(F + 1, S - 1)
        R = iv.tot
    return f'{N} {len(arcs)}\n' + '\n'.join(out) + '\n'


def wide(r, N, M, wrap=True, gap=0.002):
    """arcs that miss only a short gap, so the survivors stay many and scattered"""
    arcs = []
    for _ in range(M):
        g = max(1, int(N * gap * r.random()))
        start = r.randrange(N)
        S, F = (start + g) % N, (start - 1) % N  # everything but [start, start + g - 1]
        if not wrap and S > F:
            S, F = 0, N - 1 - r.randint(0, g)
        arcs.append((S, F))
    return arcs


def line(r, N, M):
    arcs = []
    lo, hi = 0, N - 1
    for _ in range(M):
        S = r.randint(0, max(0, lo + (hi - lo) // 50)); F = r.randint(min(N - 1, hi - (hi - lo) // 50), N - 1)
        lo, hi = max(lo, S), min(hi, F)
        arcs.append((S, F))
    return arcs


def teste(r):
    t = [(2, '5 3\n1 4\n3 0\n2 0\n'), (2, '6 2\n4 1\n2 5\n')]
    for N, M in [(1, 1), (10**9, 100000), (1000, 1000), (10**9, 3)]:
        t.append((1, make(r, N, line(r, N, M))))
    for N, M in [(1000, 1000), (7, 50), (1000, 300)]:
        t.append((2, make(r, N, wide(r, N, M, gap=0.01))))
    for N, M in [(100000, 1000), (100000, 1000), (99999, 700), (50000, 1000)]:
        t.append((3, make(r, N, wide(r, N, M, gap=0.003))))
    for N, M in [(100000, 100000), (100000, 60000), (100000, 100000), (80000, 100000)]:
        t.append((4, make(r, N, wide(r, N, M, gap=0.0001))))
    for N, M in [(10**9, 100000), (10**9, 100000), (123456789, 50000), (10**9, 30000)]:
        t.append((5, make(r, N, wide(r, N, M, gap=0.00001))))
    t.append((5, make(r, 10**9, [(r.randrange(10**9), r.randrange(10**9)) for _ in range(1000)])))
    return t
