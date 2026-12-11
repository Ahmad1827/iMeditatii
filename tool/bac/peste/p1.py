# Subiectul III.1: subprograms one step above the papers, BAC material only
import calendar, datetime, random

R = random.Random(3117)
P = []


def sub(**k):
    k['kind'] = 'sub'
    P.append(k)


def is_prime(n):
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in (2, 3, 5, 7, 11, 13, 17):
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


# 1 ------------------------------------------------------------------
def b_unice(inp):
    s = inp.strip()
    keep = [c for c in s if s.count(c) == 1]
    return str(int(''.join(keep))) if keep else '-1'


sub(id='3117', title='Cifrele care apar o singură dată',
    antet='int unice(int n)',
    cerinta='Subprogramul unice are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează numărul format din cifrele lui n care apar o singură dată în scrierea lui n, în ordinea în care apar în n. Dacă nu există nicio astfel de cifră, subprogramul returnează −1.',
    input='Numărul natural n.', output='Valoarea returnată de unice(n).',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 1232541 subprogramul returnează 354: cifrele 1 și 2 apar de câte două ori, iar 3, 5 și 4 o singură dată. Pentru n = 2002 returnează −1, iar pentru n = 110 returnează 0 (singura cifră care apare o dată este 0).',
    hint='Numără întâi de câte ori apare fiecare cifră, într-un vector de frecvență f[0..9]. Apoi parcurge din nou cifrele lui n, de la ultima la prima, și construiește rezultatul punând fiecare cifră cu f[c] = 1 în fața celor deja puse (r = c · p + r, p = p · 10). Ai nevoie și de un indicator că ai găsit cel puțin o cifră: rezultatul poate fi 0.',
    motiv='Două parcurgeri ale cifrelor, construirea numărului „în față” ca să păstrezi ordinea și capcana rezultatului 0, care nu e același lucru cu „nu există”.',
    code=r'''#include <iostream>
using namespace std;
int unice(int n) {
    int f[10] = {0}, x = n;
    while (x > 0) {
        f[x % 10]++;
        x = x / 10;
    }
    int r = 0, p = 1, gasit = 0;
    while (n > 0) {
        int c = n % 10;
        if (f[c] == 1) {
            r = c * p + r;
            p = p * 10;
            gasit = 1;
        }
        n = n / 10;
    }
    if (gasit == 0) return -1;
    return r;
}
''', main='int n;\n    cin >> n;\n    cout << unice(n);',
    tests=['1232541', '2002', '110', '7', '1000000000', '123456789', '1100', '987789', '10203', '555555551', '102', '4004', '1213141'] +
          [str(R.randint(1, 10 ** 9)) for _ in range(5)],
    brute=b_unice,
    quiz=[
        dict(q='Ce returnează unice(5105)?', o=['−1', '0', '10', '5'], a=2,
             e='5 apare de două ori; 1 și 0 o dată, în ordinea 1, 0: numărul 10.'),
        dict(q='De ce nu se poate folosi rezultatul 0 ca semn că nu există nicio cifră?', o=['Pentru că 0 poate fi un rezultat corect (n = 110)', 'Pentru că 0 nu e număr natural', 'Pentru că subprogramul nu poate returna 0', 'Se poate folosi'], a=0,
             e='Pentru n = 110 singura cifră unică este 0, deci rezultatul corect este 0. De aceea e nevoie de variabila gasit.'),
    ])


# 2 ------------------------------------------------------------------
def b_trei(inp):
    a, b = map(int, inp.split())
    m = int(b ** 0.5) + 2
    sieve = [True] * (m + 1)
    sieve[0] = sieve[1] = False
    for i in range(2, m + 1):
        if sieve[i]:
            for j in range(i * i, m + 1, i):
                sieve[j] = False
    return str(sum(1 for p in range(2, m + 1) if sieve[p] and a <= p * p <= b))


