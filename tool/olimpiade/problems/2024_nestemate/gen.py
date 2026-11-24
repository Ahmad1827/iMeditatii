"""Tests for Nestemate: 24. Distances are computed here with a BFS of their own, to place
each test in its subtask."""
from collections import deque

EX = '2\n4\n1 2\n2 1 1\n5 3 6\n4 3 5\n3 2 7\n4\n1 3\n2 1 1\n2 2 2\n4 3 5\n2 2 7\n'


def bfs(G, a):
    by = {}
    for i, g in enumerate(G):
        for v in set(g):
            by.setdefault(v, []).append(i)
    d = [-1] * len(G); d[a] = 0; q = deque([a]); used = set()
    while q:
        x = q.popleft()
        for v in set(G[x]):
            if v in used: continue
            used.add(v)
            for y in by[v]:
                if d[y] == -1: d[y] = d[x] + 1; q.append(y)
    return d


def one(r, G, maxd=None):
    for _ in range(200):
        a, b = r.sample(range(len(G)), 2)
        if sorted(G[a]) == sorted(G[b]):
            continue
        d = bfs(G, a)[b]
        if maxd is None or d == -1 or d <= maxd:
            return f'{len(G)}\n{a + 1} {b + 1}\n' + ''.join(' '.join(map(str, g)) + '\n' for g in G)
    return None


def rnd(r, n, hi):
    return [[r.randint(1, hi) for _ in range(3)] for _ in range(n)]


def chain(r, n, hub=0, back=30):
    """a tree of gems: gem i shares one value with an earlier gem (within `back`); every
    value is in at most 3 gems, unless `hub` adds a few values shared by many"""
    G = [[3 * i + 1, 3 * i + 2, 3 * i + 3] for i in range(n)]
    cnt = {}
    for g in G:
        for v in g: cnt[v] = 1
    for i in range(1, n):
        for _ in range(5):
            p = r.randint(max(0, i - back), i - 1)
            v = G[p][r.randint(1, 2)]
            if cnt[v] < 3:
                cnt[G[i][0]] -= 1; G[i][0] = v; cnt[v] += 1
                break
    if hub:
        for i in r.sample(range(n), n // 3):
            G[i][2] = 900000 + r.randint(1, hub)
    return [[(v - 1) % 500000 + 1 for v in g] for g in G]


def tests(r, k, make, maxd=None):
    out = []
    while len(out) < k:
        s = one(r, make(), maxd)
        if s: out.append(s)
    return f'{k}\n' + ''.join(out)


def teste(r):
    t = [(4, EX)]
    for hi, md in [(15, 1), (30, 1), (8, 1)]:
        t.append((1, tests(r, 5, lambda: rnd(r, 10, hi), md)))
    for hi, md in [(15, 2), (20, 2), (25, 2)]:
        t.append((2, tests(r, 5, lambda: rnd(r, 10, hi), md)))
    for hi, md in [(25, 3), (30, 3), (20, 3)]:
        t.append((3, tests(r, 5, lambda: rnd(r, 10, hi), md)))
    for back in [1, 2]:
        t.append((4, tests(r, 5, lambda: chain(r, 10, back=back))))
    for n, hi in [(1000, 3000), (1000, 2500), (1000, 600)]:
        t.append((5, tests(r, 5, lambda: rnd(r, n, hi))))
    for n in [100000, 60000, 30000]:
        t.append((6, tests(r, 3, lambda: chain(r, n))))
    for n, hub in [(100000, 50), (100000, 3), (60000, 1000), (100000, 0)]:
        t.append((7, tests(r, 3, lambda: chain(r, n, hub))))
    t.append((7, tests(r, 3, lambda: rnd(r, 100000, 150000))))
    return t
