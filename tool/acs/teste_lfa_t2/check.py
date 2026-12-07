"""Verifică prin forță brută gramaticile, APD-urile și afirmațiile din cele 3 teste simulate LFA · Testul 2.
Rulare: python3 tool/acs/teste_lfa_t2/check.py (fără pachete)."""
import re
import sys

from checklib import words, lang, trees, pda_lang, gic_to_apd, pda, is_cnf, cyk, check, gram
import checklib

AB, ABC = 'ab', 'abc'
na = lambda w, c: w.count(c)
pal = lambda w: w == w[::-1]
eq_ab = lambda w: na(w, 'a') == na(w, 'b')


def blocks(w, *ch):
    mm = re.fullmatch(''.join(f'({re.escape(c)}*)' for c in ch), w)
    return [len(x) for x in mm.groups()] if mm else None


def eqg(name, g, alpha, pred, n=9):
    got = lang(g, n)
    want = {w for w in words(alpha, n) if pred(w)}
    check(name, got == want)
    if got != want:
        print('   în plus:', sorted(got - want, key=len)[:6], ' lipsă:', sorted(want - got, key=len)[:6])


def eqp(name, p, alpha, pred, n=8):
    got = pda_lang(p, alpha, n)
    want = {w for w in words(alpha, n) if pred(w)}
    check(name, got == want)
    if got != want:
        print('   în plus:', sorted(got - want, key=len)[:6], ' lipsă:', sorted(want - got, key=len)[:6])


def eqconv(name, g, alpha, pred, n=7):
    t, s, f = gic_to_apd(g)
    got = {w for w in words(alpha, n) if pda(t, s, f, w, maxstack=n + 8)}
    want = {w for w in words(alpha, n) if pred(w)}
    check(name, got == want)


def unamb(name, g, alpha, n=9):
    check(name, all(trees(g, w) <= 1 for w in lang(g, n)))


def leftmost(text, w, maxsteps=24):
    """Toate derivările stângi ale lui w (ca liste de forme)."""
    rules, s = gram(text)
    out = []

    def go(form, hist):
        i = 0
        while i < len(form) and form[i] not in rules:
            i += 1
        pre = ''.join(form[:i])
        if not w.startswith(pre) or len(hist) > maxsteps:
            return
        if i == len(form):
            if pre == w:
                out.append(hist)
            return
        if sum(1 for x in form if x not in rules) > len(w):
            return
        for r in rules[form[i]]:
            nf = form[:i] + list(r) + form[i + 1:]
            go(nf, hist + [''.join(nf) or 'e'])

    go([s], [s])
    return out


prefix_ok = lambda w: all(na(w[:i], 'a') >= na(w[:i], 'b') for i in range(len(w) + 1))

# ================================================================ TESTUL A (fișa prac2-v1)
dyck = lambda w: eq_ab(w) and prefix_ok(w)
G1 = 'S -> aSbS | bSaS | e'
eqg('A1: L(G) = #a = #b', G1, AB, eq_ab)
check('A1c: abab are 2 arbori, aabb și baab câte 1', trees(G1, 'abab') == 2 and trees(G1, 'aabb') == 1 and trees(G1, 'baab') == 1)
check('A1b: derivarea stângă a lui aabb', ['S', 'aSbS', 'aaSbSbS', 'aabSbS', 'aabbS', 'aabb'] in leftmost(G1, 'aabb'))
two_ab = lambda w: (b := blocks(w, 'a', 'b')) and b[1] == 2 * b[0]
eqg('A2a GIC', 'S -> aSbb | e', AB, two_ab)
eqp('A2a APD', 'start s\nfinal f\ns, a, e -> s, AA\ns, e, e -> f, e\nf, b, A -> f, e', AB, two_ab)
eqg('A2b GIC', 'S -> aSa | bSb | a | b | e', AB, pal)
eqp('A2b APD', 'start s\nfinal f\ns, a, e -> s, a\ns, b, e -> s, b\ns, e, e -> f, e\ns, a, e -> f, e\ns, b, e -> f, e\nf, a, a -> f, e\nf, b, b -> f, e', AB, pal)
le2 = lambda w: (b := blocks(w, 'a', 'b')) and b[0] <= b[1] <= 2 * b[0]
eqg('A2c GIC', 'S -> aSb | aSbb | e', AB, le2)
eqg('A2c GIC neambiguă', 'S -> aSb | T\nT -> aTbb | e', AB, le2)
eqp('A2c APD', 'start s\nfinal f\ns, a, e -> s, A\ns, a, e -> s, AA\ns, e, e -> f, e\nf, b, A -> f, e', AB, le2)
p3a = lambda w: (b := blocks(w, 'a', 'b', 'c')) and (b[0] == b[1] or b[1] == b[2])
eqg('A3a GIC', 'S -> XC | AY\nX -> aXb | e\nC -> cC | e\nA -> aA | e\nY -> bYc | e', ABC, p3a)
eqp('A3a APD', 'start s\nfinal q2 q3 r2\ns, e, e -> q1, e\nq1, a, e -> q1, A\nq1, e, e -> q2, e\nq2, b, A -> q2, e\nq2, c, e -> q3, e\nq3, c, e -> q3, e\n'
    's, e, e -> r0, e\nr0, a, e -> r0, e\nr0, e, e -> r1, e\nr1, b, e -> r1, B\nr1, e, e -> r2, e\nr2, c, B -> r2, e', ABC, p3a)
