"""Divide et Impera, part one (ids 3087–3101): binary search on a vector and on
the answer, fast multiplication and powers, the majority element."""
import random

R = random.Random(3087)


def line(a):
    return ' '.join(map(str, a))


def ints(t):
    return list(map(int, t.split()))


P = []

# ---------------------------------------------------------------- 3087
def t_zero(n, z):
    return f'{n}\n' + line([1] * (n - z) + [0] * z)


def b_zero(t):
    a = ints(t)
    n, v = a[0], a[1:]
    return str(v.index(0) + 1) if 0 in v else '-1'


P.append(dict(
    id='3087', title='Primul zero, prin înjumătățire', difficulty='ușoară',
    cerinta='Se dă un vector cu n elemente care conține mai întâi numai valori 1, apoi numai valori 0 (oricare dintre cele două părți poate lipsi). Determină, prin căutare binară, poziția primului 0 (pozițiile se numără de la 1). Dacă vectorul nu conține niciun 0, afișează -1.',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente, fiecare 0 sau 1.',
    output='Poziția primului 0 sau -1.',
    constraints=['1 ≤ n ≤ 10⁵', 'toate valorile 1 sunt înaintea tuturor valorilor 0'],
    hint='Păstrează intervalul [st, dr] în care se poate afla primul 0. Dacă v[m] == 0, primul zero este la m sau în stânga lui: dr = m. Altfel este sigur în dreapta: st = m + 1. Când st == dr ai găsit poziția; verifică la sfârșit că acolo chiar e 0.',
    explicatie='Pentru 1 1 1 0 0 (n = 5): st = 1, dr = 5, m = 3, v[3] = 1, deci st = 4; m = 4, v[4] = 0, deci dr = 4; st == dr == 4 și v[4] = 0, răspunsul este 4.',
    code='''#include <iostream>
using namespace std;

int v[100001];

int main() {
    int n;
    cin >> n;
    for (int i = 1; i <= n; i++) cin >> v[i];
    int st = 1, dr = n;
    while (st < dr) {
        int m = (st + dr) / 2;
        if (v[m] == 0) dr = m;      // primul 0 e la m sau mai la stânga
        else st = m + 1;            // v[m] == 1: primul 0 e la dreapta lui m
    }
    if (v[st] == 0) cout << st;
    else cout << -1;
    return 0;
}
''',
    tests=['5\n1 1 1 0 0', '3\n1 1 1', '4\n0 0 0 0', '1\n0', '1\n1', t_zero(10, 1), t_zero(100, 37),
           t_zero(1000, 999), t_zero(5000, 0), t_zero(100000, 54321)],
    brute=b_zero,
    quiz=[
        dict(q='Dacă v[m] == 0, de ce punem dr = m și nu dr = m − 1?', o=['Pentru că m poate fi chiar primul 0', 'Pentru că altfel programul e mai lent', 'Pentru că m e mereu 1', 'Nu contează'], a=0, e='Cu dr = m − 1 am putea sări peste primul zero.'),
        dict(q='Câte comparații face, cel mult, căutarea pentru n = 10⁵?', o=['Aproximativ 17', 'Aproximativ 1000', 'Aproximativ 50 000', 'Exact 100 000'], a=0, e='Intervalul se înjumătățește la fiecare pas: log₂ 10⁵ ≈ 16,6.'),
    ]))

# ---------------------------------------------------------------- 3088
def t_steps(n, hit):
    v = sorted(R.sample(range(1, 10 * n + 10), n))
    sv = set(v)
    x = R.choice(v) if hit else R.choice([y for y in range(0, 10 * n + 12) if y not in sv])
    return f'{n}\n{line(v)}\n{x}'


def b_steps(t):
    a = ints(t)
    n, v, x = a[0], [0] + a[1:1 + a[0]], a[1 + a[0]]
    st, dr, path, found = 1, n, [], False
    while st <= dr:
        m = (st + dr) // 2
        path.append(m)
        if v[m] == x:
            found = True
            break
        if x < v[m]:
            dr = m - 1
        else:
            st = m + 1
    return line(path) + '\n' + ('DA' if found else 'NU')


P.append(dict(
    id='3088', title='Pașii căutării binare', difficulty='ușoară',
    cerinta='Se dă un vector cu n numere naturale distincte, sortat crescător, și un număr x. Simulează căutarea binară a lui x: pornești cu st = 1 și dr = n; cât timp st ≤ dr, calculezi m = (st + dr) / 2 (împărțire întreagă); dacă v[m] == x te oprești, dacă x < v[m] continui cu dr = m − 1, altfel cu st = m + 1. Afișează pozițiile m prin care trece căutarea și dacă x a fost găsit.',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente, în ordine crescătoare. Pe a treia linie, x.',
    output='Pe prima linie, pozițiile m, în ordinea în care sunt calculate, separate prin spații. Pe a doua linie, DA dacă x a fost găsit, altfel NU.',
    constraints=['1 ≤ n ≤ 10⁵', 'elementele și x sunt între 0 și 10⁹'],
    hint='Scrie exact bucla din enunț și afișează m de fiecare dată când îl calculezi. Atenție: când x nu există, bucla se oprește abia când st > dr.',
    explicatie='Pentru 2 5 8 12 16 23 38 56 72 91 și x = 23: m = 5 (16 < 23, st = 6), m = 8 (56 > 23, dr = 7), m = 6 (v[6] = 23, găsit). Se afișează 5 8 6 și DA.',
    code='''#include <iostream>
using namespace std;

int v[100001];

int main() {
    int n, x;
    cin >> n;
    for (int i = 1; i <= n; i++) cin >> v[i];
    cin >> x;
    int st = 1, dr = n;
    bool gasit = false;
    while (st <= dr) {
        int m = (st + dr) / 2;
        cout << m << ' ';
        if (v[m] == x) { gasit = true; break; }
        if (x < v[m]) dr = m - 1;
        else st = m + 1;
    }
    cout << '\\n' << (gasit ? "DA" : "NU");
    return 0;
}
''',
    tests=['10\n2 5 8 12 16 23 38 56 72 91\n23', '10\n2 5 8 12 16 23 38 56 72 91\n1', '1\n7\n7', '1\n7\n9', '2\n3 9\n9',
           t_steps(15, True), t_steps(15, False), t_steps(100, True), t_steps(1000, False), t_steps(100000, True), t_steps(65535, False)],
    brute=b_steps,
    quiz=[
        dict(q='Pentru n = 10, care este prima poziție verificată?', o=['5', '6', '1', '10'], a=0, e='m = (1 + 10) / 2 = 5, cu împărțire întreagă.'),
        dict(q='Câte poziții se verifică, cel mult, pentru n = 15?', o=['4', '15', '8', '3'], a=0, e='Intervalele au 15, 7, 3, 1 elemente: 4 pași.'),
    ]))

