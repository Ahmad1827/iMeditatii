"""Checks every solution in sol/ against a brute force in Python, on random and edge tests.
Usage: python3 tool/bac/sub3/check.py   (compiles sol/*.cpp with g++ into a temp folder)"""
import itertools, os, random, subprocess, sys, tempfile
from math import gcd
HERE = os.path.dirname(os.path.abspath(__file__))
TMP = tempfile.mkdtemp()
R = random.Random(2027)

def build(name):
    exe = os.path.join(TMP, name)
    subprocess.run(['g++', '-O2', '-o', exe, os.path.join(HERE, 'sol', name + '.cpp')], check=True)
    return exe

def run(exe, stdin='', bac=None):
    d = tempfile.mkdtemp(dir=TMP)
    if bac is not None:
        open(os.path.join(d, 'bac.txt'), 'w').write(bac)
    return subprocess.run([exe], input=stdin, capture_output=True, text=True, cwd=d, timeout=20).stdout.split()

def batch(exe, inputs, brute):
    out = run(exe, '\n'.join(inputs) + '\n')
    want = [str(brute(i)) for i in inputs]
    for i, o, w in zip(inputs, out, want):
        assert o == w, (exe, i, o, w)
    assert len(out) == len(want)

def primes(n):
    s, d = set(), 2
    while d * d <= n:
        while n % d == 0: s.add(d); n //= d
        d += 1
    if n > 1: s.add(n)
    return s

def ok(name, k): print(f'{name}: {k} teste OK')

