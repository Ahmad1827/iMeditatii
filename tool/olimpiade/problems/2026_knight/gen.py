"""Tests for Knight: 23. Deep trees (a long spine whose nodes all have 2 or 3 children) make
walking up the chain at every question too slow."""


def caterpillar(r, L, extra, root_kids=1):
    """spine 1 - 2 - ... - L, every spine node with `extra` more leaf children; the root with root_kids more"""
    par = [0, 0] + list(range(1, L))  # par[i] for i = 2..L
    for v in range(1, L + 1):
        k = root_kids if v == 1 else extra if v < L else 0
        for _ in range(k):
            par.append(v)
    return par


def rnd(r, n, w):
    return [0, 0] + [r.randint(max(1, i - w), i - 1) for i in range(2, n + 1)]


def text(C, par, qs=None):
    s = f'{C}\n{len(par) - 1}\n{" ".join(map(str, par[2:]))}\n'
    if qs is not None:
        s += f'{len(qs)}\n' + ''.join(f'{a} {b}\n' for a, b in qs)
    return s


def kids(par):
    ch = [[] for _ in par]
    for i in range(2, len(par)):
        ch[par[i]].append(i)
    return ch


def chain(par, a):
    out = [a]
    while out[-1] != 1:
        out.append(par[out[-1]])
    return out  # a, p(a), p(p(a)), ..., 1


def good_pairs(r, par, count, deep=False, root_b=False, starts=60):
    """pairs (a, b) that the knight can travel"""
    ch = kids(par)
    n = len(par) - 1
    nodes = sorted(range(2, n + 1), key=lambda v: -len(chain(par, v)) if deep else 0)[:max(starts, 1)] if deep else r.sample(range(1, n + 1), min(n, starts))
    out = []
    for a in nodes:
        anc = chain(par, a)
        if len(anc) < 3:
            continue
        for _ in range(count // len(nodes) + 1):
            hi = len(anc) - 2
            k = hi if root_b else (r.randint(max(1, hi - 5), hi) if deep and r.random() < 0.7 else r.randint(1, hi))
            q = anc[k + 1]
            opts = [v for v in ch[q] if v != anc[k]]
            if not opts or any(len(ch[x]) == 1 for x in anc[2:k + 1]):
                continue
            out.append((a, r.choice(opts)))
    r.shuffle(out)
    return out[:count]


def any_pairs(r, par, count):
    n = len(par) - 1
    out = []
    while len(out) < count:
        a, b = r.randint(1, n), r.randint(1, n)
        if a != b:
            out.append((a, b))
    return out


def teste(r):
    t = [(1, '1\n7\n1 1 3 3 3 4\n')]  # example 1
    t.append((1, '1\n1\n\n'))
    t.append((1, text(1, [0, 0, 1])))
    for n, w in [(10, 3), (100, 2), (1000, 1000), (5000, 1), (20000, 5)]:
        t.append((1, text(1, rnd(r, n, w))))
    t.append((1, text(1, caterpillar(r, 20000, 1))))
    t.append((1, text(1, caterpillar(r, 3000, 2, 4))))
    t.append((2, '2\n7\n1 1 3 3 3 4\n3\n7 2\n7 4\n6 2\n'))  # example 2
    p = rnd(r, 100, 3); t.append((2, text(2, p, good_pairs(r, p, 300) + any_pairs(r, p, 300))))
    p = caterpillar(r, 30000, 1, 2); t.append((3, text(2, p, good_pairs(r, p, 5000, deep=True) + any_pairs(r, p, 5000))))
    p = rnd(r, 40000, 4); t.append((3, text(2, p, good_pairs(r, p, 5000) + any_pairs(r, p, 5000))))
    t.append((4, '3\n7\n1 1 3 3 3 4\n3\n7 2\n7 4\n6 2\n'))  # example 3
    p = caterpillar(r, 40, 2, 3); t.append((4, text(3, p, good_pairs(r, p, 400) + any_pairs(r, p, 400))))
    p = caterpillar(r, 40000, 2, 1); t.append((5, text(3, p, good_pairs(r, p, 20000, deep=True))))
    p = rnd(r, 30000, 3); t.append((5, text(3, p, good_pairs(r, p, 3000))))
    p = caterpillar(r, 40000, 1, 5); t.append((6, text(3, p, good_pairs(r, p, 20000, deep=True, root_b=True))))
    p = caterpillar(r, 2000, 3, 3); q = good_pairs(r, p, 2000, root_b=True)
    q += [(a, b) for a, b in any_pairs(r, p, 4000) if p[b] == 1][:1000]
    t.append((6, text(3, p, q)))
    p = caterpillar(r, 40000, 2, 2); t.append((7, text(3, p, good_pairs(r, p, 15000, deep=True) + any_pairs(r, p, 5000))))
    p = rnd(r, 30000, 2); t.append((7, text(3, p, good_pairs(r, p, 4000) + any_pairs(r, p, 4000))))
    p = caterpillar(r, 5000, 1, 1)
    t.append((7, text(3, p, good_pairs(r, p, 3000) + any_pairs(r, p, 3000))))
    return t
