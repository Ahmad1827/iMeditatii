"""Verifică prin forță brută grilele care se pot verifica mecanic (ER, gramatici, lema de pompare).
Rulare: python3 tool/acs/grile_lfa_teste/check.py"""
import itertools, re

def words(alpha, n):
    for k in range(n + 1):
        for t in itertools.product(alpha, repeat=k):
            yield ''.join(t)

def er(s):
    # sintaxa grilelor: U = reuniune, e = cuvântul vid
    return re.compile('(?:' + s.replace(' ', '').replace('U', '|').replace('e', '') + ')')

def lang_re(s, alpha, n):
    r = er(s)
    return {w for w in words(alpha, n) if r.fullmatch(w)}

def cfg(rules, start, n):
    """Limbajul gramaticii până la lungimea n (punct fix). rules: {A: ['aSb', '']}; neterminale = majuscule."""
    L = {A: set() for A in rules}
    changed = True
    while changed:
        changed = False
        for A, rhss in rules.items():
            for rhs in rhss:
                partial = {''}
                for sym in rhs:
                    opts = L[sym] if sym in rules else {sym}
                    partial = {p + o for p in partial for o in opts if len(p) + len(o) <= n}
                    if not partial: break
                new = partial - L[A]
                if new:
                    L[A] |= new; changed = True
    return L[start]

ok = True
def check(name, cond):
    global ok
    print(('OK   ' if cond else 'FAIL ') + name)
    ok &= cond

N = 12
two = lambda w: sum(1 for i in range(len(w) - 1) if w[i:i+2] == '00') <= 1
T = {w for w in words('01', N) if two(w)}
E = {
 'A': '((eU0)11*)*(eU0U00)(11*(eU0))*',
 'B': '(0Ue)(eU1U10)*(eU00)(eU1U10)*',
 'C': '(eU0)(eU1U10)*(eU1U01)*(eU0)',
 'D': '(0Ue)(eU1U01)*(eU00)(eU1U01)*',
 'F': '(eU1U01)*(eU00)(eU1U10)*',
 'G': '((eU0)11*)*(eU00)(11*(eU0))*',
 'H': '(eU1U01)*(eU00U0)(eU1U10)*',
 'I': '(eU0)(eU1U10)*(eU1U10)*(eU0)',
}
good = {k: lang_re(v, '01', N) == T for k, v in E.items()}
print('ER #00<=1 corecte:', sorted(k for k in good if good[k]))
check('nr. 10: prima și a treia (A, C)', good['A'] and not good['B'] and good['C'])
check('nr. 35: doar a doua (C)', not good['D'] and good['C'] and not good['F'])
check('nr. 41: niciuna', not good['B'] and not good['F'] and not good['G'])
check('nr. 52: prima și a doua', good['A'] and good['C'] and not good['G'])
check('nr. 71: prima', good['A'] and not good['B'] and not good['F'])
check('nr. 81: prima și a treia', good['C'] and not good['F'] and good['A'])
check('nr. 83: prima și a treia', good['H'] and not good['I'] and good['A'])

check('nr. 6: a in L(r), aa nu', bool(er('a(ab*aUb*)*').fullmatch('a')) and not er('a(ab*aUb*)*').fullmatch('aa'))
check('nr. 79: 00 in L(0(0*0U1*)*)', bool(er('0(0*0U1*)*').fullmatch('00')))
check('nr. 201: ∅*ab*bb* = a(b∅ U b*)b = ab+', lang_re('ab*bb*', 'ab', 10) == lang_re('ab*b', 'ab', 10))

# gramatici
check('nr. 33: Σ*', cfg({'S': ['aSb', 'SS', 'A', 'B'], 'A': ['a', 'b'], 'B': ['']}, 'S', 8) == set(words('ab', 8)))
def pref_ok(w):
    c = [0, 0, 0]
    for x in w:
        c[int(x)] += 1
        if not (c[0] <= c[1] <= c[2]): return False
    return True