# ---------------------------------------------------------------- 3089
def t_range(n, q, hi):
    a = [R.randint(0, hi) for _ in range(n)]
    qs = []
    for _ in range(q):
        x, y = sorted((R.randint(-2, hi + 2), R.randint(-2, hi + 2)))
        qs.append(f'{x} {y}')
    return f'{n} {q}\n{line(a)}\n' + '\n'.join(qs)


def b_range(t):
    it = t.split('\n')
    n, q = map(int, it[0].split())
    a = ints(it[1])
    out = []
    for k in range(q):
        x, y = map(int, it[2 + k].split())
        out.append(str(sum(x <= v <= y for v in a)))
    return '\n'.join(out)


P.append(dict(
    id='3089', title='Câte valori sunt în intervalul [a, b]', difficulty='medie',
    cerinta='Se dă un vector cu n numere întregi și q întrebări. Fiecare întrebare are forma a b și cere câte elemente ale vectorului sunt cuprinse între a și b, inclusiv capetele. Răspunde la toate întrebările eficient.',
    input='Pe prima linie, n și q. Pe a doua linie, cele n elemente. Pe fiecare dintre următoarele q linii, câte o întrebare: a și b, cu a ≤ b.',
    output='Pentru fiecare întrebare, pe câte o linie, numărul de elemente din [a, b].',
    constraints=['1 ≤ n, q ≤ 10⁵', '0 ≤ elemente ≤ 10⁹', '−10⁹ ≤ a ≤ b ≤ 2·10⁹'],
    hint='Sortează vectorul o singură dată. Apoi, cu două căutări binare, află p = prima poziție cu v[p] ≥ a și u = prima poziție cu v[u] > b. Răspunsul este u − p. Fiecare întrebare costă O(log n).',
    explicatie='Pentru 7 1 9 3 3 5 sortat: 1 3 3 5 7 9. La întrebarea 3 7: prima valoare ≥ 3 e pe poziția 2 (indexând de la 1), prima valoare > 7 e pe poziția 6, deci 6 − 2 = 4 valori (3 3 5 7).',
    code='''#include <iostream>
#include <algorithm>
using namespace std;

int v[100000], n;

// prima poziție p cu v[p] >= x (n dacă nu există)
int primaMaiMareSauEgala(long long x) {
    int st = 0, dr = n;
    while (st < dr) {
        int m = (st + dr) / 2;
        if (v[m] >= x) dr = m;
        else st = m + 1;
    }
    return st;
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int q;
    cin >> n >> q;
    for (int i = 0; i < n; i++) cin >> v[i];
    sort(v, v + n);
    while (q--) {
        long long a, b;
        cin >> a >> b;
        cout << primaMaiMareSauEgala(b + 1) - primaMaiMareSauEgala(a) << '\\n';
    }
    return 0;
}
''',
    tests=['6 4\n7 1 9 3 3 5\n3 7\n0 0\n10 20\n1 9', '1 2\n5\n5 5\n6 7', t_range(10, 10, 10), t_range(50, 40, 20),
           t_range(1000, 500, 10**9), t_range(2000, 2000, 100)],
    brute=b_range,
    quiz=[
        dict(q='De ce căutăm prima poziție cu v[p] ≥ b + 1 și nu cu v[p] ≥ b?', o=['Ca valorile egale cu b să fie numărate', 'Ca să evităm depășirea', 'Pentru că b poate fi negativ', 'E același lucru'], a=0, e='Toate elementele egale cu b sunt înaintea primei valori > b.'),
        dict(q='Care este complexitatea totală?', o=['O(n log n + q log n)', 'O(n · q)', 'O(q)', 'O(n²)'], a=0, e='Sortarea o dată, apoi două căutări binare pe întrebare.'),
        dict(q='De ce funcția primește un long long?', o=['Pentru că b + 1 poate depăși valoarea maximă a lui int', 'Pentru că elementele sunt long long', 'Ca să fie mai rapidă', 'Nu e nevoie'], a=0, e='b poate fi 2·10⁹, iar b + 1 nu mai încape într-un int.'),
    ]))

# ---------------------------------------------------------------- 3090
def t_peak(n, p):
    up = sorted(R.sample(range(1, 10**9), p))
    top = up[-1] + R.randint(1, 100) if up else R.randint(1, 10**9)
    down = sorted(R.sample(range(1, top), n - p - 1), reverse=True)
    return f'{n}\n{line(up + [top] + down)}'


def b_peak(t):
    a = ints(t)
    v = a[1:]
    return str(v.index(max(v)) + 1)


P.append(dict(
    id='3090', title='Vârful muntelui', difficulty='ușoară',
    cerinta='Un vector este „munte” dacă valorile lui cresc strict până la un element, numit vârf, apoi scad strict (urcarea sau coborârea pot lipsi). Se dă un vector munte cu n elemente. Determină poziția vârfului (pozițiile se numără de la 1), făcând O(log n) comparații.',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente.',
    output='Poziția vârfului.',
    constraints=['1 ≤ n ≤ 10⁵', '1 ≤ elemente ≤ 2·10⁹'],
    hint='Compară v[m] cu vecinul din dreapta. Dacă v[m] < v[m + 1], ești încă pe urcare, deci vârful e în dreapta: st = m + 1. Altfel ești pe vârf sau pe coborâre: dr = m.',
    explicatie='Pentru 1 4 8 9 6 2: m = 3, v[3] = 8 < v[4] = 9, deci st = 4; m = 5, v[5] = 6 > v[6] = 2, deci dr = 5; m = 4, v[4] = 9 > v[5] = 6, deci dr = 4. Vârful este pe poziția 4.',
    code='''#include <iostream>
using namespace std;

long long v[100001];

int main() {
    int n;
    cin >> n;
    for (int i = 1; i <= n; i++) cin >> v[i];
    int st = 1, dr = n;
    while (st < dr) {
        int m = (st + dr) / 2;          // m < dr, deci v[m + 1] există
        if (v[m] < v[m + 1]) st = m + 1; // pe urcare
        else dr = m;                    // pe vârf sau pe coborâre
    }
    cout << st;
    return 0;
}
''',
    tests=['6\n1 4 8 9 6 2', '1\n5', '3\n1 2 3', '3\n3 2 1', t_peak(10, 3), t_peak(100, 0), t_peak(100, 99), t_peak(1000, 500), t_peak(100000, 77777)],
    brute=b_peak,
    quiz=[
        dict(q='De ce v[m + 1] există mereu în buclă?', o=['Cât timp st < dr, m = (st + dr) / 2 este mai mic decât dr', 'Pentru că vectorul are cel puțin 2 elemente', 'Pentru că v[n + 1] = 0', 'Nu există mereu'], a=0, e='Împărțirea întreagă rotunjește în jos, deci m < dr ≤ n.'),
        dict(q='Dacă v[m] > v[m + 1], unde poate fi vârful?', o=['La m sau în stânga lui', 'Numai în dreapta lui m', 'Numai la m + 1', 'Oriunde'], a=0, e='Suntem pe coborâre sau chiar pe vârf.'),
    ]))

