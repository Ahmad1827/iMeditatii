"""Grile: Recursivitate (Informatică, clasa a X-a).

Everything a grilă test on recursion asks in the 10th grade: the notions
(stop condition, the stack, direct and indirect recursion), the value a
subprogram returns, what it prints, how many calls it makes, the missing
piece of a subprogram, parameters by reference and global variables,
recursion on arrays and strings, functions defined by a formula, and the
usual mistakes.

Each grilă is as in dei.py; besides main, run is the code compiled with main
instead of cod (cod with a call counter, say), and py works the answer out:
pick() compiles cod with each option in place of ___ and keeps the one option
that passes the tests.
"""
import os, subprocess, tempfile

TITLU = 'Recursivitate'
DESCRIERE = ('Tot ce apare la un test grilă de recursivitate în clasa a X-a: noțiunile (condiția de oprire, stiva, '
             'recursivitatea directă și indirectă), valoarea întoarsă, ce se afișează, numărul de apeluri, '
             'completarea unui subprogram, parametri prin referință și variabile globale, vectori și șiruri, '
             'funcții date printr-o formulă și greșelile frecvente.')

S = []


def sec(titlu, descriere):
    S.append(dict(titlu=titlu, descriere=descriere, intrebari=[]))


def g(q, o, a, e, n='medie', cod=None, main=None, run=None, py=None):
    S[-1]['intrebari'].append(dict(q=q, o=o, a=a, e=e, n=n, cod=cod, main=main, run=run, py=py))


HEAD = '#include <iostream>\n#include <cstring>\nusing namespace std;\n'


def pick(cod, options, main, expected):
    """The one option that, put in place of ___ in cod, makes main print expected."""
    tmp = tempfile.mkdtemp()
    ok = []
    for i, o in enumerate(options):
        src, exe = os.path.join(tmp, f'p{i}.cpp'), os.path.join(tmp, f'p{i}')
        open(src, 'w').write(HEAD + cod.replace('___', o) + '\n\nint main() {\n    ' + main + '\n    return 0;\n}\n')
        if subprocess.run(['g++', '-std=c++17', '-O0', '-w', src, '-o', exe], capture_output=True).returncode:
            continue
        try:
            r = subprocess.run([exe], capture_output=True, text=True, timeout=5)
        except subprocess.TimeoutExpired:
            continue
        if r.returncode == 0 and r.stdout.strip() == expected:
            ok.append(o)
    return ok[0] if len(ok) == 1 else f'{len(ok)} options pass: {ok}'


# =============================================================================
sec('Noțiuni de bază', 'Ce este un subprogram recursiv, condiția de oprire, stiva, recursivitatea directă și indirectă.')

g('Ce este un subprogram recursiv?',
  ['Un subprogram care se autoapelează, direct sau prin intermediul altui subprogram',
   'Un subprogram care conține o instrucțiune repetitivă',
   'Un subprogram fără parametri',
   'Un subprogram apelat de mai multe ori din main'], 0,
  'Recursivitatea înseamnă că subprogramul se apelează pe el însuși (direct) sau printr-un alt subprogram pe care îl apelează (indirect).', 'ușoară')

g('Ce se întâmplă la executarea unui subprogram recursiv care nu are condiție de oprire?',
  ['Se autoapelează până se umple stiva, iar programul se oprește cu eroare',
   'Se execută o singură dată',
   'Compilatorul nu acceptă programul',
   'Întoarce automat valoarea 0'], 0,
  'Fiecare apel ocupă loc pe stivă. Fără oprire, apelurile nu se mai termină și stiva se umple (stack overflow). Compilatorul nu verifică asta.', 'ușoară')

g('Unde se memorează, la fiecare apel al unui subprogram recursiv, parametrii transmiși prin valoare și variabilele locale?',
  ['Pe stivă, fiecare apel având propriile copii',
   'În zona variabilelor globale, o singură dată pentru toate apelurile',
   'Pe hard disk',
   'Nu se memorează, se recalculează la nevoie'], 0,
  'La fiecare apel se pune pe stivă un nou nivel cu parametrii, variabilele locale și adresa de revenire. La terminarea apelului nivelul se elimină.', 'ușoară')

g('Subprogramul A apelează subprogramul B, iar B apelează subprogramul A. Cum se numește acest tip de recursivitate?',
  ['Recursivitate indirectă', 'Recursivitate directă', 'Iterație', 'Nu este recursivitate'], 0,
  'Recursivitatea directă: f se apelează pe sine. Indirectă: f apelează g, iar g apelează f. În C++ trebuie declarat prototipul celui definit al doilea.', 'ușoară')

g('Instrucțiunile scrise într-un subprogram recursiv DUPĂ autoapel se execută...',
  ['La revenirea din apeluri, în ordinea inversă a apelurilor',
   'Înaintea autoapelului',
   'O singură dată, la primul apel',
   'Niciodată'], 0,
  'Apelul curent așteaptă terminarea autoapelului și abia apoi continuă. Ultimul apel făcut este primul care termină, ca la o stivă.', 'medie')

# =============================================================================
sec('Ce valoare întoarce', 'Valoarea întoarsă de un subprogram recursiv. Răspunsurile au fost verificate rulând codul.')

