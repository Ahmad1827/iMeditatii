"""Divide et Impera, part two (ids 3102–3116): counting with MergeSort, the
closest pair, fractals, folds and Hanoi, divide et impera on strings and bits."""
import random
from collections import Counter

R = random.Random(3102)


def line(a):
    return ' '.join(map(str, a))


def ints(t):
    return list(map(int, t.split()))


def na(n, lo, hi):
    return f'{n}\n' + line([R.randint(lo, hi) for _ in range(n)])


P = []

# ---------------------------------------------------------------- 3102
def b_rev(t):
    a = ints(t)[1:]
    n = len(a)
    return str(sum(a[i] > 2 * a[j] for i in range(n) for j in range(i + 1, n)))


P.append(dict(
    id='3102', title='Perechi inversate de două ori', difficulty='grea',
    cerinta='Se dă un vector cu n numere întregi. Numără perechile de poziții (i, j), cu i < j, pentru care v[i] > 2 · v[j].',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente.',
    output='Numărul de perechi.',
    constraints=['1 ≤ n ≤ 10⁵', '−10⁹ ≤ elemente ≤ 10⁹'],
    hint='Ca la numărarea inversiunilor, folosește MergeSort. După ce ai sortat cele două jumătăți, înainte de interclasare, numără perechile cu i în stânga și j în dreapta cu doi indici: pentru fiecare i din stânga (în ordine crescătoare), avansează j cât timp v[i] > 2 · v[j]; j nu se întoarce niciodată. Atenție: 2 · v[j] poate depăși int.',
    explicatie='Pentru 1 3 2 3 1: perechile sunt (3, 1) de pe pozițiile 2 și 5 și (3, 1) de pe pozițiile 4 și 5, deci 2. Perechea (3, 2) nu contează, căci 3 < 4.',
    code='''#include <iostream>
using namespace std;

long long v[100000], aux[100000];

long long sorteaza(int st, int dr) {
    if (st >= dr) return 0;
    int m = (st + dr) / 2;
    long long c = sorteaza(st, m) + sorteaza(m + 1, dr);
    // perechile cu i în stânga și j în dreapta (ambele jumătăți sunt sortate)
    int j = m + 1;
    for (int i = st; i <= m; i++) {
        while (j <= dr && v[i] > 2 * v[j]) j++;
        c += j - (m + 1);
    }
    // interclasarea
    int i = st, k = st;
    j = m + 1;
    while (i <= m && j <= dr) aux[k++] = (v[i] <= v[j] ? v[i++] : v[j++]);
    while (i <= m) aux[k++] = v[i++];
    while (j <= dr) aux[k++] = v[j++];
    for (k = st; k <= dr; k++) v[k] = aux[k];
    return c;
}

int main() {
    int n;
    cin >> n;
    for (int i = 0; i < n; i++) cin >> v[i];
    cout << sorteaza(0, n - 1);
    return 0;
}
''',
    tests=['5\n1 3 2 3 1', '1\n5', '2\n5 2', '2\n4 2', '4\n-1 -1 -1 -1', '5\n-5 -3 -1 0 2', na(10, -10, 10), na(100, -100, 100),
           na(1000, -10**9, 10**9), na(2000, 1, 10), na(2000, -10**9, 10**9)],
    brute=b_rev,
    quiz=[
        dict(q='De ce j nu se întoarce înapoi când i avansează în stânga?', o=['Stânga e sortată crescător, deci perechile bune pentru v[i] rămân bune și pentru v[i + 1]', 'Pentru că j e mereu mai mare decât i', 'Pentru că v[j] e pozitiv', 'Se întoarce'], a=0, e='Dacă v[i] > 2·v[j] și v[i + 1] ≥ v[i], atunci și v[i + 1] > 2·v[j].'),
        dict(q='De ce numărăm înainte de interclasare și nu în timpul ei?', o=['Condiția v[i] > 2·v[j] nu e aceeași cu ordinea în care interclasăm', 'Ca să fie mai rapid', 'Pentru că interclasarea strică vectorul', 'Nu contează'], a=0, e='La inversiuni simple cele două coincid, aici nu.'),
    ]))

# ---------------------------------------------------------------- 3103
def t_pts(n, hi):
    return f'{n}\n' + '\n'.join(f'{R.randint(-hi, hi)} {R.randint(-hi, hi)}' for _ in range(n))


def b_pts(t):
    a = ints(t)
    n = a[0]
    p = [(a[1 + 2 * i], a[2 + 2 * i]) for i in range(n)]
    return str(min((p[i][0] - p[j][0]) ** 2 + (p[i][1] - p[j][1]) ** 2 for i in range(n) for j in range(i + 1, n)))


P.append(dict(
    id='3103', title='Cele mai apropiate două puncte', difficulty='grea',
    cerinta='Se dau n puncte în plan, cu coordonate întregi. Determină pătratul celei mai mici distanțe dintre două puncte (pătratul, ca să rămână număr întreg). Două puncte pot coincide.',
    input='Pe prima linie, n. Pe fiecare dintre următoarele n linii, coordonatele x și y ale unui punct.',
    output='Pătratul distanței minime.',
    constraints=['2 ≤ n ≤ 10⁵', '−10⁹ ≤ x, y ≤ 10⁹'],
    hint='Sortează punctele după x. Împarte-le în două jumătăți printr-o linie verticală, află recursiv distanța minimă d din fiecare jumătate. O pereche mai bună trebuie să aibă un punct de fiecare parte și ambele la distanță < d de linie: pune-le într-o „bandă”, sortate după y, și compară fiecare punct doar cu următoarele din bandă cât timp diferența pe y e < d (sunt cel mult câteva). Complexitate O(n log² n), sau O(n log n) dacă sortezi după y prin interclasare.',
    explicatie='Pentru punctele (0, 0), (5, 5), (1, 2), (8, 1), (6, 6): perechea cea mai apropiată este (5, 5)–(6, 6), cu distanța la pătrat 1 + 1 = 2.',
    code='''#include <iostream>
#include <algorithm>
#include <climits>
#include <vector>
using namespace std;

struct Punct { long long x, y; };
Punct p[100000], aux[100000];

long long d2(const Punct &a, const Punct &b) {
    return (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y);
}

// cel mai mic d2 din p[st..dr]; la ieșire, p[st..dr] e sortat după y
long long rezolva(int st, int dr) {
    if (st == dr) return LLONG_MAX;           // un singur punct: nicio pereche
    int m = (st + dr) / 2;
    long long xm = p[m].x;                   // linia verticală
    long long d = min(rezolva(st, m), rezolva(m + 1, dr));
    // interclasare după y
    int i = st, j = m + 1, k = st;
    while (i <= m && j <= dr) aux[k++] = (p[i].y <= p[j].y ? p[i++] : p[j++]);
    while (i <= m) aux[k++] = p[i++];
    while (j <= dr) aux[k++] = p[j++];
    for (k = st; k <= dr; k++) p[k] = aux[k];
    // banda: punctele cu (x - xm)^2 < d, deja în ordinea lui y
    vector<Punct> b;
    for (k = st; k <= dr; k++)
        if ((p[k].x - xm) * (p[k].x - xm) < d) b.push_back(p[k]);
    for (int a = 0; a < (int)b.size(); a++)
        for (int c = a + 1; c < (int)b.size() && (b[c].y - b[a].y) * (b[c].y - b[a].y) < d; c++)
            d = min(d, d2(b[a], b[c]));
    return d;
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n;
    cin >> n;
    for (int i = 0; i < n; i++) cin >> p[i].x >> p[i].y;
    sort(p, p + n, [](const Punct &a, const Punct &b) { return a.x < b.x; });
    cout << rezolva(0, n - 1);
    return 0;
}
''',
    tests=['5\n0 0\n5 5\n1 2\n8 1\n6 6', '2\n3 4\n3 4', '2\n-1000000000 -1000000000\n1000000000 1000000000', '3\n0 0\n0 5\n0 9',
           '4\n1 0\n2 0\n3 0\n4 0', t_pts(10, 10), t_pts(100, 100), t_pts(500, 10**9), t_pts(1500, 1000), t_pts(1500, 10**9), t_pts(1000, 3)],
    brute=b_pts,
    quiz=[
        dict(q='De ce în bandă ne oprim când diferența pe y ajunge la d?', o=['Punctele următoare sunt și mai departe pe y, deci nu pot fi mai aproape de d', 'Ca să nu ieșim din vector', 'Pentru că banda are cel mult 6 puncte', 'Nu ne oprim'], a=0, e='Banda e sortată după y.'),
        dict(q='Care e valoarea maximă posibilă a răspunsului?', o=['8·10¹⁸, aproape de limita lui long long', '4·10⁹', '2·10⁹', '10¹⁸'], a=0, e='(2·10⁹)² + (2·10⁹)² = 8·10¹⁸ < 9,22·10¹⁸.'),
    ]))

