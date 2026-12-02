#!/usr/bin/env python3
"""Informatică IX, chapter 7 (Sume parțiale și doi indici): seven classic problems
from CSES (Range Queries, Sorting and Searching) and infoarena (ssm), ids 3080–3086,
statements in our own words.

Compiles every solution, runs it on its tests, checks each answer against a Python
brute force, then adds the problems to the details, exercises.json and
problem_quizzes.json and rebuilds summaries.json:

  python3 tool/cses/build.py

The random tests are seeded, so a rerun gives the same files."""
import json, os, random, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
sys.path.insert(0, os.path.join(HERE, '..'))
import details  # noqa: E402

CHAPTER = '7. Sume parțiale și doi indici'
NORM = lambda s: '\n'.join(l.rstrip() for l in s.replace('\r', '').split('\n')).strip()
R = random.Random(3080)


def arr(n, lo, hi):
    return [R.randint(lo, hi) for _ in range(n)]


def line(a):
    return ' '.join(map(str, a))


# ---------------------------------------------------------------- tests
def t_static(n, q, lo=1, hi=10**9):
    a = arr(n, lo, hi)
    qs = []
    for _ in range(q):
        x, y = sorted((R.randint(1, n), R.randint(1, n)))
        qs.append(f'{x} {y}')
    return f'{n} {q}\n{line(a)}\n' + '\n'.join(qs)


def b_static(t, op):
    it = t.split('\n')
    n, q = map(int, it[0].split())
    a = list(map(int, it[1].split()))
    out = []
    for k in range(q):
        x, y = map(int, it[2 + k].split())
        r = 0
        for v in a[x - 1:y]:
            r = op(r, v)
        out.append(str(r))
    return '\n'.join(out)


def t_forest(n, q, dens=0.4):
    g = [''.join('*' if R.random() < dens else '.' for _ in range(n)) for _ in range(n)]
    qs = []
    for _ in range(q):
        y1, y2 = sorted((R.randint(1, n), R.randint(1, n)))
        x1, x2 = sorted((R.randint(1, n), R.randint(1, n)))
        qs.append(f'{y1} {x1} {y2} {x2}')
    return f'{n} {q}\n' + '\n'.join(g) + '\n' + '\n'.join(qs)


def b_forest(t):
    it = t.split('\n')
    n, q = map(int, it[0].split())
    g = it[1:1 + n]
    out = []
    for k in range(q):
        y1, x1, y2, x2 = map(int, it[1 + n + k].split())
        out.append(str(sum(g[i][j] == '*' for i in range(y1 - 1, y2) for j in range(x1 - 1, x2))))
    return '\n'.join(out)


def b_maxsum(t):
    it = t.split()
    n = int(it[0])
    a = list(map(int, it[1:1 + n]))
    best = None
    for i in range(n):
        s = 0
        for j in range(i, n):
            s += a[j]
            if best is None or s > best:
                best = s
    return str(best)


def b_ssm(t):
    it = t.split()
    n = int(it[0])
    a = list(map(int, it[1:1 + n]))
    best = None
    for i in range(n):
        s = 0
        for j in range(i, n):
            s += a[j]
            key = (s, -i, -j)
            if best is None or key > best:
                best = key
    return f'{best[0]} {-best[1] + 1} {-best[2] + 1}'


def b_sums2(t):
    it = t.split()
    n, x = int(it[0]), int(it[1])
    a = list(map(int, it[2:2 + n]))
    c = 0
    for i in range(n):
        s = 0
        for j in range(i, n):
            s += a[j]
            c += s == x
    return str(c)


def b_div(t):
    it = t.split()
    n = int(it[0])
    a = list(map(int, it[1:1 + n]))
    c = 0
    for i in range(n):
        s = 0
        for j in range(i, n):
            s += a[j]
            c += s % n == 0
    return str(c)


def nx(n, x, lo, hi):
    return f'{n} {x}\n{line(arr(n, lo, hi))}'


def na(n, lo, hi):
    return f'{n}\n{line(arr(n, lo, hi))}'


SURSA_CSES = 'CSES Problem Set · '
P = []