# ---------------------------------------------------------------- 3091 / 3092
def rotated(n, hi=10**9):
    v = sorted(R.sample(range(1, hi), n))
    k = R.randrange(n)
    return v[k:] + v[:k]


def t_rmin(n):
    return f'{n}\n{line(rotated(n))}'


def b_rmin(t):
    v = ints(t)[1:]
    m = min(v)
    return f'{m} {v.index(m) + 1}'


P.append(dict(
    id='3091', title='Minimul unui vector sortat și rotit', difficulty='medie',
    cerinta='Un vector cu n valori distincte, sortat crescător, a fost rotit: primele câteva elemente au fost mutate, în aceeași ordine, la sfârșit (de exemplu 2 5 7 9 11 a devenit 9 11 2 5 7). Rotirea poate fi și de 0 poziții. Află valoarea minimă și poziția ei (de la 1) în O(log n).',
    input='Pe prima linie, n. Pe a doua linie, vectorul rotit.',
    output='Minimul și poziția lui, separate printr-un spațiu.',
    constraints=['1 ≤ n ≤ 10⁵', 'valori distincte între 1 și 10⁹'],
    hint='Compară v[m] cu ultimul element al intervalului, v[dr]. Dacă v[m] > v[dr], între m și dr există „ruptura”, deci minimul e în dreapta: st = m + 1. Altfel porțiunea m..dr e crescătoare și minimul e la m sau în stânga: dr = m.',
    explicatie='Pentru 9 11 2 5 7: m = 3, v[3] = 2 < v[5] = 7, deci dr = 3; m = 2, v[2] = 11 > v[3] = 2, deci st = 3. Minimul este 2, pe poziția 3.',
    code='''#include <iostream>
using namespace std;

int v[100001];

int main() {
    int n;
    cin >> n;
    for (int i = 1; i <= n; i++) cin >> v[i];
    int st = 1, dr = n;
    while (st < dr) {
        int m = (st + dr) / 2;
        if (v[m] > v[dr]) st = m + 1;   // ruptura e între m și dr
        else dr = m;                    // m..dr e crescător
    }
    cout << v[st] << ' ' << st;
    return 0;
}
''',
    tests=['5\n9 11 2 5 7', '5\n2 5 7 9 11', '1\n4', '2\n8 3', '4\n5 6 7 1', t_rmin(10), t_rmin(100), t_rmin(1000), t_rmin(100000), t_rmin(99999)],
    brute=b_rmin,
    quiz=[
        dict(q='De ce comparăm cu v[dr] și nu cu v[st]?', o=['Dacă v[m] ≤ v[dr], porțiunea m..dr e sigur crescătoare, iar decizia nu depinde de faptul că rotirea poate fi 0', 'Pentru că v[st] poate fi 0', 'Din obișnuință, merge la fel cu v[st]', 'Ca să fie mai rapid'], a=0, e='Cu v[st] cazul vectorului nerotit cere o tratare separată.'),
        dict(q='Pentru 4 5 6 7 0 1 2, unde e minimul?', o=['Pe poziția 5', 'Pe poziția 1', 'Pe poziția 4', 'Pe poziția 7'], a=0, e='Valoarea 0 e pe a cincea poziție.'),
    ]))


def t_rsearch(n, q):
    v = rotated(n, 10 * n + 10)
    s = set(v)
    miss = [x for x in range(0, 10 * n + 12) if x not in s]
    qs = [str(R.choice(v)) if R.random() < 0.6 else str(R.choice(miss)) for _ in range(q)]
    return f'{n} {q}\n{line(v)}\n' + '\n'.join(qs)


def b_rsearch(t):
    it = t.split('\n')
    n, q = map(int, it[0].split())
    v = ints(it[1])
    out = []
    for k in range(q):
        x = int(it[2 + k])
        out.append(str(v.index(x) + 1) if x in v else '-1')
    return '\n'.join(out)


