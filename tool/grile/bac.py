"""Grile: BAC informatică, Subiectele I și II (C++), pe trei trepte peste nivelul
obișnuit: dificil, foarte dificil, extrem de dificil.

Each grilă as in dei.py: q, cod, o, a, e, n, main. Here also py: a function
that works the answer out in Python (backtracking, graphs, pseudocode), whose
result must be exactly o[a]. build.py runs both.
"""
from itertools import combinations, permutations, product
from math import comb, gcd

TITLU = 'BAC · Subiectele I și II'
DESCRIERE = ('Grile în stilul Subiectelor I și II de la bacalaureat, mai grele decât varianta obișnuită, pe trei trepte: '
             'dificil, foarte dificil și extrem de dificil. Expresii C++, recursivitate, backtracking, grafuri și arbori, '
             'algoritmi în pseudocod, șiruri de caractere, tablouri și structuri.')
NIVELURI = ('dificil', 'foarte dificil', 'extrem de dificil')
D, F, E = NIVELURI

S = []


def sec(titlu, descriere):
    S.append(dict(titlu=titlu, descriere=descriere, intrebari=[]))


def g(q, o, a, e, n, cod=None, main=None, py=None):
    # statements shown as they are and repeated by main, not definitions compiled before main
    frag = bool(cod and main and not (cod.startswith('struct') or ') {' in cod.split('\n')[0]))
    S[-1]['intrebari'].append(dict(q=q, o=o, a=a, e=e, n=n, cod=cod, main=main, py=py, frag=frag))


def which(decl, loop, target, options, negate=False):
    """A main() that tries every option on every value of the loop and prints
    the one option that always equals the target (with negate, the one option
    that differs from it at least once)."""
    lines = ['bool ok[4] = {true, true, true, true};', loop + ' {', '    ' + decl + ';' if decl else '']
    for i, x in enumerate(options):
        lines.append(f'    if (bool({x}) != bool({target})) ok[{i}] = false;')
    lines.append('}')
    names = ', '.join('R"(' + x + ')"' for x in options)
    lines.append(f'const char *o[4] = {{{names}}};')
    lines.append('for (int i = 0; i < 4; i++) if (ok[i] != ' + ('true' if negate else 'false') + ') cout << o[i];')
    return '\n    '.join(l for l in lines if l)


# =============================================================================
sec('Subiectul I · Expresii C++',
    'Valoarea unei expresii, împărțirea întreagă și restul, conversii, operatori logici evaluați scurtcircuitat.')

g('Ce se afișează în urma executării instrucțiunii de mai jos?',
  ['13', '14', '12', '16'], 0,
  '17 / 5 * 5 = 3 * 5 = 15, 17 % 5 * 2 = 2 * 2 = 4, 7 / 2 * 2 = 3 * 2 = 6. Totul cu împărțire întreagă: 15 + 4 − 6 = 13.', D,
  cod='cout << 17 / 5 * 5 + 17 % 5 * 2 - 7 / 2 * 2;', main='cout << 17 / 5 * 5 + 17 % 5 * 2 - 7 / 2 * 2;')

g('Variabila x memorează un număr natural. Care expresie are valoarea 1 dacă și numai dacă x are exact trei cifre și este divizibil cu 5, dar nu cu 10?',
  ['x >= 100 && x <= 999 && x % 10 == 5', 'x / 100 > 0 && x % 5 == 0 && x % 10 != 0',
   'x > 99 && x < 1000 && x % 5 == 0', 'x >= 100 || x <= 999 && x % 10 == 5'], 0,
  'Divizibil cu 5 și nu cu 10 înseamnă ultima cifră 5. A doua expresie acceptă și 1005 (x / 100 > 0 e adevărat pentru orice x ≥ 100), '
  'a treia acceptă și 120, iar a patra, din cauza lui ||, e adevărată pentru orice x ≥ 100.', D,
  main=which('', 'for (int x = 0; x <= 20000; x++)', 'x >= 100 && x <= 999 && x % 5 == 0 && x % 10 != 0',
             ['x >= 100 && x <= 999 && x % 10 == 5', 'x / 100 > 0 && x % 5 == 0 && x % 10 != 0',
              'x > 99 && x < 1000 && x % 5 == 0', 'x >= 100 || x <= 999 && x % 10 == 5']))

g('Ce se afișează?',
  ['11', '1', '10', '8'], 0,
  'a > b, deci se ia a % b = 7 % 3 = 1. a − 7 = 0, iar !0 = 1, deci se adună 1 · 10. Rezultat: 11.', D,
  cod='int a = 7, b = 3;\ncout << (a > b ? a % b : b % a) + !(a - 7) * 10;',
  main='int a = 7, b = 3;\n    cout << (a > b ? a % b : b % a) + !(a - 7) * 10;')

g('Variabila x memorează un număr natural cu cel puțin două cifre. Care expresie NU are mereu valoarea cifrei zecilor lui x?',
  ['x % 10 / 10', 'x / 10 % 10', 'x % 100 / 10', '(x - x / 100 * 100) / 10'], 0,
  'x % 10 este o singură cifră, deci x % 10 / 10 este mereu 0. Celelalte trei izolează ultimele două cifre (sau taie ultima) și iau cifra zecilor.', F,
  main='const char *o[4] = {R"(x % 10 / 10)", R"(x / 10 % 10)", R"(x % 100 / 10)", R"((x - x / 100 * 100) / 10))"};\n'
  '    bool bad[4] = {false, false, false, false};\n'
  '    for (int x = 10; x <= 100000; x++) {\n'
  '        int t = x / 10 % 10;\n'
  '        if (x % 10 / 10 != t) bad[0] = true;\n'
  '        if (x / 10 % 10 != t) bad[1] = true;\n'
  '        if (x % 100 / 10 != t) bad[2] = true;\n'
  '        if ((x - x / 100 * 100) / 10 != t) bad[3] = true;\n'
  '    }\n'
  '    for (int i = 0; i < 4; i++) if (bad[i]) cout << o[i];')

g('Ce se afișează?',
  ['1 2', '0 2', '1 3', 'Programul se oprește: împărțire la 0'], 0,
  'a != 0 este fals, deci b / a nu se mai evaluează (evaluare scurtcircuitată): nu există împărțire la 0. Pe ramura else, b = 5 % 3 + a++ = 2 + 0 = 2, apoi a devine 1.', F,
  cod='int a = 0, b = 5;\nif (a != 0 && b / a > 1) b = 1;\nelse b = b % 3 + a++;\ncout << a << \' \' << b;',
  main='int a = 0, b = 5;\n    if (a != 0 && b / a > 1) b = 1;\n    else b = b % 3 + a++;\n    cout << a << \' \' << b;')

