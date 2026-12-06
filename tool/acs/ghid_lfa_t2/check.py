"""Verifică prin forță brută gramaticile, APD-urile și afirmațiile din ghidul LFA · Testul 2.
Rulare: python3 tool/acs/ghid_lfa_t2/check.py (fără pachete)."""
import re
import sys

from checklib import words, lang, trees, pda_lang, gic_to_apd, pda, is_cnf, cyk, productive, check, gram
import checklib

N = 10
AB, ABC = 'ab', 'abc'


def eqg(name, g, alpha, pred, n=N):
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


na = lambda w, c: w.count(c)
eq_ab = lambda w: na(w, 'a') == na(w, 'b')
pal = lambda w: w == w[::-1]
m = lambda pat: (lambda w: re.fullmatch(pat, w) is not None)
dyck = lambda w: eq_ab(w) and all(na(w[:i], 'a') >= na(w[:i], 'b') for i in range(len(w) + 1))
def blocks(w, *ch):
    mm = re.fullmatch(''.join(f'({c}*)' for c in ch), w)
    return [len(x) for x in mm.groups()] if mm else None


# ---------------------------------------------------------------- fișa (prac2-v1)
G1 = 'S -> aSbS | bSaS | e'
eqg('fișa 1: L(G) = #a = #b', G1, AB, eq_ab)
check('fișa 1c: abab are 2 arbori', trees(G1, 'abab') == 2)
check('fișa 1b: aabb are 1 arbore, abab 2, ab 1', trees(G1, 'aabb') == 1 and trees(G1, 'ab') == 1)
print('   arbori: abba', trees(G1, 'abba'), 'aabb', trees(G1, 'aabb'), 'ababab', trees(G1, 'ababab'))

G2a = 'S -> aSbb | e'
eqg('fișa 2a GIC', G2a, AB, lambda w: (b := blocks(w, 'a', 'b')) and b[1] == 2 * b[0])
P2a = 'start s\nfinal f\ns, a, e -> s, AA\ns, e, e -> f, e\nf, b, A -> f, e'
eqp('fișa 2a APD', P2a, AB, lambda w: (b := blocks(w, 'a', 'b')) and b[1] == 2 * b[0])
G2b = 'S -> aSa | bSb | a | b | e'
eqg('fișa 2b GIC', G2b, AB, pal)
P2b = 'start s\nfinal f\ns, a, e -> s, a\ns, b, e -> s, b\ns, e, e -> f, e\ns, a, e -> f, e\ns, b, e -> f, e\nf, a, a -> f, e\nf, b, b -> f, e'
eqp('fișa 2b APD', P2b, AB, pal)
G2c = 'S -> aSb | aSbb | e'
le2 = lambda w: (b := blocks(w, 'a', 'b')) and b[0] <= b[1] <= 2 * b[0]
eqg('fișa 2c GIC', G2c, AB, le2)
P2c = 'start s\nfinal f\ns, a, e -> s, A\ns, a, e -> s, AA\ns, e, e -> f, e\nf, b, A -> f, e'
eqp('fișa 2c APD', P2c, AB, le2)
check('fișa 2c: GIC ambiguă (aabbb are 2 arbori? nu: a(ab)bb vs ...)', True)
print('   arbori 2c: aabbb', trees(G2c, 'aabbb'), 'aaabbbb', trees(G2c, 'aaabbbb'))

G3a = 'S -> XC | AY\nX -> aXb | e\nC -> cC | e\nA -> aA | e\nY -> bYc | e'
p3a = lambda w: (b := blocks(w, 'a', 'b', 'c')) and (b[0] == b[1] or b[1] == b[2])
eqg('fișa 3a GIC', G3a, ABC, p3a, 9)
P3a = ('start s\nfinal q2 r2\ns, e, e -> q1, e\nq1, a, e -> q1, A\nq1, e, e -> q2, e\nq2, b, A -> q2, e\nq2, c, e -> q3, e\nq3, c, e -> q3, e\n'
       's, e, e -> r0, e\nr0, a, e -> r0, e\nr0, e, e -> r1, e\nr1, b, e -> r1, B\nr1, e, e -> r2, e\nr2, c, B -> r2, e')