p3b = lambda w: all(pal(x) for x in w.split('c'))
eqg('A3b GIC', 'S -> P | PcS\nP -> aPa | bPb | a | b | e', ABC, p3b, 8)
eqp('A3b APD', 'start i\nfinal t\ni, e, e -> p, Z\np, a, e -> p, a\np, b, e -> p, b\np, e, e -> m, e\np, a, e -> m, e\np, b, e -> m, e\n'
    'm, a, a -> m, e\nm, b, b -> m, e\nm, c, Z -> p, Z\nm, e, Z -> t, e', ABC, p3b, 7)
eqg('A4a: palindroame de lungime pară', 'S -> aSa | bSb | e', AB, lambda w: pal(w) and len(w) % 2 == 0)
eqp('A4b: APD-ul acceptă parantezele echilibrate', 'start s\nfinal f\ns, a, e -> s, A\ns, e, e -> f, e\nf, b, A -> f, e\nf, e, e -> s, e', AB, dyck)
eqconv('A, în plus: GIC → APD 2a', 'S -> aSbb | e', AB, two_ab)

# ================================================================ TESTUL B
EXP = 'E -> E+E | E*E | a'
check('B1: a+a*a are 2 arbori', trees(EXP, 'a+a*a') == 2)
print('   derivări stângi a+a*a:', leftmost(EXP, 'a+a*a'))
EXP_U = 'E -> E+T | T\nT -> T*F | F\nF -> a'
check('B1c: E/T/F echivalentă', lang(EXP, 7) == lang(EXP_U, 7))
unamb('B1c: E/T/F neambiguă (≤ 9)', EXP_U, 'a+*')
GB2 = 'S -> bS | aA\nA -> aA | bB\nB -> aA | bS | e'
endab = lambda w: w.endswith('ab')
eqg('B1d: gramatica regulată = se termină în ab', GB2, AB, endab, 10)
eqg('B1d: la stânga', 'S -> Aab\nA -> Aa | Ab | e', AB, endab, 10)

NP = ('start s\nfinal d\ns, a, e -> s, a\ns, b, e -> s, b\ns, e, e -> m, e\ns, a, e -> m, e\ns, b, e -> m, e\n'
      'm, a, a -> m, e\nm, b, b -> m, e\nm, a, b -> d, e\nm, b, a -> d, e\n'
      'd, a, a -> d, e\nd, a, b -> d, e\nd, b, a -> d, e\nd, b, b -> d, e')
eqp('B2: APD nepalindroame', NP, AB, lambda w: not pal(w), 9)
check('B2: aab acceptat, abba respins', pda_lang(NP, AB, 4) >= {'aab'} and 'abba' not in pda_lang(NP, AB, 4))

GB3 = 'S -> aSb | A | B\nA -> aA | a\nB -> bB | b'
pB3 = lambda w: (b := blocks(w, 'a', 'b')) and b[0] != b[1]
eqg('B3: n ≠ m', GB3, AB, pB3, 10)
eqconv('B3: GIC → APD', GB3, AB, pB3, 7)
check('B3: derivarea stângă a lui aab', leftmost(GB3, 'aab') == [['S', 'aSb', 'aAb', 'aab']])

GB5 = 'S -> aSb | SS | ab'
FNC5 = 'S -> AX | SS | AB\nX -> SB\nA -> a\nB -> b'
check('B5: FNC e în formă normală', is_cnf(FNC5))
check('B5: FNC echivalentă', lang(GB5, 10) == lang(FNC5, 10))
T = cyk(FNC5, 'aabb')
print('   CYK aabb:', {k: sorted(v) for k, v in T.items()})
check('B5: aabb ∈ L (S în celula de sus)', 'S' in T[0, 3])
T2 = cyk(FNC5, 'abba')
print('   CYK abba:', {k: sorted(v) for k, v in T2.items()})
check('B5: abba ∉ L', 'S' not in T2[0, 3])

L1 = 'S -> XC\nX -> aXb | e\nC -> cC | e'
L2 = 'S -> AY\nA -> aA | e\nY -> bYc | e'
eqg('B6: L1 = aⁿbⁿcᵐ', L1, ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[0] == b[1])
eqg('B6: L2 = aᵐbⁿcⁿ', L2, ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[1] == b[2])
check('B6: L1 ∩ L2 = aⁿbⁿcⁿ', lang(L1, 9) & lang(L2, 9) == {'a' * k + 'b' * k + 'c' * k for k in range(4)})