g('Variabilele x și y memorează numere întregi nenule. Care expresie are valoarea 1 dacă și numai dacă x și y au același semn?',
  ['(x > 0) == (y > 0)', 'x > 0 && y > 0', '(x < 0) != (y < 0)', 'x + y > 0'], 0,
  'x > 0 și y > 0 sunt fiecare 0 sau 1; sunt egale exact când ambele sunt pozitive sau ambele negative. '
  'A doua uită cazul ambelor negative, a treia e chiar opusul, a patra greșește pentru x = 5, y = −1.', F,
  main=which('', 'for (int x = -20; x <= 20; x++) for (int y = -20; y <= 20; y++) if (x != 0 && y != 0)',
             '(x > 0 && y > 0) || (x < 0 && y < 0)',
             ['(x > 0) == (y > 0)', 'x > 0 && y > 0', '(x < 0) != (y < 0)', 'x + y > 0']))

g('Ce se afișează?',
  ['5.5', '6.5', '5', '6.75'], 0,
  '5 / 2 = 2 (întregi), 2 * 2.0 = 4.0. 5 % 3 = 2, 2 / 2 = 1, 1 * 1.5 = 1.5. Suma: 5.5. Tipul real apare doar când un operand e real, de la stânga la dreapta.', E,
  cod='cout << 5 / 2 * 2.0 + 5 % 3 / 2 * 1.5;', main='cout << 5 / 2 * 2.0 + 5 % 3 / 2 * 1.5;')

g('Variabila a memorează un an. Un an este bisect dacă se divide cu 4 și nu cu 100, sau dacă se divide cu 400. Care expresie NU are valoarea 1 exact pentru anii bisecți?',
  ['a % 4 == 0 || a % 100 != 0 && a % 400 == 0', 'a % 4 == 0 && a % 100 != 0 || a % 400 == 0',
   'a % 4 == 0 && (a % 100 != 0 || a % 400 == 0)', 'a % 400 == 0 || a % 100 != 0 && a % 4 == 0'], 0,
  '&& are prioritate mai mare decât ||. Prima expresie e adevărată pentru orice multiplu de 4, deci și pentru 1900, care nu e bisect. '
  'A treia e echivalentă cu definiția, pentru că orice multiplu de 400 e și multiplu de 4.', E,
  main='const char *o[4] = {R"(a % 4 == 0 || a % 100 != 0 && a % 400 == 0)", R"(a % 4 == 0 && a % 100 != 0 || a % 400 == 0)", '
       'R"(a % 4 == 0 && (a % 100 != 0 || a % 400 == 0))", R"(a % 400 == 0 || a % 100 != 0 && a % 4 == 0)"};\n'
       '    bool bad[4] = {false, false, false, false};\n'
       '    for (int a = 1; a <= 5000; a++) {\n'
       '        bool t = (a % 4 == 0 && a % 100 != 0) || a % 400 == 0;\n'
       '        if ((a % 4 == 0 || a % 100 != 0 && a % 400 == 0) != t) bad[0] = true;\n'
       '        if ((a % 4 == 0 && a % 100 != 0 || a % 400 == 0) != t) bad[1] = true;\n'
       '        if ((a % 4 == 0 && (a % 100 != 0 || a % 400 == 0)) != t) bad[2] = true;\n'
       '        if ((a % 400 == 0 || a % 100 != 0 && a % 4 == 0) != t) bad[3] = true;\n'
       '    }\n'
       '    for (int i = 0; i < 4; i++) if (bad[i]) cout << o[i];')

g('Ce se afișează?',
  ['Z10', 'z10', 'Z9', 'Y10'], 0,
  "c = 'a' + 25 = 'z'. c − 'a' + 'A' = 25 + 'A' = 'Z'. '9' − '0' = 9, plus 1 face 10, afișat ca număr din cauza conversiei la int.", E,
  cod="char c = 'a' + 25;\ncout << (char)(c - 'a' + 'A') << (int)('9' - '0' + 1);",
  main="char c = 'a' + 25;\n    cout << (char)(c - 'a' + 'A') << (int)('9' - '0' + 1);")

# =============================================================================
sec('Subiectul I · Recursivitate',
    'Ce întoarce sau ce afișează un subprogram recursiv și de câte ori se autoapelează.')

g('Subprogramul f este definit alăturat. Ce valoare are f(2024)?',
  ['8', '4202', '6', '10'], 0,
  'f adună cifrele: f(2024) = f(202) + 4 = f(20) + 2 + 4 = f(2) + 0 + 6 = 2 + 6 = 8.', D,
  cod='int f(int n) {\n    if (n < 10) return n;\n    return f(n / 10) + n % 10;\n}',
  main='cout << f(2024);')

g('Ce se afișează la apelul f(12345)?',
  ['531135', '5315', '135531', '53135'], 0,
  'Fiecare apel afișează ultima cifră, se autoapelează fără ultimele două cifre, apoi afișează din nou ultima cifră: '
  '5, apoi f(123): 3, apoi f(1): 1, f(0) nu face nimic, apoi 1, 3, 5 la întoarcere.', D,
  cod='void f(int n) {\n    if (n > 0) {\n        cout << n % 10;\n        f(n / 100);\n        cout << n % 10;\n    }\n}',
  main='f(12345);')

g('Câte apeluri ale lui f se fac (inclusiv primul) la calculul lui f(48, 18)?',
  ['4', '3', '5', '2'], 0,
  'f(48, 18) → f(18, 12) → f(12, 6) → f(6, 0), care întoarce 6. Patru apeluri: este algoritmul lui Euclid.', D,
  cod='int f(int a, int b) {\n    if (b == 0) return a;\n    return f(b, a % b);\n}',
  main='int k = 0; int a = 48, b = 18; while (true) { k++; if (b == 0) break; int r = a % b; a = b; b = r; } cout << k;')

g('Ce valoare are f(13)?',
  ['18', '13', '16', '26'], 0,
  'f(1) = 1, f(2) = 2 · f(1) = 2, f(3) = f(2) + 2 = 4, f(6) = 2 · f(3) = 8, f(12) = 2 · f(6) = 16, f(13) = f(12) + 2 = 18.', F,
  cod='int f(int n) {\n    if (n <= 1) return 1;\n    if (n % 2) return f(n - 1) + 2;\n    return 2 * f(n / 2);\n}',
  main='cout << f(13);')