# ---------------------------------------------------------------- 3104 / 3105
def b_carpet(t):
    n = int(t)
    s = 3 ** n
    rows = []
    for i in range(s):
        r = []
        for j in range(s):
            a, b, hole = i, j, False
            while a or b:
                if a % 3 == 1 and b % 3 == 1:
                    hole = True
                a //= 3
                b //= 3
            r.append('.' if hole else '#')
        rows.append(''.join(r))
    return '\n'.join(rows)


P.append(dict(
    id='3104', title='Covorul lui Sierpinski', difficulty='medie',
    cerinta='Covorul lui Sierpinski de ordin 0 este un singur pătrățel plin. Covorul de ordin n este un pătrat de 3ⁿ × 3ⁿ pătrățele, împărțit în 9 pătrate egale de 3ⁿ⁻¹ × 3ⁿ⁻¹: pătratul din mijloc este gol, iar celelalte 8 sunt covoare de ordin n − 1. Afișează covorul de ordin n, cu # pentru plin și . pentru gol.',
    input='Pe o singură linie, n.',
    output='3ⁿ linii a câte 3ⁿ caractere.',
    constraints=['0 ≤ n ≤ 6'],
    hint='Scrie o funcție deseneaza(x, y, latura, plin) care completează pătratul cu colțul (x, y): dacă latura e 1, pune # sau .; altfel împarte latura la 3 și apelează-se pentru cele 9 bucăți, cea din mijloc cu plin = false (un pătrat gol rămâne gol în întregime).',
    explicatie='Pentru n = 1 covorul are 3 × 3 pătrățele: ###, #.#, ###. Pentru n = 2, fiecare dintre cele 8 bucăți pline este un covor de ordin 1, iar mijlocul de 3 × 3 este gol.',
    code='''#include <iostream>
using namespace std;

char a[729][730];

void deseneaza(int x, int y, int lat, bool plin) {
    if (lat == 1) {
        a[x][y] = plin ? '#' : '.';
        return;
    }
    int t = lat / 3;
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 3; j++)
            deseneaza(x + i * t, y + j * t, t, plin && !(i == 1 && j == 1));
}

int main() {
    int n;
    cin >> n;
    int lat = 1;
    for (int i = 0; i < n; i++) lat *= 3;
    deseneaza(0, 0, lat, true);
    for (int i = 0; i < lat; i++) {
        a[i][lat] = 0;
        cout << a[i] << '\\n';
    }
    return 0;
}
''',
    tests=['1', '0', '2', '3', '4', '5'],
    brute=b_carpet,
    quiz=[
        dict(q='Câte pătrățele pline are covorul de ordin n?', o=['8ⁿ', '9ⁿ − 1', '3ⁿ', '8n'], a=0, e='La fiecare nivel, fiecare pătrat plin devine 8 pătrate pline.'),
        dict(q='Câte apeluri face deseneaza pentru n = 2?', o=['1 + 9 + 81 = 91', '81', '9', '8 + 64 = 72'], a=0, e='Funcția se apelează pentru toate cele 9 bucăți, chiar și pentru cele goale.'),
    ]))


def b_tri(t):
    n = int(t)
    return '\n'.join(''.join('*' if (j & i) == j else '.' for j in range(i + 1)) for i in range(2 ** n))


P.append(dict(
    id='3105', title='Triunghiul lui Sierpinski', difficulty='medie',
    cerinta='Triunghiul de ordin 0 este o singură linie cu caracterul *. Triunghiul de ordin n are 2ⁿ linii, linia i (numerotată de la 0) având i + 1 caractere: primele 2ⁿ⁻¹ linii sunt triunghiul de ordin n − 1, iar fiecare dintre următoarele 2ⁿ⁻¹ linii se obține din linia r a triunghiului de ordin n − 1 scrisă de două ori, cu atâtea puncte între ele încât linia să aibă lungimea corectă. Afișează triunghiul de ordin n.',
    input='Pe o singură linie, n.',
    output='2ⁿ linii, linia i având i + 1 caractere * sau .',
    constraints=['0 ≤ n ≤ 9'],
    hint='Construiește recursiv vectorul de linii: T(0) = {"*"}; pentru T(n), ia T(n − 1) = L, adaugă liniile lui L, apoi pentru fiecare r, linia L[r] + (2ⁿ⁻¹ − r − 1 puncte) + L[r]. Lungimea: (r + 1) + (2ⁿ⁻¹ − r − 1) + (r + 1) = 2ⁿ⁻¹ + r + 1, cât trebuie.',
    explicatie='Pentru n = 2: T(1) are liniile * și **, deci h = 2. Liniile de jos: pentru r = 0, 2 − 0 − 1 = 1 punct între copii: *.*; pentru r = 1, 0 puncte: ****. Triunghiul este *, **, *.*, ****. Caracterul de pe linia i, coloana j este * exact când combinări de i luate câte j este impar.',
    code='''#include <iostream>
#include <string>
#include <vector>
using namespace std;

vector<string> triunghi(int n) {
    if (n == 0) return {"*"};
    vector<string> L = triunghi(n - 1), T = L;
    int h = L.size();                          // 2^(n-1)
    for (int r = 0; r < h; r++)
        T.push_back(L[r] + string(h - r - 1, '.') + L[r]);
    return T;
}

int main() {
    int n;
    cin >> n;
    for (const string &s : triunghi(n)) cout << s << '\\n';
    return 0;
}
''',
    tests=['2', '0', '1', '3', '5', '7', '9'],
    brute=b_tri,
    quiz=[
        dict(q='Câte caractere * are triunghiul de ordin n?', o=['3ⁿ', '4ⁿ', '2ⁿ', 'n²'], a=0, e='Triunghiul de ordin n e format din trei triunghiuri de ordin n − 1.'),
        dict(q='Câte puncte sunt între cele două copii pe ultima linie?', o=['0', '1', 'n', '2ⁿ⁻¹'], a=0, e='Pentru r = 2ⁿ⁻¹ − 1, numărul de puncte este 2ⁿ⁻¹ − r − 1 = 0.'),
    ]))

