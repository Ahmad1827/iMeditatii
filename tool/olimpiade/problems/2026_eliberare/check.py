"""Eliberare: any order in which each car, when it leaves, has a clear road to the edge."""


def ok(inp, exp, got):
    t = inp.split()
    N, M = int(t[0]), int(t[1])
    g = ''.join(t[2:2 + N])
    T = N * M
    st = [i - 1 if i % M else -1 for i in range(T)]
    dr = [i + 1 if i % M != M - 1 else -1 for i in range(T)]
    sus = [i - M if i >= M else -1 for i in range(T)]
    jos = [i + M if i + M < T else -1 for i in range(T)]
    gone = bytearray(T)
    v = got.split()
    if len(v) != 2 * T:
        return False
    for k in range(T):
        r, c = int(v[2 * k]) - 1, int(v[2 * k + 1]) - 1
        if not (0 <= r < N and 0 <= c < M):
            return False
        x = r * M + c
        if gone[x]:
            return False
        d = g[x]
        b = sus[x] if d == '^' else jos[x] if d == 'v' else dr[x] if d == '>' else st[x]
        if b != -1:
            return False
        if st[x] != -1: dr[st[x]] = dr[x]
        if dr[x] != -1: st[dr[x]] = st[x]
        if sus[x] != -1: jos[sus[x]] = jos[x]
        if jos[x] != -1: sus[jos[x]] = sus[x]
        gone[x] = 1
    return True