# ---------------- Testul 1
def b11(s):
    n = int(s); p = primes(n); r = 1
    for q in p: r *= q
    m = n + 1
    if p == {n}: return n * n  # n prime: k*n with 1<k<n has another prime factor, so n*n
    if n > 3000:  # only multiples of rad(n) can work (same idea, independent code)
        m = (n // r + 1) * r
        while primes(m) != p: m += r
        return m
    while primes(m) != p: m += 1
    return m
ins = [str(x) for x in [2, 7, 12, 36, 30, 64, 999983, 1000000, 999999, 510510, 97, 2 * 999983]] + [str(R.randint(2, 3000)) for _ in range(800)]
# big prime: the answer is p*p (all smaller multiples of p have another factor)
batch(build('t1_1'), ins, b11); ok('III.1 T1', len(ins))

def flood_rects(m, n):
    a = [[0] * n for _ in range(m)]; rects = []
    for _ in range(R.randint(0, 8)):
        i1, j1 = R.randrange(m), R.randrange(n); i2, j2 = R.randint(i1, min(m - 1, i1 + 4)), R.randint(j1, min(n - 1, j1 + 4))
        if all(a[x][y] == 0 for x in range(max(0, i1 - 1), min(m, i2 + 2)) for y in range(max(0, j1 - 1), min(n, j2 + 2))):
            for x in range(i1, i2 + 1):
                for y in range(j1, j2 + 1): a[x][y] = 1
            rects.append((i1 + 1, j1 + 1, i2 + 1, j2 + 1))
    return a, rects
e = build('t1_2'); k = 0
for _ in range(600):
    m, n = R.randint(2, 12), R.randint(2, 12)
    a, rects = flood_rects(m, n)
    rects.sort(key=lambda r: (r[0], r[1]))
    rects.sort(key=lambda r: -(r[2] - r[0] + 1) * (r[3] - r[1] + 1))
    want = ' '.join(' '.join(map(str, r)) for r in rects) if rects else 'nu exista'
    got = ' '.join(run(e, f'{m} {n}\n' + '\n'.join(' '.join(map(str, l)) for l in a)))
    assert got == want, (a, got, want); k += 1
ok('III.2 T1', k)

e = build('t1_3'); k = 0
for t in range(300):
    v = [R.choice([R.randint(0, 12), R.randint(0, 10**9)]) for _ in range(R.randint(1, 40))]
    if t == 0: v = [0, 0, 0]
    if t == 1: v = [10**9] * 7
    want = max(h for h in range(len(v) + 1) if sum(x >= h for x in v) >= h)
    assert run(e, bac=' '.join(map(str, v))) == [str(want)], v; k += 1
ok('III.3 T1', k)

# ---------------- Testul 2
def b21(s):
    d = s
    return len({p for p in itertools.permutations(d) if p[0] != '0'})
ins = ['1', '10', '1020', '112', '1000000000', '1234567890', '987654321', '1000000', '1122334455', '100200300'] + [str(R.randint(1, 10**R.randint(1, 8))) for _ in range(300)]
ins = [x for x in ins if len(x) <= 10]
def b21f(s):
    from math import factorial
    from collections import Counter
    c = Counter(s); t = factorial(len(s))
    for v in c.values(): t //= factorial(v)
    if c['0']:
        c['0'] -= 1; z = factorial(len(s) - 1)
        for v in c.values(): z //= factorial(v)
        t -= z
    return t
for x in ins[:60]:
    if len(x) <= 8: assert b21(x) == b21f(x), x   # the formula agrees with plain enumeration
batch(build('t2_1'), ins, b21f); ok('III.1 T2', len(ins))

e = build('t2_2'); k = 0
for _ in range(500):
    base = [''.join(R.choice('ab') for _ in range(R.randint(1, 3))) for _ in range(R.randint(1, 6))]
    words = []
    while sum(len(w) + 1 for w in words) < R.randint(10, 250):
        words.append(R.choice(base) if R.random() < .5 else R.choice(base) + R.choice(base))
    while sum(len(w) + 1 for w in words) - 1 > 255: words.pop()
    if not words: continue
    out, seen = [], set()
    for w in words:
        if w in seen: continue
        seen.add(w)
        if any(w[:i] in words and w[i:] in words for i in range(1, len(w))): out.append(w)
    want = out if out else ['nu', 'exista']
    assert run(e, ' '.join(words) + '\n') == want, words; k += 1
ok('III.2 T2', k)

e = build('t2_3'); k = 0
for t in range(300):
    kk = R.randint(2, 1000) if t % 2 else R.randint(2, 6)
    v = [R.randint(1, 10**9) for _ in range(R.randint(1, 60))]
    want = sum((v[i] + v[j]) % kk == 0 for i in range(len(v)) for j in range(i + 1, len(v)))
    assert run(e, bac=f'{kk}\n' + ' '.join(map(str, v))) == [str(want)]; k += 1
# answer above 2^31: 10^5 numbers all divisible by k
v = [6] * 100000
assert run(e, bac='3\n' + ' '.join(map(str, v))) == [str(100000 * 99999 // 2)]
ok('III.3 T2', k + 1)

# ---------------- Testul 3
def b31(s):
    x = int(s); seen = []
    while x not in seen:
        seen.append(x); x = sum(int(c) ** 2 for c in str(x))
    return len(seen)
ins = ['1', '4', '7', '19', '89', '145', '999999999', '1000000000', '10', '100'] + [str(R.randint(1, 10**9)) for _ in range(400)] + [str(R.randint(1, 1500)) for _ in range(400)]
batch(build('t3_1'), ins, b31); ok('III.1 T3', len(ins))

e = build('t3_2'); k = 0
for t in range(400):
    m, n = (20, 20) if t < 2 else (R.randint(2, 20), R.randint(2, 20))
    cells = [(i, j) for i in range(1, m + 1) for j in range(1, n + 1) if (i, j) != (1, 1)]
    bl = [] if t == 0 else R.sample(cells, R.randint(0, min(len(cells), 30)))
    a = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            a[i][j] = 0 if (i, j) in bl else (1 if (i, j) == (1, 1) else a[i - 1][j] + a[i][j - 1])
    want = [str(a[i][j]) for i in range(1, m + 1) for j in range(1, n + 1)]
    got = run(e, f'{m} {n} {len(bl)}\n' + '\n'.join(f'{x} {y}' for x, y in bl))
    assert got == want; k += 1
ok('III.2 T3', k)

def b33(d):
    best = None
    for mask in range(1, 1 << len(d)):
        s = [d[i] for i in range(len(d)) if mask >> i & 1]
        if sum(s) % 3: continue
        v = int(''.join(map(str, sorted(s, reverse=True))))
        best = v if best is None else max(best, v)
    return 'nu exista' if best is None else str(best)
e = build('t3_3'); k = 0
for t in range(500):
    d = [R.choice(R.choice(['0123456789', '12', '58', '147', '0', '25'])) for _ in range(R.randint(1, 11))]
    d = list(map(int, d))
    assert ' '.join(run(e, bac=' '.join(map(str, d)))) == b33(d), d; k += 1
ok('III.3 T3', k)

# ---------------- Testul 4
def b41(s):
    for k in range(len(s) + 1):
        t = s + s[:k][::-1]
        if t == t[::-1]: return int(t)
ins = ['7', '10', '1232', '123', '12321', '1000000000', '123456789', '999999999', '1221', '11211'] + [str(R.randint(1, 10**9)) for _ in range(400)] + [''.join(R.choice('12') for _ in range(R.randint(1, 9))) for _ in range(400)]
batch(build('t4_1'), ins, b41); ok('III.1 T4', len(ins))

e = build('t4_2'); k = 0
for _ in range(500):
    s = ''.join(R.choice(R.choice(['abc', 'ab', 'abcdefghijklmnopqrstuvwxyz', 'zyx'])) for _ in range(R.randint(2, 12)))
    kk = R.randint(1, len(s) - 1)
    want = min(''.join(c) for c in itertools.combinations(s, len(s) - kk))
    assert run(e, f'{s} {kk}\n') == [want], (s, kk); k += 1
ok('III.2 T4', k)

e = build('t4_3'); k = 0
for t in range(400):
    v = [R.randint(1, R.choice([3, 1000])) for _ in range(R.randint(1, 50))]
    S = R.randint(1, sum(v) + 5)
    L = [j - i for i in range(len(v)) for j in range(i + 1, len(v) + 1) if sum(v[i:j]) >= S]
    assert run(e, bac=f'{S}\n' + ' '.join(map(str, v))) == [str(min(L) if L else 0)], (S, v); k += 1
ok('III.3 T4', k)

# ---------------- Testul 5
def b51(s):
    a, b, x, y = map(int, s.split())
    if b - a > 3000: # formula with exact Python ints, checked by brute on the small ones
        l = x * y // gcd(x, y); f = lambda d: b // d - (a - 1) // d
        return f(x) + f(y) - 2 * f(l)
    return sum((v % x == 0) != (v % y == 0) for v in range(a, b + 1))
ins = []
for t in range(600):
    a = R.randint(1, 2000); b = R.randint(a, a + 2000)
    ins.append(f'{a} {b} {R.randint(1, 60)} {R.randint(1, 60)}')
ins += ['1 1000000000 999999937 999999929', '1 1000000000 1 1', '1 1000000000 1 2', '999999999 1000000000 1000000000 999999999', '1 20 4 6', '1 1000000000 100000 300000']
batch(build('t5_1'), ins, b51); ok('III.1 T5', len(ins))

def b52(a, n, k):
    w = set()
    for i in range(n):
        for j in range(n):
            for di, dj in ((0, 1), (1, 0), (1, 1), (1, -1)):
                c = [a[i + t * di][j + t * dj] for t in range(k) if 0 <= i + t * di < n and 0 <= j + t * dj < n]
                if len(c) == k and len(set(c)) == 1 and c[0]: w.add(c[0])
    return {frozenset(): ['niciunul'], frozenset({1}): ['1'], frozenset({2}): ['2'], frozenset({1, 2}): ['ambii']}[frozenset(w)]
e = build('t5_2'); k = 0
for _ in range(600):
    n = R.randint(5, 9); kk = R.randint(3, n)
    p = R.random()
    a = [[R.choice([0, 1, 2]) if R.random() < p else 0 for _ in range(n)] for _ in range(n)]
    got = run(e, f'{n} {kk}\n' + '\n'.join(' '.join(map(str, l)) for l in a))
    assert got == b52(a, n, kk), (a, kk); k += 1
ok('III.2 T5', k)

e = build('t5_3'); k = 0
for t in range(300):
    M = R.randint(1, 10); v = [R.randint(max(1, M - 2), min(10, M + 2)) for _ in range(R.randint(1, 60))]
    want = sum(sum(v[i:j]) == M * (j - i) for i in range(len(v)) for j in range(i + 1, len(v) + 1))
    assert run(e, bac=f'{M}\n' + ' '.join(map(str, v))) == [str(want)]; k += 1
for M, x in ((10, 10), (1, 1), (10, 1), (1, 10)):
    v = [x] * 100000; want = 100000 * 100001 // 2 if M == x else 0
    assert run(e, bac=f'{M}\n' + ' '.join(map(str, v))) == [str(want)]
ok('III.3 T5', k + 4)
def lines(exe, stdin='', bac=None):  # raw stdout lines, trailing spaces kept (for justified text)
    d = tempfile.mkdtemp(dir=TMP)
    if bac is not None: open(os.path.join(d, 'bac.txt'), 'w').write(bac)
    return subprocess.run([exe], input=stdin, capture_output=True, text=True, cwd=d, timeout=20).stdout

# ---------------- Testul 6
def fact(n):
    f, d = {}, 2
    while d * d <= n:
        while n % d == 0: f[d] = f.get(d, 0) + 1; n //= d
        d += 1
    if n > 1: f[n] = f.get(n, 0) + 1
    return f
def b61(s):
    n = int(s)
    for e in range(31, 0, -1):  # largest e with an integer e-th root
        r = round(n ** (1 / e))
        for c in (r - 1, r, r + 1):
            if c >= 2 and c ** e == n: return f'{c} {e}'
ins = ['2', '64', '72', '36', '1000000000', '216000', '536870912', '999950884', '4', '3', '1000000'] + [str(R.randint(2, 10**9)) for _ in range(300)] + [str(R.randint(2, 40) ** R.randint(2, 6)) for _ in range(300)]
ins = [x for x in ins if 2 <= int(x) <= 10**9]
out = run(build('t6_1'), '\n'.join(ins) + '\n')
assert [' '.join(out[2 * i:2 * i + 2]) for i in range(len(ins))] == [b61(x) for x in ins]
ok('III.1 T6', len(ins))

e = build('t6_2'); k = 0
for _ in range(500):
    m, n = R.randint(2, 9), R.randint(2, 9); v = R.choice([2, 3, 5])
    a = [[R.randrange(v) for _ in range(n)] for _ in range(m)]
    for _ in range(R.randint(0, 2)):  # plant a square
        L = R.randint(2, min(m, n)); i, j = R.randint(0, m - L), R.randint(0, n - L); c = R.randrange(v)
        for x in range(i, i + L):
            for y in range(j, j + L): a[x][y] = c
    best = (0,)
    for i in range(m):
        for j in range(n):
            for L in range(1, min(m - i, n - j) + 1):
                if len({a[x][y] for x in range(i, i + L) for y in range(j, j + L)}) == 1 and L > best[0]: best = (L, i + 1, j + 1)
    got = run(e, f'{m} {n}\n' + '\n'.join(' '.join(map(str, l)) for l in a))
    assert got == list(map(str, best)), (a, got, best); k += 1
ok('III.2 T6', k)

e = build('t6_3'); k = 0
for t in range(400):
    v = [R.randint(1, R.choice([3, 10, 10**9])) for _ in range(R.randint(1, 50))]
    if t == 0: v = [5, 4, 3, 3, 1]
    if t == 1: v = [7]
    d = [v[j] - v[i] for i in range(len(v)) for j in range(i + 1, len(v))]
    b = max(d, default=0)
    want = ['fara', 'profit'] if b <= 0 else [str(b), str(d.count(b))]
    assert run(e, bac=' '.join(map(str, v))) == want, v; k += 1
v = [1, 2] * 300000  # 3*10^5 * (3*10^5+1)/2 pairs with profit 1
assert run(e, bac=' '.join(map(str, v))) == ['1', str(300000 * 300001 // 2)]
ok('III.3 T6', k + 1)

# ---------------- Testul 7
PAL = sorted(int(str(h) + str(h)[::-1][c:]) for h in range(1, 100000) for c in (0, 1))
from bisect import bisect_left, bisect_right
def b71(s):
    a, b = map(int, s.split())
    if b - a <= 3000: return sum(str(x) == str(x)[::-1] for x in range(a, b + 1))
    return bisect_right(PAL, b) - bisect_left(PAL, a)
assert sum(str(x) == str(x)[::-1] for x in range(1, 200000)) == b71('1 199999')  # the list agrees with plain checking
ins = ['1 150', '1 1000000000', '1000000000 1000000000', '999999999 1000000000', '1 9', '10 10', '11 11', '100 999'] + [f'{a} {a + R.randint(0, 3000)}' for a in (R.randint(1, 10**9 - 3000) for _ in range(150))] + [f'{a} {R.randint(a, 10**9)}' for a in (R.randint(1, 10**9) for _ in range(150))]
batch(build('t7_1'), ins, b71); ok('III.1 T7', len(ins))

def rot(x, y): return len(x) == len(y) and any(x[i:] + x[:i] == y for i in range(len(x)))
e = build('t7_2'); k = 0
for _ in range(500):
    base = [''.join(R.choice('ab' if R.random() < .5 else 'abc') for _ in range(R.randint(1, 5))) for _ in range(R.randint(1, 5))]
    words = []
    while sum(len(w) + 1 for w in words) < R.randint(5, 250):
        w = R.choice(base); i = R.randrange(len(w)); words.append(w[i:] + w[:i] if R.random() < .7 else w[::-1])
    while sum(len(w) + 1 for w in words) - 1 > 255: words.pop()
    if not words: continue
    want = max(sum(rot(x, y) for y in words) for x in words)
    assert run(e, ' '.join(words) + '\n') == [str(want)], words; k += 1
ok('III.2 T7', k)

e = build('t7_3'); k = 0
for t in range(400):
    hi = R.choice([10, 1000, 10**9])
    a = sorted(R.randint(1, hi) for _ in range(R.randint(1, 40))); b = sorted((R.randint(1, hi) for _ in range(R.randint(1, 40))), reverse=True)
    S = R.randint(1, min(10**9, 2 * hi))
    want = sum(x + y <= S for x in a for y in b)
    got = run(e, bac=f'{len(a)} {len(b)} {S}\n' + ' '.join(map(str, a)) + '\n' + ' '.join(map(str, b)))
    assert got == [str(want)], (a, b, S); k += 1
a = [1] * 100000
assert run(e, bac=f'100000 100000 1000000000\n' + ' '.join(map(str, a)) + '\n' + ' '.join(map(str, a))) == [str(10**10)]
ok('III.3 T7', k + 1)

# ---------------- Testul 8
def b81(s):
    a, b = map(int, s.split()); seen = {}; r = a % b; i = 0
    while r and r not in seen:  # long division: remainders until 0 or a repeat
        seen[r] = i; r = r * 10 % b; i += 1
    return f'{i} 0' if r == 0 else f'{seen[r]} {i - seen[r]}'
ins = ['1 6', '1 7', '3 28', '1 4', '1 3', '999999 1000000', '1 999983', '1 2', '7 14', '6 7'] + [f'{a} {b}' for b in (R.randint(2, 10**R.randint(1, 6)) for _ in range(500)) for a in [R.randint(1, b - 1)]]
out = run(build('t8_1'), '\n'.join(ins) + '\n')
assert [' '.join(out[2 * i:2 * i + 2]) for i in range(len(ins))] == [b81(x) for x in ins]
ok('III.1 T8', len(ins))

e = build('t8_2'); k = 0
for t in range(500):
    s = ''.join(R.choice(R.choice(['ab', 'abc', 'a', 'abcdefghijklmnopqrstuvwxyz'])) for _ in range(R.randint(1, 30 if t else 100)))
    best = ''
    for i in range(len(s)):
        for j in range(i + 1, len(s) + 1):
            if s[i:j] == s[i:j][::-1] and j - i > len(best): best = s[i:j]
    assert run(e, s + '\n') == [best], s; k += 1
ok('III.2 T8', k)

def b83(v):
    best = 0
    for i in range(len(v)):
        for j in range(i + 2, len(v)):
            w = v[i:j + 1]
            for p in range(1, len(w) - 1):
                if all(w[t] < w[t + 1] for t in range(p)) and all(w[t] > w[t + 1] for t in range(p, len(w) - 1)):
                    best = max(best, len(w))
    return best
e = build('t8_3'); k = 0
for t in range(500):
    v = [R.randint(1, R.choice([3, 5, 10**9])) for _ in range(R.randint(1, 30))]
    assert run(e, bac=' '.join(map(str, v))) == [str(b83(v))], v; k += 1
ok('III.3 T8', k)

# ---------------- Testul 9
STR = ''.join(str(i) for i in range(1, 200000))
def b91(s):
    k = int(s)
    if k <= len(STR): return STR[k - 1]
    L, c, st = 1, 9, 1  # independent: binary search on the count of digits of 1..x
    def digits(x):
        t, l, p = 0, 1, 1
        while p <= x: t += (min(x, 10 * p - 1) - p + 1) * l; l += 1; p *= 10
        return t
    lo, hi = 1, 10**9
    while lo < hi:
        mid = (lo + hi) // 2
        if digits(mid) >= k: hi = mid
        else: lo = mid + 1
    return str(lo)[k - digits(lo - 1) - 1]
ins = ['1', '9', '10', '11', '15', '189', '190', '191', '1000000000', '999999999'] + [str(R.randint(1, 10**6)) for _ in range(400)] + [str(R.randint(1, 10**9)) for _ in range(300)]
batch(build('t9_1'), ins, b91); ok('III.1 T9', len(ins))

e = build('t9_2'); k = 0
for m in range(2, 21):
    for n in range(2, 21):
        cells = sorted(((i, j) for i in range(m) for j in range(n)), key=lambda c: (c[0] + c[1], -c[0] if (c[0] + c[1]) % 2 == 0 else c[0]))
        a = [[0] * n for _ in range(m)]
        for v, (i, j) in enumerate(cells): a[i][j] = v + 1
        assert run(e, f'{m} {n}\n') == [str(x) for l in a for x in l], (m, n); k += 1
ok('III.2 T9', k)

def b93(v):
    ok_ = {0}
    for x in v: ok_ |= {s + x for s in ok_}
    s = 1
    while s in ok_: s += 1
    return s
e = build('t9_3'); k = 0
for t in range(400):
    v = [R.randint(1, R.choice([3, 10, 40, 1000])) for _ in range(R.randint(1, 14))]
    assert run(e, bac=' '.join(map(str, v))) == [str(b93(v))], v; k += 1
assert run(e, bac=' '.join(['1000'] * 10**6)) == ['1']
assert run(e, bac=' '.join(['1'] * 1000 + ['1000'] * 999000)) == [str(1000 + 999000 * 1000 + 1)]
ok('III.3 T9', k + 2)

# ---------------- Testul 10
def b101(s):
    d = list(s); best = int(s)
    for i in range(len(d)):
        for j in range(i + 1, len(d)):
            t = d[:]; t[i], t[j] = t[j], t[i]
            if t[0] != '0': best = max(best, int(''.join(t)))
    return best
ins = ['2736', '9973', '1993', '1000000000', '7', '10', '98368', '1099', '120', '999999999'] + [str(R.randint(1, 10**9)) for _ in range(400)] + [''.join(R.choice('109') for _ in range(R.randint(1, 9))).lstrip('0') or '1' for _ in range(300)]
batch(build('t10_1'), ins, b101); ok('III.1 T10', len(ins))

def b102(words, k):
    rows, cur = [], []
    for w in words:
        if cur and len(' '.join(cur + [w])) > k: rows.append(cur); cur = []
        cur.append(w)
    rows.append(cur); out = []
    for r, row in enumerate(rows):
        if r == len(rows) - 1 or len(row) == 1: out.append(' '.join(row)); continue
        g = len(row) - 1; extra = k - len(' '.join(row)); line = ''
        for t, w in enumerate(row):
            line += w
            if t < g: line += ' ' * (1 + extra // g + (t < extra % g))
        assert len(line) == k
        out.append(line)
    return ''.join(l + '\n' for l in out)
e = build('t10_2'); k = 0
for _ in range(500):
    words = []
    while sum(len(w) + 1 for w in words) < R.randint(1, 255):
        words.append(''.join(R.choice('abcxyz') for _ in range(R.randint(1, R.choice([3, 12])))))
    while sum(len(w) + 1 for w in words) - 1 > 255: words.pop()
    if not words: continue
    kk = R.randint(max(map(len, words)), max(map(len, words)) + R.choice([0, 5, 20, 80]))
    assert lines(e, ' '.join(words) + f'\n{kk}\n') == b102(words, kk), (words, kk); k += 1
ok('III.2 T10', k)

def b103(d):
    best = 0
    for i in range(len(d)):
        for j in range(i, len(d)):
            if sum(d[i:j + 1]) % 3 == 0 and (d[i] != 0 or i == j): best = max(best, j - i + 1)
    return [str(best)] if best else ['nu', 'exista']
e = build('t10_3'); k = 0
for t in range(500):
    d = [int(R.choice(R.choice(['0123456789', '12', '0124578', '1', '01', '47']))) for _ in range(R.randint(1, 30))]
    assert run(e, bac=' '.join(map(str, d))) == b103(d), d; k += 1
ok('III.3 T10', k)
print('toate soluțiile sunt corecte')
