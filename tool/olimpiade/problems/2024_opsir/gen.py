"""Tests for Opșir: 22."""


def build(r, m, al, kind):
    T = ''.join(r.choice(al) for _ in range(m))
    keep = sorted(r.sample(range(m), r.randint(max(1, m // 3), m)))
    U = [T[i] for i in keep]
    if kind == 'sub':
        S = ''.join(U)
    elif kind == 'sorted':
        S = ''.join(sorted(U)) if r.random() < 0.7 else ''.join(sorted(r.choice(al) for _ in range(len(U))))
    elif kind == 'ops':  # disjoint sorts on what is left: always DA
        i = 0
        while i < len(U):
            j = min(len(U), i + r.randint(1, 30))
            if r.random() < 0.7:
                U[i:j] = sorted(U[i:j])
            i = j
        S = ''.join(U)
        if r.random() < 0.4:  # break it a little: usually NU
            p = r.randrange(len(S)); S = S[:p] + r.choice(al) + S[p + 1:]
    else:
        S = ''.join(r.choice(al) for _ in range(len(U)))
    return S, T


def text(c, pairs):
    return f'{c}\n{len(pairs)}\n' + ''.join(f'{len(S)} {len(T)}\n{S}\n{T}\n' for S, T in pairs)


def pairs(r, k, total, al, kind):
    out = []
    for _ in range(k):
        out.append(build(r, max(1, total // k), al, kind))
    return out


def teste(r):
    t = [(1, '1\n3\n2 4\ncc\ncbbd\n3 2\naab\naa\n2 2\nac\nda\n')]
    for k, tot, al in [(100, 2000, 'abcdefghijklmnopqrstuvwxyz'), (1, 200000, 'abc'), (5, 100000, 'xyz'), (50, 50, 'a')]:
        t.append((1, text(1, [(''.join(r.choice(al) for _ in range(tot // k)), ''.join(r.choice(al) for _ in range(max(1, tot // k - 1)))) for _ in range(k)])))
    for k, tot, al in [(100, 100000, 'abcdefghij'), (1, 200000, 'abcdefghijklmnopqrstuvwxyz'), (20, 2000, 'ab')]:
        t.append((2, text(2, pairs(r, k, tot, al, 'sorted'))))
    t.append((3, '2\n1\n2 2\nzx\nzx\n'))
    for k, tot, al in [(100, 100000, 'abcdefghijklmnopqrstuvwxyz'), (1, 200000, 'ab'), (30, 3000, 'abc'), (2, 200000, 'abcdefghijklmnopqrstuvwxyz')]:
        t.append((3, text(2, pairs(r, k, tot, al, 'sub'))))
    t.append((4, '2\n2\n2 3\nab\nbca\n4 4\nbacc\ncbac\n'))
    for k, tot, al, kind in [(100, 100000, 'abcde', 'ops'), (1, 200000, 'abcdefghijklmnopqrstuvwxyz', 'ops'), (50, 5000, 'ab', 'ops'),
                             (100, 20000, 'abc', 'rand'), (10, 200000, 'abcdefghijklmnopqrstuvwxyz', 'ops'), (3, 150000, 'pq', 'ops'), (100, 100, 'abc', 'ops'), (20, 200000, 'abcdefgh', 'rand')]:
        t.append((4, text(2, pairs(r, k, tot, al, kind))))
    return t
