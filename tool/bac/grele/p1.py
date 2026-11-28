# Subiectul III.1: subprograms, harder than the papers
import math, random, itertools
from bisect import bisect_right

R = random.Random(1827)
P = []


def sub(**k):
    k['kind'] = 'sub'
    P.append(k)


def factor(n):
    f, d = {}, 2
    while d * d <= n:
        while n % d == 0:
            f[d] = f.get(d, 0) + 1
            n //= d
        d += 1
    if n > 1:
        f[n] = f.get(n, 0) + 1
    return f


# 1 ------------------------------------------------------------------
def b_baza(inp):
    n = int(inp)
    for x in range(2, math.isqrt(n) + 1):
        p = x
        while p < n:
            p *= x
        if p == n:
            return str(x)
    return str(n)


sub(id='3050', title='Cea mai mică bază a unei puteri',
    antet='int baza(int n)',
    cerinta='Orice număr natural n > 1 se poate scrie ca o putere xᵏ, cu x și k numere naturale nenule (de exemplu, cu x = n și k = 1). Subprogramul baza are un singur parametru, n, prin care primește un număr natural din intervalul [2, 10⁹]. Subprogramul returnează cea mai mică valoare x pentru care există un număr natural nenul k astfel încât xᵏ = n.',
    input='Numărul natural n.', output='Valoarea returnată de baza(n).',
    constraints=['2 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 5184 subprogramul returnează 72: 5184 = 2⁶ · 3⁴ = (2³ · 3²)² = 72², și nu există o bază mai mică (5184 nu e cub, nici puterea a patra, a șasea etc. a unui număr natural).',
    hint='Descompune n în factori primi: n = p₁^e₁ · p₂^e₂ · … Ca n să fie o putere k, k trebuie să dividă toți exponenții, deci cel mai mare k posibil este g = cmmdc(e₁, e₂, …). Baza cea mai mică este p₁^(e₁/g) · p₂^(e₂/g) · …',
    motiv='Nu ajunge să încerci bazele: trebuie văzut că exponentul maxim este cmmdc-ul exponenților din descompunerea în factori primi, apoi refăcută baza.',
    code=r'''#include <iostream>
using namespace std;
int baza(int n) {
    int prim[32], exp[32], k = 0;
    for (int d = 2; d * d <= n; d++)
        if (n % d == 0) {
            prim[k] = d;
            exp[k] = 0;
            while (n % d == 0) {
                n = n / d;
                exp[k]++;
            }
            k++;
        }
    if (n > 1) {
        prim[k] = n;
        exp[k] = 1;
        k++;
    }
    int g = 0;
    for (int i = 0; i < k; i++) {
        int a = g, b = exp[i];
        while (b != 0) {
            int r = a % b;
            a = b;
            b = r;
        }
        g = a;
    }
    int x = 1;
    for (int i = 0; i < k; i++)
        for (int j = 0; j < exp[i] / g; j++)
            x = x * prim[i];
    return x;
}
''', main='int n;\n    cin >> n;\n    cout << baza(n);',
    tests=['5184', '2', '1024', '1000000000', '999999937', '536870912', '362797056', '999950884', '216', '72', '387420489', '248832', '900', '1000000', '961'],
    brute=b_baza,
    quiz=[
        dict(q='5184 = 2⁶ · 3⁴. Care este cel mai mare k pentru care 5184 e o putere k?', o=['2', '4', '6', '10'], a=0,
             e='k trebuie să dividă și 6, și 4, deci k = cmmdc(6, 4) = 2.'),
        dict(q='Ce returnează baza(2¹⁰ · 3⁵) = baza(248832)?', o=['12', '6', '2', '248832'], a=0,
             e='cmmdc(10, 5) = 5, deci baza este 2² · 3¹ = 12, iar 12⁵ = 248832.'),
    ])


# 2 ------------------------------------------------------------------
def b_zerouri(inp):
    n, b = map(int, inp.split())
    if n <= 400:
        f = math.factorial(n)
        z = 0
        while f % b == 0:
            f //= b
            z += 1
        return str(z)
    best = None
    for p, e in factor(b).items():
        v, q = 0, p
        while q <= n:
            v += n // q
            q *= p
        best = v // e if best is None else min(best, v // e)
    return str(best)


sub(id='3051', title='Zerourile lui n! într-o bază oarecare',
    antet='int zerouri(int n, int b)',
    cerinta='Subprogramul zerouri are doi parametri, n și b, prin care primește câte un număr natural, n din intervalul [1, 10⁹] și b din intervalul [2, 1000]. Subprogramul returnează numărul de cifre 0 cu care se termină scrierea în baza b a numărului n! = 1 · 2 · … · n.',
    input='Numerele n și b.', output='Valoarea returnată de zerouri(n, b).',
    constraints=['1 ≤ n ≤ 10⁹', '2 ≤ b ≤ 1000'],
    explicatie='Pentru n = 10 și b = 12 subprogramul returnează 4: 10! = 3628800 = 2⁸ · 3⁴ · 5² · 7 și 12 = 2² · 3. Factorii 2 ajung pentru 8 / 2 = 4 împărțiri la 12, factorii 3 pentru 4 / 1 = 4, deci 10! se împarte exact de 4 ori la 12.',
    hint='Un zero la final în baza b înseamnă o împărțire exactă la b. Descompune b = p₁^e₁ · p₂^e₂ · … Exponentul unui prim p în n! este n/p + n/p² + n/p³ + … (formula lui Legendre). Numărul de zerouri este minimul, după fiecare prim p al lui b, al valorii (exponentul lui p în n!) / e.',
    motiv='n! nu se poate calcula: trebuie descompusă baza în factori primi și aplicată formula lui Legendre pentru fiecare prim, apoi luat minimul.',
    code=r'''#include <iostream>
using namespace std;
int zerouri(int n, int b) {
    int rez = -1;
    for (int p = 2; p <= b; p++)
        if (b % p == 0) {
            int e = 0;
            while (b % p == 0) {
                b = b / p;
                e++;
            }
            long long v = 0, q = n;
            while (q > 0) {
                q = q / p;
                v = v + q;
            }
            if (rez == -1 || v / e < rez) rez = v / e;
        }
    return rez;
}
''', main='int n, b;\n    cin >> n >> b;\n    cout << zerouri(n, b);',
    tests=['10 12', '10 10', '1 2', '5 7', '100 10', '100 16', '25 1000', '1000000000 10', '1000000000 2', '1000000000 997', '999999999 1000', '123456789 720', '300 991', '50 36', '1000000000 961'],
    brute=b_zerouri,
    quiz=[
        dict(q='Câte zerouri are la final 100! în baza 10?', o=['24', '20', '10', '25'], a=0,
             e='Exponentul lui 5 în 100! este 100/5 + 100/25 = 20 + 4 = 24; al lui 2 e mult mai mare, deci 24.'),
        dict(q='Pentru baza 16 = 2⁴, de ce împarți exponentul lui 2 din n! la 4?', o=['Fiecare zero în baza 16 consumă patru factori 2', 'Pentru că 16 are 4 divizori', 'Ca să nu depășească int', 'Nu se împarte'], a=0,
             e='O împărțire la 16 scoate 2⁴ din n!, deci zerourile sunt (exponentul lui 2) / 4, rotunjit în jos.'),
    ])


# 3 ------------------------------------------------------------------
def b_extreme(inp):
    k, s = map(int, inp.split())
    if k <= 6:
        good = [x for x in range(10 ** (k - 1) if k > 1 else 1, 10 ** k) if sum(map(int, str(x))) == s]
        return f'{min(good)} {max(good)}' if good else '-1 -1'
    if s > 9 * k:
        return '-1 -1'
    # smallest: fill from the right with nines, the first digit gets at least 1
    d = [0] * k
    r = s - 1
    for i in range(k - 1, 0, -1):
        d[i] = min(9, r)
        r -= d[i]
    d[0] = 1 + r
    mn = int(''.join(map(str, d)))
    nines, rest = divmod(s, 9)
    mx = '9' * nines + (str(rest) if rest else '')
    mx = int(mx + '0' * (k - len(mx)))
    return f'{mn} {mx}'


sub(id='3052', title='Cel mai mic și cel mai mare număr cu suma cifrelor dată',
    antet='void extreme(int k, int s, long long &mn, long long &mx)',
    cerinta='Subprogramul extreme are patru parametri:\n• k și s, prin care primește câte un număr natural, k din intervalul [1, 18] și s din intervalul [1, 200];\n• mn și mx, prin care furnizează cel mai mic, respectiv cel mai mare număr natural care are exact k cifre și suma cifrelor egală cu s. Dacă nu există niciun astfel de număr, mn și mx primesc valoarea -1.',
    input='Numerele k și s.', output='Valorile mn și mx, separate printr-un spațiu.',
    constraints=['1 ≤ k ≤ 18', '1 ≤ s ≤ 200'],
    explicatie='Pentru k = 4 și s = 20 se obțin mn = 1199 și mx = 9920.',
    hint='Pentru maxim, pune pe fiecare poziție, de la stânga, cea mai mare cifră posibilă: min(9, suma rămasă). Pentru minim, pune pe fiecare poziție, de la stânga, cea mai mică cifră c (prima cel puțin 1) pentru care restul sumei încă încape în pozițiile rămase: suma rămasă − c ≤ 9 · (pozițiile rămase). Nu există soluție dacă s > 9 · k. 18 cifre încap în long long.',
    motiv='Două construcții greedy diferite, iar cea pentru minim cere condiția că restul sumei mai încape în cifrele rămase; enumerarea numerelor de 18 cifre e imposibilă.',
    code=r'''#include <iostream>
using namespace std;
void extreme(int k, int s, long long &mn, long long &mx) {
    if (s > 9 * k) {
        mn = mx = -1;
        return;
    }
    mn = 0;
    int r = s;
    for (int i = 1; i <= k; i++) {
        int c = 0;
        if (i == 1) c = 1;
        while (r - c > 9 * (k - i)) c++;
        mn = mn * 10 + c;
        r = r - c;
    }
    mx = 0;
    r = s;
    for (int i = 1; i <= k; i++) {
        int c = 9;
        if (r < 9) c = r;
        mx = mx * 10 + c;
        r = r - c;
    }
}
''', main='int k, s;\n    long long mn, mx;\n    cin >> k >> s;\n    extreme(k, s, mn, mx);\n    cout << mn << " " << mx;',
    tests=['4 20', '1 5', '1 10', '3 1', '2 18', '2 19', '5 9', '6 54', '18 1', '18 162', '18 163', '18 100', '10 3', '17 80', '12 109'],
    brute=b_extreme,
    quiz=[
        dict(q='Care este cel mai mic număr de 3 cifre cu suma cifrelor 20?', o=['299', '389', '992', '1199'], a=0,
             e='Prima cifră trebuie să fie cel puțin 20 − 18 = 2, ca restul de 18 să încapă în două cifre de 9: 299.'),
        dict(q='Când nu există niciun număr de k cifre cu suma cifrelor s (s ≥ 1)?', o=['Când s > 9 · k', 'Când s > k', 'Când s este impar', 'Există mereu'], a=0,
             e='Cea mai mare sumă posibilă a k cifre este 9 · k.'),
    ])


# 4 ------------------------------------------------------------------
def b_urmator(inp):
    n = int(inp)
    s = str(n)
    if len(s) <= 8:
        c = sorted(int(''.join(p)) for p in set(itertools.permutations(s)) if p[0] != '0')
        i = bisect_right(c, n)
        return str(c[i]) if i < len(c) else '-1'
    d = list(s)
    i = len(d) - 2
    while i >= 0 and d[i] >= d[i + 1]:
        i -= 1
    if i < 0:
        return '-1'
    j = len(d) - 1
    while d[j] <= d[i]:
        j -= 1
    d[i], d[j] = d[j], d[i]
    d[i + 1:] = reversed(d[i + 1:])
    return ''.join(d)


sub(id='3053', title='Următorul număr cu aceleași cifre',
    antet='long long urmator(long long n)',
    cerinta='Subprogramul urmator are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10¹⁸). Subprogramul returnează cel mai mic număr natural strict mai mare decât n, care are exact aceleași cifre ca n, fiecare de același număr de ori, sau -1 dacă nu există un astfel de număr.',
    input='Numărul natural n.', output='Valoarea returnată de urmator(n).',
    constraints=['1 ≤ n < 10¹⁸'],
    explicatie='Pentru n = 534976 subprogramul returnează 536479. Pentru n = 4321 returnează -1, cifrele fiind deja în ordinea cea mai mare.',
    hint='Privește cifrele de la dreapta. Găsește prima cifră (de la dreapta) mai mică decât vecina ei din dreapta: în 534976 e 4. Din cifrele aflate la dreapta ei, alege cea mai mică cifră mai mare decât ea (6) și interschimbă-le: 536974. Apoi cifrele de după poziție se pun în ordine crescătoare: 536479. Dacă nu există o astfel de cifră, răspunsul e -1.',
    motiv='Este algoritmul „permutarea următoare” aplicat pe cifrele unui număr de până la 18 cifre: trebuie găsit pivotul, înlocuitorul lui și inversată coada, nu încercate numerele pe rând.',
    code=r'''#include <iostream>
using namespace std;
long long urmator(long long n) {
    int c[20] = {0}, k = 0;
    while (n > 0) {
        c[k++] = n % 10; // c[0] este ultima cifră
        n = n / 10;
    }
    int i = 1;
    while (i < k && c[i] >= c[i - 1]) i++;
    if (i == k) return -1;
    int j = 0;
    while (c[j] <= c[i]) j++;
    int t = c[i];
    c[i] = c[j];
    c[j] = t;
    for (int a = 0, b = i - 1; a < b; a++, b--) {
        t = c[a];
        c[a] = c[b];
        c[b] = t;
    }
    long long r = 0;
    for (int p = k - 1; p >= 0; p--) r = r * 10 + c[p];
    return r;
}
''', main='long long n;\n    cin >> n;\n    cout << urmator(n);',
    tests=['534976', '4321', '7', '12', '1020', '115', '1000', '987654321987654321', '999999999999999998', '123456789123456789', '199999999999999999', '210', '1342', '111111111111111111', '597443210'],
    brute=b_urmator,
    quiz=[
        dict(q='Care este următorul număr cu aceleași cifre ca 1342?', o=['1423', '1432', '2134', '1324'], a=0,
             e='Pivotul este 3 (3 < 4). Cea mai mică cifră mai mare decât 3 din dreapta lui este 4: 1432, apoi coada „32” în ordine crescătoare: 1423.'),
        dict(q='De ce după interschimbare cifrele din dreapta pivotului se pun în ordine crescătoare?', o=['Ca numărul obținut să fie cel mai mic dintre cele mai mari decât n', 'Ca suma cifrelor să rămână aceeași', 'Ca să nu apară zerouri în față', 'Nu e nevoie'], a=0,
             e='Prefixul e deja cel mai mic posibil mai mare; coada trebuie să fie cea mai mică, adică crescătoare.'),
    ])


# 5 ------------------------------------------------------------------
def b_zeck(inp):
    n = int(inp)
    f = [1, 2]
    while f[-1] + f[-2] <= n:
        f.append(f[-1] + f[-2])
    # the representation is unique: check the greedy one is valid
    out = []
    for i in range(len(f) - 1, -1, -1):
        if f[i] <= n:
            out.append(i)
            n -= f[i]
    assert n == 0 and all(a - b >= 2 for a, b in zip(out, out[1:]))
    return ' '.join(str(f[i]) for i in out)


sub(id='3054', title='Descompunerea în termeni Fibonacci neconsecutivi',
    antet='void zeckendorf(long long n)',
    cerinta='Se consideră șirul lui Fibonacci 1, 2, 3, 5, 8, 13, …, în care fiecare termen, începând cu al treilea, este suma celor doi termeni dinaintea lui. Orice număr natural nenul se poate scrie, într-un singur mod, ca sumă de termeni distincți ai acestui șir, printre care nu există doi termeni aflați pe poziții consecutive în șir.\n\nSubprogramul zeckendorf are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10¹⁸]. Subprogramul afișează pe ecran termenii acestei sume, în ordine strict descrescătoare, separați prin câte un spațiu.',
    input='Numărul natural n.', output='Termenii sumei, descrescător.',
    constraints=['1 ≤ n ≤ 10¹⁸'],
    explicatie='Pentru n = 100 se afișează 89 8 3 (100 = 89 + 8 + 3; 89, 8 și 3 nu sunt vecini în șir).',
    hint='Generează termenii șirului până la n, apoi parcurge-i de la cel mai mare: dacă un termen e cel mult cât a rămas din n, afișează-l și scade-l. Alegerea lacomă nu ia niciodată doi termeni vecini. Atenție la depășire: calculează termenul următor doar dacă f[k−1] ≤ n − f[k−2].',
    motiv='Cere demonstrarea (sau măcar intuirea) faptului că alegerea lacomă produce exact descompunerea fără termeni vecini, plus atenție la depășirea lui long long aproape de 10¹⁸.',
    code=r'''#include <iostream>
using namespace std;
void zeckendorf(long long n) {
    long long f[100];
    int k = 2;
    f[0] = 1;
    f[1] = 2;
    while (f[k - 1] <= n - f[k - 2]) {
        f[k] = f[k - 1] + f[k - 2];
        k++;
    }
    for (int i = k - 1; i >= 0 && n > 0; i--)
        if (f[i] <= n) {
            cout << f[i] << " ";
            n = n - f[i];
        }
}
''', main='long long n;\n    cin >> n;\n    zeckendorf(n);',
    tests=['100', '1', '2', '4', '12', '33', '1000', '999999', '1000000000000000000', '679891637638612258', '420196140727489673', '123456789012345678', '64', '88'],
    brute=b_zeck,
    quiz=[
        dict(q='Care este descompunerea lui 12?', o=['8 3 1', '8 4', '5 5 2', '8 2 2'], a=0,
             e='Cel mai mare termen ≤ 12 este 8, rămâne 4; cel mai mare ≤ 4 este 3, rămâne 1.'),
        dict(q='De ce condiția de oprire e f[k−1] ≤ n − f[k−2] și nu f[k−1] + f[k−2] ≤ n?', o=['Ca adunarea să nu depășească long long', 'Sunt echivalente și ca rezultat, și ca risc', 'Pentru viteză', 'Ca șirul să înceapă cu 1, 2'], a=0,
             e='Pentru n aproape de 10¹⁸, suma a doi termeni ar putea trece peste limita lui long long; scăderea nu poate.'),
    ])


# 6 ------------------------------------------------------------------
def b_fractie(inp):
    a, b = map(int, inp.split())
    q, r = divmod(a, b)
    if r == 0:
        return str(q)
    g = math.gcd(r, b)
    r2, b2 = r // g, b // g
    pre = 0
    m = b2
    while m % 2 == 0 or m % 5 == 0:
        if m % 2 == 0:
            m //= 2
        if m % 5 == 0:
            m //= 5
    # the pre-period length is the larger of the exponents of 2 and 5
    e2 = e5 = 0
    t = b2
    while t % 2 == 0:
        t //= 2; e2 += 1
    while t % 5 == 0:
        t //= 5; e5 += 1
    pre = max(e2, e5)
    per = 0
    if m > 1:
        per, x = 1, 10 % m
        while x != 1:
            x = x * 10 % m
            per += 1
    digits = []
    x = r
    for _ in range(pre + per):
        x *= 10
        digits.append(str(x // b))
        x %= b
    s = ''.join(digits)
    return f'{q}.{s[:pre]}' + (f'({s[pre:]})' if per else '')


sub(id='3055', title='Fracția zecimală periodică',
    antet='void fractie(int a, int b)',
    cerinta='Subprogramul fractie are doi parametri, a și b, prin care primește câte un număr natural, a din intervalul [0, 10⁹] și b din intervalul [1, 10⁵]. Subprogramul afișează pe ecran valoarea fracției a / b scrisă ca număr zecimal: partea întreagă, apoi, dacă fracția nu este un număr natural, simbolul punct (.) urmat de zecimale. Dacă fracția este periodică, perioada se scrie o singură dată, între paranteze rotunde, imediat după partea neperiodică, ca în exemplu.',
    input='Numerele a și b.', output='Fracția a / b în scriere zecimală.',
    constraints=['0 ≤ a ≤ 10⁹', '1 ≤ b ≤ 10⁵'],
    explicatie='Pentru a = 1 și b = 6 se afișează 0.1(6); pentru a = 22 și b = 7 se afișează 3.(142857); pentru a = 1 și b = 4 se afișează 0.25.',
    hint='Fă împărțirea „de mână”: restul r devine r · 10, cifra este r · 10 / b, noul rest r · 10 % b. Resturile sunt mai mici decât b, deci la un moment dat un rest se repetă (sau devine 0). Ține pentru fiecare rest poziția zecimalei la care a apărut prima dată: când reapare, perioada începe la acea poziție.',
    motiv='Cere simularea împărțirii cu memorarea poziției fiecărui rest; detectarea începutului perioadei (și cazul fracțiilor mixte, ca 0.1(6)) e partea grea.',
    code=r'''#include <iostream>
using namespace std;
void fractie(int a, int b) {
    static int poz[100000];
    static char cif[100001];
    cout << a / b;
    int r = a % b;
    if (r == 0) return;
    cout << ".";
    for (int i = 0; i < b; i++) poz[i] = -1;
    int k = 0;
    while (r != 0 && poz[r] == -1) {
        poz[r] = k;
        r = r * 10;
        cif[k++] = '0' + r / b;
        r = r % b;
    }
    if (r == 0) {
        for (int i = 0; i < k; i++) cout << cif[i];
    } else {
        for (int i = 0; i < poz[r]; i++) cout << cif[i];
        cout << "(";
        for (int i = poz[r]; i < k; i++) cout << cif[i];
        cout << ")";
    }
}
''', main='int a, b;\n    cin >> a >> b;\n    fractie(a, b);',
    tests=['1 6', '22 7', '1 4', '0 5', '10 5', '1 3', '1000000000 3', '1 97', '7 12', '1 1', '5 8', '123 990', '1 81', '999999999 99999', '17 280'],
    brute=b_fractie,
    quiz=[
        dict(q='Cum se scrie 7 / 12?', o=['0.58(3)', '0.(583)', '0.583', '0.5(83)'], a=0,
             e='7 / 12 = 0,58333…: zecimalele 5 și 8 nu se repetă, apoi 3 se repetă la nesfârșit.'),
        dict(q='Câte zecimale diferite pot apărea cel mult înainte ca un rest să se repete?', o=['b', '10', 'a', '9'], a=0,
             e='Resturile nenule sunt între 1 și b − 1, deci după cel mult b pași unul se repetă sau restul devine 0.'),
    ])


# 7 ------------------------------------------------------------------
_PALS = sorted({int(str(h) + str(h)[::-1][1:]) for h in range(1, 100000)} | {int(str(h) + str(h)[::-1]) for h in range(1, 100000)})


def b_pal(inp):
    a, b = map(int, inp.split())
    if b - a <= 200000:
        return str(sum(1 for x in range(a, b + 1) if str(x) == str(x)[::-1]))
    return str(bisect_right(_PALS, b) - bisect_right(_PALS, a - 1))


sub(id='3056', title='Câte palindroame are un interval',
    antet='int nrPalindroame(int a, int b)',
    cerinta='Un număr natural este palindrom dacă se citește la fel de la stânga la dreapta și de la dreapta la stânga (de exemplu 7, 44, 121, 9339).\n\nSubprogramul nrPalindroame are doi parametri, a și b, prin care primește câte un număr natural din intervalul [1, 10⁹], a ≤ b. Subprogramul returnează numărul de palindroame din intervalul [a, b].\n\nSe va utiliza un algoritm eficient: intervalul poate avea un miliard de numere, prea multe ca să fie verificate pe rând.',
    input='Numerele a și b.', output='Valoarea returnată de nrPalindroame(a, b).',
    constraints=['1 ≤ a ≤ b ≤ 10⁹'],
    explicatie='Pentru a = 10 și b = 200 subprogramul returnează 19: 11, 22, …, 99 (9 numere) și 101, 111, …, 191 (10 numere).',
    hint='Numără palindroamele din [1, x] și scade: f(b) − f(a − 1). Un palindrom de L cifre este dat de primele (L + 1) / 2 cifre, deci de L cifre sunt 9 · 10^((L+1)/2 − 1). Pentru numărul de cifre al lui x: fie h primele (L + 1) / 2 cifre ale lui x; palindroamele cu jumătatea mai mică decât h sunt h − 10^((L+1)/2 − 1), plus încă unul dacă oglindirea lui h nu trece de x.',
    motiv='Parcurgerea intervalului e prea lentă: trebuie număruți palindromii după jumătatea lor stângă, cu atenție la lungimile pare și impare și la ultimul palindrom, cel construit din cifrele lui x.',
    code=r'''#include <iostream>
using namespace std;
int nrPalindroame(int a, int b) {
    long long rez = 0;
    for (int t = 0; t < 2; t++) {
        long long x = b, cnt = 0; // palindroamele din [1, x]
        if (t == 1) x = a - 1;
        int L = 0;
        for (long long y = x; y > 0; y = y / 10) L++;
        long long p = 1; // 10 la puterea (l + 1) / 2 - 1
        for (int l = 1; l < L; l++) {
            cnt = cnt + 9 * p;
            if (l % 2 == 0) p = p * 10;
        }
        if (L > 0) {
            int h = (L + 1) / 2;
            long long jum = x;
            for (int i = 0; i < L - h; i++) jum = jum / 10;
            cnt = cnt + jum - p;
            long long pal = jum, y = jum;
            if (L % 2 == 1) y = y / 10;
            while (y > 0) {
                pal = pal * 10 + y % 10;
                y = y / 10;
            }
            if (pal <= x) cnt++;
        }
        if (t == 0) rez = rez + cnt;
        else rez = rez - cnt;
    }
    return rez;
}
''', main='int a, b;\n    cin >> a >> b;\n    cout << nrPalindroame(a, b);',
    tests=['10 200', '1 9', '1 1', '12 21', '100 999', '1 1000000000', '123456 654321', '999999999 1000000000', '1000 1000', '12321 12321', '87654321 987654321', '500000000 500000000', '1 10', '45 54', '123456789 987654321'],
    brute=b_pal,
    quiz=[
        dict(q='Câte palindroame de 4 cifre există?', o=['90', '900', '9', '100'], a=0,
             e='Un palindrom de 4 cifre e dat de primele două cifre: 10 … 99, deci 90.'),
        dict(q='De ce se calculează f(b) − f(a − 1), cu f(x) = palindroamele din [1, x]?', o=['E mai simplu de numărat până la o valoare decât într-un interval', 'Ca să nu depășească int', 'Pentru că a e mereu palindrom', 'Nu e corect'], a=0,
             e='Palindroamele din [a, b] sunt cele din [1, b] minus cele din [1, a − 1].'),
    ])


# 8 ------------------------------------------------------------------
_SEQ = ''.join(str(i) for i in range(1, 200000))


def b_cifra(inp):
    k = int(inp)
    if k <= len(_SEQ):
        return _SEQ[k - 1]

    def digits_upto(m):  # digits of 1..m
        t, L, s = 0, 1, 1
        while s * 10 <= m:
            t += 9 * s * L
            s *= 10
            L += 1
        return t + (m - s + 1) * L

    lo, hi = 1, 10 ** 15
    while lo < hi:  # first m with digits_upto(m) >= k
        mid = (lo + hi) // 2
        if digits_upto(mid) >= k:
            hi = mid
        else:
            lo = mid + 1
    return str(lo)[k - digits_upto(lo - 1) - 1]


sub(id='3057', title='A k-a cifră a șirului 123456789101112…',
    antet='int cifra(long long k)',
    cerinta='Se scriu unul după altul, fără spații, toate numerele naturale nenule, în ordine crescătoare: 1234567891011121314… Subprogramul cifra are un singur parametru, k, prin care primește un număr natural din intervalul [1, 10¹⁵]. Subprogramul returnează cifra aflată pe poziția k în acest șir (pozițiile se numerotează de la 1).',
    input='Numărul natural k.', output='Valoarea returnată de cifra(k).',
    constraints=['1 ≤ k ≤ 10¹⁵'],
    explicatie='Pentru k = 15 subprogramul returnează 2: șirul începe cu 123456789 10 11 12, iar a 15-a cifră este prima cifră a lui 12.',
    hint='Sunt 9 numere de o cifră (9 cifre), 90 de două cifre (180 de cifre), 900 de trei cifre (2700 de cifre) etc. Scade din k blocurile întregi până afli câte cifre are numărul în care cade poziția. Apoi numărul este primul de acea lungime plus (k − 1) / lungime, iar cifra este a ((k − 1) % lungime)-a din el.',
    motiv='Șirul nu poate fi construit (10¹⁵ cifre): trebuie sărit pe grupe de numere cu aceeași lungime și calculat direct numărul și cifra.',
    code=r'''#include <iostream>
using namespace std;
int cifra(long long k) {
    long long cate = 9, start = 1;
    int lung = 1;
    while (k > cate * lung) {
        k = k - cate * lung;
        cate = cate * 10;
        start = start * 10;
        lung++;
    }
    long long nr = start + (k - 1) / lung;
    int poz = (k - 1) % lung; // 0 este prima cifră a lui nr
    for (int i = 0; i < lung - 1 - poz; i++) nr = nr / 10;
    return nr % 10;
}
''', main='long long k;\n    cin >> k;\n    cout << cifra(k);',
    tests=['15', '1', '9', '10', '11', '189', '190', '2889', '2890', '1000000', '1000000000', '1000000000000000', '999999999999999', '123456789012345', '38890'],
    brute=b_cifra,
    quiz=[
        dict(q='Câte cifre au în total numerele de la 1 la 99?', o=['189', '180', '99', '198'], a=0,
             e='9 cifre pentru 1 … 9 și 90 · 2 = 180 pentru 10 … 99: 189.'),
        dict(q='Pe ce poziție începe numărul 100 în șir?', o=['190', '189', '200', '100'], a=0,
             e='Primele 189 de cifre sunt ale numerelor 1 … 99, deci 100 începe pe poziția 190.'),
    ])


# 9 ------------------------------------------------------------------
def b_gcd(inp):
    n = int(inp)
    if n <= 300000:
        return str(sum(math.gcd(i, n) for i in range(1, n + 1)))
    ds = [d for d in range(1, math.isqrt(n) + 1) if n % d == 0]
    ds = set(ds) | {n // d for d in ds}

    def phi(m):
        r = m
        for p in factor(m):
            r = r // p * (p - 1)
        return r

    return str(sum(d * phi(n // d) for d in ds))


sub(id='3058', title='Suma cmmdc-urilor cu n',
    antet='long long sumaCmmdc(int n)',
    cerinta='Subprogramul sumaCmmdc are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează suma cmmdc(1, n) + cmmdc(2, n) + … + cmmdc(n, n), unde cmmdc(x, y) este cel mai mare divizor comun al numerelor x și y.\n\nSe va utiliza un algoritm eficient din punctul de vedere al timpului de executare.',
    input='Numărul natural n.', output='Valoarea returnată de sumaCmmdc(n).',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 6 subprogramul returnează 15: cmmdc-urile lui 1, 2, 3, 4, 5, 6 cu 6 sunt 1, 2, 3, 2, 1, 6.',
    hint='cmmdc(i, n) este mereu un divizor d al lui n, iar numerele i ≤ n cu cmmdc(i, n) = d sunt exact φ(n / d) (φ = indicatorul lui Euler). Deci suma este Σ d · φ(n / d) peste divizorii d ai lui n. Funcția e multiplicativă: dacă n = p₁^e₁ · p₂^e₂ · …, suma este produsul valorilor (e + 1) · pᵉ − e · pᵉ⁻¹, calculate pentru fiecare prim.',
    motiv='Un miliard de cmmdc-uri sunt prea multe: trebuie grupate numerele după cmmdc-ul lor cu n, ceea ce cere indicatorul lui Euler și descompunerea în factori primi.',
    code=r'''#include <iostream>
using namespace std;
long long sumaCmmdc(int n) {
    long long rez = 1;
    for (int p = 2; p * p <= n; p++)
        if (n % p == 0) {
            int e = 0;
            long long pe = 1;
            while (n % p == 0) {
                n = n / p;
                e++;
                pe = pe * p;
            }
            rez = rez * ((e + 1) * pe - e * (pe / p));
        }
    if (n > 1) rez = rez * (2LL * n - 1);
    return rez;
}
''', main='int n;\n    cin >> n;\n    cout << sumaCmmdc(n);',
    tests=['6', '1', '2', '12', '97', '100', '1024', '720720', '999999937', '1000000000', '735134400', '536870912', '999999', '223092870', '29'],
    brute=b_gcd,
    quiz=[
        dict(q='Câte numere i din [1, 12] au cmmdc(i, 12) = 3?', o=['2 (3 și 9)', '4', '1', '3'], a=0,
             e='i = 3 · j cu j ≤ 4 și cmmdc(j, 4) = 1: j = 1 sau 3, deci φ(4) = 2 numere.'),
        dict(q='Cât returnează sumaCmmdc(p) pentru p prim?', o=['2p − 1', 'p', 'p + 1', '2p'], a=0,
             e='Primele p − 1 numere au cmmdc 1 cu p, iar ultimul are cmmdc p: (p − 1) + p = 2p − 1.'),
    ])


# 10 -----------------------------------------------------------------
def b_ultima(inp):
    n = int(inp)
    f = math.factorial(n)
    z, q = 0, 5
    while q <= n:
        z += n // q
        q *= 5
    return str(f // 10 ** z % 10)


sub(id='3059', title='Ultima cifră nenulă a lui n!',
    antet='int ultimaCifra(int n)',
    cerinta='Subprogramul ultimaCifra are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁵]. Subprogramul returnează ultima cifră nenulă a numărului n! = 1 · 2 · … · n.',
    input='Numărul natural n.', output='Valoarea returnată de ultimaCifra(n).',
    constraints=['1 ≤ n ≤ 10⁵'],
    explicatie='Pentru n = 10 subprogramul returnează 8: 10! = 3628800.',
    hint='Nu poți păstra doar ultima cifră a produsului: zerourile din final apar din perechi 2 · 5 și „mănâncă” informația. Scoate din fiecare factor toți factorii 2 și 5, numără câți 2 sunt în plus față de 5, înmulțește modulo 10 ce rămâne, iar la final înmulțește cu 2 de atâtea ori câți 2 au rămas fără pereche.',
    motiv='Capcana clasică: produsul modulo 10 dă 0, iar produsul modulo 10 cu zerourile tăiate pe parcurs dă rezultate greșite. Trebuie separați factorii 2 și 5.',
    code=r'''#include <iostream>
using namespace std;
int ultimaCifra(int n) {
    int doi = 0, c = 1; // doi = câți factori 2 sunt în plus față de 5
    for (int i = 2; i <= n; i++) {
        int x = i;
        while (x % 2 == 0) {
            x = x / 2;
            doi++;
        }
        while (x % 5 == 0) {
            x = x / 5;
            doi--;
        }
        c = c * (x % 10) % 10;
    }
    for (int i = 0; i < doi; i++) c = c * 2 % 10;
    return c;
}
''', main='int n;\n    cin >> n;\n    cout << ultimaCifra(n);',
    tests=['10', '1', '2', '4', '5', '15', '25', '100', '1000', '9999', '12345', '50000', '99999', '100000', '26'],
    brute=b_ultima,
    quiz=[
        dict(q='De ce nu merge să înmulțești modulo 10 și să tai zerourile pe parcurs?', o=['Cifrele de dinaintea zerourilor se pierd la fiecare mod 10', 'Pentru că produsul depășește int', 'Merge mereu', 'Pentru că 10! are două zerouri'], a=0,
             e='De exemplu 14! = 87178291200 are ultima cifră nenulă 2, dar 13! = 6227020800 păstrat ca „8” (ultima cifră nenulă) dă 8 · 14 = 112 → 2 doar din noroc; la 15!, 2 · 15 = 30 → 3, iar adevărata cifră e 8. Separând factorii 2 și 5 nu se pierde nimic.'),
        dict(q='Care este ultima cifră nenulă a lui 5! = 120?', o=['2', '1', '0', '5'], a=0,
             e='120 se termină în 20, deci ultima cifră nenulă este 2.'),
    ])