# ================================================================ TESTUL C
GC = 'S -> aB | bA\nA -> a | aS | bAA\nB -> b | bS | aBB'
eqg('C1: L(G) = cuvinte nevide cu #a = #b', GC, AB, lambda w: w != '' and eq_ab(w), 10)
check('C1a: derivarea stângă a lui aabb', leftmost(GC, 'aabb') == [['S', 'aB', 'aaBB', 'aabB', 'aabb']])
check('C1c: aabbab are 2 arbori', trees(GC, 'aabbab') == 2)
print('   derivări stângi aabbab:', leftmost(GC, 'aabbab'))
check('C1c: cel mai scurt cuvânt ambiguu are lungimea 6',
      all(trees(GC, w) <= 1 for w in words(AB, 5)))
GC2 = 'S -> aS | Sb | e'
astb = lambda w: re.fullmatch('a*b*', w) is not None
eqg('C1d: aS | Sb | e = a*b*', GC2, AB, astb, 10)
eqg('C1d: regulată la dreapta', 'S -> aS | B\nB -> bB | e', AB, astb, 10)
eqg('C1d: regulată la stânga', 'S -> Sb | A\nA -> Aa | e', AB, astb, 10)
check('C1d: aS | Sb | e e ambiguă (ab are 2 arbori)', trees(GC2, 'ab') == 2)

C2 = 'start p\nfinal f\np, a, e -> p, X\np, b, e -> p, e\np, c, e -> f, e\nf, b, X -> f, e\nf, a, e -> f, e'
def wcv(w, rel):
    if na(w, 'c') != 1:
        return False
    x, y = w.split('c')
    return rel(na(x, 'a'), na(y, 'b'))
eqp('C2: L(M) = wcv, #a(w) = #b(v)', C2, ABC, lambda w: wcv(w, lambda p, q: p == q), 8)
eqp('C2d: cu e, X/e pe f: #a(w) ≥ #b(v)', C2 + '\nf, e, X -> f, e', ABC, lambda w: wcv(w, lambda p, q: p >= q), 8)
check('C2b: abcab acceptat, aacb respins', 'abcab' in pda_lang(C2, ABC, 5) and 'aacb' not in pda_lang(C2, ABC, 5))

GC3 = 'S -> TaT\nT -> aTbT | bTaT | e'
pC3 = lambda w: na(w, 'a') == na(w, 'b') + 1
eqg('C3: #a = #b + 1', GC3, AB, pC3, 10)
eqconv('C3: GIC → APD', GC3, AB, pC3, 7)
WRONG3 = lang('S -> aSbS | bSaS | a', 7)
check('C3 barem: S -> aSbS | bSaS | a generează baaa și nu aab', 'baaa' in WRONG3 and 'aab' not in WRONG3)
check('C3: derivarea stângă a lui baa e printre cele găsite', ['S', 'TaT', 'bTaTaT', 'baTaT', 'baaT', 'baa'] in leftmost(GC3, 'baa'))

M1 = 'start p\nfinal q\np, a, e -> p, A\np, e, e -> q, e\nq, b, A -> q, e'
eqp('C5: M1 = aⁿbⁿ', M1, AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] == b[1], 10)
PROD = ('start P0\nfinal Q0\nP0, a, e -> P0, A\nP0, e, e -> Q0, e\nQ0, b, A -> Q1, e\nQ1, b, A -> Q0, e')
eqp('C5: produsul = a²ᵏb²ᵏ', PROD, AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] == b[1] and b[0] % 2 == 0, 12)

def gt_g(x, y):
    z = [c for c in 'abc' if c not in (x, y)][0]
    return f'P -> T{x}Q\nQ -> P | T\nT -> {x}T{y}T | {y}T{x}T | {z}T | e'
for x, y in [('a', 'b'), ('b', 'a'), ('b', 'c'), ('c', 'b')]:
    eqg(f'C6: #{x} > #{y} peste abc', gt_g(x, y), ABC, lambda w, x=x, y=y: na(w, x) > na(w, y), 7)
eqg('C6: T = #a = #b peste abc', 'T -> aTbT | bTaT | cT | e', ABC, lambda w: na(w, 'a') == na(w, 'b'), 7)
comp = ('S -> P1 | P2 | P3 | P4\n'
        'P1 -> T1aQ1\nQ1 -> P1 | T1\nT1 -> aT1bT1 | bT1aT1 | cT1 | e\n'
        'P2 -> T1bQ2\nQ2 -> P2 | T1\n'
        'P3 -> T3bQ3\nQ3 -> P3 | T3\nT3 -> bT3cT3 | cT3bT3 | aT3 | e\n'
        'P4 -> T3cQ4\nQ4 -> P4 | T3')
eqg('C6: complementul lui #a = #b = #c', comp, ABC, lambda w: not (na(w, 'a') == na(w, 'b') == na(w, 'c')), 7)

print('\nTOATE VERIFICĂRILE AU TRECUT' if checklib.ok else '\nEXISTĂ ERORI')
sys.exit(0 if checklib.ok else 1)