P.append(dict(
    id='3080', title='Static Range Sum Queries', difficulty='ușoară', sursa=SURSA_CSES + 'Range Queries',
    cerinta='Se dă un șir de n numere naturale. Trebuie să răspunzi la q întrebări de forma „care este suma elementelor de pe pozițiile de la a la b?”.',
    input='Pe prima linie, n și q. Pe a doua linie, cele n elemente x₁, x₂, …, xₙ. Pe fiecare dintre următoarele q linii, câte o întrebare: a și b.',
    output='Pentru fiecare întrebare, pe câte o linie, suma xₐ + xₐ₊₁ + … + x_b.',
    constraints=['1 ≤ n, q ≤ 2·10⁵', '1 ≤ xᵢ ≤ 10⁹', '1 ≤ a ≤ b ≤ n'],
    hint='Calculează o singură dată s[i] = x₁ + … + xᵢ (cu s[0] = 0). Atunci suma de la a la b este s[b] − s[a−1], deci fiecare întrebare se rezolvă în O(1). Suma poate ajunge la 2·10¹⁴: folosește long long.',
    explicatie='Pentru șirul 3 2 4 5 1 1 5 3: s = 0 3 5 9 14 15 16 21 24. Întrebarea 2 4 dă s[4] − s[1] = 14 − 3 = 11 (2 + 4 + 5); 5 6 dă 16 − 14 = 2; 1 8 dă 24; 3 3 dă 4.',
    code='''#include <iostream>
using namespace std;

long long s[200001];

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n, q;
    cin >> n >> q;
    for (int i = 1; i <= n; i++) {
        long long x;
        cin >> x;
        s[i] = s[i - 1] + x;
    }
    while (q--) {
        int a, b;
        cin >> a >> b;
        cout << s[b] - s[a - 1] << '\\n';
    }
    return 0;
}
''',
    tests=['8 4\n3 2 4 5 1 1 5 3\n2 4\n5 6\n1 8\n3 3', '1 1\n7\n1 1', t_static(5, 6, 1, 10),
           t_static(40, 30, 1, 1000), t_static(300, 200), t_static(1000, 500, 10**9, 10**9)],
    brute=lambda t: b_static(t, lambda r, v: r + v),
    quiz=[
        dict(q='Cu s[i] = x₁ + … + xᵢ, ce formulă dă suma de la a la b?', o=['s[b] − s[a − 1]', 's[b] − s[a]', 's[b − 1] − s[a]', 's[b] + s[a]'], a=0, e='Din s[b] scădem tot ce e înainte de a, adică s[a − 1].'),
        dict(q='De ce s e de tip long long?', o=['Suma tuturor poate fi 2·10⁵ · 10⁹ = 2·10¹⁴, mult peste int', 'Pentru că n e mare', 'Ca programul să meargă mai repede', 'Nu e nevoie'], a=0, e='int ține până la aproximativ 2,1·10⁹.'),
        dict(q='Care e complexitatea totală?', o=['O(n + q)', 'O(n · q)', 'O(q log n)', 'O(n²)'], a=0, e='O(n) pentru sumele parțiale și O(1) pe întrebare.'),
    ]))