g('Câte apeluri ale lui f se fac în total (inclusiv primul) la calculul lui f(6)?',
  ['15', '8', '9', '25'], 0,
  'Fie c(n) numărul de apeluri: c(1) = c(2) = 1 și c(n) = 1 + c(n − 1) + c(n − 2). c(3) = 3, c(4) = 5, c(5) = 9, c(6) = 15. '
  'Rezultatul f(6) = 8 este o capcană.', F,
  cod='int f(int n) {\n    if (n < 3) return 1;\n    return f(n - 1) + f(n - 2);\n}',
  main='int c[7] = {0, 1, 1}; for (int n = 3; n <= 6; n++) c[n] = 1 + c[n - 1] + c[n - 2]; cout << c[6];')

g('Ce se afișează la apelul f(s, 0), unde s este șirul "bacalaureat"?',
  ['teulcb', 'bclute', 'taeruaalacab', 'aaaa'], 0,
  'Afișarea se face după autoapel, deci de la sfârșit spre început, și doar pentru pozițiile pare: '
  'b(0) c(2) l(4) u(6) e(8) t(10), afișate invers: teulcb.', F,
  cod='void f(char s[], int i) {\n    if (s[i]) {\n        f(s, i + 1);\n        if (i % 2 == 0) cout << s[i];\n    }\n}',
  main='char s[] = "bacalaureat"; f(s, 0);')

g('Ce valoare are f(2, 2)?',
  ['7', '5', '6', '9'], 0,
  'f(1, y) = y + 2 (se verifică: f(1, 0) = f(0, 1) = 2 și f(1, y) = f(1, y − 1) + 1). '
  'Apoi f(2, 0) = f(1, 1) = 3, f(2, 1) = f(1, 3) = 5, f(2, 2) = f(1, 5) = 7. Este funcția lui Ackermann.', E,
  cod='int f(int x, int y) {\n    if (x == 0) return y + 1;\n    if (y == 0) return f(x - 1, 1);\n    return f(x - 1, f(x, y - 1));\n}',
  main='cout << f(2, 2);')

g('Câte caractere * afișează apelul f(4)?',
  ['14', '10', '11', '17'], 0,
  'Fie S(n) numărul de steluțe: S(0) = 0 și S(n) = n + S(n − 1) + S(max(n − 2, 0)). S(1) = 1, S(2) = 3, S(3) = 7, S(4) = 4 + 7 + 3 = 14.', E,
  cod="void f(int n) {\n    if (n == 0) return;\n    for (int i = 1; i <= n; i++) cout << '*';\n    f(n - 1);\n    f(n - 2 >= 0 ? n - 2 : 0);\n}",
  main='stringstream ss; auto old = cout.rdbuf(ss.rdbuf()); f(4); cout.rdbuf(old); cout << ss.str().size();')

g('Pentru câte valori ale lui n din intervalul [1, 100] apelul f(n) întoarce 1?',
  ['20', '13', '7', '19'], 0,
  'f(n) = 1 exact când n se reduce la 1 împărțind doar la 2 și la 3, adică n = 2^a · 3^b: '
  '1, 2, 3, 4, 6, 8, 9, 12, 16, 18, 24, 27, 32, 36, 48, 54, 64, 72, 81, 96, adică 20 de numere.', E,
  cod='int f(int n) {\n    if (n == 1) return 1;\n    if (n % 2 == 0) return f(n / 2);\n    if (n % 3 == 0) return f(n / 3);\n    return 0;\n}',
  main='int k = 0; for (int n = 1; n <= 100; n++) k += f(n); cout << k;')

# =============================================================================
sec('Subiectul I · Backtracking',
    'Ordinea în care se generează soluțiile, a câta este o soluție și câte soluții există. Răspunsurile au fost verificate generând soluțiile.')


def perm_k(n, k):
    return ''.join(map(str, list(permutations(range(1, n + 1)))[k - 1]))


g('Se generează, în ordine lexicografică, toate permutările mulțimii {1, 2, 3, 4}. Primele trei soluții sunt 1234, 1243, 1324. Care este a 10-a soluție?',
  ['2341', '2314', '2413', '2143'], 0,
  'Primele 6 permutări încep cu 1. A 7-a e 2134, apoi 2143, 2314, 2341: a 10-a este 2341.', D,
  py=lambda: perm_k(4, 10))


def comb_before(n, k, sol):
    return str(list(combinations(range(1, n + 1), k)).index(sol))


g('Se generează, în ordine lexicografică, toate submulțimile cu 3 elemente ale mulțimii {1, 2, 3, 4, 5, 6} (fiecare cu elementele în ordine crescătoare). Câte soluții se generează înaintea soluției 2 4 5?',
  ['13', '14', '15', '10'], 0,
  'Înaintea lui 2 4 5 vin toate submulțimile care încep cu 1, adică C(5, 2) = 10, apoi 2 3 4, 2 3 5 și 2 3 6. În total 13; 2 4 5 este a 14-a soluție.', D,
  py=lambda: comb_before(6, 3, (2, 4, 5)))


def arr_after(digits, k, x):
    xs = [int(''.join(map(str, p))) for p in permutations(digits, k)]
    xs.sort()
    return str(xs[xs.index(x) + 1])


g('Se generează, în ordine crescătoare, toate numerele de trei cifre distincte, cu cifre din mulțimea {1, 3, 5, 7}. Care număr se generează imediat după 375?',
  ['513', '377', '517', '531'], 0,
  'După 375 nu mai există niciun număr care începe cu 37 (cifrele trebuie să fie distincte), deci urmează cel mai mic număr care începe cu 5: 513.', D,
  py=lambda: arr_after((1, 3, 5, 7), 3, 375))


def subsets_sum(n, s):
    out = []

    def bt(start, cur, tot):
        if tot == s:
            out.append(' '.join(map(str, cur)))
            return
        for x in range(start, n + 1):
            if tot + x <= s:
                bt(x + 1, cur + [x], tot + x)
    bt(1, [], 0)
    return out


g('Se generează, în ordine lexicografică, submulțimile mulțimii {1, 2, 3, 4, 5, 6, 7} care au suma elementelor 10, fiecare cu elementele în ordine crescătoare. Primele soluții sunt 1 2 3 4, 1 2 7. Care este a patra soluție?',
  ['1 4 5', '1 3 6', '2 3 5', '1 2 3 4'], 0,
  'În ordine lexicografică, soluțiile care încep cu 1: 1 2 3 4, 1 2 7, 1 3 6, 1 4 5; apoi vin 2 3 5, 3 7, 4 6. A patra este 1 4 5.', F,
  py=lambda: subsets_sum(7, 10)[3])