g('Ce valoare are f(5)?',
  ['120', '24', '720', '15'], 0,
  'f calculează n!: f(5) = 5 · 4 · 3 · 2 · 1 · f(0) = 120.', 'ușoară',
  cod='int f(int n) {\n    if (n == 0) return 1;\n    return n * f(n - 1);\n}', main='cout << f(5);')

g('Ce valoare are p(2, 10)?',
  ['1024', '512', '20', '2048'], 0,
  'p(a, b) = a · p(a, b − 1) și p(a, 0) = 1, deci p(a, b) = a la puterea b: 2¹⁰ = 1024.', 'ușoară',
  cod='int p(int a, int b) {\n    if (b == 0) return 1;\n    return a * p(a, b - 1);\n}', main='cout << p(2, 10);')

g('Ce valoare are f(36, 24)?',
  ['12', '6', '24', '4'], 0,
  'Este cmmdc prin scăderi repetate: (36, 24) → (12, 24) → (12, 12) → 12.', 'ușoară',
  cod='int f(int a, int b) {\n    if (a == b) return a;\n    if (a > b) return f(a - b, b);\n    return f(a, b - a);\n}', main='cout << f(36, 24);')

g('Ce valoare are f(7)?',
  ['13', '8', '21', '7'], 0,
  'Șirul lui Fibonacci cu f(0) = 0, f(1) = 1: 0, 1, 1, 2, 3, 5, 8, 13. f(7) = 13.', 'ușoară',
  cod='int f(int n) {\n    if (n <= 1) return n;\n    return f(n - 1) + f(n - 2);\n}', main='cout << f(7);')

g('Ce valoare are f(52918)?',
  ['9', '8', '5', '1'], 0,
  'f întoarce cea mai mare cifră: compară ultima cifră cu maximul cifrelor rămase.', 'ușoară',
  cod='int f(int n) {\n    if (n < 10) return n;\n    int c = f(n / 10);\n    if (c > n % 10) return c;\n    return n % 10;\n}', main='cout << f(52918);')

g('Ce valoare are f(123456)?',
  ['12', '9', '21', '6'], 0,
  'O cifră se adună doar dacă numărul curent e par, adică dacă ultima lui cifră e pară. Se adună cifrele pare: 6 + 4 + 2 = 12.', 'medie',
  cod='int f(int n) {\n    if (n == 0) return 0;\n    if (n % 2 == 0) return n % 10 + f(n / 10);\n    return f(n / 10);\n}', main='cout << f(123456);')

g('Ce valoare are f(1230, 0)?',
  ['321', '3210', '1230', '123'], 0,
  'Al doilea parametru adună cifrele în ordine inversă: r = 0, 0, 3, 32, 321. Zeroul din coada lui 1230 ajunge în față, unde nu contează.', 'medie',
  cod='int f(int n, int r) {\n    if (n == 0) return r;\n    return f(n / 10, r * 10 + n % 10);\n}', main='cout << f(1230, 0);')

g('Ce valoare are f(13)?',
  ['1101', '1011', '13', '111'], 0,
  'f scrie n în baza 2, ca număr zecimal: resturile împărțirii la 2 sunt 1, 0, 1, 1 (de la ultima cifră), iar înmulțirea cu 10 le pune la locul lor: 1101.', 'medie',
  cod='int f(int n) {\n    if (n == 0) return 0;\n    return n % 2 + 10 * f(n / 2);\n}', main='cout << f(13);')

g('Ce valoare are f(12, 1)?',
  ['6', '4', '5', '12'], 0,
  'f(n, d) numără divizorii lui n mai mari sau egali cu d. Divizorii lui 12: 1, 2, 3, 4, 6, 12.', 'medie',
  cod='int f(int n, int d) {\n    if (d > n) return 0;\n    return (n % d == 0) + f(n, d + 1);\n}', main='cout << f(12, 1);')

g('Ce valoare are f(2741365)?',
  ['7135', '5317', '2416', '246'], 0,
  'Cifrele pare se sar, cele impare se păstrează în ordinea lor: 7, 1, 3, 5 → 7135.', 'medie',
  cod='int f(int n) {\n    if (n == 0) return 0;\n    if (n % 2 == 0) return f(n / 10);\n    return f(n / 10) * 10 + n % 10;\n}', main='cout << f(2741365);')

g('Ce valoare are f(8)?',
  ['13', '9', '19', '8'], 0,
  'Se calculează de jos în sus: f(0) = f(1) = f(2) = 1, f(3) = 2, f(4) = 3, f(5) = 4, f(6) = 6, f(7) = 9, f(8) = f(7) + f(5) = 13.', 'grea',
  cod='int f(int n) {\n    if (n < 3) return 1;\n    return f(n - 1) + f(n - 3);\n}', main='cout << f(8);')

g('Ce valoare are f(7, 13)?',
  ['91', '20', '98', '84'], 0,
  'Este înmulțirea „a la russe”: a se dublează, b se înjumătățește, iar a se adună când b e impar. 13 = 8 + 4 + 1, deci 7 + 28 + 56 = 91 = 7 · 13.', 'grea',
  cod='int f(int a, int b) {\n    if (b == 0) return 0;\n    if (b % 2 == 0) return f(a + a, b / 2);\n    return a + f(a + a, b / 2);\n}', main='cout << f(7, 13);')