# ---------------------------------------------------------------- 3106
def b_bst(t):
    a = ints(t)
    n, v = a[0], a[1:]
    out = []
    stack = [(0, n - 1)]
    height = 0
    levels = [(0, n - 1, 1)]
    while levels:
        st, dr, h = levels.pop()
        if st > dr:
            continue
        height = max(height, h)
        m = (st + dr) // 2
        out.append(v[m])
        levels.append((m + 1, dr, h + 1))
        levels.append((st, m - 1, h + 1))
    del stack
    return line(out) + '\n' + str(height)


def t_sorted(n):
    return f'{n}\n' + line(sorted(R.sample(range(1, 10**6), n)))


P.append(dict(
    id='3106', title='Arbore echilibrat dintr-un vector sortat', difficulty='ușoară',
    cerinta='Dintr-un vector sortat crescător cu n elemente se construiește un arbore binar de căutare echilibrat astfel: rădăcina este elementul din mijloc, v[m] cu m = (st + dr) / 2, subarborele stâng se construiește la fel din v[st..m − 1], iar cel drept din v[m + 1..dr]. Afișează elementele în ordinea în care devin noduri (rădăcina, apoi tot subarborele stâng, apoi tot subarborele drept) și numărul de niveluri ale arborelui.',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente, crescător.',
    output='Pe prima linie, elementele în ordinea cerută. Pe a doua linie, numărul de niveluri.',
    constraints=['1 ≤ n ≤ 10⁵'],
    hint='O funcție construieste(st, dr, nivel): dacă st > dr se oprește; altfel afișează v[m], ține minte cel mai mare nivel atins, apoi se apelează pentru (st, m − 1, nivel + 1) și (m + 1, dr, nivel + 1).',
    explicatie='Pentru 1 2 3 4 5 6 7 (pozițiile 0–6): m = 3 dă rădăcina 4; stânga 1 2 3 dă 2, apoi 1 și 3; dreapta 5 6 7 dă 6, apoi 5 și 7. Ordinea: 4 2 1 3 6 5 7, cu 3 niveluri.',
    code='''#include <iostream>
using namespace std;

int v[100000], niveluri = 0;

void construieste(int st, int dr, int nivel) {
    if (st > dr) return;
    int m = (st + dr) / 2;
    cout << v[m] << ' ';
    if (nivel > niveluri) niveluri = nivel;
    construieste(st, m - 1, nivel + 1);
    construieste(m + 1, dr, nivel + 1);
}

int main() {
    int n;
    cin >> n;
    for (int i = 0; i < n; i++) cin >> v[i];
    construieste(0, n - 1, 1);
    cout << '\\n' << niveluri;
    return 0;
}
''',
    tests=['7\n1 2 3 4 5 6 7', '1\n5', '2\n1 9', '3\n4 5 6', '8\n1 2 3 4 5 6 7 8', t_sorted(15), t_sorted(16), t_sorted(100), t_sorted(1000), t_sorted(100000)],
    brute=b_bst,
    quiz=[
        dict(q='Câte niveluri are arborele pentru n = 8?', o=['4', '3', '8', '5'], a=0, e='Un arbore echilibrat are ⌊log₂ n⌋ + 1 niveluri: ⌊log₂ 8⌋ + 1 = 4.'),
        dict(q='Ce element e rădăcina pentru 10 20 30 40?', o=['20', '30', '10', '25'], a=0, e='m = (0 + 3) / 2 = 1, deci v[1] = 20.'),
    ]))

# ---------------------------------------------------------------- 3107
def b_fold(t):
    n = int(t)
    res = set()

    def go(seq):
        if len(seq) == 1:
            res.add(seq[0])
            return
        h = len(seq) // 2
        go(seq[:h])
        go(seq[len(seq) - h:])
    go(list(range(1, n + 1)))
    return line(sorted(res))


P.append(dict(
    id='3107', title='Plierea vectorului', difficulty='medie',
    cerinta='Elementele unui vector sunt numerotate de la 1 la n. O pliere a unei secvențe de lungime L > 1 se face astfel: dacă L e impar, elementul din mijloc se aruncă; apoi una dintre jumătățile rămase (de câte L/2 elemente, împărțire întreagă) se suprapune peste cealaltă și dispare. Plierile continuă până rămâne un singur element. Care elemente pot rămâne la sfârșit, alegând potrivit la fiecare pliere jumătatea care se păstrează?',
    input='Pe o singură linie, n.',
    output='Numerele elementelor care pot rămâne, în ordine crescătoare, separate prin spații.',
    constraints=['1 ≤ n ≤ 10⁶'],
    hint='Funcția plieaza(st, dr) primește o secvență: dacă st == dr, elementul st poate rămâne. Altfel h = (dr − st + 1) / 2 și se apelează pentru jumătatea stângă (st, st + h − 1) și pentru cea dreaptă (dr − h + 1, dr). Pe fiecare nivel al recursiei lungimile însumate sunt cel mult n, iar nivelurile sunt log n.',
    explicatie='Pentru n = 7: mijlocul 4 se aruncă, rămân 1 2 3 sau 5 6 7. Din 1 2 3 se aruncă 2, rămân 1 sau 3; la fel 5 sau 7. Răspuns: 1 3 5 7.',
    code='''#include <iostream>
using namespace std;

bool poate[1000001];

void plieaza(int st, int dr) {
    if (st == dr) {
        poate[st] = true;
        return;
    }
    int h = (dr - st + 1) / 2;
    plieaza(st, st + h - 1);         // se păstrează jumătatea stângă
    plieaza(dr - h + 1, dr);         // se păstrează jumătatea dreaptă
}

int main() {
    int n;
    cin >> n;
    plieaza(1, n);
    for (int i = 1; i <= n; i++)
        if (poate[i]) cout << i << ' ';
    return 0;
}
''',
    tests=['7', '1', '2', '3', '6', '10', '16', '100', '1000', '4097'],
    brute=b_fold,
    quiz=[
        dict(q='Pentru n = 4, ce elemente pot rămâne?', o=['1 2 3 4', '1 4', '2 3', '1 3'], a=0, e='Jumătățile 1 2 și 3 4, apoi fiecare se mai pliază o dată fără să se arunce nimic.'),
        dict(q='Pentru n = 5, ce elemente pot rămâne?', o=['1 2 4 5', '1 5', '3', '1 3 5'], a=0, e='3 se aruncă la început, apoi 1 2 și 4 5 se pliază fără pierderi.'),
    ]))

