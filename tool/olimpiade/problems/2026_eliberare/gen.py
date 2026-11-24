"""Tests for Eliberare: 25 (10 + 7 + 3 + 5). General parkings are built backwards: cars are
parked from the middle outwards, each facing a direction whose road is still empty."""


def text(g):
    return f'{len(g)} {len(g[0])}\n' + ''.join(''.join(row) + '\n' for row in g)


def same(N, M, d):
    return [[d] * M for _ in range(N)]


def perp(r, N, M, v, h):
    return [[r.choice([v, h]) for _ in range(M)] for _ in range(N)]


def opposite(r, N, M, vertical):
    if vertical:  # every column: '^' on top, 'v' below
        g = [[None] * M for _ in range(N)]
        for c in range(M):
            k = r.randint(0, N)
            for i in range(N):
                g[i][c] = '^' if i < k else 'v'
        return g
    return [['<'] * (k := r.randint(0, M)) + ['>'] * (M - k) for _ in range(N)]


def general(r, N, M, dirs='^v<>', prefer=''):
    cells = [(i, j) for i in range(N) for j in range(M)]
    r.shuffle(cells)
    dist = {'^': lambda i, j: i, 'v': lambda i, j: N - 1 - i, '<': lambda i, j: j, '>': lambda i, j: M - 1 - j}
    cells.sort(key=lambda p: -min(dist[d](*p) for d in dirs))  # deepest first (by the allowed ways out), ties at random
    INF = 10**9
    top = [INF] * M; bot = [-1] * M; lef = [INF] * N; rig = [-1] * N
    g = [[None] * M for _ in range(N)]
    for i, j in cells:
        opts = [d for d in dirs if (d == '^' and top[j] > i) or (d == 'v' and bot[j] < i) or (d == '<' and lef[i] > j) or (d == '>' and rig[i] < j)]
        pref = [d for d in opts if d in prefer]
        g[i][j] = r.choice(pref if pref and r.random() < 0.85 else opts)
        top[j] = min(top[j], i); bot[j] = max(bot[j], i); lef[i] = min(lef[i], j); rig[i] = max(rig[i], j)
    return g


def teste(r):
    t = []
    for (N, M), d in zip([(1, 1), (1, 100), (100, 1), (100, 100), (37, 64), (100, 100), (64, 37), (100, 100), (2, 3), (99, 98)], '^v<>^v<>><'):
        t.append((1, text(same(N, M, d))))
    for v, h in [('^', '>'), ('^', '<'), ('v', '>'), ('v', '<')]:
        t.append((2, text(perp(r, 300, 300 - r.randint(0, 50), v, h))))
    t.append((2, text(opposite(r, 300, 300, True))))
    t.append((2, text(opposite(r, 250, 300, False))))
    t.append((2, text(opposite(r, 300, 120, True))))
    t.append((3, '3 4\n<^>^\n^>^>\n>v>v\n'))  # example 1
    t.append((3, '2 3\n>^v\n<^<\n'))  # example 2
    t.append((3, text(general(r, 100, 100, prefer='v>'))))
    t.append((4, text(general(r, 300, 400, prefer='v>'))))
    t.append((4, text(general(r, 400, 400, '^v<', prefer='v'))))
    t.append((4, text(general(r, 1, 1000))))
    t.append((4, text(general(r, 800, 800, prefer='v>'))))
    t.append((4, text(general(r, 1000, 1000, prefer='v'))))  # mostly south: a pass from the top frees few cars
    return t