# =============================================================================
sec('Ce se afișează', 'Afișarea înainte sau după autoapel, pe numere, caractere, vectori și șiruri. Verificate rulând codul.')

g('Ce se afișează la apelul f(4)?',
  ['4321', '1234', '43210', '321'], 0,
  'Afișarea e înaintea autoapelului: 4, apoi f(3) afișează 3 și așa mai departe. f(0) nu afișează nimic.', 'ușoară',
  cod='void f(int n) {\n    if (n > 0) {\n        cout << n;\n        f(n - 1);\n    }\n}', main='f(4);')

g('Ce se afișează la apelul f(4)?',
  ['1234', '4321', '01234', '123'], 0,
  'Afișarea e după autoapel: f(4) așteaptă f(3), care așteaptă f(2)… Primul care afișează este f(1).', 'ușoară',
  cod='void f(int n) {\n    if (n > 0) {\n        f(n - 1);\n        cout << n;\n    }\n}', main='f(4);')

g('Ce se afișează la apelul f(3)?',
  ['321123', '123321', '3213', '32123'], 0,
  'La coborâre se afișează 3, 2, 1, iar la revenire, în ordine inversă, 1, 2, 3.', 'medie',
  cod='void f(int n) {\n    if (n > 0) {\n        cout << n;\n        f(n - 1);\n        cout << n;\n    }\n}', main='f(3);')

g('Ce se afișează la apelul f(s), unde s este șirul "info"?',
  ['ofni', 'info', 'fni', 'nfoi'], 0,
  'f(s + 1) înseamnă șirul fără primul caracter. Caracterul curent se afișează după restul, deci șirul apare inversat.', 'ușoară',
  cod='void f(char *s) {\n    if (*s) {\n        f(s + 1);\n        cout << *s;\n    }\n}', main='char s[] = "info"; f(s);')

g('Pentru v = {4, 7, 2, 9, 6, 8}, ce se afișează la apelul f(v, 6)?',
  ['8624', '4268', '79', '862'], 0,
  'Afișarea e înaintea autoapelului și se merge de la ultimul element spre primul: se afișează elementele pare de la dreapta la stânga.', 'medie',
  cod='void f(int v[], int n) {\n    if (n > 0) {\n        if (v[n - 1] % 2 == 0) cout << v[n - 1];\n        f(v, n - 1);\n    }\n}', main='int v[] = {4, 7, 2, 9, 6, 8}; f(v, 6);')

g('Ce se afișează la apelul f(25, 3)?',
  ['221', '122', '25', '2201'], 0,
  'f afișează n în baza k: întâi cifrele lui n / k, apoi restul. 25 = 2 · 9 + 2 · 3 + 1, deci 221.', 'medie',
  cod='void f(int n, int k) {\n    if (n == 0) return;\n    f(n / k, k);\n    cout << n % k;\n}', main='f(25, 3);')

g('Ce se afișează la apelul f(3)?',
  ['112123', '123121', '123112', '321211'], 0,
  'f(3) apelează întâi f(2), care apelează f(1). Apoi, la revenire: f(1) afișează 1, f(2) afișează 12, f(3) afișează 123.', 'medie',
  cod='void f(int n) {\n    if (n > 0) {\n        f(n - 1);\n        for (int i = 1; i <= n; i++) cout << i;\n    }\n}', main='f(3);')

g('Ce se afișează la apelul f(5)?',
  ['1315131', '135', '531', '13531'], 0,
  'f(1) afișează 1 (f(−1) nu face nimic). f(3) = f(1), 3, f(1): 131. f(5) = f(3), 5, f(3): 1315131.', 'grea',
  cod='void f(int n) {\n    if (n >= 1) {\n        f(n - 2);\n        cout << n;\n        f(n - 2);\n    }\n}', main='f(5);')

g('Ce se afișează la apelul f(12345)?',
  ['53124', '13542', '12345', '42135'], 0,
  'Numerele impare 12345, 123, 1 își afișează ultima cifră la coborâre: 5, 3, 1. Cele pare, 1234 și 12, o afișează la revenire, în ordine inversă: 2, apoi 4.', 'grea',
  cod='void f(int n) {\n    if (n != 0) {\n        if (n % 2 == 1) cout << n % 10;\n        f(n / 10);\n        if (n % 2 == 0) cout << n % 10;\n    }\n}', main='f(12345);')

# =============================================================================
sec('Numărul de apeluri', 'De câte ori se apelează subprogramul (inclusiv primul apel) și câte niveluri ocupă pe stivă. Verificate numărând apelurile.')

g('Câte apeluri ale lui f se fac, inclusiv primul, la calculul lui f(5)?',
  ['6', '5', '4', '120'], 0,
  'f(5), f(4), f(3), f(2), f(1), f(0): șase apeluri. Rezultatul 120 este o capcană.', 'ușoară',
  cod='int f(int n) {\n    if (n == 0) return 1;\n    return n * f(n - 1);\n}',
  run='int k = 0;\nint f(int n) {\n    k++;\n    if (n == 0) return 1;\n    return n * f(n - 1);\n}', main='f(5); cout << k;')