P.append(dict(
    id='3092', title='Căutare într-un vector sortat și rotit', difficulty='medie',
    cerinta='Se dă un vector cu n valori distincte care a fost sortat crescător, apoi rotit (primele câteva elemente au fost mutate, în aceeași ordine, la sfârșit; rotirea poate fi și de 0 poziții). Răspunde la q întrebări: pe ce poziție (de la 1) se află valoarea x? Dacă x nu apare, răspunsul este -1. Fiecare întrebare trebuie rezolvată în O(log n).',
    input='Pe prima linie, n și q. Pe a doua linie, vectorul. Pe fiecare dintre următoarele q linii, câte o valoare x.',
    output='Pentru fiecare întrebare, pe câte o linie, poziția lui x sau -1.',
    constraints=['1 ≤ n, q ≤ 10⁵', 'valori între 0 și 10⁹'],
    hint='La fiecare pas, una dintre jumătățile [st, m] și [m, dr] este sigur sortată. Dacă v[st] ≤ v[m], stânga e sortată: dacă v[st] ≤ x < v[m] cauți acolo, altfel în dreapta. Altfel dreapta e sortată: dacă v[m] < x ≤ v[dr] cauți acolo, altfel în stânga.',
    explicatie='Pentru 15 18 22 3 7 11 și x = 7: m = 3, v[1] = 15 ≤ 22, stânga 15..22 e sortată, dar 7 nu e între 15 și 22, deci st = 4; m = 5, v[5] = 7, găsit pe poziția 5.',
    code='''#include <iostream>
using namespace std;

int v[100001], n;

int cauta(int x) {
    int st = 1, dr = n;
    while (st <= dr) {
        int m = (st + dr) / 2;
        if (v[m] == x) return m;
        if (v[st] <= v[m]) {                    // [st, m] e sortat
            if (v[st] <= x && x < v[m]) dr = m - 1;
            else st = m + 1;
        } else {                                // [m, dr] e sortat
            if (v[m] < x && x <= v[dr]) st = m + 1;
            else dr = m - 1;
        }
    }
    return -1;
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int q;
    cin >> n >> q;
    for (int i = 1; i <= n; i++) cin >> v[i];
    while (q--) {
        int x;
        cin >> x;
        cout << cauta(x) << '\\n';
    }
    return 0;
}
''',
    tests=['6 4\n15 18 22 3 7 11\n7\n15\n11\n10', '1 2\n5\n5\n6', '2 3\n9 4\n4\n9\n5', t_rsearch(10, 20), t_rsearch(100, 100), t_rsearch(1000, 1000), t_rsearch(3000, 2000)],
    brute=b_rsearch,
    quiz=[
        dict(q='De ce o jumătate este mereu sortată?', o=['Ruptura (locul unde valoarea scade) poate fi doar într-una dintre jumătăți', 'Pentru că vectorul e sortat', 'Pentru că valorile sunt distincte', 'Nu e mereu'], a=0, e='Vectorul rotit are cel mult o ruptură.'),
        dict(q='Pentru 6 7 1 2 3 4 5 și m = 4 (v[m] = 2), care jumătate e sortată?', o=['Dreapta, 2 3 4 5', 'Stânga, 6 7 1 2', 'Amândouă', 'Niciuna'], a=0, e='v[st] = 6 > v[m] = 2, deci ruptura e în stânga.'),
    ]))

# ---------------------------------------------------------------- 3093
def b_kroot(t):
    n, k = ints(t)
    r = int(round(n ** (1.0 / k)))
    while r ** k > n:
        r -= 1
    while (r + 1) ** k <= n:
        r += 1
    return str(r)


P.append(dict(
    id='3093', title='Rădăcina de ordin k, prin înjumătățire', difficulty='medie',
    cerinta='Se dau numerele naturale n și k. Determină cel mai mare număr natural r pentru care rᵏ ≤ n, folosind căutarea binară pe rezultat.',
    input='Pe o singură linie, n și k.',
    output='Numărul r.',
    constraints=['0 ≤ n ≤ 10¹⁸', '2 ≤ k ≤ 60'],
    hint='Răspunsul e între 0 și 10⁹ (căci 10⁹ la pătrat e deja 10¹⁸). Pentru un candidat m, calculează mᵏ înmulțind pe rând, dar oprește-te imediat ce produsul depășește n: altfel înmulțirea poate depăși long long. Funcția „mᵏ ≤ n” e adevărată până la un prag, apoi falsă: cauți ultimul m pentru care e adevărată.',
    explicatie='Pentru n = 100 și k = 3: 4³ = 64 ≤ 100, dar 5³ = 125 > 100, deci r = 4. Căutarea pornește cu st = 0, dr = 10⁹ și înjumătățește intervalul până rămâne o singură valoare.',
    code='''#include <iostream>
using namespace std;

long long n;
int k;

// adevărat dacă m^k <= n, fără să depășească long long
bool merge(long long m) {
    long long p = 1;
    for (int i = 0; i < k; i++) {
        if (m != 0 && p > n / m) return false;  // p * m ar depăși n
        p *= m;
    }
    return p <= n;
}

int main() {
    cin >> n >> k;
    long long st = 0, dr = 1000000000;
    while (st < dr) {
        long long m = (st + dr + 1) / 2;    // rotunjit în sus: cel mai mare m bun
        if (merge(m)) st = m;
        else dr = m - 1;
    }
    cout << st;
    return 0;
}
''',
    tests=['100 3', '0 2', '1 60', '99 2', '100 2', '1000000000000000000 2', '1000000000000000000 3', '1000000000000000000 60',
           '999999999999999999 2', '576460752303423488 59', '576460752303423487 59', '576460752303423488 60'] +
          [f'{R.randint(0, 10**18)} {R.randint(2, 60)}' for _ in range(6)],
    brute=b_kroot,
    quiz=[
        dict(q='De ce se calculează m = (st + dr + 1) / 2?', o=['Ca st = m să facă intervalul mai mic chiar când dr = st + 1', 'Ca să nu depășească int', 'Pentru că rădăcina e mereu impară', 'Nu e nevoie, merge și (st + dr) / 2'], a=0, e='Cu rotunjire în jos, pentru dr = st + 1 am avea m = st și bucla n-ar mai avansa.'),
        dict(q='De ce se verifică p > n / m înainte de înmulțire?', o=['Ca să nu depășească long long', 'Ca să evite împărțirea la 0', 'Pentru precizie', 'Ca să fie mai rapid'], a=0, e='p · m > n exact atunci când p > n / m (cu împărțire întreagă), fără să calculăm produsul.'),
    ]))

# ---------------------------------------------------------------- 3094
def zeros(n):
    z = 0
    while n:
        n //= 5
        z += n
    return z


def b_fact(t):
    k = int(t)
    # the first n with enough zeros: start below and walk by fives
    n = max(0, 4 * k - 100)
    n -= n % 5
    while zeros(n) < k:
        n += 5
    return str(n)