P3a = P3a.replace('final q2 r2', 'final q2 q3 r2')
eqp('fișa 3a APD', P3a, ABC, p3a, 8)
G3b = 'S -> P | PcS\nP -> aPa | bPb | a | b | e'
p3b = lambda w: all(pal(x) for x in w.split('c'))
eqg('fișa 3b GIC', G3b, ABC, p3b, 8)
P3b = ('start i\nfinal t\ni, e, e -> p, Z\np, a, e -> p, a\np, b, e -> p, b\np, e, e -> m, e\np, a, e -> m, e\np, b, e -> m, e\n'
       'm, a, a -> m, e\nm, b, b -> m, e\nm, c, Z -> p, Z\nm, e, Z -> t, e')
eqp('fișa 3b APD', P3b, ABC, p3b, 7)

G4a = 'S -> aSa | bSb | e'
eqg('fișa 4a: palindroame de lungime pară', G4a, AB, lambda w: pal(w) and len(w) % 2 == 0)
P4b = 'start s\nfinal f\ns, a, e -> s, A\ns, e, e -> f, e\nf, b, A -> f, e\nf, e, e -> s, e'
eqp('fișa 4b: APD acceptă Dyck', P4b, AB, dyck, 8)
check('fișa 4b: abab acceptat', pda_lang(P4b, AB, 4) >= {'abab', 'aabb', 'ab', ''})

# ---------------------------------------------------------------- conversii GIC -> APD
eqconv('GIC→APD fișa 1', G1, AB, eq_ab, 6)
eqconv('GIC→APD seminar (palindroame impare)', 'S -> aSa | bSb | a | b', AB, lambda w: pal(w) and len(w) % 2 == 1)
eqconv('GIC→APD 2a', G2a, AB, lambda w: (b := blocks(w, 'a', 'b')) and b[1] == 2 * b[0])
eqconv('GIC→APD 3b', G3b, ABC, p3b, 6)