g('Câte apeluri ale lui f se fac, inclusiv primul, la calculul lui f(2026)?',
  ['4', '3', '5', '8'], 0,
  'f(2026) → f(202) → f(20) → f(2). Câte un apel pentru fiecare cifră.', 'ușoară',
  cod='int f(int n) {\n    if (n < 10) return n;\n    return f(n / 10) + n % 10;\n}',
  run='int k = 0;\nint f(int n) {\n    k++;\n    if (n < 10) return n;\n    return f(n / 10) + n % 10;\n}', main='f(2026); cout << k;')

g('Câte apeluri ale lui f se fac, inclusiv primul, la calculul lui f(5)?',
  ['15', '9', '5', '8'], 0,
  'Fie c(n) numărul de apeluri: c(0) = c(1) = 1, c(n) = 1 + c(n − 1) + c(n − 2). c(2) = 3, c(3) = 5, c(4) = 9, c(5) = 15.', 'medie',
  cod='int f(int n) {\n    if (n <= 1) return n;\n    return f(n - 1) + f(n - 2);\n}',
  run='int k = 0;\nint f(int n) {\n    k++;\n    if (n <= 1) return n;\n    return f(n - 1) + f(n - 2);\n}', main='f(5); cout << k;')

g('Câte caractere * afișează apelul f(8)?',
  ['15', '8', '16', '7'], 0,
  'Fiecare apel afișează o steluță. T(1) = 1 și T(n) = 1 + 2 · T(n / 2): T(2) = 3, T(4) = 7, T(8) = 15.', 'medie',
  cod="void f(int n) {\n    if (n > 1) {\n        f(n / 2);\n        f(n / 2);\n    }\n    cout << '*';\n}",
  main='stringstream ss; auto old = cout.rdbuf(ss.rdbuf()); f(8); cout.rdbuf(old); cout << ss.str().size();')

g('Câte apeluri ale lui f se fac, inclusiv primul, la calculul lui f(89, 55)?',
  ['10', '9', '11', '5'], 0,
  'Algoritmul lui Euclid pe doi termeni Fibonacci consecutivi face cei mai mulți pași: (89, 55), (55, 34), (34, 21), (21, 13), (13, 8), (8, 5), (5, 3), (3, 2), (2, 1), (1, 0).', 'grea',
  cod='int f(int a, int b) {\n    if (b == 0) return a;\n    return f(b, a % b);\n}',
  run='int k = 0;\nint f(int a, int b) {\n    k++;\n    if (b == 0) return a;\n    return f(b, a % b);\n}', main='f(89, 55); cout << k;')

g('La calculul lui f(6), care este numărul maxim de apeluri ale lui f aflate în curs în același timp (niveluri pe stivă)?',
  ['6', '7', '25', '8'], 0,
  'Cel mai lung lanț este f(6) → f(5) → f(4) → f(3) → f(2) → f(1): 6 niveluri. Numărul total de apeluri (25) e altceva, iar f(6) = 8 e capcana.', 'grea',
  cod='int f(int n) {\n    if (n <= 1) return n;\n    return f(n - 1) + f(n - 2);\n}',
  run='int d = 0, dmax = 0;\nint f(int n) {\n    d++; if (d > dmax) dmax = d;\n    int r;\n    if (n <= 1) r = n;\n    else r = f(n - 1) + f(n - 2);\n    d--;\n    return r;\n}', main='f(6); cout << dmax;')

# =============================================================================
sec('Completează subprogramul', 'Ce trebuie scris în locul punctelor ca subprogramul să facă ce cere enunțul: condiția de oprire, autoapelul sau valoarea întoarsă. Verificate încercând fiecare variantă.')

_c = 'int f(int n) {\n    if (n == 0) return ___;\n    return n * f(n - 1);\n}'
g('Subprogramul f trebuie să întoarcă n!. Ce se scrie în locul punctelor?',
  ['1', '0', 'n', '-1'], 0,
  '0! = 1. Cu 0, toate produsele ar ieși 0; cu n la fel, pentru că oprirea are loc la n = 0.', 'ușoară',
  cod=_c.replace('___', '...'), py=lambda: pick(_c, ['1', '0', 'n', '-1'], 'cout << f(5) << f(1) << f(0);', '12011'))

_c2 = 'int f(int n) {\n    if (n < 10) return 1;\n    return ___;\n}'
_o2 = ['1 + f(n / 10)', 'f(n / 10)', '1 + f(n % 10)', 'n % 10 + f(n / 10)']
g('Subprogramul f trebuie să întoarcă numărul de cifre ale lui n. Ce se scrie în locul punctelor?',
  _o2, 0,
  'O cifră (ultima) se numără și se continuă cu numărul fără ea, n / 10. f(n % 10) ar întoarce 1 indiferent de câte cifre are n.', 'ușoară',
  cod=_c2.replace('___', '...'), py=lambda: pick(_c2, _o2, 'cout << f(7) << f(45) << f(908) << f(12345);', '1235'))

_c3 = 'int s(int v[], int n) {\n    if (n == 0) return 0;\n    return ___;\n}'
_o3 = ['v[n - 1] + s(v, n - 1)', 'v[n] + s(v, n - 1)', 'v[0] + s(v, n - 1)', 's(v, n - 1)']
g('Subprogramul s trebuie să întoarcă suma primelor n elemente ale vectorului v (indexat de la 0). Ce se scrie în locul punctelor?',
  _o3, 0,
  'Ultimul dintre primele n elemente este v[n − 1]; v[n] este deja în afara lor.', 'medie',
  cod=_c3.replace('___', '...'), py=lambda: pick(_c3, _o3, 'int v[] = {3, 5, 9, 4, 1}; cout << s(v, 5) << " " << s(v, 2);', '22 8'))