def partitions(n):
    out = []

    def bt(rest, low, cur):
        if rest == 0:
            out.append('+'.join(map(str, cur)))
            return
        for x in range(low, rest + 1):
            bt(rest - x, x, cur + [x])
    bt(n, 1, [])
    return out


g('Se generează, în ordine lexicografică, toate modurile de a scrie numărul 8 ca sumă de numere naturale nenule, cu termenii fiecărei sume în ordine crescătoare (prima soluție este 1+1+1+1+1+1+1+1). Ce soluție se generează imediat după 1+1+2+4?',
  ['1+1+3+3', '1+1+2+2+2', '1+1+6', '1+2+5'], 0,
  'După 1+1+2+4 nu mai există nicio sumă care începe cu 1+1+2 (următorul termen ar trebui să fie ≥ 4 și să facă restul 4 cu cel puțin doi termeni). '
  'Se mărește al treilea termen la 3: 1+1+3+3.', F,
  py=lambda: partitions(8)[partitions(8).index('1+1+2+4') + 1])

g('Se generează toate șirurile formate din 5 litere din mulțimea {a, b}, în care nu există două litere b alăturate. Câte șiruri se generează?',
  ['13', '16', '8', '21'], 0,
  'Fie s(n) numărul de șiruri bune de lungime n: s(1) = 2, s(2) = 3 și s(n) = s(n − 1) + s(n − 2) (șirul se termină cu a sau cu ab). s(3) = 5, s(4) = 8, s(5) = 13.', F,
  py=lambda: str(sum(1 for w in product('ab', repeat=5) if 'bb' not in ''.join(w))))

g('Se generează, în ordine lexicografică, toate permutările mulțimii {1, 2, 3, 4, 5}. Care este a 100-a soluție?',
  ['51342', '45321', '51234', '52134'], 0,
  'Câte 24 de permutări încep cu aceeași cifră: 1, 2, 3 și 4 acoperă primele 96. A 97-a este 51234, apoi 51243, 51324, 51342: a 100-a.', E,
  py=lambda: perm_k(5, 100))


def parens(n):
    out = []

    def bt(s, op, cl):
        if len(s) == 2 * n:
            out.append(s)
            return
        if op < n:
            bt(s + '(', op + 1, cl)
        if cl < op:
            bt(s + ')', op, cl + 1)
    bt('', 0, 0)
    return sorted(out)


g('Se generează, în ordine lexicografică, toate șirurile de 4 perechi de paranteze rotunde închise corect, considerând că ( este înaintea lui ). Prima soluție este (((()))). Care este a 8-a soluție?',
  ['(())(())', '(()()())', '(()(()))', '()((()))'], 0,
  'Sunt 14 șiruri în total. În ordine: (((()))), ((()())), ((())()), ((()))(), (()(())), (()()()), (()())(), (())(()). '
  'La fiecare pas se pune ( cât timp se mai poate, apoi se revine la ultima poziție unde ( se poate înlocui cu ).', E,
  py=lambda: parens(4)[7])


def incr_before(x):
    xs = [int(''.join(map(str, c))) for c in combinations(range(1, 10), 4) if sum(c) == 20]
    xs.sort()
    return str(xs.index(x))


g('Se generează, în ordine crescătoare, toate numerele de patru cifre care au cifrele strict crescătoare de la stânga la dreapta și suma cifrelor 20. Câte numere se generează înaintea numărului 3458?',
  ['10', '11', '9', '12'], 0,
  'Cifrele sunt nenule (prima nu poate fi 0, iar următoarele sunt mai mari decât ea) și distincte. Încep cu 1: 1289, 1379, 1469, 1478, 1568. '
  'Încep cu 2: 2369, 2378, 2459, 2468, 2567. Care încep cu 3, cel mai mic este chiar 3458 (3 + 4 + 5 + 8 = 20). Deci înainte sunt 10 numere.', E,
  py=lambda: incr_before(3458))

# =============================================================================
sec('Subiectul I · Grafuri neorientate',
    'Număr de muchii, componente conexe, cicluri, lanțuri, grafuri complete și conexe. Răspunsurile au fost verificate în Python.')


def edges_of(s):
    return [tuple(map(int, p.split(','))) for p in s.strip('[]').split('],[')]


def comps(n, ed):
    p = list(range(n + 1))

    def find(x):
        while p[x] != x:
            p[x] = p[p[x]]
            x = p[x]
        return x
    for a, b in ed:
        p[find(a)] = find(b)
    return len({find(x) for x in range(1, n + 1)})


def cycles(n, ed):
    adj = {x: set() for x in range(1, n + 1)}
    for a, b in ed:
        adj[a].add(b)
        adj[b].add(a)
    found = set()

    def dfs(start, cur, path):
        for y in adj[cur]:
            if y == start and len(path) >= 3:
                found.add(frozenset(frozenset(e) for e in zip(path, path[1:] + path[:1])))
            elif y not in path and y > start:
                dfs(start, y, path + [y])
    for s in range(1, n + 1):
        dfs(s, s, [s])
    return len(found)


g('Câte grafuri neorientate distincte cu nodurile 1, 2, 3, 4 există (două grafuri sunt distincte dacă au mulțimi de muchii diferite)?',
  ['64', '16', '24', '4096'], 0,
  'Există C(4, 2) = 6 muchii posibile, iar fiecare poate fi prezentă sau nu: 2⁶ = 64 de grafuri (inclusiv cel fără muchii).', D,
  py=lambda: str(2 ** comb(4, 2)))

G1 = '[1,2],[1,3],[2,3],[3,4],[4,5],[4,6],[5,6],[2,4]'
g(f'Un graf neorientat cu 6 noduri are muchiile {G1}. Câte cicluri elementare distincte are graful?',
  ['4', '2', '3', '6'], 0,
  'Ciclurile: 1-2-3, 2-3-4, 1-2-4-3, 4-5-6. Al treilea folosește muchiile [1,2], [2,4], [4,3], [3,1]. Ciclurile prin 5 și 6 trec doar prin nodul 4, deci nu se pot uni cu celelalte.', D,
  py=lambda: str(cycles(6, edges_of(G1))))


def max_edges(n, k):
    best = 0

    def bt(rest, parts, low):
        nonlocal best
        if parts == 0:
            if rest == 0:
                best = max(best, sum(comb(x, 2) for x in cur))
            return
        for x in range(low, rest + 1):
            cur.append(x)
            bt(rest - x, parts - 1, x)
            cur.pop()
    cur = []
    bt(n, k, 1)
    return best