P.append(dict(
    id='3094', title='Factorialul cu cel puțin k zerouri', difficulty='medie',
    cerinta='Se dă un număr natural k. Determină cel mai mic număr natural n pentru care n! se termină cu cel puțin k cifre 0.',
    input='Pe o singură linie, k.',
    output='Numărul n.',
    constraints=['1 ≤ k ≤ 10¹⁵'],
    hint='Numărul de zerouri de la sfârșitul lui n! este z(n) = [n/5] + [n/25] + [n/125] + …, iar z crește odată cu n. Caută binar cel mai mic n cu z(n) ≥ k între 0 și 5k (pentru n = 5k avem deja z(n) ≥ k).',
    explicatie='z(24) = 4 + 0 = 4, z(25) = 5 + 1 = 6. Pentru k = 5 nu există n cu exact 5 zerouri, iar cel mai mic n cu cel puțin 5 zerouri este 25.',
    code='''#include <iostream>
using namespace std;

long long zerouri(long long n) {
    long long z = 0;
    while (n > 0) {
        n /= 5;
        z += n;
    }
    return z;
}

int main() {
    long long k;
    cin >> k;
    long long st = 0, dr = 5 * k;
    while (st < dr) {
        long long m = (st + dr) / 2;
        if (zerouri(m) >= k) dr = m;
        else st = m + 1;
    }
    cout << st;
    return 0;
}
''',
    tests=['5', '1', '6', '24', '30', '100', '1000000', '1000000000000000', '123456789012', '999999999999999'],
    brute=b_fact,
    quiz=[
        dict(q='Câte zerouri are la sfârșit 100!?', o=['24', '20', '10', '25'], a=0, e='100/5 + 100/25 = 20 + 4.'),
        dict(q='De ce putem căuta binar pe n?', o=['Pentru că z(n) nu scade când n crește', 'Pentru că n! e par', 'Pentru că k e mic', 'Pentru că z(n) e prim'], a=0, e='O funcție monotonă împarte valorile lui n în „prea mic” și „bun”.'),
    ]))

# ---------------------------------------------------------------- 3095
def t_trans(n, k, hi):
    return f'{n} {k}\n' + line([R.randint(1, hi) for _ in range(n)])


def b_trans(t):
    a = ints(t)
    n, k, w = a[0], a[1], a[2:]
    INF = float('inf')
    best = [[INF] * (k + 1) for _ in range(n + 1)]  # best[i][j]: first i packages in j trips
    best[0][0] = 0
    for i in range(1, n + 1):
        for j in range(1, k + 1):
            s = 0
            for p in range(i, 0, -1):
                s += w[p - 1]
                best[i][j] = min(best[i][j], max(best[p - 1][j - 1], s))
    return str(min(best[n][j] for j in range(1, k + 1)))


P.append(dict(
    id='3095', title='Transport cu un camion', difficulty='medie',
    cerinta='Pe o rampă stau n colete, în ordine, cu greutățile g₁, g₂, …, gₙ. Un camion le duce pe toate, în cel mult k drumuri. La fiecare drum încarcă următoarele colete din șir (nu are voie să sară peste vreunul sau să le schimbe ordinea), fără să depășească o capacitate C. Determină cea mai mică valoare a lui C pentru care transportul este posibil.',
    input='Pe prima linie, n și k. Pe a doua linie, cele n greutăți.',
    output='Capacitatea minimă C.',
    constraints=['1 ≤ k ≤ n ≤ 10⁵', '1 ≤ gᵢ ≤ 10⁴'],
    hint='Pentru o capacitate dată C, numărul de drumuri se află greedy: încarci cât încape, apoi pleci. Cu cât C e mai mare, cu atât sunt necesare mai puține drumuri, deci poți căuta binar cel mai mic C între max(gᵢ) și suma tuturor greutăților.',
    explicatie='Pentru greutățile 7 2 5 10 8 și k = 2: cu C = 18 drumurile sunt 7 2 5 (14) și 10 8 (18), deci merge; cu C = 17 sunt 7 2 5, 10, 8: trei drumuri. Răspunsul este 18.',
    code='''#include <iostream>
using namespace std;

int g[100000], n, k;

int drumuri(long long C) {
    int d = 1;
    long long incarcat = 0;
    for (int i = 0; i < n; i++) {
        if (incarcat + g[i] > C) {   // nu mai încape: camionul pleacă
            d++;
            incarcat = 0;
        }
        incarcat += g[i];
    }
    return d;
}

int main() {
    cin >> n >> k;
    long long st = 0, dr = 0;
    for (int i = 0; i < n; i++) {
        cin >> g[i];
        if (g[i] > st) st = g[i];
        dr += g[i];
    }
    while (st < dr) {
        long long m = (st + dr) / 2;
        if (drumuri(m) <= k) dr = m;
        else st = m + 1;
    }
    cout << st;
    return 0;
}
''',
    tests=['5 2\n7 2 5 10 8', '1 1\n9', '4 4\n3 1 4 1', '4 1\n3 1 4 1', t_trans(8, 3, 10), t_trans(12, 4, 100), t_trans(30, 5, 50),
           t_trans(60, 7, 10000), t_trans(80, 80, 10), t_trans(80, 1, 10000)],
    brute=b_trans,
    quiz=[
        dict(q='De ce căutarea pornește de la max(gᵢ)?', o=['Un colet mai greu decât C nu ar putea fi dus niciodată', 'Pentru că e mai rapid', 'Pentru că primul colet e cel mai greu', 'Nu contează de unde pornește'], a=0, e='Orice capacitate mai mică decât cel mai greu colet e imposibilă.'),
        dict(q='Ce proprietate face căutarea binară corectă?', o=['Dacă transportul merge cu C, merge și cu orice C mai mare', 'Greutățile sunt sortate', 'k ≤ n', 'Suma greutăților e pară'], a=0, e='Monotonia: răspunsurile „merge” formează un sufix al valorilor lui C.'),
    ]))

# ---------------------------------------------------------------- 3096
def b_table(t):
    n, m, k = ints(t)
    return str(sorted(i * j for i in range(1, n + 1) for j in range(1, m + 1))[k - 1])


P.append(dict(
    id='3096', title='Al k-lea număr din tabla înmulțirii', difficulty='grea',
    cerinta='Tabla înmulțirii n × m are pe linia i și coloana j numărul i · j. Dacă scriem toate cele n · m numere în ordine crescătoare (cu repetiții), care este al k-lea?',
    input='Pe o singură linie, n, m și k.',
    output='Al k-lea număr din tabla înmulțirii, în ordine crescătoare.',
    constraints=['1 ≤ n, m ≤ 5·10⁵', '1 ≤ k ≤ n · m'],
    hint='Nu construi tabla. Pentru o valoare x, pe linia i sunt min(m, x / i) numere ≤ x, deci câte(x) se calculează în O(n). Al k-lea număr este cel mai mic x cu câte(x) ≥ k: caută-l binar între 1 și n · m.',
    explicatie='Pentru n = 3, m = 3 tabla conține 1 2 3 2 4 6 3 6 9; sortate: 1 2 2 3 3 4 6 6 9. Al 5-lea este 3: câte(2) = 3 < 5, câte(3) = 3 + 1 + 1 = 5 ≥ 5.',
    code='''#include <iostream>
using namespace std;

long long n, m, k;

long long cate(long long x) {      // câte numere din tablă sunt <= x
    long long c = 0;
    for (long long i = 1; i <= n; i++) c += min(m, x / i);
    return c;
}

int main() {
    cin >> n >> m >> k;
    long long st = 1, dr = n * m;
    while (st < dr) {
        long long mij = (st + dr) / 2;
        if (cate(mij) >= k) dr = mij;
        else st = mij + 1;
    }
    cout << st;
    return 0;
}
''',
    tests=['3 3 5', '1 1 1', '2 3 6', '1 10 7', '10 1 4', '10 10 50', '20 30 1', '20 30 600', '37 41 777', '100 100 5000', '200 150 12345'],
    brute=b_table,
    quiz=[
        dict(q='Câte numere ≤ x sunt pe linia i?', o=['min(m, x / i)', 'x / i', 'm', 'x − i'], a=0, e='Sunt i, 2i, 3i, … până la x, dar cel mult m.'),
        dict(q='De ce rezultatul căutării se află sigur în tablă?', o=['Cel mai mic x cu câte(x) ≥ k e chiar o valoare din tablă, altfel câte(x − 1) ar fi la fel de mare', 'Pentru că n · m e în tablă', 'Nu e sigur, trebuie verificat', 'Pentru că x e prim'], a=0, e='câte crește doar în valorile din tablă.'),
    ]))