_c4 = 'bool p(char s[], int i, int j) {\n    if (i >= j) return true;\n    if (s[i] != s[j]) return false;\n    return ___;\n}'
_o4 = ['p(s, i + 1, j - 1)', 'p(s, i + 1, j)', 'p(s, i, j - 1)', 'true']
g('Apelul p(s, 0, strlen(s) − 1) trebuie să verifice dacă șirul s este palindrom. Ce se scrie în locul punctelor?',
  _o4, 0,
  'Primul și ultimul caracter sunt egale, deci se verifică restul: de la i + 1 la j − 1. Cu true, „abca” ar ieși palindrom.', 'medie',
  cod=_c4.replace('___', '...'),
  py=lambda: pick(_c4, _o4, 'const char *t[] = {"aba", "abca", "abba", "abcda", "aab", "x"}; for (auto w : t) { char s[20]; strcpy(s, w); cout << p(s, 0, strlen(s) - 1); }', '101001'))

_c6 = 'void f(int n) {\n    if (___) {\n        f(n / 10);\n        cout << n % 10;\n    }\n}'
_o6 = ['n > 0', 'n > 9', 'n == 0', 'n % 10 > 0']
g('Apelul f(n), pentru n > 0, trebuie să afișeze cifrele lui n, în ordine, de la prima la ultima. Ce se scrie în locul punctelor?',
  _o6, 0,
  'Se continuă cât timp mai sunt cifre. Cu n > 9 s-ar pierde prima cifră, iar n % 10 > 0 s-ar opri la prima cifră 0 (de exemplu la 105).', 'medie',
  cod=_c6.replace('___', '...'), py=lambda: pick(_c6, _o6, 'f(105); cout << " "; f(7); cout << " "; f(2468);', '105 7 2468'))

_c8 = 'int f(int a, int b) {\n    if (b == 0) return a;\n    return f(___);\n}'
_o8 = ['b, a % b', 'a, a % b', 'a % b, b', 'a - b, a']
g('Subprogramul f trebuie să întoarcă cmmdc(a, b) prin algoritmul lui Euclid. Ce se scrie în locul punctelor?',
  _o8, 0,
  'cmmdc(a, b) = cmmdc(b, a % b), iar cmmdc(a, 0) = a. Cu „a % b, b” al doilea parametru nu scade niciodată la 0 și recursia nu se oprește.', 'grea',
  cod=_c8.replace('___', '...'), py=lambda: pick(_c8, _o8, 'cout << f(48, 18) << " " << f(17, 5) << " " << f(12, 36) << " " << f(100, 75);', '6 1 12 25'))

_c9 = 'int f(int n) {\n    if (n == 0) return 0;\n    return ___;\n}'
_o9 = ['n % 10 + f(n / 10)', 'n / 10 + f(n % 10)', 'n % 10 + f(n % 10)', 'f(n / 10)']
g('Subprogramul f trebuie să întoarcă suma cifrelor lui n. Ce se scrie în locul punctelor?',
  _o9, 0,
  'Ultima cifră, n % 10, plus suma cifrelor numărului fără ea, n / 10. Cu f(n % 10) parametrul nu mai scade la 0 și recursia nu se oprește.', 'ușoară',
  cod=_c9.replace('___', '...'), py=lambda: pick(_c9, _o9, 'cout << f(1234) << " " << f(7) << " " << f(905);', '10 7 14'))

_c10 = 'int f(int n) {\n    if (___) return 1;\n    return f(n - 1) + f(n - 2);\n}'
_o10 = ['n <= 2', 'n == 1', 'n == 0', 'n < 2']
g('Subprogramul f trebuie să întoarcă al n-lea termen al șirului 1, 1, 2, 3, 5, 8, … (n ≥ 1). Ce se scrie în locul punctelor?',
  _o10, 0,
  'Primii doi termeni sunt 1. Cu n == 1, f(2) ar apela f(0), apoi f(−1)… fără oprire. Cu n < 2, f(2) = f(1) + f(0) = 2, greșit.', 'ușoară',
  cod=_c10.replace('___', '...'), py=lambda: pick(_c10, _o10, 'for (int i = 1; i <= 7; i++) cout << f(i) << " ";', '1 1 2 3 5 8 13'))

_c11 = 'int f(int a, int b) {\n    if (___) return a;\n    if (a > b) return f(a - b, b);\n    return f(a, b - a);\n}'
_o11 = ['a == b', 'a == 0', 'a < b', 'a > b']
g('Subprogramul f trebuie să întoarcă cmmdc(a, b), pentru a, b > 0, prin scăderi repetate. Ce se scrie în locul punctelor?',
  _o11, 0,
  'Prin scăderi, numerele rămân pozitive și se opresc când devin egale; atunci acea valoare e cmmdc. a nu ajunge niciodată la 0, iar cu a < b sau a > b recursia s-ar opri prea devreme.', 'ușoară',
  cod=_c11.replace('___', '...'), py=lambda: pick(_c11, _o11, 'cout << f(36, 24) << " " << f(7, 5) << " " << f(10, 10) << " " << f(9, 27);', '12 1 10 9'))