g('Un graf neorientat cu 10 noduri are exact 3 componente conexe. Care este numărul maxim de muchii pe care le poate avea?',
  ['28', '36', '21', '7'], 0,
  'Muchiile sunt cele mai multe când o componentă e cât mai mare și completă, iar celelalte două sunt noduri izolate: C(8, 2) = 28.', D,
  py=lambda: str(max_edges(10, 3)))

g('Un graf neorientat cu 9 noduri nu are niciun nod izolat. Care este numărul minim de muchii?',
  ['5', '4', '8', '9'], 0,
  'O muchie acoperă cel mult două noduri, deci sunt necesare cel puțin ⌈9 / 2⌉ = 5 muchii; 5 ajung (patru muchii disjuncte și una care leagă al nouălea nod).', F,
  py=lambda: str(next(m for m in range(10) if any(
      len({x for e in c for x in e}) == 9 for c in combinations(list(combinations(range(1, 10), 2)), m)))))

G2 = '[1,2],[1,3],[2,3],[2,4],[3,4],[4,5],[5,6],[6,7],[5,7],[8,9]'
g(f'Un graf neorientat cu 9 noduri are muchiile {G2}. Care este numărul minim de muchii care trebuie eliminate pentru ca graful să nu mai conțină niciun ciclu?',
  ['3', '2', '4', '1'], 0,
  'Un graf fără cicluri cu n noduri și p componente conexe are n − p muchii. Aici n = 9, p = 2 (nodurile 8 și 9 sunt separate), deci rămân 7 muchii din 10: se elimină 3.', F,
  py=lambda: str(len(edges_of(G2)) - (9 - comps(9, edges_of(G2)))))


def longest_path(n, ed, a, b):
    adj = {x: set() for x in range(1, n + 1)}
    for x, y in ed:
        adj[x].add(y)
        adj[y].add(x)
    best = -1

    def dfs(x, seen, ln):
        nonlocal best
        if x == b:
            best = max(best, ln)
            return
        for y in adj[x]:
            if y not in seen:
                dfs(y, seen | {y}, ln + 1)
    dfs(a, {a}, 0)
    return best


G3 = '[1,2],[1,5],[2,3],[2,5],[3,4],[3,6],[4,6],[5,6]'
g(f'Un graf neorientat cu 6 noduri are muchiile {G3}. Care este lungimea (numărul de muchii) celui mai lung lanț elementar cu extremitățile 1 și 6?',
  ['5', '4', '3', '6'], 0,
  'Un lanț elementar nu repetă noduri. 1-5-2-3-4-6 folosește toate cele 6 noduri, deci are 5 muchii, cel mai mult posibil.', F,
  py=lambda: str(longest_path(6, edges_of(G3), 1, 6)))


def connected_graphs(n):
    es = list(combinations(range(1, n + 1), 2))
    return sum(1 for mask in range(1 << len(es)) if comps(n, [e for i, e in enumerate(es) if mask >> i & 1]) == 1)


g('Câte grafuri neorientate cu nodurile 1, 2, 3, 4 sunt conexe?',
  ['38', '64', '16', '41'], 0,
  'Din cele 64 de grafuri se scad cele neconexe. Se poate număra după numărul de muchii: cu 3 muchii, 16 din cele 20 sunt arbori (conexe); '
  'cu 4, 5 și 6 muchii toate sunt conexe (15 + 6 + 1); cu mai puțin de 3 niciunul. 16 + 15 + 6 + 1 = 38.', E,
  py=lambda: str(connected_graphs(4)))

g('Care dintre afirmații este adevărată pentru un graf neorientat?',
  ['Nu există un graf cu 9 noduri în care toate nodurile să aibă gradul 3',
   'Orice graf cu 9 noduri și 8 muchii este arbore',
   'Orice graf conex cu n noduri are cel puțin n muchii',
   'Un graf cu 9 noduri în care fiecare nod are gradul cel puțin 4 poate fi neconex'], 0,
  'Suma gradelor este dublul numărului de muchii, deci pară; 9 · 3 = 27 e impar. A doua e falsă (poate avea un ciclu și un nod izolat), '
  'a treia e falsă (arborii au n − 1 muchii), a patra e falsă: două noduri neadiacente cu grad ≥ 4 au, între cele 7 noduri rămase, un vecin comun, deci graful e conex.', E)

g('Câte cicluri hamiltoniene distincte are graful complet cu 5 noduri (două cicluri sunt distincte dacă au mulțimi de muchii diferite)?',
  ['12', '24', '120', '60'], 0,
  'Se fixează nodul de start: (5 − 1)! = 24 de ordini, dar fiecare ciclu e numărat de două ori (în cele două sensuri): 24 / 2 = 12.', E,
  py=lambda: str(len({frozenset(frozenset(e) for e in zip((1,) + p, p + (1,))) for p in permutations(range(2, 6))})))

# =============================================================================
sec('Subiectul I · Arbori și grafuri orientate',
    'Vectorul de tați, frunze, înălțime, ascendenți și frați; grade interne și externe, tare conexitate. Răspunsurile au fost verificate în Python.')

T1 = [4, 4, 0, 3, 3, 1, 1, 2]


def tree(t):
    n = len(t)
    kids = {x: [y for y in range(1, n + 1) if t[y - 1] == x] for x in range(1, n + 1)}
    root = t.index(0) + 1
    return n, kids, root


def depth(t, x):
    d = 0
    while t[x - 1]:
        x = t[x - 1]
        d += 1
    return d


g(f'Un arbore cu 8 noduri, numerotate de la 1 la 8, are vectorul de tați ({", ".join(map(str, T1))}). Câte frunze are arborele?',
  ['4', '3', '5', '2'], 0,
  'Rădăcina este 3 (tatăl ei e 0). Frunzele sunt nodurile care nu apar ca tată nimănui: în vector apar 4, 3, 1, 2, deci frunzele sunt 5, 6, 7, 8.', D,
  py=lambda: str(sum(1 for x in range(1, 9) if x not in T1)))

g(f'Pentru arborele cu vectorul de tați ({", ".join(map(str, T1))}), care este înălțimea arborelui (numărul de muchii al celui mai lung lanț de la rădăcină la o frunză)?',
  ['3', '2', '4', '8'], 0,
  'Rădăcina 3 are fiii 4 și 5; 4 are fiii 1 și 2; 1 are fiii 6 și 7, iar 2 are fiul 8. Lanțul 3-4-1-6 are 3 muchii.', D,
  py=lambda: str(max(depth(T1, x) for x in range(1, 9))))