sub(id='3118', title='Numere cu exact trei divizori',
    antet='int trei(int a, int b)',
    cerinta='Subprogramul trei are doi parametri, a și b, prin care primește câte un număr natural din intervalul [1, 10⁹], a ≤ b. Subprogramul returnează câte numere din intervalul [a, b] au exact trei divizori naturali.\n\nProiectează un subprogram eficient: intervalul poate avea un miliard de numere.',
    input='Numerele a și b.', output='Valoarea returnată de trei(a, b).',
    constraints=['1 ≤ a ≤ b ≤ 10⁹'],
    explicatie='Pentru a = 5 și b = 50 subprogramul returnează 3: numerele 9 (1, 3, 9), 25 (1, 5, 25) și 49 (1, 7, 49).',
    hint='Divizorii unui număr vin în perechi d și n/d; ca numărul lor să fie impar, n trebuie să fie pătrat perfect, n = x². Divizorii lui x² sunt exact trei doar când x este prim: 1, x, x². Deci parcurgi x = 2, 3, … cât timp x · x ≤ b și numeri valorile prime x cu x · x ≥ a.',
    motiv='Parcurgerea intervalului ar însemna un miliard de numere; trebuie dedus că singurele numere cu trei divizori sunt pătratele numerelor prime.',
    code=r'''#include <iostream>
using namespace std;
int trei(int a, int b) {
    int nr = 0;
    for (int x = 2; x * x <= b; x++)
        if (x * x >= a) {
            int prim = 1;
            for (int d = 2; d * d <= x; d++)
                if (x % d == 0) prim = 0;
            if (prim == 1) nr++;
        }
    return nr;
}
''', main='int a, b;\n    cin >> a >> b;\n    cout << trei(a, b);',
    tests=['5 50', '1 1', '1 3', '4 4', '1 1000000000', '10 24', '961 961', '962 1368', '1000000 1000000000', '999950884 1000000000', '49 49', '50 120'] +
          [f'{x} {y}' for x, y in (sorted([R.randint(1, 10 ** 9), R.randint(1, 10 ** 9)]) for _ in range(4))],
    brute=b_trei,
    quiz=[
        dict(q='Care dintre numere are exact trei divizori?', o=['121', '36', '16', '30'], a=0,
             e='121 = 11², iar 11 e prim: divizorii sunt 1, 11, 121. 16 = 2⁴ are cinci divizori.'),
        dict(q='Până la ce valoare merge x când b = 10⁹?', o=['Până la aproximativ 31622', 'Până la 10⁹', 'Până la 10⁹ / 2', 'Până la 1000'], a=0,
             e='Condiția este x · x ≤ b, iar √(10⁹) ≈ 31622.'),
    ])


# 3 ------------------------------------------------------------------
def b_vecine(inp):
    n = int(inp)
    a = n
    while not is_prime(a):
        a -= 1
    b = n
    while not is_prime(b):
        b += 1
    return f'{a} {b}'