# ---------------------------------------------------------------- 3097
def t_mat(n, m, q):
    vals = sorted(R.sample(range(1, 20 * n * m + 20), n * m))
    s = set(vals)
    rows = [line(vals[i * m:(i + 1) * m]) for i in range(n)]
    miss = [x for x in range(0, 20 * n * m + 22) if x not in s][:5000]
    qs = [str(R.choice(vals)) if R.random() < 0.6 else str(R.choice(miss)) for _ in range(q)]
    return f'{n} {m} {q}\n' + '\n'.join(rows) + '\n' + '\n'.join(qs)


def b_mat(t):
    it = t.split('\n')
    n, m, q = map(int, it[0].split())
    pos = {}
    for i in range(n):
        for j, v in enumerate(ints(it[1 + i])):
            pos[v] = f'{i + 1} {j + 1}'
    return '\n'.join(pos.get(int(it[1 + n + k]), 'NU') for k in range(q))


P.append(dict(
    id='3097', title='Căutare într-o matrice sortată', difficulty='ușoară',
    cerinta='Se dă o matrice cu n linii și m coloane ale cărei valori, citite linie cu linie, de la stânga la dreapta, formează un șir strict crescător. Răspunde la q întrebări: pe ce linie și ce coloană se află valoarea x? Folosește o singură căutare binară pe întreaga matrice, ca și cum ar fi un vector cu n · m elemente.',
    input='Pe prima linie, n, m și q. Pe următoarele n linii, câte m numere. Pe fiecare dintre următoarele q linii, câte o valoare x.',
    output='Pentru fiecare întrebare, pe câte o linie, linia și coloana lui x (numerotate de la 1) sau NU dacă x nu apare.',
    constraints=['1 ≤ n, m ≤ 1000', '1 ≤ q ≤ 10⁵', 'valori între 0 și 2·10⁹'],
    hint='Numerotează elementele de la 0 la n · m − 1: elementul cu numărul p este pe linia p / m și coloana p % m. Cauți binar pe p ca într-un vector obișnuit.',
    explicatie='Pentru matricea 3 × 4 cu 1 3 5 7 / 10 11 16 20 / 23 30 34 60 și x = 16: p = 6 dă linia 6 / 4 = 1 și coloana 6 % 4 = 2 (de la 0), adică linia 2, coloana 3.',
    code='''#include <iostream>
using namespace std;

long long a[1000][1000];
int n, m;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int q;
    cin >> n >> m >> q;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) cin >> a[i][j];
    while (q--) {
        long long x;
        cin >> x;
        int st = 0, dr = n * m - 1;
        bool gasit = false;
        while (st <= dr) {
            int p = (st + dr) / 2;
            long long v = a[p / m][p % m];
            if (v == x) {
                cout << p / m + 1 << ' ' << p % m + 1 << '\\n';
                gasit = true;
                break;
            }
            if (x < v) dr = p - 1;
            else st = p + 1;
        }
        if (!gasit) cout << "NU\\n";
    }
    return 0;
}
''',
    tests=['3 4 3\n1 3 5 7\n10 11 16 20\n23 30 34 60\n16\n60\n13', '1 1 2\n5\n5\n4', t_mat(2, 3, 10), t_mat(5, 1, 10), t_mat(1, 7, 10), t_mat(10, 10, 100), t_mat(40, 25, 500)],
    brute=b_mat,
    quiz=[
        dict(q='Într-o matrice cu m = 4 coloane, unde e elementul cu numărul p = 9 (de la 0)?', o=['Linia 2, coloana 1 (de la 0)', 'Linia 1, coloana 2 (de la 0)', 'Linia 2, coloana 2 (de la 0)', 'Linia 3, coloana 0 (de la 0)'], a=0, e='9 / 4 = 2 și 9 % 4 = 1.'),
        dict(q='Câți pași face, cel mult, căutarea pentru o matrice de 1000 × 1000?', o=['Aproximativ 20', 'Aproximativ 1000', 'Aproximativ 2000', 'Aproximativ 10⁶'], a=0, e='log₂ 10⁶ ≈ 20.'),
    ]))