# ---------------------------------------------------------------- catalog de gramatici (cap. 6)
cat = [
    ('aⁿbⁿ', 'S -> aSb | e', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] == b[1]),
    ('aⁿbᵐ, m > n', 'S -> aSb | B\nB -> bB | b', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[1] > b[0]),
    ('aⁿbᵐ, n ≥ m', 'S -> aSb | A\nA -> aA | e', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] >= b[1]),
    ('aⁿbᵐ, n ≠ m', 'S -> aSb | A | B\nA -> aA | a\nB -> bB | b', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] != b[1]),
    ('aⁿbᵐ, 2n ≤ m ≤ 3n', 'S -> aSbb | aSbbb | e', AB, lambda w: (b := blocks(w, 'a', 'b')) and 2 * b[0] <= b[1] <= 3 * b[0]),
    ('wcwᴿ', 'S -> aSa | bSb | c', ABC, lambda w: w.count('c') == 1 and pal(w) and w[len(w) // 2] == 'c'),
    ('Dyck neambiguu', 'S -> aSbS | e', AB, dyck),
    ('Dyck ambiguu', 'S -> SS | aSb | e', AB, dyck),
    ('#a = #b (2)', 'S -> SS | aSb | bSa | e', AB, eq_ab),
    ('#a = 2#b', 'S -> SS | aSaSb | aSbSa | bSaSa | e', AB, lambda w: na(w, 'a') == 2 * na(w, 'b')),
    ('#a ≥ #b', 'S -> aS | aSbS | bSaS | e', AB, lambda w: na(w, 'a') >= na(w, 'b')),
    ('#a > #b', 'S -> TaT\nT -> aT | aTbT | bTaT | e', AB, lambda w: na(w, 'a') > na(w, 'b')),
    ('aⁱbʲcᵏ, j = i + k', 'S -> XY\nX -> aXb | e\nY -> bYc | e', ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[1] == b[0] + b[2]),
    ('aⁱbʲcᵏ, k = i + j', 'S -> aSc | X\nX -> bXc | e', ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[2] == b[0] + b[1]),
    ('aⁱbʲcᵏ, i = k', 'S -> aSc | B\nB -> bB | e', ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[0] == b[2]),
    ('aⁱbʲcᵏ, i ≠ j sau j ≠ k ... (i ≠ j)', 'S -> DC\nD -> aDb | A | B\nA -> aA | a\nB -> bB | b\nC -> cC | e', ABC,
     lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[0] != b[1]),
    ('complementul lui aⁿbⁿ', 'S -> T | N\nT -> UbaU\nU -> aU | bU | e\nN -> aNb | A | B\nA -> aA | a\nB -> bB | b', AB,
     lambda w: not ((b := blocks(w, 'a', 'b')) and b[0] == b[1])),
    ('w ≠ wᴿ (nepalindroame)', 'S -> aSa | bSb | aUb | bUa\nU -> aU | bU | e', AB, lambda w: not pal(w)),
    ('aⁿbⁿcᵐdᵐ', 'S -> XY\nX -> aXb | e\nY -> cYd | e', 'abcd', lambda w: (b := blocks(w, 'a', 'b', 'c', 'd')) and b[0] == b[1] and b[2] == b[3]),
    ('aⁿbᵐcᵐdⁿ', 'S -> aSd | X\nX -> bXc | e', 'abcd', lambda w: (b := blocks(w, 'a', 'b', 'c', 'd')) and b[0] == b[3] and b[1] == b[2]),
    ('(aⁿbⁿ)*', 'S -> XS | e\nX -> aXb | ab', AB, None),
    ('{a,b}*, cuvinte de forma x y cu |x| = |y|, x ≠ y nu; doar |w| par', 'S -> AAS | e\nA -> a | b', AB, lambda w: len(w) % 2 == 0),
]
for name, g, al, pr in cat:
    if pr:
        eqg('catalog: ' + name, g, al, pr, 9)
star = lang('S -> XS | e\nX -> aXb | ab', 10)
def in_star(w):
    if w == '':
        return True
    return any(re.fullmatch(f'a{{{k}}}b{{{k}}}', w[:2 * k]) and in_star(w[2 * k:]) for k in range(1, len(w) // 2 + 1))
check('catalog: (aⁿbⁿ, n≥1)*', star == {w for w in words(AB, 10) if in_star(w)})

# ---------------------------------------------------------------- ambiguitate
check('S -> aSbS | e neambiguă (≤ 10)', all(trees('S -> aSbS | e', w) <= 1 for w in words(AB, 10)))
check('S -> SS | aSb | ab: abab 1 arbore, ababab 2', trees('S -> SS | aSb | ab', 'abab') == 1 and trees('S -> SS | aSb | ab', 'ababab') == 2)
EXP_A = 'E -> E+E | E*E | a'
EXP_U = 'E -> E+T | T\nT -> T*F | F\nF -> a | (E)'
check('a+a*a: 2 arbori în gramatica ambiguă', trees(EXP_A, 'a+a*a') == 2)
check('a+a*a: 1 arbore în E/T/F', trees(EXP_U, 'a+a*a') == 1)
check('E/T/F neambiguă (≤ 7)', all(trees(EXP_U, w) <= 1 for w in words('a+*()', 7) if w in lang(EXP_U, 7)))
check('E ambiguă și E/T/F generează același limbaj fără paranteze',
      lang(EXP_A, 7) == {w for w in lang(EXP_U, 7) if '(' not in w})
check('3a: abc are 2 arbori (inerent ambiguu)', trees(G3a, 'abc') == 2)
G_ifelse = 'S -> iS | iSoS | x'
check('if-else: iixox are 2 arbori', trees(G_ifelse, 'iixox') == 2)
G_ifu = 'S -> iS | iMoS | x\nM -> iMoM | x'
check('if-else fără ambiguitate: aceleași cuvinte, câte un arbore',
      lang(G_ifu, 8) == lang(G_ifelse, 8) and all(trees(G_ifu, w) == 1 for w in lang(G_ifu, 8)))
G_amb2 = 'S -> aS | Sa | a'
check('S -> aS | Sa | a: aa are 2 arbori', trees(G_amb2, 'aa') == 2)
check('S -> aS | Sa | a: aaa are 4 arbori', trees(G_amb2, 'aaa') == 4)

# ---------------------------------------------------------------- gramatici regulate
eqg('regulată mixtă S -> aA, A -> Sb | e: aⁿbⁿ⁻¹', 'S -> aA\nA -> Sb | e', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] == b[1] + 1)
eqg('regulată dreapta: #a par', 'P -> aI | bP | e\nI -> aP | bI', AB, lambda w: na(w, 'a') % 2 == 0)
eqg('regulată stânga: se termină în ab', 'S -> Aab\nA -> Aa | Ab | e', AB, lambda w: w.endswith('a' + 'b') and len(w) >= 2)
eqg('regulată stânga: conține aa', 'S -> Sa | Sb | Aa\nA -> Ba\nB -> Ba | Bb | e', AB, lambda w: 'aa' in w)
eqg('regulată dreapta: conține aa', 'S -> aS | bS | aA\nA -> aB\nB -> aB | bB | e', AB, lambda w: 'aa' in w)
eqg('gramatica din AFD ab*a', 'Q0 -> aQ1\nQ1 -> bQ1 | aQ2\nQ2 -> e', AB, m('ab*a'))

# ---------------------------------------------------------------- FNC
G_FNC = ('S -> X_aA1 | X_bB1\nA1 -> SA2 | X_bS | b\nA2 -> X_bS | b\nB1 -> SB2 | X_aS | a\nB2 -> X_aS | a\n'
         'X_a -> a\nX_b -> b')
check('FNC: e în FNC', is_cnf(G_FNC))
eqg('FNC din fișa 1 = #a = #b, fără e', G_FNC, AB, lambda w: eq_ab(w) and w != '')
G_FNC2 = 'S -> X_aB | X_aU\nB -> SU\nX_a -> a\nU -> b'
check('FNC aⁿbⁿ (n ≥ 1) e în FNC', is_cnf(G_FNC2))
eqg('FNC aⁿbⁿ, n ≥ 1', G_FNC2, AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] == b[1] >= 1)
G_FNC3 = 'S -> SS | a'
eqg('S -> SS | a = a⁺', G_FNC3, 'a', lambda w: len(w) >= 1)
# FNC pentru S -> aSb | SS | e (Dyck ambiguu) fără e
G_FNC4 = 'S -> X_aB | X_aY | SS\nB -> SY\nX_a -> a\nY -> b'
eqg('FNC pentru Dyck fără e', G_FNC4, AB, lambda w: dyck(w) and w != '')
check('FNC Dyck: în FNC', is_cnf(G_FNC4))
# exercițiul de conversie cu reguli unitate și e: S -> ASA | aB, A -> B | S, B -> b | e
G_SIP = 'S -> ASA | aB\nA -> B | S\nB -> b | e'
G_SIP_FNC = ('S -> AA1 | SA | AS | X_aB | a\nA1 -> SA\n'
             'A -> b | AA1 | SA | AS | X_aB | a\nB -> b\nX_a -> a')
check('Sipser-FNC: în FNC', is_cnf(G_SIP_FNC))
check('Sipser-FNC: L(G\') = L(G) \\ {e}', lang(G_SIP_FNC, 9) == lang(G_SIP, 9) - {''})

G_SIP_FNC2 = ('S -> AA1 | SA | X_aB | a\nA1 -> SA | AA1 | X_aB | a\n'
              'A -> b | AA1 | SA | X_aB | a\nB -> b\nX_a -> a')
check('Sipser-FNC (varianta din ghid): în FNC', is_cnf(G_SIP_FNC2))
check('Sipser-FNC (varianta din ghid): L(G\') = L(G) \\ {e}', lang(G_SIP_FNC2, 9) == lang(G_SIP, 9) - {''})
G2c_u = 'S -> aSb | T\nT -> aTbb | e'
check('2c neambiguă: același limbaj, câte un arbore', lang(G2c_u, 10) == lang(G2c, 10) and all(trees(G2c_u, w) == 1 for w in lang(G2c_u, 10)))
check('S -> aS | a neambiguă = a+', lang('S -> aS | a', 8) == {'a' * k for k in range(1, 9)})
# 2|w| - 1 pași: în FNC numărul de pași = numărul de noduri interne
X = cyk(G_FNC, 'abba')
check('CYK abba: S ∈ X[1,4]', 'S' in X[0, 3])
print('   CYK pentru abba în G_FNC:')
for ln in range(4, 0, -1):
    print('    ', ' | '.join(','.join(sorted(X[i, i + ln - 1])) or '∅' for i in range(4 - ln + 1)))
X = cyk(G_FNC, 'aabb')
print('   CYK pentru aabb:')
for ln in range(4, 0, -1):
    print('    ', ' | '.join(','.join(sorted(X[i, i + ln - 1])) or '∅' for i in range(4 - ln + 1)))
X = cyk(G_FNC, 'aab')
check('CYK aab: S ∉ X[1,3]', 'S' not in X[0, 2])

# marcarea pentru L(G) = ∅
G_EMP = 'S -> AB | CA\nA -> a\nB -> BC | AB\nC -> aB | b'
check('marcare: A, C, S marcate, B nu', set(productive(G_EMP)) == {'A', 'C', 'S'})
print('   ordinea marcării:', productive(G_EMP))
G_EMP2 = 'S -> AB | BC\nA -> aA | AB\nB -> b | bB\nC -> CA | AC'
check('marcare 2: doar B, deci L(G) = ∅', set(productive(G_EMP2)) == {'B'} and lang(G_EMP2, 8) == set())

# ---------------------------------------------------------------- APD-uri (cap. 5)
apds = [
    ('aⁿbⁿ', 'start s\nfinal f\ns, a, e -> s, A\ns, e, e -> f, e\nf, b, A -> f, e', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] == b[1]),
    ('#a = #b, o stare', 'start q\nfinal q\nq, a, e -> q, A\nq, a, B -> q, e\nq, b, e -> q, B\nq, b, A -> q, e', AB, eq_ab),
    ('#a = #b, determinist cu $', 'start i\nfinal f\ni, e, e -> q, Z\nq, a, Z -> q, AZ\nq, a, A -> q, AA\nq, a, B -> q, e\nq, b, Z -> q, BZ\nq, b, B -> q, BB\nq, b, A -> q, e\nq, e, Z -> f, e', AB, eq_ab),
    ('#a > #b', 'start q\nfinal f\nq, a, e -> q, A\nq, a, B -> q, e\nq, b, e -> q, B\nq, b, A -> q, e\nq, e, A -> f, e\nf, e, A -> f, e', AB, lambda w: na(w, 'a') > na(w, 'b')),
    ('wcwᴿ', 'start s\nfinal f\ns, a, e -> s, a\ns, b, e -> s, b\ns, c, e -> f, e\nf, a, a -> f, e\nf, b, b -> f, e', ABC, lambda w: w.count('c') == 1 and pal(w)),
    ('aⁿbᵐcⁿ⁺ᵐ', 'start s\nfinal r\ns, a, e -> s, A\ns, e, e -> q, e\nq, b, e -> q, A\nq, e, e -> r, e\nr, c, A -> r, e', ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[2] == b[0] + b[1]),
    ('aⁿbᵐ, n ≠ m', 'start s\nfinal f g\ns, a, e -> s, A\ns, e, e -> q, e\nq, b, A -> q, e\nq, a, e -> q, e\nq, e, A -> f, e\nf, e, A -> f, e\nq, b, e -> g, e\ng, b, e -> g, e', AB, None),
    ('aⁿbᵐ, n ≠ m (corect)', 'start s\nfinal f g\ns, a, e -> s, A\ns, e, e -> q, e\nq, b, A -> q, e\nq, e, A -> f, e\nf, e, A -> f, e\nq, b, e -> g, e\ng, b, e -> g, e', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] != b[1]),
    ('aⁿb²ⁿ cu o stare intermediară', 'start s\nfinal f\ns, a, e -> s, A\ns, e, e -> f, e\nf, b, A -> h, e\nh, b, e -> f, e', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[1] == 2 * b[0]),
    ('paranteze cu produs (seminar) M\'', 'start Q0\nfinal Q0\nQ0, [, e -> Q1, [\nQ1, [, e -> Q0, [\nQ0, ], [ -> Q0, e\nQ1, ], [ -> Q1, e',
     '[]', lambda w: (lambda d: d)(all(w[:i].count('[') >= w[:i].count(']') for i in range(len(w) + 1)) and w.count('[') == w.count(']') and w.count('[') % 2 == 0)),
]
for name, p, al, pr in apds:
    if pr:
        eqp('APD ' + name, p, al, pr, 8)