# ---------------------------------------------------------------- 3108
def b_pairs(t):
    a = ints(t)
    n, x, v = a[0], a[1], a[2:]
    return str(sum(v[i] + v[j] <= x for i in range(n) for j in range(i + 1, n)))


def t_pairs(n, lo, hi):
    return f'{n} {R.randint(2 * lo, 2 * hi)}\n' + line([R.randint(lo, hi) for _ in range(n)])


P.append(dict(
    id='3108', title='Perechi cu suma cel mult x', difficulty='medie',
    cerinta='Se dau un vector cu n numere întregi și un număr x. Numără perechile de poziții (i, j), cu i < j, pentru care v[i] + v[j] ≤ x.',
    input='Pe prima linie, n și x. Pe a doua linie, cele n elemente.',
    output='Numărul de perechi.',
    constraints=['1 ≤ n ≤ 10⁵', '−10⁹ ≤ elemente ≤ 10⁹', '−2·10⁹ ≤ x ≤ 2·10⁹'],
    hint='Ordinea în vector nu contează pentru numărul de perechi, deci sortează. Pentru fiecare i, caută binar ultima poziție u > i cu v[i] + v[u] ≤ x: perechile lui i sunt cele cu j de la i + 1 la u. Rezultatul poate fi aproape 5·10⁹: long long.',
    explicatie='Pentru 5 1 4 2 și x = 6, sortat 1 2 4 5: pentru 1, perechile cu 2, 4, 5 (3); pentru 2, cu 4 (1); pentru 4 niciuna. Total 4.',
    code='''#include <iostream>
#include <algorithm>
using namespace std;

long long v[100000];

int main() {
    int n;
    long long x;
    cin >> n >> x;
    for (int i = 0; i < n; i++) cin >> v[i];
    sort(v, v + n);
    long long total = 0;
    for (int i = 0; i < n; i++) {
        // ultima poziție u din [i + 1, n - 1] cu v[i] + v[u] <= x (u = i dacă nu există)
        int st = i, dr = n - 1;
        while (st < dr) {
            int m = (st + dr + 1) / 2;
            if (v[i] + v[m] <= x) st = m;
            else dr = m - 1;
        }
        total += st - i;
    }
    cout << total;
    return 0;
}
''',
    tests=['4 6\n5 1 4 2', '1 10\n3', '2 0\n0 0', '2 -1\n0 0', '3 -2000000000\n-1000000000 -1000000000 -1000000000',
           t_pairs(10, -5, 5), t_pairs(100, -50, 50), t_pairs(1000, -10**9, 10**9), t_pairs(2000, 1, 20), t_pairs(2000, -10**9, 10**9)],
    brute=b_pairs,
    quiz=[
        dict(q='De ce putem sorta vectorul fără să stricăm răspunsul?', o=['O pereche de valori se numără o singură dată oricum le-am așeza', 'Pentru că valorile sunt distincte', 'Pentru că i < j după sortare', 'Nu putem'], a=0, e='Numărul de perechi neordonate nu depinde de ordine.'),
        dict(q='De ce căutarea pornește de la st = i și nu de la i + 1?', o=['Ca să putem obține 0 perechi atunci când nici v[i + 1] nu merge', 'Ca să fie mai rapidă', 'Pentru că v[i] + v[i] ≤ x', 'E o greșeală'], a=0, e='Rezultatul u = i înseamnă că nu există perechi pentru i.'),
    ]))

# ---------------------------------------------------------------- 3109
def t_kv(k, maxlen, hi):
    rows = []
    for _ in range(k):
        L = R.randint(1, maxlen)
        rows.append(f'{L} ' + line(sorted(R.randint(0, hi) for _ in range(L))))
    return f'{k}\n' + '\n'.join(rows)


def b_kv(t):
    it = t.split('\n')
    allv = []
    for r in it[1:]:
        allv += ints(r)[1:]
    return line(sorted(allv))


P.append(dict(
    id='3109', title='Interclasarea a k vectori', difficulty='medie',
    cerinta='Se dau k vectori, fiecare sortat crescător. Interclasează-i într-un singur vector sortat, prin divide et impera: interclasarea vectorilor de la a la b se obține interclasând rezultatul pentru a..m cu rezultatul pentru m + 1..b.',
    input='Pe prima linie, k. Pe fiecare dintre următoarele k linii, lungimea unui vector urmată de elementele lui.',
    output='Toate elementele, în ordine crescătoare.',
    constraints=['1 ≤ k ≤ 10⁴', 'fiecare vector are cel puțin un element', 'în total cel mult 2·10⁵ elemente', 'elemente între 0 și 10⁹'],
    hint='Dacă ai interclasa vectorii unul câte unul în rezultat, primele elemente ar fi copiate de k ori. Cu divide et impera, fiecare element trece prin cel mult log₂ k + 1 interclasări, deci totalul este O(N log k).',
    explicatie='Pentru vectorii 1 4 9, 2 3 și 0 10: se interclasează (1 4 9 cu 2 3) = 1 2 3 4 9, apoi acesta cu 0 10, rezultând 0 1 2 3 4 9 10.',
    code='''#include <iostream>
#include <vector>
using namespace std;

vector<int> v[10000];

vector<int> interclaseaza(const vector<int> &a, const vector<int> &b) {
    vector<int> r;
    size_t i = 0, j = 0;
    while (i < a.size() && j < b.size()) r.push_back(a[i] <= b[j] ? a[i++] : b[j++]);
    while (i < a.size()) r.push_back(a[i++]);
    while (j < b.size()) r.push_back(b[j++]);
    return r;
}

vector<int> rezolva(int a, int b) {
    if (a == b) return v[a];
    int m = (a + b) / 2;
    return interclaseaza(rezolva(a, m), rezolva(m + 1, b));
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int k;
    cin >> k;
    for (int i = 0; i < k; i++) {
        int l;
        cin >> l;
        v[i].resize(l);
        for (int &x : v[i]) cin >> x;
    }
    for (int x : rezolva(0, k - 1)) cout << x << ' ';
    return 0;
}
''',
    tests=['3\n3 1 4 9\n2 2 3\n2 0 10', '1\n1 5', '2\n1 7\n1 7', t_kv(5, 5, 20), t_kv(50, 10, 1000), t_kv(1000, 3, 10**9), t_kv(10000, 2, 10**9), t_kv(3, 2000, 10**9)],
    brute=b_kv,
    quiz=[
        dict(q='De câte ori e copiat, cel mult, un element când se interclasează prin divide et impera 8 vectori?', o=['De 3 ori', 'De 8 ori', 'O dată', 'De 7 ori'], a=0, e='Arborele de apeluri are log₂ 8 = 3 niveluri de interclasări.'),
        dict(q='Care e complexitatea dacă interclasăm vectorii unul după altul, fiecare cu n/k elemente?', o=['O(n · k)', 'O(n log k)', 'O(n)', 'O(k²)'], a=0, e='Rezultatul crește mereu și se recopiază de k ori.'),
    ]))