_c12 = 'int f(int n) {\n    if (n == 0) return 0;\n    if (___) return 1 + f(n / 10);\n    return f(n / 10);\n}'
_o12 = ['n % 2 == 0', 'n % 10 == 0', 'n / 10 % 2 == 0', 'n % 2 == 1']
g('Subprogramul f trebuie să întoarcă numărul de cifre pare ale lui n (n > 0). Ce se scrie în locul punctelor?',
  _o12, 0,
  'Ultima cifră are aceeași paritate ca n, deci n % 2 == 0 e totuna cu n % 10 % 2 == 0. n % 10 == 0 ar număra doar zerourile.', 'ușoară',
  cod=_c12.replace('___', '...'), py=lambda: pick(_c12, _o12, 'cout << f(2468) << f(1357) << f(1203) << f(5);', '4020'))

_c13 = 'int f(int n, int r) {\n    if (n == 0) return r;\n    return f(n / 10, ___);\n}'
_o13 = ['r * 10 + n % 10', 'r + n % 10', 'r * 10 + n / 10', 'n % 10 * 10 + r']
g('Apelul f(n, 0) trebuie să întoarcă oglinditul lui n (de exemplu 4321 pentru 1234). Ce se scrie în locul punctelor?',
  _o13, 0,
  'r ține cifrele deja mutate; noua cifră n % 10 se adaugă la dreapta lui: r · 10 + n % 10.', 'medie',
  cod=_c13.replace('___', '...'), py=lambda: pick(_c13, _o13, 'cout << f(1234, 0) << " " << f(560, 0) << " " << f(8, 0);', '4321 65 8'))

_c14 = 'int m(int v[], int n) {\n    if (___) return v[0];\n    int x = m(v, n - 1);\n    if (x > v[n - 1]) return x;\n    return v[n - 1];\n}'
_o14 = ['n == 1', 'n == 2', 'n > 1', 'v[0] > v[1]']
g('Subprogramul m trebuie să întoarcă maximul primelor n elemente ale vectorului v (n ≥ 1, indexat de la 0). Ce se scrie în locul punctelor?',
  _o14, 0,
  'Un singur element este propriul maxim. Cu n == 2, v[1] nu ar fi comparat niciodată.', 'medie',
  cod=_c14.replace('___', '...'), py=lambda: pick(_c14, _o14, 'int v[] = {3, 9, 4, 1, 7}; int w[] = {2, 5}; cout << m(v, 5) << " " << m(w, 2) << " " << m(v, 1);', '9 5 3'))

_c15 = 'void f(int v[], int n) {\n    if (n > 0) {\n        ___\n    }\n}'
_o15 = ['cout << v[n - 1] << " "; f(v, n - 1);', 'f(v, n - 1); cout << v[n - 1] << " ";',
        'cout << v[n] << " "; f(v, n - 1);', 'f(v, n - 1); cout << v[n] << " ";']
g('Apelul f(v, n) trebuie să afișeze elementele v[0], …, v[n − 1] în ordine inversă, de la ultimul la primul. Ce se scrie în locul punctelor?',
  _o15, 0,
  'Ultimul element este v[n − 1] și trebuie afișat primul, deci înaintea autoapelului. Afișat după autoapel, ordinea ar fi cea normală.', 'medie',
  cod=_c15.replace('___', '...'), py=lambda: pick(_c15, _o15, 'int v[] = {1, 2, 3, 4}; f(v, 4);', '4 3 2 1'))

_c16 = 'int f(char s[]) {\n    if (s[0] == 0) return 0;\n    return (strchr("aeiou", s[0]) != 0) + ___;\n}'
_o16 = ['f(s + 1)', 'f(s)', 'f(s - 1)', 'f(s[1])']
g('Subprogramul f trebuie să întoarcă numărul de vocale ale șirului s (litere mici). Ce se scrie în locul punctelor?',
  _o16, 0,
  's + 1 este adresa caracterului următor, deci șirul fără primul caracter. f(s) nu avansează, iar f(s[1]) nu se compilează: s[1] e un caracter, nu un șir.', 'medie',
  cod=_c16.replace('___', '...'), py=lambda: pick(_c16, _o16, 'char a[] = "informatica", b[] = "xyz"; cout << f(a) << f(b);', '50'))

_c17 = 'bool p(int n) {\n    if (n == 1) return true;\n    if (___) return false;\n    return p(n / 2);\n}'
_o17 = ['n % 2 == 1', 'n % 2 == 0', 'n == 0', 'n > 2']
g('Subprogramul p trebuie să verifice dacă n ≥ 1 este o putere a lui 2. Ce se scrie în locul punctelor?',
  _o17, 0,
  'O putere a lui 2 se împarte exact la 2 până la 1. Dacă pe drum apare un număr impar mai mare ca 1, nu este putere a lui 2.', 'medie',
  cod=_c17.replace('___', '...'), py=lambda: pick(_c17, _o17, 'for (int n = 1; n <= 20; n++) cout << p(n);', '11010001000000010000'))

