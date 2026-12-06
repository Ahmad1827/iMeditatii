"""Unelte de verificare prin forță brută pentru ghidul LFA · Testul 2 (fără pachete).

Gramatici: un text ca 'S -> aSb | e\\nA -> ...'; neterminalele sunt majuscule, eventual cu indice
(A1, X_a, S'), e = cuvântul vid. Prima regulă dă simbolul de start.
APD-uri (notația Lewis & Papadimitriou): tranziții (p, u, beta, q, gamma), u citit,
beta scos (vârful e primul caracter), gamma pus; acceptă cu stare finală ȘI stivă goală.
"""
import itertools
import re
from functools import lru_cache

SYM = re.compile(r"[A-Z](?:_[a-z]|[0-9]+)?'*|[^\sA-Z]")


def toks(s):
    return [t for t in SYM.findall(s) if t != 'e']


def gram(text):
    rules, start = {}, None
    for line in text.strip().split('\n'):
        left, right = line.split('->')
        left = left.strip()
        start = start or left
        rules.setdefault(left, []).extend(tuple(toks(alt)) for alt in right.split('|'))
    return rules, start


def words(alpha, n):
    for k in range(n + 1):
        for t in itertools.product(alpha, repeat=k):
            yield ''.join(t)


def lang(text, n, start=None):
    """Cuvintele de lungime <= n generate (punct fix)."""
    rules, s0 = gram(text)
    L = {A: set() for A in rules}
    changed = True
    while changed:
        changed = False
        for A, alts in rules.items():
            for rhs in alts:
                part = {''}
                for x in rhs:
                    opts = L[x] if x in rules else {x}
                    part = {p + o for p in part for o in opts if len(p) + len(o) <= n}
                    if not part:
                        break
                new = part - L[A]
                if new:
                    L[A] |= new
                    changed = True
    return L[start or s0]


def trees(text, w, cap=50):
    """Numărul de arbori de derivare ai lui w (până la cap). Gramatica nu are cicluri A =>+ A."""
    rules, start = gram(text)

    @lru_cache(None)
    def cnt(A, i, j, depth):
        if depth > 3 * len(w) + 8:
            return 0
        return min(cap, sum(cover(rhs, 0, i, j, depth) for rhs in rules[A]))

    @lru_cache(None)
    def cover(rhs, k, i, j, depth):
        if k == len(rhs):
            return 1 if i == j else 0
        x = rhs[k]
        tot = 0
        if x not in rules:
            if i < j and w[i] == x:
                tot = cover(rhs, k + 1, i + 1, j, depth)
            return tot
        for m in range(i, j + 1):
            c = cnt(x, i, m, depth + 1)
            if c:
                tot += c * cover(rhs, k + 1, m, j, depth)
        return min(tot, cap)

    return cnt(start, 0, len(w), 0)


def pda(trans, start, finals, w, maxstack=None):
    """Acceptă APD-ul cuvântul w? BFS pe configurații (stare, poziție, stivă)."""
    maxstack = maxstack or 2 * len(w) + 6
    seen = set()
    todo = [(start, 0, '')]
    while todo:
        c = todo.pop()
        if c in seen:
            continue
        seen.add(c)
        q, i, st = c
        if i == len(w) and st == '' and q in finals:
            return True
        for (p, u, b, r, g) in trans:
            if p != q or not w.startswith(u, i) or not st.startswith(b):
                continue
            ns = g + st[len(b):]
            if len(ns) <= maxstack:
                todo.append((r, i + len(u), ns))
    return False


def parse_pda(text):
    """Linii 'p, u, beta -> q, gamma'; 'start s'; 'final f g'. e = vid."""
    trans, start, finals = [], None, set()
    for line in text.strip().split('\n'):
        line = line.strip()
        if line.startswith('start'):
            start = line.split()[1]
        elif line.startswith('final'):
            finals = set(line.split()[1:])
        else:
            a, b = line.split('->')
            p, u, be = [x.strip() for x in a.split(',')]
            q, g = [x.strip() for x in b.split(',')]
            z = lambda s: '' if s == 'e' else s
            trans.append((p, z(u), z(be), q, z(g)))
    return trans, start, finals


def pda_lang(text, alpha, n):
    t, s, f = parse_pda(text)
    return {w for w in words(alpha, n) if pda(t, s, f, w)}


def gic_to_apd(text):
    """Construcția din curs: 2 stări, q0 pune S, q1 expandează și potrivește. Stiva: un caracter pe simbol."""
    rules, start = gram(text)
    code = {}
    for A in rules:
        code[A] = A if len(A) == 1 else chr(0x100 + len(code))
    enc = lambda rhs: ''.join(code.get(x, x) for x in rhs)
    trans = [('q0', '', '', 'q1', code[start])]
    terms = set()
    for A, alts in rules.items():
        for rhs in alts:
            trans.append(('q1', '', code[A], 'q1', enc(rhs)))
            terms |= {x for x in rhs if x not in rules}
    for a in terms:
        trans.append(('q1', a, a, 'q1', ''))
    return trans, 'q0', {'q1'}


def is_cnf(text):
    rules, start = gram(text)
    for A, alts in rules.items():
        for r in alts:
            if len(r) == 1 and r[0] not in rules:
                continue
            if len(r) == 2 and all(x in rules for x in r):
                continue
            return False
    return True


def cyk(text, w):
    rules, start = gram(text)
    n = len(w)
    X = {}
    for i in range(n):
        X[i, i] = {A for A, alts in rules.items() if (w[i],) in alts}
    for ln in range(2, n + 1):
        for i in range(n - ln + 1):
            j = i + ln - 1
            X[i, j] = set()
            for k in range(i, j):
                for A, alts in rules.items():
                    for r in alts:
                        if len(r) == 2 and r[0] in X[i, k] and r[1] in X[k + 1, j]:
                            X[i, j].add(A)
    return X


def productive(text):
    rules, _ = gram(text)
    marked, order = set(), []
    changed = True
    while changed:
        changed = False
        for A, alts in rules.items():
            if A not in marked and any(all(x in marked or x not in rules for x in r) for r in alts):
                marked.add(A)
                order.append(A)
                changed = True
    return order


ok = True


def check(name, cond):
    global ok
    print(('OK   ' if cond else 'FAIL ') + name)
    ok = ok and bool(cond)