# ---------------------------------------------------------------- 3110
def b_rs(t):
    a = ints(t)
    n, L, Rr, v = a[0], a[1], a[2], a[3:]
    c = 0
    for i in range(n):
        s = 0
        for j in range(i, n):
            s += v[j]
            c += L <= s <= Rr
    return str(c)


def t_rs(n, lo, hi):
    L = R.randint(lo * 3, hi * 3)
    Rr = L + R.randint(0, (hi - lo) * 3)
    return f'{n} {L} {Rr}\n' + line([R.randint(lo, hi) for _ in range(n)])


P.append(dict(
    id='3110', title='Secvențe cu suma între L și R', difficulty='grea',
    cerinta='Se dă un vector cu n numere întregi (și negative). Numără secvențele (elemente pe poziții consecutive, cel puțin unul) a căror sumă este cel puțin L și cel mult R.',
    input='Pe prima linie, n, L și R. Pe a doua linie, cele n elemente.',
    output='Numărul de secvențe.',
    constraints=['1 ≤ n ≤ 10⁵', '−10⁹ ≤ elemente ≤ 10⁹', '−10¹⁴ ≤ L ≤ R ≤ 10¹⁴'],
    hint='Cu sumele parțiale s[0..n], cerința devine: câte perechi i < j au L ≤ s[j] − s[i] ≤ R. Fă MergeSort pe vectorul s. Înainte de interclasarea a două jumătăți sortate, pentru fiecare s[i] din stânga, valorile s[j] bune din dreapta sunt într-un interval [s[i] + L, s[i] + R], găsit cu doi indici care doar avansează.',
    explicatie='Pentru 2 −1 3 cu L = 2, R = 3: sumele sunt 2, −1, 3, 1, 2, 4; cele între 2 și 3: 2 (prima), 3 (a treia), 2 (−1 + 3). Răspunsul este 3.',
    code='''#include <iostream>
using namespace std;

long long s[100001], aux[100001], L, R;

long long numara(int st, int dr) {
    if (st >= dr) return 0;
    int m = (st + dr) / 2;
    long long c = numara(st, m) + numara(m + 1, dr);
    int lo = m + 1, hi = m + 1;
    for (int i = st; i <= m; i++) {
        while (lo <= dr && s[lo] - s[i] < L) lo++;   // primul j cu s[j] - s[i] >= L
        while (hi <= dr && s[hi] - s[i] <= R) hi++;  // primul j cu s[j] - s[i] > R
        c += hi - lo;
    }
    int i = st, j = m + 1, k = st;
    while (i <= m && j <= dr) aux[k++] = (s[i] <= s[j] ? s[i++] : s[j++]);
    while (i <= m) aux[k++] = s[i++];
    while (j <= dr) aux[k++] = s[j++];
    for (k = st; k <= dr; k++) s[k] = aux[k];
    return c;
}

int main() {
    int n;
    cin >> n >> L >> R;
    for (int i = 1; i <= n; i++) {
        long long x;
        cin >> x;
        s[i] = s[i - 1] + x;
    }
    cout << numara(0, n);
    return 0;
}
''',
    tests=['3 2 3\n2 -1 3', '1 5 5\n5', '1 6 9\n5', '4 0 0\n0 0 0 0', t_rs(10, -5, 5), t_rs(100, -10, 10), t_rs(500, -10**9, 10**9),
           t_rs(1500, -3, 3), t_rs(1500, -10**9, 10**9), '3 -100000000000000 100000000000000\n1000000000 -1000000000 1000000000'],
    brute=b_rs,
    quiz=[
        dict(q='De ce indicii lo și hi doar avansează?', o=['Valorile s[i] din stânga sunt sortate crescător, deci și capetele intervalului [s[i] + L, s[i] + R] cresc', 'Pentru că L ≤ R', 'Pentru că elementele sunt pozitive', 'Nu avansează doar'], a=0, e='Jumătatea stângă e deja sortată când ajungem aici.'),
        dict(q='De ce MergeSort se face pe s[0..n] și nu pe s[1..n]?', o=['Ca secvențele care încep la prima poziție (s[j] − s[0]) să fie numărate', 'Pentru că s[0] e cel mai mic', 'Ca să fie n + 1 elemente, număr par', 'Nu contează'], a=0, e='s[0] = 0 corespunde începutului vectorului.'),
    ]))

# ---------------------------------------------------------------- 3111
def b_smaller(t):
    a = ints(t)[1:]
    n = len(a)
    return line([sum(a[j] < a[i] for j in range(i + 1, n)) for i in range(n)])