# ---------------------------------------------------------------- 3098
def b_geo(t):
    a, n, m = ints(t)
    if a % m == 1 % m and a == 1:
        return str((n + 1) % m)
    if a == 1:
        return str((n + 1) % m)
    mod = m * (a - 1)
    return str((pow(a, n + 1, mod) - 1) // (a - 1) % m)


P.append(dict(
    id='3098', title='Suma unei progresii geometrice, modulo m', difficulty='grea',
    cerinta='Se dau numerele naturale a, n și m. Calculează restul împărțirii la m a sumei S = 1 + a + a² + … + aⁿ. Numărul m nu este neapărat prim, deci formula (aⁿ⁺¹ − 1) / (a − 1) nu se poate folosi cu resturi.',
    input='Pe o singură linie, a, n și m.',
    output='S mod m.',
    constraints=['1 ≤ a ≤ 10⁹', '0 ≤ n ≤ 10¹⁸', '1 ≤ m ≤ 10⁹'],
    hint='Fie S(n) = 1 + a + … + aⁿ. Dacă n este impar, termenii se împart în două jumătăți egale de câte h + 1 termeni, cu h = (n − 1) / 2: S(n) = S(h) · (1 + aʰ⁺¹). Dacă n este par și pozitiv, S(n) = 1 + a · S(n − 1). Cazul de bază: S(0) = 1. Puterea aʰ⁺¹ se calculează prin exponențiere rapidă. La fiecare pas n cel puțin se înjumătățește la două apeluri, deci sunt O(log n) apeluri.',
    explicatie='Pentru a = 2, n = 5, m = 100: S(5) = S(2) · (1 + 2³) = 7 · 9 = 63, iar 1 + 2 + 4 + 8 + 16 + 32 = 63. S(2) = 1 + 2 · S(1) = 1 + 2 · 3 = 7.',
    code='''#include <iostream>
using namespace std;

long long a, m;

long long putere(long long b, long long e) {
    long long r = 1 % m;
    b %= m;
    while (e > 0) {
        if (e % 2 == 1) r = r * b % m;
        b = b * b % m;
        e /= 2;
    }
    return r;
}

long long S(long long n) {                     // 1 + a + ... + a^n, modulo m
    if (n == 0) return 1 % m;
    if (n % 2 == 1) {
        long long h = (n - 1) / 2;
        return S(h) * ((1 + putere(a, h + 1)) % m) % m;
    }
    return (1 + a % m * S(n - 1)) % m;
}

int main() {
    long long n;
    cin >> a >> n >> m;
    cout << S(n);
    return 0;
}
''',
    tests=['2 5 100', '1 0 1', '1 1000000000000000000 1000000000', '3 0 7', '7 1 1', '10 3 1000000000', '2 62 1000000000',
           '999999999 1000000000000000000 999999937', '6 999999999999999999 1000000000'] +
          [f'{R.randint(1, 10**9)} {R.randint(0, 10**18)} {R.randint(1, 10**9)}' for _ in range(5)] +
          [f'{R.randint(1, 20)} {R.randint(0, 40)} {R.randint(1, 1000)}' for _ in range(4)],
    brute=b_geo,
    quiz=[
        dict(q='De ce S(n) = S(h) · (1 + aʰ⁺¹) pentru n impar?', o=['A doua jumătate a termenilor este prima jumătate înmulțită cu aʰ⁺¹', 'Pentru că n e impar', 'Din formula (aⁿ⁺¹ − 1) / (a − 1)', 'Nu e adevărat'], a=0, e='aʰ⁺¹ + … + aⁿ = aʰ⁺¹ · (1 + … + aʰ).'),
        dict(q='De ce nu folosim (aⁿ⁺¹ − 1) / (a − 1) cu resturi?', o=['Împărțirea nu se poate face direct pe resturi când m nu e prim (sau a − 1 nu e prim cu m)', 'Pentru că aⁿ⁺¹ e prea mare', 'Pentru că a − 1 poate fi 1', 'Se poate folosi'], a=0, e='Ar trebui un invers modular, care nu există mereu.'),
        dict(q='De ce returnăm 1 % m și nu 1?', o=['Pentru m = 1 răspunsul trebuie să fie 0', 'Ca să evităm overflow', 'Pentru că 1 nu e rest', 'Nu e diferență'], a=0, e='Orice număr dă restul 0 la împărțirea cu 1.'),
    ]))

# ---------------------------------------------------------------- 3099 / 3100
P.append(dict(
    id='3099', title='Înmulțire modulară prin înjumătățire', difficulty='medie',
    cerinta='Se dau numerele naturale a, b și m, fiecare până la 10¹⁸. Calculează a · b mod m. Produsul a · b nu încape în long long, așa că trebuie calculat prin divide et impera: a · b = 2 · (a · [b/2]) dacă b e par și a · b = 2 · (a · [b/2]) + a dacă b e impar, luând restul la m după fiecare adunare.',
    input='Pe o singură linie, a, b și m.',
    output='a · b mod m.',
    constraints=['0 ≤ a, b ≤ 10¹⁸', '1 ≤ m ≤ 10¹⁸'],
    hint='inm(a, b) = 0 dacă b = 0; altfel t = inm(a, b / 2), apoi t = (t + t) % m și, dacă b e impar, t = (t + a) % m. Ia mai întâi a %= m: atunci toate valorile sunt sub 10¹⁸, iar o sumă de două e sub 2·10¹⁸, care încape în long long (până la ~9,2·10¹⁸).',
    explicatie='Pentru a = 7, b = 13, m = 10: 13 = 1101 în baza 2. inm(7, 1) = 7, inm(7, 3) = 14 + 7 = 21 → 1, inm(7, 6) = 2 → 2, inm(7, 13) = 4 + 7 = 11 → 1. Într-adevăr 7 · 13 = 91, restul 1.',
    code='''#include <iostream>
using namespace std;

long long m;

long long inm(long long a, long long b) {      // a * b % m, cu a < m
    if (b == 0) return 0;
    long long t = inm(a, b / 2);
    t = (t + t) % m;
    if (b % 2 == 1) t = (t + a) % m;
    return t;
}

int main() {
    long long a, b;
    cin >> a >> b >> m;
    cout << inm(a % m, b);
    return 0;
}
''',
    tests=['7 13 10', '0 5 3', '5 0 3', '123 456 1', '1000000000000000000 1000000000000000000 999999999999999989',
           '999999999999999999 999999999999999999 1000000000000000000'] +
          [f'{R.randint(0, 10**18)} {R.randint(0, 10**18)} {R.randint(1, 10**18)}' for _ in range(8)],
    brute=lambda t: str(ints(t)[0] * ints(t)[1] % ints(t)[2]),
    quiz=[
        dict(q='Câte apeluri face inm pentru b ≈ 10¹⁸?', o=['Aproximativ 60', 'Aproximativ 10⁹', 'Aproximativ 10¹⁸', 'Exact 2'], a=0, e='b se înjumătățește la fiecare apel: log₂ 10¹⁸ ≈ 60.'),
        dict(q='De ce e important a %= m la început?', o=['Ca t + a să rămână sub 2·10¹⁸ și să încapă în long long', 'Ca rezultatul să fie pozitiv', 'Ca b să fie mai mic', 'Nu e important'], a=0, e='Altfel a ar putea fi mai mare decât m și suma ar putea crește necontrolat.'),
    ]))

P.append(dict(
    id='3100', title='Exponențiere cu numere până la 10¹⁸', difficulty='medie',
    cerinta='Se dau numerele naturale a, b și m, fiecare până la 10¹⁸. Calculează aᵇ mod m prin exponențiere rapidă. Cum produsele intermediare nu încap în long long, înmulțirile modulo m se fac și ele prin înjumătățire (ca în problema „Înmulțire modulară prin înjumătățire”).',
    input='Pe o singură linie, a, b și m.',
    output='aᵇ mod m.',
    constraints=['0 ≤ a, b ≤ 10¹⁸', '1 ≤ m ≤ 10¹⁸', 'prin convenție, 0⁰ = 1'],
    hint='putere(a, b): dacă b = 0 rezultatul e 1 % m; altfel p = putere(a, b / 2), p = inm(p, p), iar dacă b e impar, p = inm(p, a). Sunt O(log b) apeluri de putere, fiecare cu O(log m) pași în inm.',
    explicatie='Pentru a = 3, b = 13, m = 100: 3¹³ = 1 594 323, restul 23. Exponentul 13 se înjumătățește: 13 → 6 → 3 → 1 → 0.',
    code='''#include <iostream>
using namespace std;

long long m;

long long inm(long long a, long long b) {      // a * b % m, cu a, b < m
    if (b == 0) return 0;
    long long t = inm(a, b / 2);
    t = (t + t) % m;
    if (b % 2 == 1) t = (t + a) % m;
    return t;
}

long long putere(long long a, long long b) {
    if (b == 0) return 1 % m;
    long long p = putere(a, b / 2);
    p = inm(p, p);
    if (b % 2 == 1) p = inm(p, a);
    return p;
}

int main() {
    long long a, b;
    cin >> a >> b >> m;
    cout << putere(a % m, b);
    return 0;
}
''',
    tests=['3 13 100', '0 0 7', '0 0 1', '5 0 1000', '0 9 5', '2 1000000000000000000 1000000000000000000',
           '999999999999999999 999999999999999999 999999999999999989'] +
          [f'{R.randint(0, 10**18)} {R.randint(0, 10**18)} {R.randint(1, 10**18)}' for _ in range(7)],
    brute=lambda t: str(pow(ints(t)[0], ints(t)[1], ints(t)[2])),
    quiz=[
        dict(q='Câte înmulțiri modulare face putere pentru b = 10¹⁸, cel mult?', o=['Aproximativ 120 (două pe nivel, 60 de niveluri)', 'Aproximativ 10¹⁸', 'Aproximativ 10⁹', 'Exact 60'], a=0, e='La fiecare nivel: un pătrat și poate o înmulțire cu a.'),
        dict(q='Ce întoarce programul pentru a = 0, b = 0, m = 1?', o=['0', '1', 'Nimic, se blochează', '-1'], a=0, e='1 % 1 = 0: orice rest la 1 este 0.'),
    ]))

# ---------------------------------------------------------------- 3101
def t_major(n, has):
    if has:
        x = R.randint(1, 10**9)
        k = n // 2 + 1 + R.randint(0, (n - 1) // 2 - 0 if n > 1 else 0) // 3
        a = [x] * min(k, n) + [R.randint(1, 10**9) for _ in range(n - min(k, n))]
    else:
        a = [R.randint(1, 5) for _ in range(n)]
    R.shuffle(a)
    return f'{n}\n{line(a)}'


def b_major(t):
    a = ints(t)[1:]
    from collections import Counter
    v, c = Counter(a).most_common(1)[0]
    return str(v) if 2 * c > len(a) else '-1'


P.append(dict(
    id='3101', title='Elementul majoritar, prin divide et impera', difficulty='medie',
    cerinta='Un element al unui vector cu n elemente este majoritar dacă apare de mai mult de n/2 ori. Determină elementul majoritar prin divide et impera, sau afișează -1 dacă nu există.',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente.',
    output='Elementul majoritar sau -1.',
    constraints=['1 ≤ n ≤ 10⁵', '1 ≤ elemente ≤ 10⁹'],
    hint='Dacă x e majoritar în v[st..dr], atunci e majoritar în cel puțin una dintre jumătăți (altfel ar apărea de cel mult jumătate din ori). Deci afli candidatul fiecărei jumătăți și numeri, în tot intervalul, de câte ori apare fiecare candidat. Complexitate: O(n log n).',
    explicatie='Pentru 2 7 2 7 7 (n = 5): stânga 2 7 2 are majoritarul 2, dreapta 7 7 are majoritarul 7. În tot vectorul, 2 apare de 2 ori, 7 de 3 ori, iar 3 > 5/2: răspunsul este 7.',
    code='''#include <iostream>
using namespace std;

int v[100000];

int numara(int x, int st, int dr) {
    int c = 0;
    for (int i = st; i <= dr; i++) c += (v[i] == x);
    return c;
}

// elementul majoritar din v[st..dr] sau -1
int majoritar(int st, int dr) {
    if (st == dr) return v[st];
    int m = (st + dr) / 2;
    int a = majoritar(st, m), b = majoritar(m + 1, dr);
    int lung = dr - st + 1;
    if (a != -1 && 2 * numara(a, st, dr) > lung) return a;
    if (b != -1 && 2 * numara(b, st, dr) > lung) return b;
    return -1;
}

int main() {
    int n;
    cin >> n;
    for (int i = 0; i < n; i++) cin >> v[i];
    cout << majoritar(0, n - 1);
    return 0;
}
''',
    tests=['5\n2 7 2 7 7', '1\n9', '2\n4 5', '2\n4 4', '4\n1 2 1 2', '7\n3 3 4 2 4 4 2', t_major(11, True), t_major(50, True), t_major(51, False),
           t_major(1000, True), t_major(100000, True), t_major(100000, False)],
    brute=b_major,
    quiz=[
        dict(q='De ce elementul majoritar din tot intervalul este majoritar și într-o jumătate?', o=['Dacă ar fi cel mult jumătate în fiecare jumătate, ar fi cel mult jumătate în total', 'Pentru că jumătățile sunt egale', 'Pentru că e cel mai mare', 'Nu e mereu adevărat'], a=0, e='a ≤ L₁/2 și b ≤ L₂/2 dau a + b ≤ (L₁ + L₂)/2.'),
        dict(q='Care este complexitatea?', o=['O(n log n)', 'O(n²)', 'O(n)', 'O(log n)'], a=0, e='Pe fiecare nivel al recursiei numărăm în total O(n) elemente, iar nivelurile sunt log n.'),
    ]))