P.append(dict(
    id='3081', title='Range Xor Queries', difficulty='ușoară', sursa=SURSA_CSES + 'Range Queries',
    cerinta='Se dă un șir de n numere naturale. Trebuie să răspunzi la q întrebări de forma „cât face xₐ XOR xₐ₊₁ XOR … XOR x_b?”. XOR (operatorul ^ din C++) este „sau exclusiv” bit cu bit.',
    input='Pe prima linie, n și q. Pe a doua linie, cele n elemente. Pe fiecare dintre următoarele q linii, câte o întrebare: a și b.',
    output='Pentru fiecare întrebare, pe câte o linie, rezultatul XOR pe intervalul [a, b].',
    constraints=['1 ≤ n, q ≤ 2·10⁵', '1 ≤ xᵢ ≤ 10⁹', '1 ≤ a ≤ b ≤ n'],
    hint='Același truc ca la sume: p[i] = x₁ ^ x₂ ^ … ^ xᵢ, cu p[0] = 0. XOR-ul își este propriul invers (v ^ v = 0), deci rezultatul pe [a, b] este p[b] ^ p[a−1].',
    explicatie='Pentru 3 2 4 5 1 1 5 3: p = 0 3 1 5 0 1 0 5 6. Întrebarea 2 4 dă p[4] ^ p[1] = 0 ^ 3 = 3 (2 ^ 4 ^ 5 = 3); 5 6 dă 0 ^ 1 = 0; 1 8 dă 6; 3 3 dă 4.',
    code='''#include <iostream>
using namespace std;

int p[200001];

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n, q;
    cin >> n >> q;
    for (int i = 1; i <= n; i++) {
        int x;
        cin >> x;
        p[i] = p[i - 1] ^ x;
    }
    while (q--) {
        int a, b;
        cin >> a >> b;
        cout << (p[b] ^ p[a - 1]) << '\\n';
    }
    return 0;
}
''',
    tests=['8 4\n3 2 4 5 1 1 5 3\n2 4\n5 6\n1 8\n3 3', '1 1\n7\n1 1', t_static(6, 8, 1, 7),
           t_static(50, 40, 1, 1000), t_static(400, 300), t_static(1000, 500, 1, 3)],
    brute=lambda t: b_static(t, lambda r, v: r ^ v),
    quiz=[
        dict(q='De ce merge p[b] ^ p[a − 1]?', o=['Pentru că v ^ v = 0: elementele de dinainte de a apar de două ori și se anulează', 'Pentru că XOR e la fel cu scăderea', 'Pentru că elementele sunt pozitive', 'Nu merge, trebuie parcurs intervalul'], a=0, e='p[a − 1] conține x₁…xₐ₋₁, care apar și în p[b]; XOR-ul lor cu ele însele dă 0.'),
        dict(q='E nevoie de long long pentru p?', o=['Nu: XOR-ul unor numere sub 2³⁰ rămâne sub 2³⁰', 'Da, ca la sume', 'Da, pentru că n e mare', 'Doar dacă q e mare'], a=0, e='XOR nu „crește” peste cel mai mare bit al operanzilor; 10⁹ < 2³⁰.'),
        dict(q='Cât face 5 ^ 3?', o=['6', '8', '2', '7'], a=0, e='101 ^ 011 = 110 = 6.'),
    ]))

P.append(dict(
    id='3082', title='Forest Queries', difficulty='medie', sursa=SURSA_CSES + 'Range Queries',
    cerinta='O pădure este o hartă de n × n pătrățele; fiecare pătrățel este gol (.) sau are un copac (*). Trebuie să răspunzi la q întrebări: câți copaci sunt în dreptunghiul cu colțul stânga-sus în (y₁, x₁) și colțul dreapta-jos în (y₂, x₂)? y este linia, x este coloana, numerotate de la 1.',
    input='Pe prima linie, n și q. Pe următoarele n linii, harta: câte n caractere . sau *. Pe fiecare dintre următoarele q linii, câte o întrebare: y₁ x₁ y₂ x₂.',
    output='Pentru fiecare întrebare, pe câte o linie, numărul de copaci din dreptunghi.',
    constraints=['1 ≤ n ≤ 1000', '1 ≤ q ≤ 2·10⁵', '1 ≤ y₁ ≤ y₂ ≤ n', '1 ≤ x₁ ≤ x₂ ≤ n'],
    hint='Sume parțiale pe matrice: s[i][j] = câți copaci sunt în dreptunghiul (1, 1)–(i, j). Se calculează cu s[i][j] = s[i−1][j] + s[i][j−1] − s[i−1][j−1] + (copac în (i, j)). Răspunsul este s[y₂][x₂] − s[y₁−1][x₂] − s[y₂][x₁−1] + s[y₁−1][x₁−1]: colțul scăzut de două ori se adună înapoi.',
    explicatie='În exemplu, dreptunghiul 2 2 3 4 cuprinde liniile 2–3 și coloanele 2–4: „*..” și „**.” — 3 copaci. 3 1 3 1 este un singur pătrățel, cu copac. 1 1 1 4 este prima linie, „.*..”, cu 1 copac.',
    code='''#include <iostream>
using namespace std;

int s[1001][1001];

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n, q;
    cin >> n >> q;
    for (int i = 1; i <= n; i++) {
        string row;
        cin >> row;
        for (int j = 1; j <= n; j++)
            s[i][j] = s[i - 1][j] + s[i][j - 1] - s[i - 1][j - 1] + (row[j - 1] == '*');
    }
    while (q--) {
        int y1, x1, y2, x2;
        cin >> y1 >> x1 >> y2 >> x2;
        cout << s[y2][x2] - s[y1 - 1][x2] - s[y2][x1 - 1] + s[y1 - 1][x1 - 1] << '\\n';
    }
    return 0;
}
''',
    tests=['4 3\n.*..\n*.**\n**..\n****\n2 2 3 4\n3 1 3 1\n1 1 1 4', '1 2\n*\n1 1 1 1\n1 1 1 1', '2 1\n..\n..\n1 1 2 2',
           t_forest(5, 10), t_forest(20, 40, 0.5), t_forest(60, 100, 0.3), t_forest(100, 200, 0.9)],
    brute=b_forest,
    quiz=[
        dict(q='De ce se adună înapoi s[y₁ − 1][x₁ − 1]?', o=['Colțul de sus-stânga a fost scăzut de două ori', 'Ca să numărăm și copacul din (y₁, x₁)', 'Pentru că indicii încep de la 1', 'Nu trebuie adunat'], a=0, e='Dreptunghiul de deasupra și cel din stânga se suprapun exact în acel colț.'),
        dict(q='Cât costă răspunsul la o întrebare, după precalculare?', o=['O(1)', 'O(n)', 'O(n²)', 'O(log n)'], a=0, e='Patru valori din tabel.'),
        dict(q='De ce matricea s are dimensiunea 1001 × 1001 și nu 1000 × 1000?', o=['Linia și coloana 0 rămân 0, ca formula să meargă și la marginea hărții', 'Pentru siguranță', 'Pentru caracterul de final de șir', 'Ca să încapă q'], a=0, e='Când y₁ = 1, formula folosește s[0][…] = 0.'),
    ]))