_c18 = 'bool p(int n, int d) {\n    if (d * d > n) return true;\n    if (n % d == 0) return false;\n    return ___;\n}'
_o18 = ['p(n, d + 1)', 'p(n, d + 2)', 'p(n + 1, d)', 'p(n / d, d)']
g('Apelul p(n, 2), pentru n ≥ 2, trebuie să verifice dacă n este prim. Ce se scrie în locul punctelor?',
  _o18, 0,
  'Se încearcă pe rând divizorii 2, 3, 4, … până la √n. Cu d + 2 s-ar sări 3, 5, 7: 9 ar ieși prim.', 'medie',
  cod=_c18.replace('___', '...'), py=lambda: pick(_c18, _o18, 'for (int n = 2; n <= 30; n++) if (p(n, 2)) cout << n << " ";', '2 3 5 7 11 13 17 19 23 29'))

_c19 = 'void f(int n, int &k) {\n    if (n > 0) {\n        if (n % 10 == 0) ___;\n        f(n / 10, k);\n    }\n}'
_o19 = ['k++', 'k = 1', 'n++', 'return']
g('După int k = 0; f(n, k); variabila k trebuie să fie numărul de cifre 0 ale lui n > 0. Ce se scrie în locul punctelor?',
  _o19, 0,
  'k este prin referință, deci toate apelurile cresc aceeași variabilă. k = 1 ar spune doar dacă există un zero, iar return ar opri numărarea.', 'medie',
  cod=_c19.replace('___', '...'), py=lambda: pick(_c19, _o19, 'int k = 0; f(1020300, k); int j = 0; f(5, j); cout << k << j;', '40'))

_c20 = 'int c(int v[], int st, int dr, int x) {\n    if (st > dr) return 0;\n    int m = (st + dr) / 2;\n    if (v[m] == x) return 1;\n    if (x < v[m]) return c(v, st, m - 1, x);\n    return c(___, x);\n}'
_o20 = ['v, m + 1, dr', 'v, m, dr', 'v, st, m - 1', 'v, m + 1, st']
g('Apelul c(v, 0, n − 1, x) trebuie să caute binar x în vectorul crescător v și să întoarcă 1 dacă îl găsește, 0 altfel. Ce se scrie în locul punctelor?',
  _o20, 0,
  'x > v[m], deci x poate fi doar la dreapta lui m: în v[m + 1..dr]. Cu m în loc de m + 1, intervalul poate să nu mai scadă (st = dr = m) și recursia nu se oprește.', 'grea',
  cod=_c20.replace('___', '...'), py=lambda: pick(_c20, _o20, 'int v[] = {2, 5, 8, 12, 16, 23, 38}; for (int x : {2, 23, 38, 7, 40, 1}) cout << c(v, 0, 6, x);', '111000'))

_c21 = "void h(int n, char a, char b, char c) {\n    if (n > 0) {\n        h(n - 1, a, c, b);\n        cout << a << c << ' ';\n        h(___);\n    }\n}"
_o21 = ['n - 1, b, a, c', 'n - 1, a, b, c', 'n - 1, c, a, b', 'n - 1, b, c, a']
g("Apelul h(n, 'a', 'b', 'c') trebuie să afișeze mutările pentru Turnurile din Hanoi: n discuri de pe tija a pe tija c, folosind tija b. Ce se scrie în locul punctelor?",
  _o21, 0,
  'Cele n − 1 discuri mutate pe b trebuie duse acum de pe b pe c, folosind a ca tijă auxiliară: h(n − 1, b, a, c).', 'grea',
  cod=_c21.replace('___', '...'), py=lambda: pick(_c21, _o21, "h(2, 'a', 'b', 'c'); cout << '|'; h(3, 'a', 'b', 'c');", 'ab ac bc |ac ab cb ac ba bc ac'))

# =============================================================================
sec('Referință, variabile globale și recursivitate indirectă',
    'Ce se schimbă când un parametru e transmis prin referință sau când apelurile folosesc o variabilă globală; subprograme care se apelează unul pe altul. Verificate rulând codul.')

g('Ce se afișează la executarea secvenței: int a = 3; f(a); ?',
  ['000', '210', '012', '321'], 0,
  'x este prin referință, deci toate apelurile lucrează cu variabila a. Ea scade 3 → 2 → 1 → 0, apoi fiecare apel, la revenire, afișează valoarea ei actuală: 0.', 'medie',
  cod='void f(int &x) {\n    if (x > 0) {\n        x--;\n        f(x);\n        cout << x;\n    }\n}', main='int a = 3; f(a);')

g('Ce se afișează la executarea secvenței: int a = 3; f(a); ?',
  ['012', '000', '210', '123'], 0,
  'x este prin valoare: fiecare apel are copia lui. Apelurile au, după decrementare, x = 2, 1, 0, iar afișarea se face la revenire: întâi 0, apoi 1, apoi 2.', 'medie',
  cod='void f(int x) {\n    if (x > 0) {\n        x--;\n        f(x);\n        cout << x;\n    }\n}', main='int a = 3; f(a);')

g('Ce se afișează la executarea secvenței: int s = 0; f(1234, s); cout << s; ?',
  ['4321', '1234', '10', '0'], 0,
  's este prin referință: fiecare apel îi adaugă ultima cifră a lui n la dreapta: 4, 43, 432, 4321.', 'medie',
  cod='void f(int n, int &s) {\n    if (n != 0) {\n        s = s * 10 + n % 10;\n        f(n / 10, s);\n    }\n}', main='int s = 0; f(1234, s); cout << s;')

