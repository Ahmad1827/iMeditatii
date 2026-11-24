"""Tests for Veri: 20. Only graphs with a solution are kept (checked with a BFS here)."""
from collections import deque


def reach(n, E, s, rev=False):
    g = [[] for _ in range(n + 1)]
    for x, y in E:
        if rev: g[y].append(x)
        else: g[x].append(y)
    d = [-1] * (n + 1); d[s] = 0; q = deque([s])
    while q:
        x = q.popleft()
        for y in g[x]:
            if d[y] < 0: d[y] = d[x] + 1; q.append(y)
    return d


def solvable(n, E, S, A, B):
    dS, dA, dB = reach(n, E, S), reach(n, E, A, True), reach(n, E, B, True)
    adj = [[] for _ in range(n + 1)]
    for x, y in E: adj[x].append(y)
    for i in range(1, n + 1):
        if dS[i] >= 0 and dA[i] >= 0 and dB[i] >= 0:
            d = reach(n, E, i)
            if any(i in adj[u] for u in range(1, n + 1) if d[u] >= 0):
                return True
    return False


def text(c, n, E, S, A, B):
    return f'{c}\n{n} {len(E)}\n{S} {A} {B}\n' + ''.join(f'{x} {y}\n' for x, y in E)


def rnd_graph(r, n, m):
    """random edges plus a planted route: S -> ... -> v (a cycle back to v) -> ... -> A, and -> ... -> B"""
    S = r.randint(1, n); A, B = r.sample([x for x in range(1, n + 1) if x != S] if n > 2 else range(1, n + 1), 2)
    E = set()
    others = [x for x in range(1, n + 1) if x not in (S, A, B)]
    walk = [S] + r.sample(others, min(len(others), r.randint(2, 12)))
    for x, y in zip(walk, walk[1:]):
        E.add((x, y))
    E.add((walk[-1], walk[r.randrange(1, len(walk) - 1)]))  # closes a cycle
    v = walk[r.randrange(1, len(walk))]
    for t in (A, B):
        path = [v] + r.sample(others, min(len(others), r.randint(0, 6))) + [t]
        for x, y in zip(path, path[1:]):
            if x != y: E.add((x, y))
    while len(E) < m:
        x, y = r.sample(range(1, n + 1), 2); E.add((x, y))
    return n, list(E), S, A, B


def teste(r):
    t = []
    ex = ['7 8\n1 3 4\n1 2\n2 5\n5 7\n7 6\n6 7\n6 5\n5 3\n7 4\n', '7 8\n1 2 5\n1 3\n1 4\n3 2\n4 5\n6 4\n7 3\n3 6\n4 7\n',
          '5 6\n1 3 5\n1 2\n2 3\n3 4\n4 3\n3 1\n3 5\n', '4 4\n1 2 4\n1 3\n3 2\n2 3\n2 4\n']
    t += [(2, '2\n' + ex[0]), (2, '2\n' + ex[1]), (2, '2\n' + ex[2]), (2, '1\n' + ex[3])]
    for c, n in [(1, 500), (2, 500), (1, 2), (2, 7)]:
        S = r.randint(1, n); A, B = r.sample(range(1, n + 1), 2)
        t.append((1, text(c, n, [(i, i % n + 1) for i in range(1, n + 1)], S, A, B)))
    for c, n, m in [(1, 500, 2000), (2, 500, 2000), (1, 500, 600), (2, 300, 40000), (1, 500, 100000), (2, 400, 900)]:
        t.append((2, text(c, *rnd_graph(r, n, m))))
    for c, n, m in [(1, 5000, 20000), (2, 5000, 20000), (1, 5000, 6000), (2, 4000, 16000), (1, 5000, 5500), (2, 5000, 19999)]:
        t.append((3, text(c, *rnd_graph(r, n, m))))
    return t
