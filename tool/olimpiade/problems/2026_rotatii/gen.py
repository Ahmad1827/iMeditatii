"""Tests for Rotații: 25 (7 + 7 + 2 + 3 + 2 + 4)."""


def walk(tr, rots):
    x = y = 0
    for c, r in zip(tr, rots):
        x += (c == 'E') - (c == 'V')
        y += (c == 'N') - (c == 'S')
        x, y = {0: (x, y), 90: (y, -x), 180: (-x, -y), 270: (-y, x)}[r]
    return x, y


def trs(r, n, bias=None):
    return ''.join(bias if bias and r.random() < 0.7 else r.choice('NSEV') for _ in range(n))


def target(r, n, kind):
    """a point reachable in n steps (|a| + |b| <= n, same parity)"""
    if kind == 'far':
        d = min(n, 100000) if (n - min(n, 100000)) % 2 == 0 else min(n, 100000) - 1
    elif kind == 'home':
        d = n % 2
    else:
        d = r.randrange(n % 2, min(n, 100000) + 1, 2)
    a = r.randint(0, d)
    return r.choice([1, -1]) * a, r.choice([1, -1]) * (d - a)


def c1(r, n, zero=False, bias=None):
    tr = trs(r, n, bias)
    rots = [0] * n if zero else [r.choice([0, 90, 180, 270]) for _ in range(n)]
    return f'1\n{n}\n{tr}\n{" ".join(map(str, rots))}\n'


def c3(r, n, kind, bias=None):
    tr = trs(r, n, bias)
    a, b = target(r, n, kind)
    return f'3\n{n}\n{tr}\n{a} {b}\n'


def teste(r):
    t = []
    t.append((1, '1\n3\nNNE\n0 0 0\n'))
    for n, b in [(1, None), (10, None), (1000, 'N'), (100000, 'E'), (100000, None), (99999, 'V')]:
        t.append((1, c1(r, n, True, b)))
    t.append((2, '1\n4\nNNSV\n0 270 90 90\n'))  # example 1
    for n in [1, 5, 100, 5000, 100000, 100000]:
        t.append((2, c1(r, n)))
    t.append((3, '2 5\n4\nNNSV\n2 2\n4\nNNSV\n-2 2\n6\nNNNNEE\n2 4\n5\nSSSSS\n100 100\n4\nNNSV\n-2 1\n'))  # example 2
    sc = []
    for _ in range(10):
        n = r.choice([1, 2, 3, 50, 1000, 100000])
        tr = trs(r, n)
        if r.random() < 0.5:
            a, b = target(r, n, r.choice(['far', 'home', 'any']))
        else:
            a, b = r.randint(-100000, 100000), r.randint(-100000, 100000)
            if r.random() < 0.5:
                a, b = r.choice([(n + 1, 0), (0, -(n - 1)), (1, n - 2)]) if n > 2 else (n + 2, 0)
        sc.append(f'{n}\n{tr}\n{a} {b}\n')
    t.append((3, f'2 {len(sc)}\n' + ''.join(sc)))
    t.append((4, '3\n4\nNNSV\n2 2\n'))  # example 3
    t.append((4, c3(r, 100, 'far')))
    t.append((4, c3(r, 99, 'home', 'N')))
    t.append((5, c3(r, 1000, 'far', 'E')))
    t.append((5, c3(r, 777, 'any')))
    t.append((6, c3(r, 100000, 'far')))
    t.append((6, c3(r, 100000, 'home', 'S')))
    t.append((6, c3(r, 99999, 'any')))
    t.append((6, c3(r, 54321, 'far', 'V')))
    return t