g65 = cfg({'S': ['2S1S0S', '2S1S', '2S', '']}, 'S', 9)
P65 = {w for w in words('012', 9) if pref_ok(w)}
check('nr. 65: L(G) inclus strict în a) (21201 lipsește)', g65 < P65 and '21201' in P65 - g65)
g147 = cfg({'S': ['AX', 'YC'], 'A': ['aA', ''], 'B': ['bB', ''], 'C': ['cC', ''], 'X': ['bXc', 'bB', 'cC'], 'Y': ['aYb', 'aA', 'bB']}, 'S', 8)
check('nr. 147: aaacccc da, aabbcc și aaba nu', 'aaacccc' in g147 and 'aabbcc' not in g147 and 'aaba' not in g147)
g198 = cfg({'S': ['SS', 'aAB', 'BB'], 'A': ['a', 'A', 'AAB', ''], 'B': ['bB', 'AS', 'SAA']}, 'S', 10)
check('nr. 198: limbaj vid', g198 == set())
g290 = cfg({'S': ['1B1', '0B0', 'ASA'], 'B': ['ABA', '#'], 'A': ['0', '1']}, 'S', 9)
comp = lambda x: ''.join('1' if c == '0' else '0' for c in x)
exp290 = {w + '#' + x for k in range(5) for w in words('01', k) if len(w) == k for x in words('01', k) if len(x) == k and x != comp(w[::-1])}
check('nr. 290: {w#x : |w|=|x|, x != (w^R)^c}', g290 == exp290)
g313 = cfg({'S': ['#', 'ASA'], 'A': ['0', '1']}, 'S', 9)
check('nr. 313: {w#x : |w|=|x|}', g313 == {w + '#' + x for k in range(5) for w in words('01', k) if len(w) == k for x in words('01', k) if len(x) == k})
g221 = cfg({'S': ['AX', 'YC'], 'A': ['aA', ''], 'C': ['cC', ''], 'X': ['bXc', ''], 'Y': ['aYb', '']}, 'S', 8)
check('nr. 221: abcabc, aaba, aabbbc nu sunt generate', not ({'abcabc', 'aaba', 'aabbbc'} & g221))

# nr. 181: lema de pompare pentru LR nu e satisfăcută
def in181(w):
    return w.count('a') == w.count('b') and 'aaaa' not in w and 'bbbb' not in w
fails = True
for p in range(1, 13):
    w = 'aaab' * p + 'a' + 'bbba' * p + 'b'
    assert in181(w)
    # există descompunere x y z, |xy| <= p, y != e, cu x y^i z în L pentru i = 0..3?
    exists = any(all(in181(w[:i] + w[i:j] * k + w[j:]) for k in range(4))
                 for i in range(p) for j in range(i + 1, p + 1))
    if exists: fails = False
check('nr. 181: w = (aaab)^p a (bbba)^p b nu se poate pompa, p <= 12', fails)

# nr. 15 / 18: clasificări pe cuvinte mici
L18 = {w for w in words('01', 10) if all(abs(w[i:j].count('0') - w[i:j].count('1')) <= 1 for i in range(len(w)+1) for j in range(i, len(w)+1))}
check('nr. 18: litere alternante', L18 == {w for w in words('01', 10) if '00' not in w and '11' not in w})
check('nr. 143: {0^n 0^m | n != m} = 0+', {'0' * (n + m) for n in range(8) for m in range(8) if n != m and n + m <= 7} == {'0' * k for k in range(1, 8)})
check('nr. 239: Σ* a^p (p prim <= 200) = Σ* aa (până la lungimea 9)',
      {w for w in words('ab', 9) if any(w.endswith('a' * p) for p in (2, 3, 5, 7))} == {w for w in words('ab', 9) if w.endswith('aa')})
print('TOTUL OK' if ok else 'ESECURI')