P.append(dict(
    id='3111', title='Câte elemente mai mici sunt la dreapta', difficulty='grea',
    cerinta='Se dă un vector cu n numere întregi. Pentru fiecare poziție i, află câte elemente aflate după ea (pe pozițiile j > i) sunt strict mai mici decât v[i].',
    input='Pe prima linie, n. Pe a doua linie, cele n elemente.',
    output='n numere: pentru fiecare poziție, câte elemente mai mici sunt în dreapta ei.',
    constraints=['1 ≤ n ≤ 10⁵', '−10⁹ ≤ elemente ≤ 10⁹'],
    hint='Sortează prin interclasare perechi (valoare, poziția inițială). La interclasarea a două jumătăți, când un element din stânga e pus în rezultat, toate elementele din dreapta puse deja înaintea lui sunt mai mici și se aflau după el în vector: adaugă numărul lor la răspunsul poziției lui. La egalitate pune întâi elementul din stânga, ca valorile egale să nu fie numărate.',
    explicatie='Pentru 5 2 6 1: după 5 sunt mai mici 2 și 1 (2); după 2 doar 1 (1); după 6, 1 (1); după 1 nimic (0). Răspunsul: 2 1 1 0.',
    code='''#include <iostream>
using namespace std;

int val[100000], poz[100000], auxv[100000], auxp[100000], rez[100000];

void sorteaza(int st, int dr) {
    if (st >= dr) return;
    int m = (st + dr) / 2;
    sorteaza(st, m);
    sorteaza(m + 1, dr);
    int i = st, j = m + 1, k = st;
    while (i <= m || j <= dr) {
        if (j > dr || (i <= m && val[i] <= val[j])) {
            rez[poz[i]] += j - (m + 1);    // cele din dreapta deja puse sunt mai mici
            auxv[k] = val[i]; auxp[k++] = poz[i++];
        } else {
            auxv[k] = val[j]; auxp[k++] = poz[j++];
        }
    }
    for (k = st; k <= dr; k++) { val[k] = auxv[k]; poz[k] = auxp[k]; }
}

int main() {
    int n;
    cin >> n;
    for (int i = 0; i < n; i++) { cin >> val[i]; poz[i] = i; }
    sorteaza(0, n - 1);
    for (int i = 0; i < n; i++) cout << rez[i] << ' ';
    return 0;
}
''',
    tests=['4\n5 2 6 1', '1\n3', '3\n2 2 2', '5\n1 2 3 4 5', '5\n5 4 3 2 1', na(10, -5, 5), na(100, -100, 100), na(1000, -10**9, 10**9), na(2000, 1, 10), na(2000, -10**9, 10**9)],
    brute=b_smaller,
    quiz=[
        dict(q='De ce ținem și poziția inițială a fiecărui element?', o=['După sortare elementele se mută, dar răspunsul trebuie dat pentru poziția din vectorul inițial', 'Pentru ordinea stabilă', 'Ca să știm câte sunt', 'Nu e nevoie'], a=0, e='rez[poz[i]] adună la locul potrivit.'),
        dict(q='Ce s-ar întâmpla dacă la egalitate am pune întâi elementul din dreapta?', o=['Valorile egale din dreapta ar fi numărate ca mai mici', 'Nimic', 'Programul s-ar bloca', 'Vectorul n-ar mai fi sortat'], a=0, e='Se cer elemente strict mai mici.'),
    ]))

# ---------------------------------------------------------------- 3112
def b_kstr(t):
    s, k = t.split()
    k = int(k)
    n, best = len(s), 0
    for i in range(n):
        c = Counter()
        for j in range(i, n):
            c[s[j]] += 1
            if min(c.values()) >= k:
                best = max(best, j - i + 1)
    return str(best)


def t_kstr(n, alpha, k):
    return ''.join(R.choice('abcdefghijklmnopqrstuvwxyz'[:alpha]) for _ in range(n)) + f' {k}'


P.append(dict(
    id='3112', title='Secvența în care fiecare literă apare de cel puțin k ori', difficulty='grea',
    cerinta='Se dă un cuvânt format din litere mici și un număr k. Determină lungimea celei mai lungi secvențe (litere pe poziții consecutive) în care fiecare literă care apare, apare de cel puțin k ori. Dacă nu există nicio astfel de secvență, răspunsul este 0.',
    input='Pe o singură linie, cuvântul și k, separate printr-un spațiu.',
    output='Lungimea maximă.',
    constraints=['1 ≤ lungimea cuvântului ≤ 10⁵', '1 ≤ k ≤ 10⁵'],
    hint='În secvența curentă numără aparițiile fiecărei litere. O literă care apare de mai puțin de k ori (dar măcar o dată) nu poate face parte din nicio secvență bună: împarte secvența în bucățile dintre aparițiile ei și rezolvă fiecare bucată separat. Dacă nu există o astfel de literă, toată secvența e bună. La fiecare nivel al recursiei dispare cel puțin o literă, deci sunt cel mult 26 de niveluri.',
    explicatie='Pentru aaabbcbb și k = 3: c apare o dată, deci împărțim în aaabb și bb. În aaabb, b apare de 2 ori: rămâne aaa, cu lungimea 3. În bb, b apare de 2 ori, iar bucățile sunt goale. Răspunsul este 3.',
    code='''#include <iostream>
#include <string>
using namespace std;

string s;
int k;

int rezolva(int st, int dr) {                    // secvența s[st..dr]
    if (dr - st + 1 < k) return 0;
    int cnt[26] = {0};
    for (int i = st; i <= dr; i++) cnt[s[i] - 'a']++;
    int best = 0, start = st;
    bool taiat = false;
    for (int i = st; i <= dr; i++) {
        int c = cnt[s[i] - 'a'];
        if (c > 0 && c < k) {                    // litera asta nu poate fi în răspuns
            taiat = true;
            best = max(best, rezolva(start, i - 1));
            start = i + 1;
        }
    }
    if (!taiat) return dr - st + 1;
    return max(best, rezolva(start, dr));
}

int main() {
    cin >> s >> k;
    cout << rezolva(0, (int)s.size() - 1);
    return 0;
}
''',
    tests=['aaabbcbb 3', 'a 1', 'a 2', 'ababbc 2', 'abcabc 2', t_kstr(20, 3, 2), t_kstr(60, 4, 3), t_kstr(150, 5, 4),
           t_kstr(250, 2, 10), t_kstr(250, 26, 1), t_kstr(300, 3, 7)],
    brute=b_kstr,
    quiz=[
        dict(q='De ce o literă care apare de mai puțin de k ori în secvența curentă nu poate fi în răspuns?', o=['Orice subsecvență o conține de și mai puține ori', 'Pentru că e la margine', 'Pentru că k e mare', 'Poate fi'], a=0, e='Numărul aparițiilor nu crește când micșorăm secvența.'),
        dict(q='Pentru abcabc și k = 2, care este răspunsul?', o=['6', '0', '2', '3'], a=0, e='Fiecare literă apare de exact 2 ori în tot cuvântul.'),
    ]))

# ---------------------------------------------------------------- 3113
def hanoi_moves(n, a, b, c, out):
    if n == 0:
        return
    hanoi_moves(n - 1, a, c, b, out)
    out.append((n, a, b))
    hanoi_moves(n - 1, c, b, a, out)


def b_hk(t):
    it = t.split('\n')
    n, q = map(int, it[0].split())
    mv = []
    hanoi_moves(n, 1, 3, 2, mv)
    return '\n'.join(line(mv[int(it[1 + i]) - 1]) for i in range(q))