sub(id='3119', title='Cele mai apropiate numere prime',
    antet='void vecine(int n, int &a, int &b)',
    cerinta='Subprogramul vecine are trei parametri:\n• n, prin care primește un număr natural din intervalul [2, 10⁹];\n• a și b, prin care furnizează cel mai mare număr prim mai mic sau egal cu n, respectiv cel mai mic număr prim mai mare sau egal cu n.',
    input='Numărul natural n.', output='Valorile a și b, separate printr-un spațiu.',
    constraints=['2 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 90 se obțin a = 89 și b = 97. Pentru n = 13, care e prim, a = b = 13.',
    hint='Scrie întâi o funcție (sau o secvență) care verifică primalitatea în √x pași. Apoi a pornește de la n și scade până dă de un prim, iar b pornește de la n și crește. Atenție: pentru n = 10⁹, b = 1000000007, care încape în int, dar verificarea d * d ≤ x trebuie să nu depășească: d merge doar până la √x.',
    motiv='Parametri prin referință, o verificare de primalitate eficientă folosită de mai multe ori și cazul n prim, când a = b = n.',
    code=r'''#include <iostream>
using namespace std;
int prim(int x) {
    if (x < 2) return 0;
    for (int d = 2; d <= x / d; d++)
        if (x % d == 0) return 0;
    return 1;
}
void vecine(int n, int &a, int &b) {
    a = n;
    while (prim(a) == 0) a--;
    b = n;
    while (prim(b) == 0) b++;
}
''', main='int n, a, b;\n    cin >> n;\n    vecine(n, a, b);\n    cout << a << " " << b;',
    tests=['90', '2', '13', '1000000000', '24', '999999937', '370262', '4', '1000', '1327', '2147'] + [str(R.randint(2, 10 ** 9)) for _ in range(4)],
    brute=b_vecine,
    quiz=[
        dict(q='Ce furnizează vecine(25, a, b)?', o=['a = 23, b = 29', 'a = 23, b = 27', 'a = 25, b = 25', 'a = 19, b = 29'], a=0,
             e='24 și 25 nu sunt prime, deci a = 23; 26, 27, 28 nu sunt prime, deci b = 29.'),
        dict(q='De ce în funcția prim condiția este d <= x / d și nu d * d <= x?', o=['Ca d * d să nu depășească tipul int pentru x mare', 'Pentru că e mai rapid', 'Pentru că d * d nu se poate scrie în C++', 'Nu există nicio diferență'], a=0,
             e='Pentru x aproape de limita lui int, d * d poate depăși 2³¹ − 1. Împărțirea evită depășirea; altă soluție este long long.'),
    ])


# 4 ------------------------------------------------------------------
def b_rot(inp):
    s = inp.strip()
    return str(len({s[i:] + s[:i] for i in range(len(s)) if s[i] != '0'}))


sub(id='3120', title='Permutările circulare ale cifrelor',
    antet='int rotatii(int n)',
    cerinta='O permutare circulară a cifrelor unui număr se obține mutând prima lui cifră la sfârșit, de una sau mai multe ori (numărul însuși este și el o permutare circulară). Subprogramul rotatii are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează câte numere distincte, care nu încep cu cifra 0, se pot obține ca permutări circulare ale cifrelor lui n.',
    input='Numărul natural n.', output='Valoarea returnată de rotatii(n).',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 1212 se returnează 2 (1212 și 2121). Pentru n = 1020 se returnează 2: dintre 1020, 0201, 2010 și 0102, doar 1020 și 2010 nu încep cu 0.',
    hint='Dacă n are k cifre și p = 10^(k−1), rotirea este x = (x % p) · 10 + x / p: funcționează și când x „începe” cu 0, adică x < p. O rotire e validă dacă x ≥ p. Păstrează rotirile valide găsite într-un vector (cel mult 10) și numără-le doar pe cele care nu au apărut deja. Folosește long long: (x % p) · 10 poate depăși int.',
    motiv='Rotirea numerică cu p = 10^(k−1) și păstrarea zerourilor de la început, eliminarea duplicatelor și depășirea pentru n cu 10 cifre.',
    code=r'''#include <iostream>
using namespace std;
int rotatii(int n) {
    long long p = 1, x = n, v[10];
    int k = 1, nr = 0;
    while (p * 10 <= n) {
        p = p * 10;
        k++;
    }
    for (int i = 0; i < k; i++) {
        if (x >= p) {
            int nou = 1;
            for (int j = 0; j < nr; j++)
                if (v[j] == x) nou = 0;
            if (nou == 1) {
                v[nr] = x;
                nr++;
            }
        }
        x = (x % p) * 10 + x / p;
    }
    return nr;
}
''', main='int n;\n    cin >> n;\n    cout << rotatii(n);',
    tests=['1212', '1020', '7', '1000000000', '123456789', '111111111', '100', '1010', '987654321', '1001', '123123123', '505050505'] +
          [str(R.randint(1, 10 ** 9)) for _ in range(4)],
    brute=b_rot,
    quiz=[
        dict(q='Ce returnează rotatii(100)?', o=['1', '3', '2', '0'], a=0,
             e='Rotirile sunt 100, 001 și 010; doar 100 nu începe cu 0.'),
        dict(q='Pentru x = 2010, k = 4, p = 1000, ce dă (x % p) · 10 + x / p?', o=['102 (adică 0102)', '201', '1020', '2100'], a=0,
             e='x % p = 10, 10 · 10 = 100, x / p = 2: 102, care e „0102”, o rotire ce începe cu 0 (x < p).'),
    ])


# 5 ------------------------------------------------------------------
def b_extreme(inp):
    s = sorted(inp.strip())
    mare = ''.join(reversed(s))
    i = next(i for i, c in enumerate(s) if c != '0')
    mic = s[i] + ''.join(s[:i] + s[i + 1:])
    return f'{int(mare)} {int(mic)}'


sub(id='3121', title='Cel mai mare și cel mai mic număr cu aceleași cifre',
    antet='void extreme(int n, int &mare, int &mic)',
    cerinta='Subprogramul extreme are trei parametri:\n• n, prin care primește un număr natural din intervalul [1, 10⁹];\n• mare și mic, prin care furnizează cel mai mare, respectiv cel mai mic număr natural care se poate scrie folosind toate cifrele lui n, fiecare de câte ori apare în n, fără ca scrierea să înceapă cu 0.',
    input='Numărul natural n.', output='Valorile mare și mic, separate printr-un spațiu.',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 3020 se obțin mare = 3200 și mic = 2003. Pentru n = 5 se obțin mare = mic = 5.',
    hint='Numără cifrele într-un vector de frecvență. Cel mai mare număr: cifrele de la 9 la 0. Cel mai mic: întâi cea mai mică cifră nenulă (o singură apariție), apoi toate cifrele rămase de la 0 la 9.',
    motiv='Construcția celui mai mic număr fără 0 la început cere ca o cifră nenulă să fie scoasă înaintea zerourilor; doi parametri prin referință.',
    code=r'''#include <iostream>
using namespace std;
void extreme(int n, int &mare, int &mic) {
    int f[10] = {0};
    while (n > 0) {
        f[n % 10]++;
        n = n / 10;
    }
    mare = 0;
    for (int c = 9; c >= 0; c--)
        for (int i = 0; i < f[c]; i++)
            mare = mare * 10 + c;
    int c = 1;
    while (f[c] == 0) c++;
    mic = c;
    f[c]--;
    for (c = 0; c <= 9; c++)
        for (int i = 0; i < f[c]; i++)
            mic = mic * 10 + c;
}
''', main='int n, mare, mic;\n    cin >> n;\n    extreme(n, mare, mic);\n    cout << mare << " " << mic;',
    tests=['3020', '5', '1000000000', '987654321', '100', '90', '55505', '123450', '700000001', '111', '204060'] + [str(R.randint(1, 10 ** 9)) for _ in range(5)],
    brute=b_extreme,
    quiz=[
        dict(q='Ce valoare are mic pentru n = 30100?', o=['10003', '00113', '113', '30100'], a=0,
             e='Cea mai mică cifră nenulă, 1, merge în față, apoi 0, 0, 0, 3: 10003.'),
        dict(q='De ce se face f[c]-- după ce c este pus primul în mic?', o=['Ca cifra să nu fie folosită de două ori', 'Ca să se oprească bucla', 'Pentru a scăpa de zerouri', 'Nu este necesar'], a=0,
             e='Cifra pusă în față consumă o apariție; restul cifrelor se pun apoi din frecvențele rămase.'),
    ])


# 6 ------------------------------------------------------------------
def b_sume(inp):
    n = int(inp)
    while n % 2 == 0:
        n //= 2
    nd, d = 1, 3
    while d * d <= n:
        e = 0
        while n % d == 0:
            n //= d
            e += 1
        nd *= e + 1
        d += 2
    if n > 1:
        nd *= 2
    return str(nd - 1)


sub(id='3122', title='Sume de numere consecutive',
    antet='int sume(int n)',
    cerinta='Subprogramul sume are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează în câte moduri se poate scrie n ca sumă de cel puțin două numere naturale nenule consecutive.\n\nProiectează un subprogram eficient din punctul de vedere al timpului de executare.',
    input='Numărul natural n.', output='Valoarea returnată de sume(n).',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 15 se returnează 3: 15 = 7 + 8 = 4 + 5 + 6 = 1 + 2 + 3 + 4 + 5. Pentru n = 8 se returnează 0.',
    hint='O sumă de k numere consecutive care începe cu a este k · a + k(k − 1)/2. Deci, pentru fiecare k ≥ 2 cu k(k + 1)/2 ≤ n, se verifică dacă n − k(k − 1)/2 se împarte exact la k (atunci a ≥ 1). k ajunge doar până la aproximativ √(2n), deci cel mult vreo 45000 de pași.',
    motiv='Trebuie scrisă suma ca formulă în funcție de primul termen și de numărul de termeni, apoi văzut că numărul de termeni e mic (≈ √(2n)).',
    code=r'''#include <iostream>
using namespace std;
int sume(int n) {
    int nr = 0;
    for (long long k = 2; k * (k + 1) / 2 <= n; k++)
        if ((n - k * (k - 1) / 2) % k == 0) nr++;
    return nr;
}
''', main='int n;\n    cin >> n;\n    cout << sume(n);',
    tests=['15', '8', '1', '2', '3', '9', '1000000000', '536870912', '999999937', '45', '105', '1081080', '735134400', '100'] + [str(R.randint(1, 10 ** 9)) for _ in range(4)],
    brute=b_sume,
    quiz=[
        dict(q='Ce returnează sume(9)?', o=['2', '1', '3', '0'], a=0,
             e='9 = 4 + 5 = 2 + 3 + 4. Cu patru termeni ar trebui 4a + 6 = 9, imposibil.'),
        dict(q='O sumă de 4 numere consecutive care începe cu a este egală cu:', o=['4a + 6', '4a + 4', '4a + 10', 'a + 6'], a=0,
             e='a + (a + 1) + (a + 2) + (a + 3) = 4a + 6, adică k · a + k(k − 1)/2 pentru k = 4.'),
    ])


# 7 ------------------------------------------------------------------
def b_pivot(inp):
    a = list(map(int, inp.split()))
    n, v = a[0], a[1:]
    if n <= 400:
        return str(sum(1 for i in range(n) if all(v[j] < v[i] for j in range(i)) and all(v[j] > v[i] for j in range(i + 1, n))))
    suf = [0] * (n + 1)
    suf[n] = float('inf')
    for i in range(n - 1, -1, -1):
        suf[i] = min(suf[i + 1], v[i])
    mx, c = -1, 0
    for i in range(n):
        if v[i] > mx and v[i] < suf[i + 1]:
            c += 1
        mx = max(mx, v[i])
    return str(c)


sub(id='3123', title='Elementele care separă vectorul',
    antet='int pivot(int v[], int n)',
    cerinta='Subprogramul pivot are doi parametri:\n• v, prin care primește un tablou unidimensional de cel mult 10⁵ numere naturale din intervalul [0, 10⁹], indexat de la 0;\n• n, numărul de elemente ale tabloului.\nSubprogramul returnează numărul de elemente v[i] care sunt strict mai mari decât toate elementele aflate înaintea lor și strict mai mici decât toate elementele aflate după ele.\n\nProiectează un subprogram eficient: o verificare cu două bucle pentru fiecare element este prea lentă pentru n = 10⁵.',
    input='Numărul n, apoi cele n elemente.', output='Valoarea returnată de pivot(v, n).',
    constraints=['1 ≤ n ≤ 10⁵', 'elementele sunt din [0, 10⁹]'],
    explicatie='Pentru v = (3, 1, 4, 9, 7, 10, 12, 11) se returnează 2: 4 (mai mare decât 3 și 1, mai mic decât 9, 7, 10, 12, 11) și 10 (mai mare decât toate dinainte, mai mic decât 12 și 11).',
    hint='Calculează, de la dreapta la stânga, minimul elementelor de după fiecare poziție, într-un vector auxiliar: mn[i] = minimul lui v[i..n−1]. Apoi parcurge de la stânga ținând maximul de până acum: v[i] e numărat dacă v[i] > maxim și v[i] < mn[i + 1].',
    motiv='Soluția directă e O(n²); trebuie precalculate minimele sufixelor și ținut maximul prefixului, cu atenție la primul și ultimul element.',
    code=r'''#include <iostream>
using namespace std;
int pivot(int v[], int n) {
    static int mn[100001];
    mn[n] = 2000000000;
    for (int i = n - 1; i >= 0; i--)
        if (v[i] < mn[i + 1]) mn[i] = v[i];
        else mn[i] = mn[i + 1];
    int maxim = -1, nr = 0;
    for (int i = 0; i < n; i++) {
        if (v[i] > maxim && v[i] < mn[i + 1]) nr++;
        if (v[i] > maxim) maxim = v[i];
    }
    return nr;
}
''', main='int n;\n    static int v[100000];\n    cin >> n;\n    for (int i = 0; i < n; i++) cin >> v[i];\n    cout << pivot(v, n);',
    tests=['8 3 1 4 9 7 10 12 11', '1 5', '5 1 2 3 4 5', '5 5 4 3 2 1', '4 2 2 2 2', '6 1 3 3 5 6 7', '3 0 1000000000 7', '7 4 1 2 8 9 6 10'] +
          [f'{n} ' + ' '.join(str(R.randint(0, 10 ** 9)) for _ in range(n)) for n in (10, 300)] +
          [f'{n} ' + ' '.join(str(i * 3 + R.randint(-4, 4) + 10) for i in range(n)) for n in (50, 2000, 30000)] +
          ['40000 ' + ' '.join(str(i) for i in range(40000))],
    brute=b_pivot,
    quiz=[
        dict(q='Pentru v = (2, 1, 5, 6), câte elemente numără pivot?', o=['2 (5 și 6)', '4', '1', '3'], a=0,
             e='2 nu e mai mic decât 1, care e după el; 1 nu e mai mare decât 2; 5 și 6 îndeplinesc ambele condiții.'),
        dict(q='Ce reține mn[i]?', o=['Minimul elementelor v[i], v[i + 1], …, v[n − 1]', 'Minimul elementelor dinaintea lui i', 'Poziția minimului', 'Numărul de elemente mai mici decât v[i]'], a=0,
             e='Se calculează de la dreapta la stânga; pentru v[i] contează mn[i + 1], minimul de după el.'),
    ])


# 8 ------------------------------------------------------------------
def b_comprima(inp):
    s = inp.strip()
    out, i = '', 0
    while i < len(s):
        j = i
        while j < len(s) and s[j] == s[i]:
            j += 1
        out += s[i] + str(j - i)
        i = j
    return str(int(out))


sub(id='3124', title='Comprimarea cifrelor',
    antet='long long comprima(int n)',
    cerinta='Subprogramul comprima are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează numărul obținut înlocuind, în scrierea lui n, fiecare grup maximal de cifre egale aflate pe poziții consecutive prin cifra respectivă urmată de numărul de cifre din grup.',
    input='Numărul natural n.', output='Valoarea returnată de comprima(n).',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 1112233 se returnează 132232 (1 de trei ori, 2 de două ori, 3 de două ori). Pentru n = 100 se returnează 1102, iar pentru n = 1000000000 se returnează 1109.',
    hint='Parcurge cifrele de la ultima spre prima. Numără câte cifre egale cu cifra curentă urmează; când grupul se termină, pune „cifra, lungimea” în fața rezultatului: r = (c · 10 + lungime) · p + r, p = p · 100. Un grup are cel mult 9 cifre, deci lungimea e o singură cifră. Rezultatul poate avea 18 cifre: long long.',
    motiv='Gruparea cifrelor consecutive, construirea rezultatului de la dreapta cu un multiplicator care crește din 100 în 100 și depășirea tipului int.',
    code=r'''#include <iostream>
using namespace std;
long long comprima(int n) {
    long long r = 0, p = 1;
    while (n > 0) {
        int c = n % 10, lung = 0;
        while (n > 0 && n % 10 == c) {
            lung++;
            n = n / 10;
        }
        r = (c * 10 + lung) * p + r;
        p = p * 100;
    }
    return r;
}
''', main='int n;\n    cin >> n;\n    cout << comprima(n);',
    tests=['1112233', '100', '1000000000', '7', '123456789', '989898989', '999999999', '1001', '110011', '5000005', '777777778'] + [str(R.randint(1, 10 ** 9)) for _ in range(4)],
    brute=b_comprima,
    quiz=[
        dict(q='Ce returnează comprima(5000)?', o=['5103', '53', '5130', '5000'], a=0,
             e='5 o dată, 0 de trei ori: 5 1 0 3.'),
        dict(q='De ce p crește de 100 de ori la fiecare grup?', o=['Fiecare grup adaugă două cifre: cifra și lungimea', 'Pentru că n are cel mult 100 de cifre', 'Ca să nu depășească', 'Pentru că lungimea e cel mult 100'], a=0,
             e='Perechea (cifră, lungime) ocupă două poziții zecimale, deci următoarea pereche se pune cu două poziții mai la stânga.'),
    ])


# 9 ------------------------------------------------------------------
def b_baza(inp):
    n = int(inp)
    b = 2
    while True:
        d, x = [], n
        while x:
            d.append(x % b)
            x //= b
        if d == d[::-1]:
            return str(b)
        b += 1


sub(id='3125', title='Baza în care numărul este palindrom',
    antet='int baza(int n)',
    cerinta='Subprogramul baza are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁶]. Subprogramul returnează cea mai mică bază b ≥ 2 în care scrierea lui n este un palindrom (se citește la fel de la stânga la dreapta și de la dreapta la stânga).',
    input='Numărul natural n.', output='Valoarea returnată de baza(n).',
    constraints=['1 ≤ n ≤ 10⁶'],
    explicatie='Pentru n = 10 se returnează 3: în baza 2, 10 se scrie 1010 (nu e palindrom), iar în baza 3 se scrie 101. Pentru n = 2 se returnează 3 (în baza 2 se scrie 10, în baza 3 se scrie 2).',
    hint='Pentru fiecare bază b = 2, 3, … pune cifrele lui n în baza b într-un vector (resturile împărțirii repetate la b) și verifică dacă vectorul e palindrom. O bază se găsește sigur: în baza n + 1, n are o singură cifră. Pentru n ≥ 3, baza n − 1 dă scrierea 11.',
    motiv='Conversia într-o bază oarecare, păstrarea cifrelor într-un vector și verificarea de palindrom, puse într-o căutare care trebuie să se termine.',
    code=r'''#include <iostream>
using namespace std;
int baza(int n) {
    int b = 2;
    while (1) {
        int c[25], k = 0, x = n;
        while (x > 0) {
            c[k] = x % b;
            k++;
            x = x / b;
        }
        int pal = 1;
        for (int i = 0; i < k / 2; i++)
            if (c[i] != c[k - 1 - i]) pal = 0;
        if (pal == 1) return b;
        b++;
    }
}
''', main='int n;\n    cin >> n;\n    cout << baza(n);',
    tests=['10', '2', '1', '3', '4', '6', '1000000', '999999', '585', '16', '17', '511', '720720', '65536'] + [str(R.randint(1, 10 ** 6)) for _ in range(4)],
    brute=b_baza,
    quiz=[
        dict(q='Ce returnează baza(5)?', o=['2', '4', '3', '6'], a=0,
             e='În baza 2, 5 = 101, care e palindrom.'),
        dict(q='De ce bucla while (1) se termină sigur pentru n ≥ 3?', o=['În baza n − 1, n se scrie 11, care e palindrom', 'Pentru că n e mic', 'Pentru că b crește', 'Nu se termină'], a=0,
             e='n = 1 · (n − 1) + 1, deci în baza n − 1 cifrele sunt 1 și 1. Pentru n = 1, 2 baza 2, respectiv 3, ajunge.'),
    ])


# 10 -----------------------------------------------------------------
def b_zile(inp):
    z1, l1, z2, l2, a = map(int, inp.split())
    return str((datetime.date(a, l2, z2) - datetime.date(a, l1, z1)).days)


def rdate(a):
    l = R.randint(1, 12)
    return R.randint(1, calendar.monthrange(a, l)[1]), l


def zile_test():
    a = R.choice([1900, 2000, 2024, 2025, 2100, R.randint(1900, 2100)])
    d1, d2 = sorted([rdate(a), rdate(a)], key=lambda d: (d[1], d[0]))
    return f'{d1[0]} {d1[1]} {d2[0]} {d2[1]} {a}'


sub(id='3126', title='Zile între două date',
    antet='int zile(int z1, int l1, int z2, int l2, int a)',
    cerinta='Subprogramul zile are cinci parametri, prin care primește două date calendaristice din același an a: ziua z1 a lunii l1 și ziua z2 a lunii l2, a doua dată nefiind înaintea primei; a este din intervalul [1900, 2100]. Subprogramul returnează numărul de zile care trec de la prima dată la a doua.\n\nUn an este bisect (februarie are 29 de zile) dacă se împarte exact la 4 și nu la 100, sau dacă se împarte exact la 400.',
    input='Numerele z1, l1, z2, l2, a.', output='Valoarea returnată de zile(z1, l1, z2, l2, a).',
    constraints=['datele sunt corecte, din același an a ∈ [1900, 2100]', 'a doua dată nu este înaintea primei'],
    explicatie='Pentru 25 2 3 3 2024 se returnează 7: anul 2024 e bisect, deci de la 25 februarie la 3 martie sunt 4 zile până la 29 februarie, plus 3. Pentru 25 2 3 3 2100 se returnează 6: 2100 se împarte la 100, nu și la 400, deci nu e bisect.',
    hint='Calculează pentru fiecare dată a câta zi din an este: suma zilelor lunilor dinainte plus ziua. Ține zilele lunilor într-un vector și pune 29 la februarie dacă anul e bisect. Rezultatul este diferența celor două numere.',
    motiv='Regula completă a anilor bisecți (1900 și 2100 nu sunt, 2000 este), un vector cu zilele lunilor și transformarea unei date în numărul zilei din an.',
    code=r'''#include <iostream>
using namespace std;
int zile(int z1, int l1, int z2, int l2, int a) {
    int luna[13] = {0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
    if ((a % 4 == 0 && a % 100 != 0) || a % 400 == 0) luna[2] = 29;
    int x = z1, y = z2;
    for (int i = 1; i < l1; i++) x = x + luna[i];
    for (int i = 1; i < l2; i++) y = y + luna[i];
    return y - x;
}
''', main='int z1, l1, z2, l2, a;\n    cin >> z1 >> l1 >> z2 >> l2 >> a;\n    cout << zile(z1, l1, z2, l2, a);',
    tests=['25 2 3 3 2024', '25 2 3 3 2100', '25 2 3 3 2000', '1 1 31 12 2023', '1 1 31 12 2024', '1 1 31 12 1900', '15 6 15 6 2025', '28 2 1 3 2001', '31 1 1 2 2020', '1 3 31 12 2000'] +
          [zile_test() for _ in range(6)],
    brute=b_zile,
    quiz=[
        dict(q='Care dintre ani este bisect?', o=['2000', '1900', '2100', '2023'], a=0,
             e='2000 se împarte la 400. 1900 și 2100 se împart la 100, dar nu la 400.'),
        dict(q='Ce returnează zile(28, 2, 1, 3, 2024)?', o=['2', '1', '3', '29'], a=0,
             e='2024 e bisect: 28 februarie → 29 februarie → 1 martie, două zile.'),
    ])
