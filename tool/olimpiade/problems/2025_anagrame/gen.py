"""Tests for Anagrame: 26. Every generated window is longer than the number of letters
the string can hold, so some letter repeats and the support string is never empty."""

EX = '5 5\nabcar\nb 3\n1 4\nr 4\nr 2\n2 4\n'


def case(r, C, N, M, k, upd, short=None, letters=None, wide=False):
    L = letters or [chr(97 + i) for i in range(k)]
    A = ''.join(r.choice(L) for _ in range(N))
    ops = []
    for _ in range(M):
        if upd and r.random() < 0.4:
            ops.append(f'{r.choice(L)} {r.randint(1, N)}')
        else:
            w = len(L) + 1
            if short:
                x = r.randint(1, N - 5); y = x + 5
            else:
                x = r.randint(1, N - w + 1); y = r.randint(x + w - 1, N)
                if wide:
                    x = r.randint(1, max(1, N // 20)); y = r.randint(N - N // 20, N)
            ops.append(f'{x} {y}')
    return f'{C} {N} {M}\n{A}\n' + '\n'.join(ops) + '\n'


def same(r, C, N, M):
    ch = chr(97 + r.randrange(26))
    ops = []
    for _ in range(M):
        x = r.randint(1, N - 1); y = r.randint(x + 1, N)
        ops.append(f'{x} {y}')
    return f'{C} {N} {M}\n{ch * N}\n' + '\n'.join(ops) + '\n'


def teste(r):
    t = []
    for N, M in [(10000, 100000), (2, 1), (5000, 30000)]:
        t.append((1, same(r, 1, N, M)))
    t.append((2, '1 ' + EX))
    for N, M, k in [(500, 500, 3), (500, 500, 26), (200, 300, 1), (500, 500, 8)]:
        t.append((2, case(r, 1, N, M, k, True)))
    for N, M, k in [(10000, 100000, 26), (10000, 100000, 4), (10000, 30000, 12), (9999, 30000, 2), (10000, 30000, 20)]:
        t.append((3, case(r, 1, N, M, k, False, wide=M > 50000)))
    for N, M, k in [(100000, 30000, 26), (100000, 30000, 5), (50000, 30000, 15)]:
        t.append((4, case(r, 1, N, M, k, True, wide=True)))
    for N, M in [(10000, 30000), (3, 2)]:
        t.append((5, same(r, 2, N, M)))
    t.append((6, '2 ' + EX))
    for N, k in [(10000, 5), (100, 3), (10000, 2)]:
        t.append((6, case(r, 2, N, 50, k, True, short=True)))
    for N, M in [(10000, 30000), (5000, 10000)]:
        t.append((7, case(r, 2, N, M, 2, True)))
    for N, M, k in [(100000, 30000, 26), (100000, 30000, 3), (60000, 30000, 10)]:
        t.append((8, case(r, 2, N, M, k, True)))
    return t