A1 = [(1, 2), (2, 3), (3, 1), (3, 4), (4, 5), (5, 4), (2, 5)]
g('Un graf orientat cu 5 noduri are arcele (1,2), (2,3), (3,1), (3,4), (4,5), (5,4), (2,5). Câte noduri au gradul interior egal cu gradul exterior?',
  ['1', '2', '3', '0'], 0,
  'Gradele (interior, exterior): nodul 1 (1, 1), nodul 2 (1, 2), nodul 3 (1, 2), nodul 4 (2, 1), nodul 5 (2, 1). Doar nodul 1 are gradele egale.', D,
  py=lambda: str(sum(1 for x in range(1, 6) if sum(1 for a, b in A1 if b == x) == sum(1 for a, b in A1 if a == x))))

T2 = [3, 5, 5, 2, 0, 4, 6, 3, 8]
def anc(t, x):
    r = []
    while t[x - 1]:
        x = t[x - 1]
        r.append(x)
    return ', '.join(map(str, r))


g(f'Un arbore cu 9 noduri are vectorul de tați ({", ".join(map(str, T2))}). Care sunt ascendenții nodului 7, de la tatăl lui spre rădăcină?',
  ['6, 4, 2, 5', '6, 4, 2', '5, 2, 4, 6', '6, 3, 5'], 0,
  'Tatăl lui 7 este 6, al lui 6 este 4, al lui 4 este 2, al lui 2 este 5, iar 5 e rădăcina (tatăl lui e 0).', F,
  py=lambda: anc(T2, 7))


def scc(n, arcs):
    reach = [[x == y for y in range(n + 1)] for x in range(n + 1)]
    for a, b in arcs:
        reach[a][b] = True
    for k in range(1, n + 1):
        for i in range(1, n + 1):
            for j in range(1, n + 1):
                if reach[i][k] and reach[k][j]:
                    reach[i][j] = True
    return len({frozenset(y for y in range(1, n + 1) if reach[x][y] and reach[y][x]) for x in range(1, n + 1)})


A2 = [(1, 2), (2, 3), (3, 1), (3, 4), (4, 5), (5, 6), (6, 4), (7, 6), (7, 8), (8, 7)]
g('Un graf orientat cu 8 noduri are arcele (1,2), (2,3), (3,1), (3,4), (4,5), (5,6), (6,4), (7,6), (7,8), (8,7). Câte componente tare conexe are?',
  ['3', '2', '4', '1'], 0,
  'Componentele tare conexe sunt {1, 2, 3}, {4, 5, 6} și {7, 8}: în fiecare se poate ajunge de la oricare nod la oricare altul. Arcele (3,4) și (7,6) merg într-un singur sens.', F,
  py=lambda: str(scc(8, A2)))

