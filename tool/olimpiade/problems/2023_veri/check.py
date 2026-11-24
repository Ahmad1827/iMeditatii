"""Veri: for c = 1 one number; for c = 2 any three walks with the smallest value."""


def walks(text):
    t = text.split()
    out, k = [], 0
    for _ in range(3):
        L = int(t[k]); k += 1
        out.append(list(map(int, t[k:k + L + 1]))); k += L + 1
    if k != len(t):
        raise ValueError
    return out


def ok(inp, exp, got):
    t = list(map(int, inp.split()))
    c, n, m, S, A, B = t[:6]
    if c == 1:
        return got.split() == exp.split()
    E = set((t[6 + 2 * i], t[7 + 2 * i]) for i in range(m))
    try:
        p1, p2, p3 = walks(got)
        e1, e2, e3 = walks(exp)
    except (ValueError, IndexError):
        return False
    for p in (p1, p2, p3):
        if any((p[i], p[i + 1]) not in E for i in range(len(p) - 1)):
            return False
    Z = p1[-1]
    if p1[0] != S or len(p1) < 2 or len(set(p1[:-1])) != len(p1) - 1 or Z not in p1[:-1]:
        return False  # the first node met twice must be the last one
    if p2[0] != Z or p2[-1] != A or p3[0] != Z or p3[-1] != B:
        return False
    val = lambda a, b, c: len(a) - 1 + max(len(b) - 1, len(c) - 1)
    return val(p1, p2, p3) == val(e1, e2, e3)