P.append(dict(
    id='3083', title='Maximum Subarray Sum', difficulty='medie', sursa=SURSA_CSES + 'Sorting and Searching',
    cerinta='Se dă un șir de n numere întregi. Afișează cea mai mare sumă a unei secvențe nevide (elemente aflate pe poziții consecutive).',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente.',
    output='Suma maximă a unei secvențe nevide.',
    constraints=['1 ≤ n ≤ 2·10⁵', '−10⁹ ≤ xᵢ ≤ 10⁹'],
    hint='Cu sume parțiale: secvența care se termină în j are suma maximă s[j] − min(s[0], …, s[j−1]). Parcurgi o dată, ținând minimul sumelor parțiale de până acum (algoritmul lui Kadane spune același lucru: cur = max(x, cur + x)). Dacă toate numerele sunt negative, răspunsul este cel mai mare dintre ele, nu 0.',
    explicatie='Pentru −1 3 −2 5 3 −5 2 2 cea mai bună secvență este 3 −2 5 3, cu suma 9.',
    code='''#include <iostream>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n;
    cin >> n;
    long long s = 0, mn = 0, best = -4e18;
    for (int i = 0; i < n; i++) {
        long long x;
        cin >> x;
        s += x;                       // s = suma primelor i + 1 elemente
        if (s - mn > best) best = s - mn;
        if (s < mn) mn = s;           // minimul lui s[0..i]
    }
    cout << best;
    return 0;
}
''',
    tests=['8\n-1 3 -2 5 3 -5 2 2', '1\n-5', '3\n-3 -1 -2', '4\n1000000000 1000000000 1000000000 1000000000',
           na(10, -10, 10), na(50, -100, 100), na(300, -10**9, 10**9), na(1000, -10**9, 10**9), na(1000, -10**9, -1)],
    brute=b_maxsum,
    quiz=[
        dict(q='Care e răspunsul pentru șirul −3 −1 −2?', o=['−1', '0', '−6', '−3'], a=0, e='Secvența trebuie să fie nevidă, deci cea mai bună e doar −1.'),
        dict(q='De ce se actualizează best înainte de mn la fiecare pas?', o=['Ca secvența să conțină cel puțin elementul curent (nu poate fi vidă)', 'E indiferent', 'Ca să fie mai rapid', 'Pentru numerele pozitive'], a=0, e='Dacă mn ar include deja s curent, s − mn ar putea fi 0, adică secvența vidă.'),
        dict(q='Încape rezultatul în int?', o=['Nu: poate ajunge la 2·10¹⁴', 'Da', 'Doar pentru numere pozitive', 'Da, dacă n ≤ 10⁵'], a=0, e='2·10⁵ elemente de 10⁹.'),
    ]))

