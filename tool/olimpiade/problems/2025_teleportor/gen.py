"""Tests for Teleportor: 22 (6 + 5 + 5 + 6). Every value 1..K stays present after every change."""


def make(r, N, K, mode):
    if mode == 'perm':  # K = N^2 - 1: a permutation with one value twice
        vals = list(range(1, K + 1)) + [r.randint(1, K)]
        r.shuffle(vals)
        if r.random() < 0.5:  # mostly a snake, so many neighbours are consecutive
            vals = sorted(vals)
            g = [vals[i * N:(i + 1) * N] for i in range(N)]
            for i in range(1, N, 2):
                g[i].reverse()
            for _ in range(N * N // 10):
                a, b, c, d = r.randrange(N), r.randrange(N), r.randrange(N), r.randrange(N)
                g[a][b], g[c][d] = g[c][d], g[a][b]
            return g
        return [vals[i * N:(i + 1) * N] for i in range(N)]
    vals = list(range(1, K + 1)) + [r.randint(1, K) for _ in range(N * N - K)]
    if mode == 'snake':
        vals.sort()
        g = [vals[i * N:(i + 1) * N] for i in range(N)]
        for i in range(1, N, 2):
            g[i].reverse()
        return g
    r.shuffle(vals)
    return [vals[i * N:(i + 1) * N] for i in range(N)]


def changes(r, g, K, Q):
    N = len(g)
    where = {}
    for i in range(N):
        for j in range(N):
            where.setdefault(g[i][j], []).append((i, j))
    multi = [v for v, c in where.items() if len(c) >= 2]  # values a change can take away from one room
    out = []
    while len(out) < Q:
        v = r.choice(multi)
        cells = where[v]
        k = r.randrange(len(cells))
        i, j = cells[k]
        c = r.randint(1, K) if r.random() < 0.6 else max(1, min(K, v + r.choice([-1, 1])))
        cells[k] = cells[-1]; cells.pop()
        if len(cells) == 1:
            multi.remove(v)
        where.setdefault(c, []).append((i, j))
        if len(where[c]) == 2:
            multi.append(c)
        g[i][j] = c
        out.append((i + 1, j + 1, c))
    return out


def case(r, N, K, Q, mode):
    g = make(r, N, K, mode)
    head = f'{N} {K}\n' + ''.join(' '.join(map(str, row)) + '\n' for row in g)
    ch = changes(r, g, K, Q)
    return head + f'{len(ch)}\n' + ''.join(f'{a} {b} {c}\n' for a, b, c in ch)


def teste(r):
    t = [(1, '3 3\n2 1 1\n1 2 1\n3 1 3\n2\n3 2 3\n2 1 2\n')]  # the example
    t.append((1, '1 1\n1\n1\n1 1 1\n'))
    for N, K, Q, m in [(50, 50, 50, 'rand'), (50, 7, 50, 'rand'), (30, 50, 50, 'snake'), (7, 48, 50, 'perm')]:
        t.append((1, case(r, N, K, Q, m)))
    for N, K, Q, m in [(100, 9999, 100, 'perm'), (100, 300, 100, 'rand'), (100, 5000, 100, 'snake'), (100, 3, 100, 'rand'), (64, 4095, 100, 'snake')]:
        t.append((2, case(r, N, K, Q, m)))
    for N in [300, 250, 200, 300, 150]:
        t.append((3, case(r, N, N * N - 1, 20000, 'perm')))
    for N, K, m in [(300, 1000, 'rand'), (300, 40000, 'snake'), (250, 20, 'rand'), (300, 89000, 'snake'), (200, 39000, 'rand'), (300, 2, 'rand')]:
        t.append((4, case(r, N, K, 20000, m)))
    return t