g('Un arbore cu rădăcină are proprietatea că fiecare nod are fie 0, fie exact 3 fii. Arborele are 22 de noduri. Câte frunze are?',
  ['15', '7', '14', '16'], 0,
  'Fie k numărul de noduri cu 3 fii. Toate nodurile, în afară de rădăcină, sunt fiii cuiva: 22 − 1 = 3k, deci k = 7, iar frunzele sunt 22 − 7 = 15.', F,
  py=lambda: str(22 - (22 - 1) // 3))


def parent_vectors(n):
    k = 0
    for t in product(range(1, n + 1), repeat=n - 1):
        par = [0] + list(t)
        if any(par[i] == i + 1 for i in range(1, n)):
            continue
        ok = True
        for x in range(2, n + 1):
            seen, y = set(), x
            while y != 1 and y not in seen:
                seen.add(y)
                y = par[y - 1]
            ok &= y == 1
        k += ok
    return str(k)


g('Câți vectori de tați distincți există pentru arborii cu 4 noduri, numerotate de la 1 la 4, care au rădăcina 1?',
  ['16', '6', '24', '27'], 0,
  'Fiecare arbore cu 4 noduri etichetate, cu rădăcina fixată în 1, are un singur vector de tați. Numărul arborilor cu n noduri etichetate este n^(n−2) = 4² = 16.', E,
  py=lambda: parent_vectors(4))


def min_add_strong(n, arcs):
    allp = [(a, b) for a in range(1, n + 1) for b in range(1, n + 1) if a != b and (a, b) not in arcs]
    for k in range(0, 5):
        for add in combinations(allp, k):
            if scc(n, arcs + list(add)) == 1:
                return str(k)


A3 = [(1, 2), (2, 3), (3, 1), (3, 4), (4, 5), (2, 6), (6, 5)]
g('Un graf orientat cu 6 noduri are arcele (1,2), (2,3), (3,1), (3,4), (4,5), (2,6), (6,5). Care este numărul minim de arce care trebuie adăugate pentru ca graful să devină tare conex?',
  ['1', '2', '3', '0'], 0,
  'Nodul 5 nu are arce care pleacă din el: e suficient arcul (5, 1). Din 5 se ajunge atunci în 1, deci în tot ciclul 1-2-3, iar din acesta se ajunge în 4, 6 și 5. Un singur arc ajunge.', E,
  py=lambda: min_add_strong(6, A3))

T3 = [0, 1, 1, 1, 2, 2, 3, 4, 4, 4, 5]
g(f'Un arbore cu 11 noduri are vectorul de tați ({", ".join(map(str, T3))}). Câte noduri au exact un frate?',
  ['2', '4', '6', '3'], 0,
  'Frații sunt fiii aceluiași tată. 1 are fiii 2, 3, 4 (fiecare are doi frați); 2 are fiii 5 și 6 (câte un frate); 3 are doar fiul 7; '
  '4 are fiii 8, 9, 10 (câte doi frați); 5 are doar fiul 11. Doar 5 și 6 au exact un frate.', E,
  py=lambda: str(sum(1 for x in range(2, 12) if sum(1 for y in range(2, 12) if y != x and T3[y - 1] == T3[x - 1]) == 1)))

# =============================================================================
sec('Subiectul II · Algoritmi în pseudocod',
    'Ce afișează un algoritm, ce date trebuie citite pentru un anumit rezultat, câte valori au o proprietate. Răspunsurile au fost verificate simulând algoritmul.')

P1 = '''citește n (număr natural)
p ← 1; m ← 0
┌cât timp n > 0 execută
│  c ← n % 10
│  ┌dacă c > 4 atunci
│  │  m ← m + (c - 5) * p
│  │  p ← p * 10
│  └■
│  n ← [n / 10]
└■
scrie m'''


def p1(n):
    p, m = 1, 0
    while n > 0:
        c = n % 10
        if c > 4:
            m += (c - 5) * p
            p *= 10
        n //= 10
    return m


g('Ce se afișează dacă se citește n = 67382? (x % y este restul împărțirii lui x la y, iar [x] este partea întreagă a lui x.)',
  ['123', '213', '1238', '23'], 0,
  'Cifrele se iau de la dreapta: 2 (sărită), 8 → m = 3, p = 10; 3 (sărită); 7 → m = 3 + 2 · 10 = 23, p = 100; 6 → m = 23 + 1 · 100 = 123.', D,
  cod=P1, py=lambda: str(p1(67382)))

g('Câte numere de trei cifre, citite pentru n, fac algoritmul să afișeze 0?',
  ['180', '125', '216', '150'], 0,
  'm = 0 când nicio cifră nu e mai mare decât 5 (cifrele 5 adaugă 0). Fiecare cifră e din {0, ..., 5}, prima nenulă: 5 · 6 · 6 = 180.', D,
  cod=P1, py=lambda: str(sum(1 for n in range(100, 1000) if p1(n) == 0)))

g('Care este cel mai mic număr care, citit pentru n, face algoritmul să afișeze 1234?',
  ['6789', '56789', '1234', '9876'], 0,
  'Fiecare cifră c > 4 a lui n devine cifra c − 5 a lui m, în aceeași ordine; cifrele mai mici decât 5 dispar. Pentru 1234 trebuie cifrele 6, 7, 8, 9, în ordine. '
  'Cel mai mic astfel de număr are doar aceste patru cifre: 6789. Și 56789 afișează 1234 (cifra 5 dă un 0 în față), dar e mai mare.', D,
  cod=P1, py=lambda: str(next(n for n in range(1, 10 ** 6) if p1(n) == 1234)))

P2 = '''citește a, b (numere naturale nenule)
k ← 0
┌cât timp a ≠ b execută
│  ┌dacă a > b atunci a ← a - b
│  │ altfel b ← b - a
│  └■
│  k ← k + 1
└■
scrie a, ' ', k'''


def p2(a, b):
    k = 0
    while a != b:
        if a > b:
            a -= b
        else:
            b -= a
        k += 1
    return a, k


g('Ce se afișează dacă se citesc a = 50 și b = 12?',
  ['2 9', '2 4', '4 9', '2 8'], 0,
  'a scade de 4 ori câte 12 (38, 26, 14, 2), apoi b scade de 5 ori câte 2 (10, 8, 6, 4, 2): 9 pași. a = b = 2, cmmdc-ul.', F,
  cod=P2, py=lambda: '%d %d' % p2(50, 12))

g('Pentru câte perechi (a, b), cu a și b din intervalul [1, 10], prima valoare afișată este 1?',
  ['63', '64', '55', '45'], 0,
  'Algoritmul calculează cmmdc(a, b) prin scăderi. Se numără perechile de numere prime între ele din [1, 10]: 63 (inclusiv perechea (1, 1)).', F,
  cod=P2, py=lambda: str(sum(1 for a in range(1, 11) for b in range(1, 11) if p2(a, b)[0] == 1)))

g('Se citește a = 100. Care dintre valorile de mai jos, citită pentru b, face algoritmul să execute cei mai mulți pași (k cel mai mare)?',
  ['1', '3', '51', '50'], 0,
  'Cu b = 1, a scade de 99 de ori câte 1: k = 99. Cu b = 3: 33 de pași până la a = 1, apoi încă 2 (k = 35). Cu b = 51: 1 + 1 + 24 + 1 = 27. Cu b = 50: un singur pas.', F,
  cod=P2, py=lambda: max(['1', '3', '51', '50'], key=lambda b: p2(100, int(b))[1]))

P3 = '''citește n (număr natural, n > 1)
s ← 0; d ← 2
┌cât timp n > 1 execută
│  p ← 0
│  ┌cât timp n % d = 0 execută
│  │  n ← [n / d]; p ← p + 1
│  └■
│  ┌dacă p % 2 = 1 atunci s ← s + d
│  └■
│  d ← d + 1
└■
scrie s'''


def p3(n):
    s, d = 0, 2
    while n > 1:
        p = 0
        while n % d == 0:
            n //= d
            p += 1
        if p % 2 == 1:
            s += d
        d += 1
    return s


g('Ce se afișează dacă se citește n = 360?',
  ['7', '10', '2', '5'], 0,
  '360 = 2³ · 3² · 5. Se adună factorii primi cu exponent impar: 2 și 5, deci 7.', E,
  cod=P3, py=lambda: str(p3(360)))

g('Câte numere din intervalul [2, 50], citite pentru n, fac algoritmul să afișeze 0?',
  ['6', '7', '5', '0'], 0,
  's = 0 când toți exponenții din descompunere sunt pari, adică n este pătrat perfect: 4, 9, 16, 25, 36, 49.', E,
  cod=P3, py=lambda: str(sum(1 for n in range(2, 51) if p3(n) == 0)))

g('Care este cel mai mic număr care, citit pentru n, face algoritmul să afișeze 10?',
  ['21', '30', '10', '42'], 0,
  'Trebuie ca suma factorilor primi cu exponent impar să fie 10: {3, 7} sau {2, 3, 5}. Cel mai mic n e 3 · 7 = 21 (30 = 2 · 3 · 5 e mai mare, iar înmulțirea cu un pătrat doar crește n).', E,
  cod=P3, py=lambda: str(next(n for n in range(2, 1000) if p3(n) == 10)))

# =============================================================================
sec('Subiectul II · Șiruri de caractere, tablouri și structuri',
    'Secvențe cu char[], strchr, strtok, strlen, tablouri bidimensionale și înregistrări. Codul a fost rulat.')

g('Ce se afișează?',
  ['bAcAlAUrEAt', 'BACALAUREAT', 'bacalaureat', 'bAcAlAurEAt'], 0,
  'strchr("aeiou", s[i]) e nenul exact pentru vocale, care devin majuscule: a → A, u → U, e → E.', D,
  cod='char s[20] = "bacalaureat";\nfor (int i = 0; s[i]; i++)\n    if (strchr("aeiou", s[i])) s[i] = s[i] - \'a\' + \'A\';\ncout << s;',
  main='char s[20] = "bacalaureat";\n    for (int i = 0; s[i]; i++)\n        if (strchr("aeiou", s[i])) s[i] = s[i] - \'a\' + \'A\';\n    cout << s;')

g('Ce se afișează?',
  ['9 3', '8 3', '9 4', '12 3'], 0,
  'p indică primul spațiu, aflat pe poziția 3. Șirul de la p este " are mere", de lungime 9 (cu spațiul de la început). p − s = 3.', D,
  cod='char s[30] = "ana are mere";\nchar *p = strchr(s, \' \');\ncout << strlen(p) << \' \' << p - s;',
  main='char s[30] = "ana are mere";\n    char *p = strchr(s, \' \');\n    cout << strlen(p) << \' \' << p - s;')

g('Câte elemente egale cu 0 are tabloul a după executarea secvenței?',
  ['8', '9', '5', '10'], 0,
  'a[i][j] = 0 când i + j se divide cu 3, adică i + j ∈ {0, 3, 6}. i + j = 0: (0,0); i + j = 3: (0,3), (1,2), (2,1), (3,0); i + j = 6: (2,4), (3,3), (4,2). În total 8.', D,
  cod='int a[5][5];\nfor (int i = 0; i < 5; i++)\n    for (int j = 0; j < 5; j++)\n        a[i][j] = (i + j) % 3;',
  main='int a[5][5], k = 0;\n    for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) { a[i][j] = (i + j) % 3; k += a[i][j] == 0; }\n    cout << k;')

g('Ce se afișează?',
  ['11 Bac', '11 Bac,la,informatica,2026', '4 Bac', '11 2026'], 0,
  'Cel mai lung cuvânt este "informatica" (11 litere). strtok înlocuiește separatorii din s cu \'\\0\', deci la final s se termină după primul cuvânt: se afișează "Bac".', F,
  cod='char s[50] = "Bac,la,informatica,2026", *p = strtok(s, ",");\nint k = 0;\nwhile (p) {\n    if (strlen(p) > k) k = strlen(p);\n    p = strtok(NULL, ",");\n}\ncout << k << \' \' << s;',
  main='char s[50] = "Bac,la,informatica,2026", *p = strtok(s, ",");\n    int k = 0;\n    while (p) { if ((int)strlen(p) > k) k = strlen(p); p = strtok(NULL, ","); }\n    cout << k << \' \' << s;')

g('Ce valoare are suma elementelor de pe diagonala secundară a tabloului a, după executarea secvenței?',
  ['9', '8', '10', '6'], 0,
  'Diagonala secundară: a[i][4 − i]. Pentru i = 0, 1, 2 avem i ≤ j, deci se ia j − i: 4, 2, 0. Pentru i = 3, j = 1: 3 · 1 % 4 = 3. Pentru i = 4, j = 0: 0. Suma: 9.', F,
  cod='int a[6][6], n = 5;\nfor (int i = 0; i < n; i++)\n    for (int j = 0; j < n; j++)\n        a[i][j] = (i <= j ? j - i : i * j % 4);',
  main='int a[6][6], n = 5, s = 0;\n    for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) a[i][j] = (i <= j ? j - i : i * j % 4);\n    for (int i = 0; i < n; i++) s += a[i][n - 1 - i];\n    cout << s;')

g('Se consideră declarările de mai jos. Care expresie are ca valoare prima literă a numelui celui de-al treilea elev din tablou?',
  ['e[2].nume[0]', 'e.nume[2][0]', 'e[3].nume[1]', 'e[2][0].nume'], 0,
  'e este un tablou de înregistrări: e[2] este al treilea elev (indicii încep de la 0), e[2].nume este numele lui, iar [0] prima literă. '
  'e.nume nu are sens (e nu e o înregistrare), iar e[2][0] nu are sens (e[2] nu e tablou).', F,
  cod='struct elev {\n    char nume[20];\n    float medii[3];\n} e[10];')

g('Ce se afișează?',
  ['arbadacarba', 'abracadabra', 'arbacadabra', 'abradacarba'], 0,
  'Perechile de poziții simetrice care diferă se interschimbă, iar cele egale rămân (ar fi fost oricum la fel după interschimbare). Rezultatul e șirul inversat.', E,
  cod='char s[] = "abracadabra";\nint n = strlen(s);\nfor (int i = 0; i < n / 2; i++)\n    if (s[i] != s[n - 1 - i]) {\n        char c = s[i]; s[i] = s[n - 1 - i]; s[n - 1 - i] = c;\n    }\ncout << s;',
  main='char s[] = "abracadabra";\n    int n = strlen(s);\n    for (int i = 0; i < n / 2; i++) if (s[i] != s[n - 1 - i]) { char c = s[i]; s[i] = s[n - 1 - i]; s[n - 1 - i] = c; }\n    cout << s;')

g('Ce se afișează?',
  ['14 13', '13 11', '14 12', '12 10'], 0,
  'Tabloul se completează pe diagonalele i + j = d, fiecare de sus în jos. d = 0, 1, 2, 3 au 1, 2, 3, 4 elemente: numerele 1–10. '
  'd = 4: a[1][3] = 11, a[2][2] = 12, a[3][1] = 13. d = 5: a[2][3] = 14, a[3][2] = 15.', E,
  cod='int a[4][4], k = 0;\nfor (int d = 0; d < 7; d++)\n    for (int i = 0; i < 4; i++) {\n        int j = d - i;\n        if (j >= 0 && j < 4) a[i][j] = ++k;\n    }\ncout << a[2][3] << \' \' << a[3][1];',
  main='int a[4][4], k = 0;\n    for (int d = 0; d < 7; d++) for (int i = 0; i < 4; i++) { int j = d - i; if (j >= 0 && j < 4) a[i][j] = ++k; }\n    cout << a[2][3] << \' \' << a[3][1];')

g('Câte litere apar de cel puțin două ori în șirul s?',
  ['4', '5', '6', '3'], 0,
  'f numără aparițiile fiecărei litere, iar k crește exact când o literă ajunge la a doua apariție, deci numără literele care apar de cel puțin două ori. '
  'În "examenul de bacalaureat": a (5 apariții), e (4), u (2), l (2). Celelalte (x, m, n, d, b, c, r, t) apar o singură dată.', E,
  cod='char s[] = "examenul de bacalaureat";\nint f[26] = {0}, k = 0;\nfor (int i = 0; s[i]; i++)\n    if (s[i] != \' \' && ++f[s[i] - \'a\'] == 2) k++;\ncout << k;',
  main='char s[] = "examenul de bacalaureat";\n    int f[26] = {0}, k = 0;\n    for (int i = 0; s[i]; i++) if (s[i] != \' \' && ++f[s[i] - \'a\'] == 2) k++;\n    cout << k;')
