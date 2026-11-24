"""Tests for Macarie: 25. The positions are drawn from the real length of D."""


def ndiv_total(A):
    V = max(A)
    f = [0] * (V + 1)
    for a in A:
        f[a] += 1
    tot = 0
    for d in range(1, V + 1):
        tot += sum(f[d::d])
    return tot


def case(r, A, Q, cap=None):
    L = ndiv_total(A) if max(A) <= 10**6 else None
    hi = min(L, cap) if cap else L
    P = [r.randint(1, hi) for _ in range(Q - 2)] + [1, hi]
    return f'{len(A)} {len(P)}\n{" ".join(map(str, A))}\n{" ".join(map(str, P))}\n'


def primes(n):
    s = bytearray([1]) * (n + 1); s[0] = s[1] = 0
    for i in range(2, int(n ** 0.5) + 1):
        if s[i]:
            s[i * i::i] = bytearray(len(s[i * i::i]))
    return [i for i in range(n + 1) if s[i]]


P = primes(10**6)


def teste(r):
    t = [(1, '4 5\n32 42 49 21\n2 5 9 7 17\n'), (1, '5 4\n24 56 8 490 28\n35 25 28 38\n')]
    for N in [1, 1000, 500, 1000]:
        t.append((1, case(r, [r.randint(1, 1000) for _ in range(N)], 1000, 1000)))
    t.append((1, case(r, [720] * 1000, 1000, 1000)))
    for N in [1000000, 300000, 5, 200000]:
        t.append((2, case(r, [r.choice(P) for _ in range(N)], 100000)))
    for N in [10000, 10000, 7000, 10000, 3000]:
        t.append((3, case(r, [r.randint(1, 10**6) for _ in range(N)], 100000, 2 * 10**6)))
    for N in [300000, 500000, 200000]:
        t.append((4, case(r, [r.randint(1, 10**6) for _ in range(N)], 100000, 2 * 10**6)))
    for N, hi in [(300000, 10**6), (500000, 10**6), (100000, 1000), (300000, 720720), (1000000, 10**6)]:
        A = [r.randint(1, hi) for _ in range(N)]
        if hi == 720720:
            A = [720720 // r.choice([1, 2, 3, 4, 5, 6, 7, 8, 10, 12]) for _ in range(N)]
        t.append((5, case(r, A, 100000)))
    return t