P.append(dict(
    id='3084', title='ssm', difficulty='medie', sursa='infoarena · ssm (Subsecvență de sumă maximă)',
    cerinta='Se dă un șir de n numere întregi. Găsește secvența (elemente pe poziții consecutive, cel puțin unul) cu suma maximă. Dacă sunt mai multe, alege-o pe cea care începe cel mai devreme, iar dintre acestea pe cea mai scurtă. Pe infoarena datele se citesc din ssm.in și se scriu în ssm.out; aici, de la tastatură și pe ecran.',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente.',
    output='Suma maximă, poziția de început și poziția de sfârșit a secvenței, separate prin spațiu (pozițiile numerotate de la 1).',
    constraints=['1 ≤ n ≤ 6·10⁶', '|xᵢ| ≤ 10⁴'],
    hint='Sume parțiale cu minimul de până acum, ca la Maximum Subarray Sum, dar ții minte și unde a fost minimul. Ca secvența să înceapă cât mai devreme, mută poziția minimului doar când găsești o sumă strict mai mică; ca ea să fie cât mai scurtă, actualizează răspunsul doar la o sumă strict mai mare. n e mare: citește repede (ios::sync_with_stdio(false)) și nu păstra șirul.',
    explicatie='Pentru 5 −6 3 4 −2 3 −3: secvența 3 4 −2 3, de pe pozițiile 3–6, are suma 8, cea mai mare.',
    code='''#include <iostream>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n;
    cin >> n;
    long long s = 0, mn = 0, best = -4e18;
    int mnPos = 0, beg = 1, end = 1;  // s[mnPos] = mn, minimul lui s[0..i-1]
    for (int i = 1; i <= n; i++) {
        int x;
        cin >> x;
        s += x;
        if (s - mn > best) {          // strict: la egalitate rămâne secvența mai scurtă
            best = s - mn;
            beg = mnPos + 1;
            end = i;
        }
        if (s < mn) {                 // strict: la egalitate rămâne începutul mai devreme
            mn = s;
            mnPos = i;
        }
    }
    cout << best << ' ' << beg << ' ' << end;
    return 0;
}
''',
    tests=['7\n5 -6 3 4 -2 3 -3', '1\n-7', '4\n-2 -1 -1 -3', '5\n1 -1 1 -1 1', '6\n0 0 3 -3 0 3', '3\n0 0 0',
           na(10, -5, 5), na(30, -3, 3), na(200, -10**4, 10**4), na(1000, -2, 2), na(1500, -10**4, 10**4)],
    brute=b_ssm,
    quiz=[
        dict(q='Pentru 1 −1 1 −1 1 ce se afișează?', o=['1 1 1', '1 5 5', '1 1 5', '1 3 3'], a=0, e='Mai multe secvențe au suma 1; prima începe la 1 și cea mai scurtă de acolo e chiar 1.'),
        dict(q='De ce mutăm poziția minimului doar când s < mn (strict)?', o=['La egalitate, minimul mai vechi dă un început mai devreme', 'Ca să fie mai scurtă secvența', 'E indiferent', 'Pentru că sumele sunt pozitive'], a=0, e='Același minim mai la stânga înseamnă o secvență cu aceeași sumă care începe mai devreme.'),
        dict(q='De ce nu păstrăm șirul într-un vector?', o=['Nu e nevoie: fiecare număr e folosit o singură dată, când e citit', 'Nu încape în memorie nici cu int', 'Vectorii sunt lenți', 'Așa cere enunțul'], a=0, e='Ajung câteva variabile; memoria rămâne O(1).'),
    ]))