def b_hk_any(t):
    # small n: every move listed; large n: the bit formula for move k (pegs 0, 1, 2),
    # its pegs renamed by the mapping that matches the listing for a small n of the same parity
    it = t.split('\n')
    n, q = map(int, it[0].split())
    if n <= 18:
        return b_hk(t)
    small = 4 if n % 2 == 0 else 5
    mv = []
    hanoi_moves(small, 1, 3, 2, mv)
    name = {}
    for k, (d, a, b) in enumerate(mv, 1):
        name[(k & (k - 1)) % 3] = a
        name[((k | (k - 1)) + 1) % 3] = b
    out = []
    for i in range(q):
        k = int(it[1 + i])
        d = (k & -k).bit_length()
        out.append(f'{d} {name[(k & (k - 1)) % 3]} {name[((k | (k - 1)) + 1) % 3]}')
    return '\n'.join(out)


def t_hk(n, q):
    return f'{n} {q}\n' + '\n'.join(str(R.randint(1, 2 ** n - 1)) for _ in range(q))


P.append(dict(
    id='3113', title='A k-a mutare din Turnurile din Hanoi', difficulty='grea',
    cerinta='În problema Turnurilor din Hanoi, n discuri (1 este cel mai mic, n cel mai mare) se mută de pe tija 1 pe tija 3, folosind tija 2, prin algoritmul recursiv obișnuit: se mută n − 1 discuri de pe tija 1 pe tija 2, apoi discul n de pe 1 pe 3, apoi cele n − 1 discuri de pe 2 pe 3. Sunt 2ⁿ − 1 mutări. Pentru q valori k, afișează a k-a mutare, fără să le generezi pe toate.',
    input='Pe prima linie, n și q. Pe fiecare dintre următoarele q linii, câte un k.',
    output='Pentru fiecare k, pe câte o linie: discul mutat, tija de pe care pleacă și tija pe care ajunge.',
    constraints=['1 ≤ n ≤ 60', '1 ≤ q ≤ 10⁴', '1 ≤ k ≤ 2ⁿ − 1'],
    hint='Mutarea discului n este chiar mutarea cu numărul 2ⁿ⁻¹. Dacă k < 2ⁿ⁻¹, mutarea face parte din mutarea celor n − 1 discuri de pe sursă pe tija auxiliară; dacă k > 2ⁿ⁻¹, face parte din mutarea lor de pe auxiliară pe destinație, ca mutarea cu numărul k − 2ⁿ⁻¹. Coboară așa până găsești discul.',
    explicatie='Pentru n = 3 mutările sunt: 1 1 3, 2 1 2, 1 3 2, 3 1 3, 1 2 1, 2 2 3, 1 1 3. Pentru k = 6: 6 > 4, deci căutăm mutarea 2 din mutarea a 2 discuri de pe tija 2 pe tija 3 (cu tija 1 ajutătoare); 2 = 2¹, deci discul 2 trece de pe 2 pe 3.',
    code='''#include <iostream>
using namespace std;

int main() {
    int n, q;
    cin >> n >> q;
    while (q--) {
        long long k;
        cin >> k;
        int sursa = 1, dest = 3, aux = 2;
        for (int d = n; d >= 1; d--) {
            long long jum = 1LL << (d - 1);       // mutarea discului d
            if (k == jum) {
                cout << d << ' ' << sursa << ' ' << dest << '\\n';
                break;
            }
            if (k < jum) {
                int t = dest; dest = aux; aux = t;      // d - 1 discuri: sursa -> aux
            } else {
                k -= jum;
                int t = sursa; sursa = aux; aux = t;    // d - 1 discuri: aux -> dest
            }
        }
    }
    return 0;
}
''',
    tests=['3 7\n1\n2\n3\n4\n5\n6\n7', '1 1\n1', t_hk(5, 31), t_hk(10, 50), t_hk(16, 300),
           '60 3\n1\n576460752303423488\n1152921504606846975', '19 3\n1\n262144\n524287',
           '40 20\n' + '\n'.join(str(R.randint(1, 2 ** 40 - 1)) for _ in range(20)),
           '59 20\n' + '\n'.join(str(R.randint(1, 2 ** 59 - 1)) for _ in range(20))],
    brute=b_hk_any,
    quiz=[
        dict(q='Ce mutare este a 2ⁿ⁻¹-a?', o=['Mutarea discului cel mai mare, de pe tija 1 pe tija 3', 'Mutarea discului 1', 'Ultima mutare', 'Mutarea discului n − 1'], a=0, e='Înaintea ei sunt cele 2ⁿ⁻¹ − 1 mutări ale celor n − 1 discuri.'),
        dict(q='Ce disc se mută la mutările cu număr impar?', o=['Discul 1', 'Discul n', 'Discul 2', 'Depinde de n'], a=0, e='Discul d se mută la mutările k cu exact d − 1 zerouri la sfârșitul scrierii în baza 2.'),
    ]))

# ---------------------------------------------------------------- 3114 / 3115
def b_tm(t):
    it = ints(t)
    return '\n'.join(str(bin(k - 1).count('1') % 2) for k in it[1:])


P.append(dict(
    id='3114', title='Al k-lea termen din șirul Thue–Morse', difficulty='medie',
    cerinta='Șirul Thue–Morse se construiește din cuvântul 0: la fiecare pas, cuvântul curent este urmat de complementul lui (0 devine 1 și 1 devine 0): 0 → 01 → 0110 → 01101001 → … Pentru q valori k, afișează al k-lea caracter al șirului (numerotat de la 1).',
    input='Pe prima linie, q. Pe a doua linie, cele q valori k.',
    output='Pentru fiecare k, pe câte o linie, 0 sau 1.',
    constraints=['1 ≤ q ≤ 10⁵', '1 ≤ k ≤ 10¹⁸'],
    hint='Fie p cea mai mare putere a lui 2 mai mică decât k. Primele 2p caractere sunt primele p urmate de complementul lor, deci caracterul k este complementul caracterului k − p. Repetă până ajungi la k = 1, care este 0. Numeri doar de câte ori ai complementat.',
    explicatie='Pentru k = 7: p = 4, caracterul 7 este complementul caracterului 3; pentru 3, p = 2, complementul caracterului 1, care este 0. Deci caracterul 3 este 1, iar caracterul 7 este 0. Într-adevăr, 01101001 are pe poziția 7 un 0.',
    code='''#include <iostream>
using namespace std;

int termen(long long k) {                    // k >= 1
    if (k == 1) return 0;
    long long p = 1;
    while (2 * p < k) p *= 2;                // cea mai mare putere a lui 2 mai mică decât k
    return 1 - termen(k - p);
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int q;
    cin >> q;
    while (q--) {
        long long k;
        cin >> k;
        cout << termen(k) << '\\n';
    }
    return 0;
}
''',
    tests=['8\n1 2 3 4 5 6 7 8', '1\n1', '3\n1000000000000000000 576460752303423488 576460752303423489',
           '20\n' + line(range(1, 21)), '50\n' + line(R.randint(1, 10**18) for _ in range(50)), '1000\n' + line(R.randint(1, 10**6) for _ in range(1000))],
    brute=b_tm,
    quiz=[
        dict(q='Care sunt primele 8 caractere ale șirului?', o=['01101001', '01010101', '01100110', '01101010'], a=0, e='0110 urmat de complementul lui, 1001.'),
        dict(q='Câte apeluri face termen, cel mult, pentru k ≤ 10¹⁸?', o=['Aproximativ 60', 'Aproximativ 10⁹', 'Exact 2', 'Aproximativ 10¹⁸'], a=0, e='Fiecare apel scoate cel mai semnificativ bit al lui k − 1.'),
    ]))