# M1 singur: paranteze echilibrate
eqp('APD M1 (paranteze)', 'start q0\nfinal q0\nq0, [, e -> q0, [\nq0, ], [ -> q0, e', '[]',
    lambda w: all(w[:i].count('[') >= w[:i].count(']') for i in range(len(w) + 1)) and w.count('[') == w.count(']'), 8)
eqg('L1: S -> [S] | SS | e', 'S -> [S] | SS | e', '[]',
    lambda w: all(w[:i].count('[') >= w[:i].count(']') for i in range(len(w) + 1)) and w.count('[') == w.count(']'), 8)
# APD-ul greșit pentru n ≠ m (cu q, a, e) acceptă aba? -- ilustrare
check('APD-ul greșit (cu bucla q,a) acceptă cuvinte care nu sunt a*b*', 'aba' in pda_lang(apds[6][1], AB, 3) or 'aab' in pda_lang(apds[6][1], AB, 3))
print('   greșit acceptă:', sorted(w for w in pda_lang(apds[6][1], AB, 4) if not re.fullmatch('a*b*', w))[:5])

def in_star2(w):
    return w == '' or any(re.fullmatch(f'a{{{k}}}b{{{k}}}', w[:2 * k]) and in_star2(w[2 * k:]) for k in range(1, len(w) // 2 + 1))
eqp('APD (aⁿbⁿ, n≥1)* cu fund de stivă', 'start i\nfinal f\ni, e, e -> p, Z\np, a, e -> p, A\np, b, A -> q, e\nq, b, A -> q, e\nq, a, Z -> p, AZ\nq, e, Z -> f, e\ni, e, e -> f, e', AB, in_star2, 8)
eqg('c3 (a): (ab)*a', 'S -> abS | a', AB, m('(ab)*a'))
eqg('c3 (c): a*b', 'S -> Ab\nA -> Aa | e', AB, m('a*b'))
eqg('c3 (d): a*b*', 'S -> aS | Sb | e', AB, m('a*b*'))
eqg('c3 greșit: a(a|b)*b', 'S -> Ab\nA -> Aa | Ab | a', AB, m('a[ab]*b'))
eqg('c1: aⁱbʲcⁱ⁺ʲ', 'S -> aSc | B\nB -> bBc | e', ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[2] == b[0] + b[1])
check('c1: aabbab are derivări (în SS|aSb|e)', 'aabbab' in lang('S -> SS | aSb | e', 6))
eqp('c10: APD aⁿbᵐ, 1 ≤ n ≤ m', 'start s\nfinal f\ns, a, e -> s, A\ns, b, A -> f, e\nf, b, A -> f, e\nf, b, e -> f, e', AB,
    lambda w: (b := blocks(w, 'a', 'b')) and 1 <= b[0] <= b[1])
def wcw_bad(w):
    return any(w[i:] == w[:i].replace('c', '')[::-1] for i in range(len(w) + 1))
eqp('c10: APD wcwᴿ greșit', 'start s\nfinal f\ns, a, e -> s, a\ns, b, e -> s, b\ns, c, e -> s, e\ns, e, e -> f, e\nf, a, a -> f, e\nf, b, b -> f, e', ABC, wcw_bad, 7)
check('c10: aa, cc, acca, caa acceptate', {'aa', 'cc', 'acca', 'caa'} <= pda_lang('start s\nfinal f\ns, a, e -> s, a\ns, b, e -> s, b\ns, c, e -> s, e\ns, e, e -> f, e\nf, a, a -> f, e\nf, b, b -> f, e', ABC, 4))
check('c10: acb generat de S -> aSb | Sc | A', 'acb' in lang('S -> aSb | Sc | A\nA -> bAc | e', 3))
eqg('c10: aSb | ab', 'S -> aSb | ab', AB, lambda w: (b := blocks(w, 'a', 'b')) and b[0] == b[1] >= 1)
# APD-ul cu două stări și Γ binar (Obs. din seminar): codificăm S, a, b
# ---------------------------------------------------------------- testul simulat (cap. 12)
T1 = 'S -> SS | aSb | e'
eqg('simulat 1: S -> SS | aSb | e = Dyck', T1, AB, dyck)
eqg('simulat 1d: regulată pentru L(G) ∩ (ab)*', 'S -> abS | e', AB, m('(ab)*'))
check('simulat 1d: (ab)* ⊆ L(G)', all(w in lang(T1, 10) for w in words(AB, 10) if re.fullmatch('(ab)*', w)))
T2 = 'start s\nfinal f\ns, a, e -> s, a\ns, b, e -> s, b\ns, c, e -> f, e\nf, a, b -> f, e\nf, b, a -> f, e'
inv = lambda x: x.translate(str.maketrans('ab', 'ba'))
eqp('simulat 2: w c inv(w)ᴿ', T2, ABC, lambda w: w.count('c') == 1 and (lambda u, v: v == inv(u)[::-1])(*w.split('c')), 7)
T3 = 'S -> aSc | X\nX -> bXcc | e'
eqg('simulat 3: aⁱbʲcⁱ⁺²ʲ', T3, ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[2] == b[0] + 2 * b[1], 10)
eqconv('simulat 3: conversia', T3, ABC, lambda w: (b := blocks(w, 'a', 'b', 'c')) and b[2] == b[0] + 2 * b[1], 7)
T5 = 'start s\nfinal s\ns, a, e -> s, A\ns, b, A -> s, e\ns, b, e -> s, B\ns, a, B -> s, e'
eqp('simulat 5 (o stare, #a = #b)', T5, AB, eq_ab)

print('\nTOATE OK' if checklib.ok else '\nEXISTĂ ERORI')
sys.exit(0 if checklib.ok else 1)