P.append(dict(
    id='3085', title='Subarray Sums II', difficulty='grea', sursa=SURSA_CSES + 'Sorting and Searching',
    cerinta='Se dă un șir de n numere întregi și un număr x. Numără secvențele (elemente pe poziții consecutive, cel puțin unul) care au suma exact x.',
    input='Pe prima linie, n și x. Pe a doua linie, cele n elemente.',
    output='Numărul de secvențe cu suma x.',
    constraints=['1 ≤ n ≤ 2·10⁵', '−10⁹ ≤ x, aᵢ ≤ 10⁹'],
    hint='Secvența (i, j] are suma s[j] − s[i]. Ea e egală cu x dacă s[i] = s[j] − x. Parcurgi șirul și, pentru fiecare j, aduni de câte ori a apărut deja suma s[j] − x. Sumele pot fi negative și foarte mari, deci nu merge un vector de frecvență: folosește map<long long, int> (sau unordered_map). Doi indici nu merg, pentru că numerele pot fi negative.',
    explicatie='Pentru 2 −1 3 5 −2 și x = 2: s = 0 2 1 4 9 7. Perechile i < j cu s[j] − s[i] = 2 sunt (0, 1) și (1, 3), adică secvențele 2 și −1 3. Răspunsul este 2.',
    code='''#include <iostream>
#include <map>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n;
    long long x;
    cin >> n >> x;
    map<long long, int> seen;         // de câte ori a apărut fiecare sumă parțială
    seen[0] = 1;                      // s[0] = 0
    long long s = 0, cnt = 0;
    for (int i = 0; i < n; i++) {
        long long a;
        cin >> a;
        s += a;
        auto it = seen.find(s - x);
        if (it != seen.end()) cnt += it->second;
        seen[s]++;
    }
    cout << cnt;
    return 0;
}
''',
    tests=['5 2\n2 -1 3 5 -2', '1 5\n5', '1 -3\n4', '4 0\n0 0 0 0', '6 3\n1 2 -2 2 1 0',
           nx(20, 0, -3, 3), nx(60, 5, -5, 5), nx(400, 10, -10, 10), nx(800, 0, -1, 1),
           nx(1000, 10**9, -10**9, 10**9), f'5 -1000000000\n-1000000000 1000000000 -1000000000 0 0'],
    brute=b_sums2,
    quiz=[
        dict(q='De ce nu merge metoda cu doi indici, ca la numere pozitive?', o=['Cu numere negative, suma nu mai crește când lărgești secvența', 'Pentru că n e prea mare', 'Pentru că x poate fi 0', 'Merge și aici'], a=0, e='Doi indici se bazează pe monotonia sumei.'),
        dict(q='De ce seen[0] = 1 de la început?', o=['Pentru secvențele care încep la prima poziție (s[0] = 0)', 'Ca map-ul să nu fie gol', 'Pentru x = 0', 'Nu e necesar'], a=0, e='Fără el, o secvență 1..j cu suma x n-ar fi numărată.'),
        dict(q='Cât de mare poate fi rezultatul pentru n = 2·10⁵?', o=['Aproximativ 2·10¹⁰, deci long long', 'Cel mult n', 'Cel mult 10⁹', 'Cel mult 2·10⁵ · 2'], a=0, e='Dacă toate elementele și x sunt 0, toate n(n+1)/2 secvențele contează.'),
    ]))

P.append(dict(
    id='3086', title='Subarray Divisibility', difficulty='grea', sursa=SURSA_CSES + 'Sorting and Searching',
    cerinta='Se dă un șir de n numere întregi. Numără secvențele (elemente pe poziții consecutive, cel puțin unul) a căror sumă se împarte exact la n.',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente.',
    output='Numărul de secvențe cu suma divizibilă cu n.',
    constraints=['1 ≤ n ≤ 2·10⁵', '−10⁹ ≤ aᵢ ≤ 10⁹'],
    hint='Suma s[j] − s[i] se împarte la n exact când s[i] și s[j] dau același rest la împărțirea cu n. Numără câte sume parțiale (inclusiv s[0] = 0) dau fiecare rest r; fiecare pereche cu același rest e o secvență: cnt[r]·(cnt[r] − 1)/2. Atenție: în C++, −7 % 5 este −2, nu 3; restul corect se obține cu ((s % n) + n) % n.',
    explicatie='Pentru 3 1 2 7 2 (n = 5): sumele parțiale 0 3 4 6 13 15 dau resturile 0 3 4 1 3 0. Restul 0 apare de 2 ori (s[0] și s[5]: tot șirul, cu suma 15), iar restul 3 de 2 ori (s[1] și s[4]: secvența 1 2 7, cu suma 10). Răspunsul este 2.',
    code='''#include <iostream>
using namespace std;

long long cnt[200000];

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n;
    cin >> n;
    cnt[0] = 1;                       // s[0] = 0
    long long r = 0, ans = 0;
    for (int i = 0; i < n; i++) {
        long long a;
        cin >> a;
        r = ((r + a) % n + n) % n;    // restul lui s[i], mereu între 0 și n - 1
        ans += cnt[r];
        cnt[r]++;
    }
    cout << ans;
    return 0;
}
''',
    tests=['5\n3 1 2 7 2', '1\n-5', '3\n-1 -2 -3', '4\n2 2 2 2', '6\n-7 1 0 6 -6 12',
           na(10, -10, 10), na(50, -100, 100), na(300, -10**9, 10**9), na(1000, -10**9, 10**9), na(1000, -3, 3)],
    brute=b_div,
    quiz=[
        dict(q='Cât face −7 % 5 în C++?', o=['−2', '3', '2', '−3'], a=0, e='Semnul restului e cel al deîmpărțitului; de aceea se adaugă n și se ia iar % n.'),
        dict(q='Când e suma de la i + 1 la j divizibilă cu n?', o=['Când s[i] și s[j] au același rest la n', 'Când s[j] e divizibil cu n', 'Când j − i e divizibil cu n', 'Când s[i] = s[j]'], a=0, e='s[j] − s[i] ≡ 0 (mod n) ⇔ s[i] ≡ s[j] (mod n).'),
        dict(q='De ce vectorul cnt poate avea doar n elemente?', o=['Resturile la n sunt între 0 și n − 1', 'Pentru că sunt n numere', 'Pentru că sumele sunt mici', 'Nu poate, trebuie map'], a=0, e='Aici împărțitorul este chiar n ≤ 2·10⁵.'),
    ]))