g('Variabila s este globală și are inițial valoarea 0. Ce valoare are s după apelul f(7)?',
  ['12', '16', '4', '10'], 0,
  'Se adună 7, 5, 3, 1 (16), iar fiecare dintre cele patru apeluri care au adunat scade 1 la revenire: 16 − 4 = 12.', 'medie',
  cod='int s = 0;\nvoid f(int n) {\n    if (n > 0) {\n        s += n;\n        f(n - 2);\n        s -= 1;\n    }\n}', main='f(7); cout << s;')

g('Ce valoare are f(7)?',
  ['0', '1', '7', '6'], 0,
  'f și g se apelează alternativ, scăzând n cu 1: f(7) → g(6) → f(5) → g(4) → f(3) → g(2) → f(1) → g(0) = 0. f(n) întoarce 1 doar pentru n par.', 'medie',
  cod='int g(int n);\nint f(int n) {\n    if (n == 0) return 1;\n    return g(n - 1);\n}\nint g(int n) {\n    if (n == 0) return 0;\n    return f(n - 1);\n}', main='cout << f(7);')

g('Ce se afișează la apelul a(10)?',
  ['104139', '1041', '931410', '10439'], 0,
  'a(10) afișează 10 și apelează b(9) → a(4) afișează 4 și apelează b(3) → a(1) afișează 1, b(0) nu face nimic. La revenire b(3) afișează 3, apoi b(9) afișează 9.', 'grea',
  cod='void b(int n);\nvoid a(int n) {\n    if (n > 0) {\n        cout << n;\n        b(n - 1);\n    }\n}\nvoid b(int n) {\n    if (n > 0) {\n        a(n / 2);\n        cout << n;\n    }\n}', main='a(10);')

# =============================================================================
sec('Funcții definite printr-o formulă', 'Funcții date matematic, ca în enunțurile de grilă, calculate de jos în sus. Verificate rulând codul.')

g('Se consideră funcția f(n) = 1 pentru n = 0 și f(n) = 2 · f(n − 1) + 1 pentru n > 0. Ce valoare are f(5)?',
  ['63', '31', '11', '64'], 0,
  'f(1) = 3, f(2) = 7, f(3) = 15, f(4) = 31, f(5) = 63; în general f(n) = 2ⁿ⁺¹ − 1.', 'ușoară',
  cod='int f(int n) {\n    if (n == 0) return 1;\n    return 2 * f(n - 1) + 1;\n}', main='cout << f(5);')

g('Se consideră C(n, k) = 1 dacă k = 0 sau k = n, iar altfel C(n, k) = C(n − 1, k − 1) + C(n − 1, k). Ce valoare are C(6, 2)?',
  ['15', '12', '30', '6'], 0,
  'Este triunghiul lui Pascal: C(6, 2) = combinări de 6 luate câte 2 = 6 · 5 / 2 = 15.', 'medie',
  cod='int C(int n, int k) {\n    if (k == 0 || k == n) return 1;\n    return C(n - 1, k - 1) + C(n - 1, k);\n}', main='cout << C(6, 2);')

g('Se consideră f(n) = n − 10 dacă n > 100, iar altfel f(n) = f(f(n + 11)). Ce valoare are f(95)?',
  ['91', '85', '106', '95'], 0,
  'Este funcția 91 a lui McCarthy: pentru orice n ≤ 100, f(n) = 91. De exemplu f(100) = f(f(111)) = f(101) = 91.', 'grea',
  cod='int f(int n) {\n    if (n > 100) return n - 10;\n    return f(f(n + 11));\n}', main='cout << f(95);')

# =============================================================================
sec('Greșeli frecvente', 'Recursii care nu se opresc, autoapeluri greșite, return uitat și recursii prea lente.')

g('Ce se întâmplă la apelul f(3)?',
  ['Recursia nu se oprește: apelurile continuă cu valori negative până se umple stiva',
   'Întoarce 6',
   'Întoarce 0',
   'Programul nu se compilează'], 0,
  'Lipsește condiția de oprire: f(3) → f(2) → f(1) → f(0) → f(−1) → … Compilatorul acceptă programul, eroarea apare la executare.', 'ușoară',
  cod='int f(int n) {\n    return n * f(n - 1);\n}')

g('Pentru care dintre apeluri subprogramul f se oprește?',
  ['f(6)', 'f(5)', 'f(7)', 'f(-2)'], 0,
  'Oprirea are loc doar la n == 0, iar n scade din 2 în 2: din 6 se ajunge la 4, 2, 0. Din număr impar sau negativ se trece pe lângă 0 și recursia nu se mai termină.', 'medie',
  cod='void f(int n) {\n    if (n == 0) return;\n    cout << n;\n    f(n - 2);\n}')

g('Ce se întâmplă la apelul f(3)?',
  ['Se afișează 3 la nesfârșit, până se umple stiva',
   'Se afișează 321',
   'Se afișează 3',
   'Se afișează 32'], 0,
  'f(n--) transmite valoarea lui n de dinainte de decrementare, deci fiecare autoapel primește tot 3. Corect este f(n − 1).', 'medie',
  cod='void f(int n) {\n    if (n > 0) {\n        cout << n;\n        f(n--);\n    }\n}')