def fold_string(n):
    s = 'V'
    for _ in range(n - 1):
        s = s + 'V' + ''.join('M' if c == 'V' else 'V' for c in reversed(s))
    return s


def b_fold2(t):
    it = ints(t)
    n, q, ks = it[0], it[1], it[2:]
    s = fold_string(n)
    return '\n'.join(s[k - 1] for k in ks)


P.append(dict(
    id='3115', title='Îndoiturile hârtiei', difficulty='grea',
    cerinta='O fâșie de hârtie se îndoaie în două, de n ori, mereu în același sens (capătul drept peste capătul stâng). Despăturită, fâșia are 2ⁿ − 1 îndoituri, fiecare „vale” (V) sau „munte” (M). Notând D(n) șirul îndoiturilor de la stânga la dreapta, D(1) = V și D(n) = D(n − 1), apoi V, apoi D(n − 1) citit invers și cu V și M schimbate între ele. Pentru q valori k, afișează a k-a îndoitură din D(n).',
    input='Pe prima linie, n și q. Pe a doua linie, cele q valori k.',
    output='Pentru fiecare k, pe câte o linie, litera V sau M.',
    constraints=['1 ≤ n ≤ 60', '1 ≤ q ≤ 10⁵', '1 ≤ k ≤ 2ⁿ − 1'],
    hint='Mijlocul lui D(n) este poziția 2ⁿ⁻¹: acolo e V. Dacă k e mai mic, e îndoitura k din D(n − 1). Dacă e mai mare, este îndoitura simetrică, 2ⁿ − k, din D(n − 1), dar schimbată. Coboară cu n până ajungi la mijloc.',
    explicatie='D(1) = V, D(2) = V V M, D(3) = VVM V VMM. Pentru n = 3 și k = 6: 6 > 4, deci e opusul îndoiturii 8 − 6 = 2 din D(2), care este V; răspunsul e M.',
    code='''#include <iostream>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    int n, q;
    cin >> n >> q;
    while (q--) {
        long long k;
        cin >> k;
        bool schimbat = false;
        for (int d = n; d >= 1; d--) {
            long long mij = 1LL << (d - 1);
            if (k == mij) break;
            if (k > mij) {
                k = 2 * mij - k;           // poziția simetrică în D(d - 1)
                schimbat = !schimbat;
            }
        }
        cout << (schimbat ? 'M' : 'V') << '\\n';
    }
    return 0;
}
''',
    tests=['3 7\n1 2 3 4 5 6 7', '1 1\n1', '4 15\n' + line(range(1, 16)), '12 100\n' + line(R.randint(1, 4095) for _ in range(100)),
           '18 1000\n' + line(R.randint(1, 2**18 - 1) for _ in range(1000))],
    brute=b_fold2,
    quiz=[
        dict(q='Ce îndoitură este în mijlocul fâșiei, pentru orice n?', o=['V', 'M', 'Depinde de n', 'Nu există mijloc'], a=0, e='Prima îndoitură făcută ajunge mereu la mijloc.'),
        dict(q='Câte îndoituri are fâșia după 4 îndoiri?', o=['15', '16', '8', '4'], a=0, e='2⁴ − 1 = 15.'),
    ]))

# ---------------------------------------------------------------- 3116
def ones(n):
    tot, b = 0, 0
    while (1 << b) <= n:
        block = 1 << (b + 1)
        tot += (n + 1) // block * (1 << b) + max(0, (n + 1) % block - (1 << b))
        b += 1
    return tot


P.append(dict(
    id='3116', title='Biții de 1 de la 1 la n', difficulty='grea',
    cerinta='Se scriu în baza 2 toate numerele de la 1 la n. Câte cifre de 1 s-au scris, în total?',
    input='Pe o singură linie, n.',
    output='Numărul total de cifre 1.',
    constraints=['1 ≤ n ≤ 10¹⁷'],
    hint='Fie p = 2ᵗ cea mai mare putere a lui 2 cu p ≤ n. Numerele de la 0 la p − 1 au, împreună, t · 2ᵗ⁻¹ cifre de 1 (pe fiecare dintre cei t biți, jumătate sunt 1). Numerele de la p la n au toate bitul t egal cu 1 (n − p + 1 cifre), iar restul biților lor sunt exact numerele de la 0 la n − p. Deci f(n) = t · 2ᵗ⁻¹ + (n − p + 1) + f(n − p), cu f(0) = 0.',
    explicatie='Pentru n = 6: 1, 10, 11, 100, 101, 110 au 1 + 1 + 2 + 1 + 2 + 2 = 9 cifre de 1. Cu formula: p = 4, t = 2: 2 · 2 + (6 − 4 + 1) + f(2) = 4 + 3 + 2 = 9, iar f(2) = 1 · 1 + 1 + f(0) = 2.',
    code='''#include <iostream>
using namespace std;

long long f(long long n) {               // cifrele de 1 ale numerelor de la 0 la n
    if (n == 0) return 0;
    long long p = 1;
    int t = 0;
    while (2 * p <= n) {
        p *= 2;
        t++;
    }
    long long sub = (t == 0 ? 0 : (long long)t * (p / 2));   // 0 .. p - 1
    return sub + (n - p + 1) + f(n - p);
}

int main() {
    long long n;
    cin >> n;
    cout << f(n);
    return 0;
}
''',
    tests=['6', '1', '2', '7', '8', '100', '1023', '1024', '100000000000000000', '72057594037927935', '72057594037927936'] + [str(R.randint(1, 10**17)) for _ in range(4)],
    brute=lambda t: str(ones(int(t))),
    quiz=[
        dict(q='Câte cifre de 1 au, împreună, numerele de la 0 la 7?', o=['12', '8', '7', '16'], a=0, e='t = 3 biți, pe fiecare jumătate din cele 8 numere au 1: 3 · 4 = 12.'),
        dict(q='Câte apeluri face f, cel mult, pentru n ≤ 10¹⁷?', o=['Aproximativ 57, câți biți are n', 'Aproximativ 10⁸', 'Exact 2', 'Aproximativ n / 2'], a=0, e='Fiecare apel elimină cel mai semnificativ bit al lui n.'),
    ]))