def main():
    tmp = tempfile.mkdtemp()
    recs, quizzes, bad = {}, {}, []
    for p in P:
        pid = p['id']
        src, exe = os.path.join(tmp, pid + '.cpp'), os.path.join(tmp, pid)
        open(src, 'w').write(p['code'])
        c = subprocess.run(['g++', '-std=c++17', '-O2', '-Wall', '-Wextra', src, '-o', exe], capture_output=True, text=True)
        if c.returncode or c.stderr.strip():
            bad.append(f'{pid}: compile\n{c.stderr}')
            continue
        tests = []
        for t in p['tests']:
            r = subprocess.run([exe], input=t, capture_output=True, text=True, timeout=20)
            got, want = NORM(r.stdout), NORM(p['brute'](t))
            if r.returncode or got != want:
                bad.append(f'{pid}: {t[:50]!r} got {got[:60]!r} want {want[:60]!r}')
            tests.append({'input': t, 'output': got})
        for q in p['quiz']:
            assert len(set(q['o'])) == len(q['o']) and 0 <= q['a'] < len(q['o']), pid
        recs[pid] = {
            'title': p['title'], 'category': CHAPTER, 'difficulty': p['difficulty'],
            'description': p['cerinta'], 'input': p['input'], 'output': p['output'],
            'hint': p['hint'], 'constraints': p['constraints'], 'examples': dict(tests[0]),
            'official_solution': {'language': 'C++', 'code': p['code'].rstrip() + '\n'},
            'tests': tests, 'cerinta': p['cerinta'], 'explicatie': p['explicatie'], 'sursa': p['sursa'],
        }
        quizzes[pid] = p['quiz']
        print(pid, p['title'], len(tests), 'tests; example ->', tests[0]['output'].replace('\n', ' / ')[:60])
    if bad:
        print('\n'.join(bad))
        sys.exit(1)

    allp = details.merge()
    allp['Informatică']['9'].update(recs)
    details.split(allp)

    ex_path = os.path.join(ROOT, 'assets', 'data', 'exercises.json')
    ex = json.load(open(ex_path, encoding='utf-8'))
    ch = ex['Informatică']['9'][CHAPTER]
    ch[:] = [e for e in ch if e['id'] not in recs] + [{'id': k, 'title': v['title'], 'difficulty': v['difficulty']} for k, v in recs.items()]
    open(ex_path, 'w', encoding='utf-8').write(json.dumps(ex, ensure_ascii=False, indent=2) + '\n')

    qz_path = os.path.join(ROOT, 'assets', 'data', 'problem_quizzes.json')
    qz = json.load(open(qz_path, encoding='utf-8'))
    qz['Informatică']['9'].update(quizzes)
    open(qz_path, 'w', encoding='utf-8').write(json.dumps(qz, ensure_ascii=False, indent=1) + '\n')

    subprocess.run([sys.executable, os.path.join(HERE, '..', 'summaries.py')], check=True)
    print(f'all {len(recs)} problems pass and are in Informatică 9 → {CHAPTER}')


main()
