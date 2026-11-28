# Subiectul III.2: strings and matrices, harder than the papers
import random

R = random.Random(2027)
P = []


def prog(**k):
    k['kind'] = 'prog'
    P.append(k)


def mat_in(a):
    return f'{len(a)} {len(a[0])}\n' + '\n'.join(' '.join(map(str, r)) for r in a)


def mat_out(a):
    return '\n'.join(' '.join(map(str, r)) for r in a)


def rmat(n, m, lo, hi):
    return [[R.randint(lo, hi) for _ in range(m)] for _ in range(n)]


def read_mat(inp):
    t = list(map(int, inp.split()))
    n, m = t[0], t[1]
    return n, m, [t[2 + i * m:2 + (i + 1) * m] for i in range(n)]


# 1 ------------------------------------------------------------------
def b_inele(inp):
    n, m, a = read_mat(inp)
    b = [r[:] for r in a]
    for l in range(min(n, m) // 2 + 1):
        t, bo, le, ri = l, n - 1 - l, l, m - 1 - l
        if t >= bo or le >= ri:
            continue
        # walk the border clockwise from the top-left corner, turning at the corners
        cells, i, j, di, dj = [], t, le, 0, 1
        while True:
            cells.append((i, j))
            ni, nj = i + di, j + dj
            if not (t <= ni <= bo and le <= nj <= ri):
                di, dj = dj, -di
                ni, nj = i + di, j + dj
            i, j = ni, nj
            if (i, j) == (t, le):
                break
        for x in range(len(cells)):
            ci, cj = cells[(x + 1) % len(cells)]
            pi, pj = cells[x]
            b[ci][cj] = a[pi][pj]
    return mat_out(b)


prog(id='3060', title='Rotirea chenarelor unei matrice',
     cerinta='Elementele unui tablou bidimensional cu n linii și m coloane sunt grupate în chenare concentrice: primul chenar este format din elementele de pe prima și ultima linie și de pe prima și ultima coloană, al doilea chenar din elementele de pe marginea tabloului rămas după îndepărtarea primului chenar, și așa mai departe.\n\nScrie un program care citește de la tastatură numerele naturale n și m (n, m ∈ [2, 20]) și elementele tabloului, numere naturale din intervalul [0, 10⁴]. Programul rotește fiecare chenar cu o poziție în sensul acelor de ceasornic: fiecare element al chenarului trece pe poziția următoare a chenarului, parcurs în sensul acelor de ceasornic. Un chenar format dintr-o singură linie sau dintr-o singură coloană rămâne neschimbat. Programul afișează pe ecran tabloul obținut, fiecare linie pe câte o linie a ecranului, cu elementele separate prin câte un spațiu.',
     input='n și m, apoi cele n linii ale tabloului.', output='Tabloul după rotire.',
     constraints=['2 ≤ n, m ≤ 20', 'elementele sunt din [0, 10⁴]'],
     explicatie='În exemplu, chenarul exterior 1 2 3 4 8 12 11 10 9 5 (parcurs în sensul acelor de ceasornic) devine 5 1 2 3 4 8 12 11 10 9, iar chenarul interior, 6 7, este o singură linie și rămâne neschimbat.',
     hint='Pentru chenarul k (de la 0): liniile sus = k, jos = n − 1 − k, coloanele st = k, dr = m − 1 − k; există ca chenar adevărat doar dacă sus < jos și st < dr. Copiază elementele lui într-un vector, în sensul acelor de ceasornic (linia de sus spre dreapta, coloana din dreapta în jos, linia de jos spre stânga, coloana din stânga în sus), apoi scrie-le înapoi pornind de la poziția a doua: ultimul element ajunge în colțul din stânga sus.',
     motiv='Cere parcurgerea corectă a fiecărui chenar, fără a număra colțurile de două ori, și tratarea chenarelor degenerate când n ≠ m.',
     code=r'''#include <iostream>
using namespace std;
int a[20][20], v[80];
int main() {
    int n, m;
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) cin >> a[i][j];
    for (int k = 0; 2 * k < n && 2 * k < m; k++) {
        int sus = k, jos = n - 1 - k, st = k, dr = m - 1 - k;
        if (sus == jos || st == dr) continue;
        int t = 0;
        for (int j = st; j < dr; j++) v[t++] = a[sus][j];
        for (int i = sus; i < jos; i++) v[t++] = a[i][dr];
        for (int j = dr; j > st; j--) v[t++] = a[jos][j];
        for (int i = jos; i > sus; i--) v[t++] = a[i][st];
        // elementul x trece pe poziția x + 1; ultimul ajunge pe poziția 0
        int p = t - 1;
        for (int j = st; j < dr; j++) {
            a[sus][j] = v[p];
            p = (p + 1) % t;
        }
        for (int i = sus; i < jos; i++) {
            a[i][dr] = v[p];
            p = (p + 1) % t;
        }
        for (int j = dr; j > st; j--) {
            a[jos][j] = v[p];
            p = (p + 1) % t;
        }
        for (int i = jos; i > sus; i--) {
            a[i][st] = v[p];
            p = (p + 1) % t;
        }
    }
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}''',
     tests=['3 4\n1 2 3 4\n5 6 7 8\n9 10 11 12', '2 2\n1 2\n3 4', '4 4\n1 2 3 4\n5 6 7 8\n9 10 11 12\n13 14 15 16', '5 5\n' + '\n'.join(' '.join(str(i * 5 + j + 1) for j in range(5)) for i in range(5)),
            '4 2\n1 2\n3 4\n5 6\n7 8', '2 5\n1 2 3 4 5\n6 7 8 9 10', '6 3\n' + '\n'.join(' '.join(str(i * 3 + j) for j in range(3)) for i in range(6))] +
           [mat_in(rmat(n, m, 0, 10000)) for n, m in [(7, 9), (10, 10), (20, 20), (20, 13), (3, 20)]],
     brute=b_inele,
     quiz=[
         dict(q='Câte elemente are chenarul exterior al unui tablou cu n linii și m coloane (n, m ≥ 2)?', o=['2 · (n + m) − 4', '2 · (n + m)', 'n · m', '4 · n'], a=0,
              e='Două linii de câte m și două coloane de câte n, dar cele 4 colțuri sunt numărate de două ori.'),
         dict(q='Câte chenare adevărate (nu o singură linie sau coloană) are un tablou 3 × 4?', o=['1', '2', '0', '3'], a=0,
              e='Al doilea chenar ar fi linia 2, coloanele 2–3: o singură linie, care rămâne neschimbată.'),
     ])


# 2 ------------------------------------------------------------------
def b_patrat(inp):
    n, m, a = read_mat(inp)
    S = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(n):
        for j in range(m):
            S[i + 1][j + 1] = a[i][j] + S[i][j + 1] + S[i + 1][j] - S[i][j]
    for L in range(min(n, m), 0, -1):
        for i in range(n - L + 1):
            for j in range(m - L + 1):
                if S[i + L][j + L] - S[i][j + L] - S[i + L][j] + S[i][j] == L * L:
                    return f'{L} {i + 1} {j + 1}'
    return '0'


def ones(n, m, p):
    return [[1 if R.random() < p else 0 for _ in range(m)] for _ in range(n)]


def with_square(n, m, p, L, i, j):
    a = ones(n, m, p)
    for x in range(L):
        for y in range(L):
            a[i + x][j + y] = 1
    return a


prog(id='3061', title='Cel mai mare pătrat plin cu 1',
     cerinta='Scrie un program care citește de la tastatură numerele naturale n și m (n, m ∈ [1, 100]) și elementele unui tablou bidimensional cu n linii și m coloane, fiecare egal cu 0 sau cu 1. Programul afișează pe ecran latura L a celei mai mari zone pătratice din tablou (L linii consecutive și L coloane consecutive) care conține numai valori 1, urmată de linia și coloana colțului ei din stânga sus (liniile și coloanele se numerotează de la 1), separate prin câte un spațiu. Dacă există mai multe astfel de zone, se alege cea cu colțul pe linia cea mai mică, iar la aceeași linie, pe coloana cea mai mică. Dacă tabloul nu conține nicio valoare 1, se afișează doar 0.\n\nSe va utiliza un algoritm eficient din punctul de vedere al timpului de executare.',
     input='n și m, apoi cele n linii ale tabloului.', output='L, linia și coloana colțului din stânga sus, sau 0.',
     constraints=['1 ≤ n, m ≤ 100', 'elementele sunt 0 sau 1'],
     explicatie='În exemplu cel mai mare pătrat plin cu 1 are latura 3 și colțul din stânga sus pe linia 2, coloana 2.',
     hint='Fie d[i][j] latura celui mai mare pătrat plin cu 1 al cărui colț din dreapta jos este (i, j). Dacă a[i][j] = 0, d[i][j] = 0; altfel d[i][j] = 1 + min(d[i−1][j], d[i][j−1], d[i−1][j−1]). Latura maximă e cel mai mare d. Colțul din stânga sus al pătratului terminat în (i, j) este (i − L + 1, j − L + 1): dintre toate celulele cu d[i][j] ≥ L alege colțul cel mai sus, apoi cel mai la stânga.',
     motiv='Verificarea fiecărui pătrat posibil e lentă; relația d[i][j] = 1 + min(sus, stânga, diagonală) este un raționament de programare dinamică, peste nivelul obișnuit al subiectului III.2. Și regula de alegere a pătratului cere atenție.',
     code=r'''#include <iostream>
using namespace std;
int a[101][101], d[101][101];
int main() {
    int n, m;
    cin >> n >> m;
    for (int i = 1; i <= n; i++)
        for (int j = 1; j <= m; j++) cin >> a[i][j];
    int L = 0;
    for (int i = 1; i <= n; i++)
        for (int j = 1; j <= m; j++)
            if (a[i][j] == 1) {
                int x = d[i - 1][j];
                if (d[i][j - 1] < x) x = d[i][j - 1];
                if (d[i - 1][j - 1] < x) x = d[i - 1][j - 1];
                d[i][j] = x + 1;
                if (d[i][j] > L) L = d[i][j];
            }
    if (L == 0) {
        cout << 0;
        return 0;
    }
    int li = n + 1, co = m + 1;
    for (int i = 1; i <= n; i++)
        for (int j = 1; j <= m; j++)
            if (d[i][j] >= L) {
                int x = i - L + 1, y = j - L + 1;
                if (x < li || (x == li && y < co)) {
                    li = x;
                    co = y;
                }
            }
    cout << L << " " << li << " " << co;
    return 0;
}''',
     tests=['5 6\n1 0 1 1 0 0\n0 1 1 1 1 0\n1 1 1 1 1 1\n0 1 1 1 0 1\n1 1 0 1 1 1', '1 1\n0', '1 1\n1', '2 3\n0 0 0\n0 0 0', '3 3\n1 1 1\n1 1 1\n1 1 1',
            '4 4\n1 1 0 0\n1 1 0 0\n0 0 1 1\n0 0 1 1', '3 5\n0 1 1 0 1\n1 1 1 1 1\n1 1 0 1 1', '1 6\n0 1 0 1 1 1'] +
           [mat_in(a) for a in [ones(20, 30, 0.8), ones(50, 50, 0.9), with_square(100, 100, 0.85, 9, 60, 70), with_square(100, 80, 0.7, 7, 3, 40), ones(100, 100, 0.97)]],
     brute=b_patrat,
     quiz=[
         dict(q='Dacă a[i][j] = 1, iar d de sus, din stânga și de pe diagonală sunt 3, 2 și 4, cât e d[i][j]?', o=['3', '5', '4', '2'], a=0,
              e='1 + min(3, 2, 4) = 3: pătratul e limitat de cel mai mic dintre vecini.'),
         dict(q='Dacă pătratul de latură L are colțul din dreapta jos în (i, j), unde e colțul din stânga sus?', o=['(i − L + 1, j − L + 1)', '(i − L, j − L)', '(i + L − 1, j + L − 1)', '(L, L)'], a=0,
              e='Pătratul ocupă liniile i − L + 1 … i și coloanele j − L + 1 … j.'),
     ])


# 3 ------------------------------------------------------------------
def b_diag(inp):
    n, m, a = read_mat(inp)
    groups = {}
    for i in range(n):
        for j in range(m):
            groups.setdefault(i - j, []).append(a[i][j])
    for k in groups:
        groups[k].sort(reverse=True)
    b = [[groups[i - j].pop() for j in range(m)] for i in range(n)]
    return mat_out(b)


prog(id='3062', title='Diagonalele sortate',
     cerinta='Scrie un program care citește de la tastatură numerele naturale n și m (n, m ∈ [1, 50]) și elementele unui tablou bidimensional cu n linii și m coloane, numere întregi din intervalul [-10⁴, 10⁴]. Programul ordonează crescător, independent unul de altul, elementele de pe fiecare „diagonală” a tabloului paralelă cu diagonala principală (elementele a[i][j] cu aceeași diferență i − j), astfel încât pe fiecare astfel de diagonală elementele să fie în ordine crescătoare de la stânga sus spre dreapta jos. Programul afișează pe ecran tabloul obținut, fiecare linie pe câte o linie a ecranului, cu elementele separate prin câte un spațiu.',
     input='n și m, apoi cele n linii ale tabloului.', output='Tabloul cu diagonalele ordonate.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt din [-10⁴, 10⁴]'],
     explicatie='În exemplu, diagonala care pornește din colțul din stânga sus are elementele 9, 5, 1, iar după ordonare are 1, 5, 9; la fel se ordonează fiecare altă diagonală.',
     hint='O diagonală începe fie pe prima linie (în (0, j)), fie pe prima coloană (în (i, 0)). Pornind de la începutul ei, mergi pe (i + 1, j + 1) cât timp ești în tablou: copiază elementele într-un vector, ordonează-l, apoi scrie-l înapoi pe același drum.',
     motiv='Pe lângă sortare, cere enumerarea corectă a tuturor celor n + m − 1 diagonale ale unui tablou dreptunghiular și parcurgerea fiecăreia, de lungimi diferite.',
     code=r'''#include <iostream>
using namespace std;
int a[50][50], v[50];
int main() {
    int n, m;
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) cin >> a[i][j];
    for (int s = 0; s < n + m - 1; s++) {
        int i0 = 0, j0 = 0; // începutul diagonalei
        if (s < n) i0 = n - 1 - s;
        else j0 = s - n + 1;
        int k = 0;
        for (int i = i0, j = j0; i < n && j < m; i++, j++) v[k++] = a[i][j];
        for (int x = 1; x < k; x++) { // sortare prin inserție
            int y = v[x], p = x - 1;
            while (p >= 0 && v[p] > y) {
                v[p + 1] = v[p];
                p--;
            }
            v[p + 1] = y;
        }
        k = 0;
        for (int i = i0, j = j0; i < n && j < m; i++, j++) a[i][j] = v[k++];
    }
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}''',
     tests=['3 4\n9 8 7 6\n4 5 3 2\n0 1 1 -3', '1 1\n5', '1 5\n5 4 3 2 1', '5 1\n5\n4\n3\n2\n1', '3 3\n9 8 7\n6 5 4\n3 2 1', '2 3\n-1 -2 -3\n-4 -5 -6'] +
           [mat_in(rmat(n, m, -10000, 10000)) for n, m in [(4, 7), (8, 3), (10, 10), (50, 50), (50, 17), (13, 50)]],
     brute=b_diag,
     quiz=[
         dict(q='Câte diagonale paralele cu diagonala principală are un tablou cu n linii și m coloane?', o=['n + m − 1', 'n + m', 'n · m', 'max(n, m)'], a=0,
              e='Fiecare valoare a lui i − j de la −(m − 1) la n − 1 dă o diagonală: n + m − 1 valori.'),
         dict(q='Ce au în comun elementele unei astfel de diagonale?', o=['Aceeași diferență i − j', 'Aceeași sumă i + j', 'Aceeași linie', 'Aceeași valoare'], a=0,
              e='Mergând cu o poziție în jos și una la dreapta, i și j cresc amândouă cu 1, deci i − j rămâne la fel.'),
     ])


# 4 ------------------------------------------------------------------
def b_zigzag(inp):
    n, m = map(int, inp.split())
    cells = sorted(((i, j) for i in range(n) for j in range(m)), key=lambda c: (c[0] + c[1], c[0] if (c[0] + c[1]) % 2 else -c[0]))
    a = [[0] * m for _ in range(n)]
    for k, (i, j) in enumerate(cells):
        a[i][j] = k + 1
    return mat_out(a)


prog(id='3063', title='Completarea în zigzag pe diagonale',
     cerinta='Scrie un program care citește de la tastatură două numere naturale, n și m (n, m ∈ [1, 20]), și construiește în memorie un tablou bidimensional cu n linii și m coloane, completat cu numerele 1, 2, 3, …, n · m, în această ordine, parcurgând tabloul în zigzag pe diagonalele paralele cu diagonala secundară: se pornește din colțul din stânga sus, iar diagonalele se parcurg una după alta, alternativ de jos în sus și de sus în jos. Mai exact, liniile și coloanele fiind numerotate de la 1, elementele cu i + j par se parcurg de jos în sus (spre dreapta sus), iar cele cu i + j impar de sus în jos (spre stânga jos), ca în exemplu.\n\nProgramul afișează pe ecran tabloul obținut, fiecare linie pe câte o linie a ecranului, cu elementele separate prin câte un spațiu.',
     input='Numerele n și m.', output='Tabloul completat în zigzag.',
     constraints=['1 ≤ n, m ≤ 20'],
     explicatie='Pentru n = 3 și m = 4: 1 în (1, 1); 2, 3 pe diagonala i + j = 3, de sus în jos; 4, 5, 6 pe diagonala i + j = 4, de jos în sus; 7, 8, 9 de sus în jos; 10, 11 de jos în sus; 12 în (3, 4).',
     hint='Parcurge sumele s = i + j de la 2 la n + m. Pe o diagonală, linia i ia valorile de la max(1, s − m) la min(n, s − 1): crescător pentru s impar, descrescător pentru s par, iar coloana este j = s − i.',
     motiv='Trebuie găsite capetele fiecărei diagonale într-un tablou dreptunghiular (nu pătratic) și schimbat sensul de la o diagonală la alta; e parcurgerea folosită de formatul JPEG.',
     code=r'''#include <iostream>
using namespace std;
int a[21][21];
int main() {
    int n, m, k = 0;
    cin >> n >> m;
    for (int s = 2; s <= n + m; s++) {
        int lo = 1, hi = n;
        if (s - m > lo) lo = s - m;
        if (s - 1 < hi) hi = s - 1;
        if (s % 2 == 1)
            for (int i = lo; i <= hi; i++) a[i][s - i] = ++k;
        else
            for (int i = hi; i >= lo; i--) a[i][s - i] = ++k;
    }
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= m; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}''',
     tests=['3 4', '1 1', '1 5', '5 1', '2 2', '4 4', '5 3', '6 9', '20 20', '20 1', '13 20', '2 17'],
     brute=b_zigzag,
     quiz=[
         dict(q='Pe diagonala cu i + j = s (numerotare de la 1), între ce valori poate fi linia i?', o=['max(1, s − m) … min(n, s − 1)', '1 … s', '1 … n', 's − n … s − 1'], a=0,
              e='Trebuie 1 ≤ i ≤ n și 1 ≤ j = s − i ≤ m, adică s − m ≤ i ≤ s − 1.'),
         dict(q='Câte diagonale are un tablou cu n linii și m coloane?', o=['n + m − 1', 'n + m', 'n · m', 'n'], a=0,
              e='Suma i + j ia toate valorile de la 2 la n + m.'),
     ])


# 5 ------------------------------------------------------------------
def b_dreptunghi(inp):
    n, m, a = read_mat(inp)
    best = None
    for i1 in range(n):
        col = [0] * m
        for i2 in range(i1, n):
            for j in range(m):
                col[j] += a[i2][j]
            for j1 in range(m):
                s = 0
                for j2 in range(j1, m):
                    s += col[j2]
                    if best is None or s > best:
                        best = s
    return str(best)


prog(id='3064', title='Zona dreptunghiulară de sumă maximă',
     cerinta='Scrie un program care citește de la tastatură numerele naturale n și m (n, m ∈ [1, 50]) și elementele unui tablou bidimensional cu n linii și m coloane, numere întregi din intervalul [-100, 100]. Programul afișează pe ecran cea mai mare sumă a elementelor unei zone dreptunghiulare nevide a tabloului, formată din elementele aflate pe câteva linii consecutive și, totodată, pe câteva coloane consecutive.\n\nSe va utiliza un algoritm eficient din punctul de vedere al timpului de executare.',
     input='n și m, apoi cele n linii ale tabloului.', output='Suma maximă.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt din [-100, 100]'],
     explicatie='În exemplu zona de sumă maximă este formată din liniile 2–4 și coloanele 1–2: 9 + 2 − 4 + 1 − 1 + 8 = 15.',
     hint='Fixează linia de sus i1 și linia de jos i2. Suma pe coloane între cele două linii dă un vector de m numere (îl actualizezi adăugând linia i2 când i2 crește). Cea mai bună zonă între i1 și i2 este secvența de sumă maximă a acestui vector, aflată cu algoritmul lui Kadane. Total: n · n · m operații.',
     motiv='Încercarea tuturor celor aproximativ (n · m)² / 4 zone, fiecare însumată, este mult prea lentă; trebuie redusă problema la secvența de sumă maximă (Kadane) pe sume de coloane.',
     code=r'''#include <iostream>
using namespace std;
int a[50][50], col[50];
int main() {
    int n, m;
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) cin >> a[i][j];
    int best = a[0][0];
    for (int i1 = 0; i1 < n; i1++) {
        for (int j = 0; j < m; j++) col[j] = 0;
        for (int i2 = i1; i2 < n; i2++) {
            for (int j = 0; j < m; j++) col[j] += a[i2][j];
            int s = 0; // Kadane pe col
            for (int j = 0; j < m; j++) {
                if (s < 0) s = col[j];
                else s = s + col[j];
                if (s > best) best = s;
            }
        }
    }
    cout << best;
    return 0;
}''',
     tests=['4 4\n0 -2 -7 0\n9 2 -6 2\n-4 1 -4 1\n-1 8 0 -2', '1 1\n-5', '1 1\n7', '2 2\n-1 -2\n-3 -4', '3 3\n1 1 1\n1 1 1\n1 1 1', '1 6\n2 -1 2 -5 4 1', '6 1\n2\n-1\n2\n-5\n4\n1'] +
           [mat_in(rmat(n, m, -100, 100)) for n, m in [(5, 8), (10, 10), (30, 30), (50, 50), (50, 50)]] + [mat_in(rmat(50, 50, -100, -1)), mat_in(rmat(40, 50, -20, 100))],
     brute=b_dreptunghi,
     quiz=[
         dict(q='Câte zone dreptunghiulare are un tablou cu n linii și m coloane?', o=['n(n + 1)/2 · m(m + 1)/2', 'n · m', 'n² · m²', '2ⁿ⁺ᵐ'], a=0,
              e='O zonă e dată de o pereche de linii (cu repetare) și de o pereche de coloane: n(n + 1)/2 · m(m + 1)/2, adică peste 1,6 milioane pentru 50 × 50.'),
         dict(q='Ce afișezi dacă toate elementele sunt negative?', o=['Cel mai mare element', '0', 'Suma lor', 'Cel mai mic element'], a=0,
              e='Zona trebuie să fie nevidă, iar orice zonă cu mai multe elemente are suma mai mică decât cel mai mare element singur.'),
     ])


# 6 ------------------------------------------------------------------
WORDS = 'ana naa an na rac car arc cra mar ram arm ama lac cal cala alac sare rase sera arse ras ser cer rec mere ream mare rame armă'.split()


def b_anagrame(inp):
    w = inp.split()
    out = [x for i, x in enumerate(w) if any(j != i and y != x and sorted(y) == sorted(x) for j, y in enumerate(w))]
    return ' '.join(out) if out else 'nu exista'


def rtext(k, pool):
    return ' '.join(R.choice(pool) for _ in range(k))


prog(id='3065', title='Cuvintele care au anagrame în text',
     cerinta='Două cuvinte diferite sunt anagrame dacă unul se obține din celălalt prin rearanjarea literelor (de exemplu rac și car). Un text are cel mult 255 de caractere, iar cuvintele lui sunt formate din litere mici ale alfabetului englez și sunt separate prin câte un spațiu.\n\nScrie un program care citește de la tastatură un text de tipul precizat și afișează pe ecran, separate prin câte un spațiu, în ordinea în care apar în text, cuvintele care sunt anagrame cu cel puțin un alt cuvânt al textului. Un cuvânt care apare de mai multe ori și îndeplinește condiția se afișează de fiecare dată. Dacă nu există niciun astfel de cuvânt, se afișează pe ecran mesajul nu exista.',
     input='Textul, pe o linie.', output='Cuvintele care au anagrame în text, sau nu exista.',
     constraints=['textul are cel mult 255 de caractere', 'litere mici și câte un spațiu între cuvinte'],
     explicatie='În exemplu rac, car și arc sunt anagrame între ele (car apare de două ori și se afișează de două ori), la fel mare și rame; ana și lac nu au anagrame în text.',
     hint='Separă textul în cuvinte (de exemplu cu strtok) și păstrează-le într-un tablou de șiruri. Două cuvinte sunt anagrame dacă au aceeași lungime, sunt diferite (strcmp ≠ 0) și au aceleași frecvențe ale literelor: un vector de 26 de contoare, în care adaugi literele primului și le scazi pe ale celui de-al doilea, trebuie să rămână zero.',
     motiv='Combină despărțirea textului în cuvinte, păstrarea lor ca tablou de șiruri, comparări pe perechi și verificarea anagramei prin frecvențe, plus excepția cuvintelor identice.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
char s[256], w[128][256];
bool anagrame(char a[], char b[]) {
    if (strlen(a) != strlen(b) || strcmp(a, b) == 0) return false;
    int f[26] = {0};
    for (int i = 0; a[i]; i++) f[a[i] - 'a']++;
    for (int i = 0; b[i]; i++) f[b[i] - 'a']--;
    for (int i = 0; i < 26; i++)
        if (f[i] != 0) return false;
    return true;
}
int main() {
    cin.getline(s, 256);
    int k = 0;
    for (char *p = strtok(s, " "); p; p = strtok(NULL, " ")) strcpy(w[k++], p);
    bool gasit = false;
    for (int i = 0; i < k; i++) {
        bool are = false;
        for (int j = 0; j < k && !are; j++)
            if (j != i && anagrame(w[i], w[j])) are = true;
        if (are) {
            cout << w[i] << " ";
            gasit = true;
        }
    }
    if (!gasit) cout << "nu exista";
    return 0;
}''',
     tests=['ana rac mare car lac rame arc car', 'ana are mere', 'abc', 'ab ba ab ba', 'aa aa aa', 'sare rase ser res sera mare', 'abc acb bac bca cab cba abcd',
            rtext(40, ['ana', 'naa', 'rac', 'car', 'mar', 'ram', 'lac', 'cal', 'sare', 'mere', 'pom', 'ion']), rtext(50, ['ab', 'ba', 'abc', 'cab', 'x', 'y', 'xy', 'aab', 'aba']),
            rtext(30, ['carte', 'trace', 'react', 'caret', 'creta', 'xyz', 'xzy', 'zzz']), rtext(25, ['unu', 'doi', 'trei', 'patru', 'cinci']),
            ' '.join(['a'] * 127)],
     brute=b_anagrame,
     quiz=[
         dict(q='Pentru textul „ab ab”, ce se afișează?', o=['nu exista', 'ab ab', 'ab', 'ba'], a=0,
              e='Cele două cuvinte sunt identice, iar anagramele trebuie să fie cuvinte diferite.'),
         dict(q='Cum verifici repede că două cuvinte au aceleași litere?', o=['Cu un vector de 26 de frecvențe', 'Cu strcmp', 'Comparând prima și ultima literă', 'Comparând lungimile'], a=0,
              e='Numeri literele primului cuvânt, le scazi pe ale celui de-al doilea: dacă totul e 0, au aceleași litere de același număr de ori.'),
     ])


# 7 ------------------------------------------------------------------
def rexpr(k, top):
    out = [str(R.randint(0, top))]
    for _ in range(k):
        out.append(R.choice('+-*'))
        out.append(str(R.randint(0, top)))
    return ''.join(out)


def b_expr(inp):
    return str(eval(inp.strip()))


prog(id='3066', title='Valoarea unei expresii cu +, − și *',
     cerinta='O expresie are cel mult 255 de caractere și este formată din numere naturale din intervalul [0, 1000] (scrise fără zerouri nesemnificative) și din operatorii +, - și *, fără spații și fără paranteze; expresia începe și se termină cu un număr, iar între oricare două numere se află exact un operator. Ca în matematică, înmulțirile se efectuează înaintea adunărilor și scăderilor, iar operațiile de același fel se efectuează de la stânga la dreapta.\n\nScrie un program care citește de la tastatură o expresie de tipul precizat și afișează pe ecran valoarea ei. Se garantează că valoarea expresiei și valoarea oricărui produs din ea sunt, în valoare absolută, cel mult 10¹⁸.',
     input='Expresia, pe o linie.', output='Valoarea expresiei.',
     constraints=['expresia are cel mult 255 de caractere', 'numerele sunt din [0, 1000]'],
     explicatie='12+3*4-5*2*3+7 = 12 + 12 − 30 + 7 = 1.',
     hint='Expresia este o sumă de termeni cu semn, iar fiecare termen este un produs. Parcurge șirul: citește un număr (cifră cu cifră), apoi, cât timp urmează *, citește încă un număr și înmulțește. Când termenul s-a încheiat, adună-l la total cu semnul lui (semnul operatorului dinaintea lui: + sau −). Folosește long long.',
     motiv='Cere respectarea priorității operatorilor fără paranteze și fără stive: termenul curent se încheie doar la + sau −, iar semnul lui trebuie ținut minte separat.',
     code=r'''#include <iostream>
using namespace std;
char s[256];
int main() {
    cin >> s;
    long long total = 0;
    int i = 0, semn = 1;
    while (s[i]) {
        long long termen = 0;
        while (s[i] >= '0' && s[i] <= '9') termen = termen * 10 + (s[i++] - '0');
        while (s[i] == '*') {
            i++;
            long long x = 0;
            while (s[i] >= '0' && s[i] <= '9') x = x * 10 + (s[i++] - '0');
            termen = termen * x;
        }
        total = total + semn * termen;
        if (s[i] == '+') semn = 1;
        else if (s[i] == '-') semn = -1;
        if (s[i]) i++;
    }
    cout << total;
    return 0;
}''',
     tests=['12+3*4-5*2*3+7', '5', '0', '1000*1000*1000*1000*1000*1000', '1-2-3-4', '2*3+4*5', '7-1000*1000+3', '100*0*5+1', '1000-1000*1000*1000*1000*1000*1000',
            rexpr(40, 9), rexpr(45, 1000).replace('*', '+'), rexpr(70, 30), '999*999*999+1-1-1*1000*1000*1000'],
     brute=b_expr,
     quiz=[
         dict(q='Cât valorează 2-3*4+5?', o=['-5', '1', '9', '-9'], a=0,
              e='Întâi înmulțirea: 2 − 12 + 5 = −5.'),
         dict(q='Când se încheie un termen al sumei?', o=['La un + sau − (ori la sfârșitul expresiei)', 'La fiecare operator', 'La fiecare cifră', 'La un *'], a=0,
              e='Un termen e un produs; * îl continuă, iar + și − încep un termen nou.'),
     ])


# 8 ------------------------------------------------------------------
def b_pali(inp):
    s = inp.strip()
    best = s[0]
    for i in range(len(s)):
        for j in range(i + 1, len(s) + 1):
            t = s[i:j]
            if len(t) > len(best) and t == t[::-1]:
                best = t
    return best


def rword(k, letters):
    return ''.join(R.choice(letters) for _ in range(k))


prog(id='3067', title='Cea mai lungă secvență palindrom dintr-un cuvânt',
     cerinta='Un șir de caractere este palindrom dacă se citește la fel de la stânga la dreapta și de la dreapta la stânga. Scrie un program care citește de la tastatură un cuvânt format din cel mult 255 de litere mici ale alfabetului englez și afișează pe ecran cea mai lungă secvență a lui (caractere aflate pe poziții consecutive) care este palindrom. Dacă există mai multe astfel de secvențe de lungime maximă, se afișează cea care începe cel mai la stânga.',
     input='Cuvântul.', output='Cea mai lungă secvență palindrom.',
     constraints=['cuvântul are între 1 și 255 de litere mici'],
     explicatie='În cuvântul abacabaxy, secvențele palindrom cele mai lungi au 7 litere: abacaba.',
     hint='Orice palindrom are un centru: o literă (lungime impară) sau spațiul dintre două litere (lungime pară). Pentru fiecare dintre cele 2 · n − 1 centre extinde-te spre stânga și spre dreapta cât timp literele sunt egale și ține minte cea mai lungă secvență găsită; o înlocuiești doar la lungime strict mai mare, ca să rămână cea mai din stânga.',
     motiv='Verificarea fiecărei secvențe costă n³; extinderea din centru (cu ambele tipuri de centre, impar și par) e o idee de algoritmică peste nivelul obișnuit al subiectului.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
char s[256];
int main() {
    cin >> s;
    int n = strlen(s), start = 0, lung = 1;
    for (int c = 0; c < 2 * n - 1; c++) {
        int st = c / 2, dr = st + c % 2; // centru pe o literă sau între două litere
        while (st >= 0 && dr < n && s[st] == s[dr]) {
            st--;
            dr++;
        }
        int l = dr - st - 1; // palindromul este s[st + 1 .. dr - 1]
        if (l > lung || (l == lung && st + 1 < start)) {
            lung = l;
            start = st + 1;
        }
    }
    for (int i = start; i < start + lung; i++) cout << s[i];
    return 0;
}''',
     tests=['abacabaxy', 'a', 'ab', 'aa', 'abcd', 'abba', 'xyzzyxabcba', 'abcbaxabba', 'banana', 'z' * 255, rword(255, 'ab'), rword(200, 'abc'), rword(255, 'abcdefghij'), 'ab' * 60 + 'c' + 'ba' * 60 + 'q'],
     brute=b_pali,
     quiz=[
         dict(q='Câte centre posibile are un cuvânt de n litere?', o=['2 · n − 1', 'n', 'n / 2', 'n²'], a=0,
              e='n centre pe litere (palindroame impare) și n − 1 între litere vecine (palindroame pare).'),
         dict(q='Care e cea mai lungă secvență palindrom din banana?', o=['anana', 'ana', 'nan', 'banab'], a=0,
              e='anana (pozițiile 2–6) are 5 litere; banana întreg nu e palindrom.'),
     ])


# 9 ------------------------------------------------------------------
def b_rotiri(inp):
    return ' '.join(min(w[i:] + w[:i] for i in range(len(w))) for w in inp.split())


prog(id='3068', title='Cea mai mică rotire a fiecărui cuvânt',
     cerinta='Prin rotirea unui cuvânt se înțelege mutarea primei lui litere la sfârșit, de câte ori se dorește; de exemplu, rotirile cuvântului bca sunt bca, cab și abc. Un text are cel mult 255 de caractere, iar cuvintele lui sunt formate din litere mici ale alfabetului englez și sunt separate prin câte un spațiu.\n\nScrie un program care citește de la tastatură un text de tipul precizat și îl transformă în memorie, înlocuind fiecare cuvânt cu acea rotire a lui care este cea mai mică în ordine lexicografică (alfabetică). Programul afișează pe ecran textul obținut.',
     input='Textul, pe o linie.', output='Textul transformat.',
     constraints=['textul are cel mult 255 de caractere', 'litere mici și câte un spațiu între cuvinte'],
     explicatie='bca devine abc; banana are rotirile banana, ananab, nanaba, anaban, nabana, abanan, iar cea mai mică este abanan; ana devine aan.',
     hint='Pentru un cuvânt de lungime L, rotirea care începe la poziția k este w[k], w[k+1], …, w[L−1], w[0], …, w[k−1]; litera i a ei este w[(k + i) % L]. Compară rotirile între ele literă cu literă, fără să le construiești, și păstrează poziția de start a celei mai mici; apoi scrie cuvântul rotit în locul celui vechi.',
     motiv='Cere lucrul cu indici modulo lungimea cuvântului și compararea lexicografică a rotirilor, apoi modificarea textului pe loc, cuvânt cu cuvânt.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
char s[256], aux[256];
int main() {
    cin.getline(s, 256);
    int n = strlen(s), i = 0;
    while (i < n) {
        int L = 0;
        while (s[i + L] >= 'a' && s[i + L] <= 'z') L++;
        char *w = s + i;
        int best = 0;
        for (int k = 1; k < L; k++) {
            int t = 0;
            while (t < L && w[(k + t) % L] == w[(best + t) % L]) t++;
            if (t < L && w[(k + t) % L] < w[(best + t) % L]) best = k;
        }
        for (int t = 0; t < L; t++) aux[t] = w[(best + t) % L];
        for (int t = 0; t < L; t++) w[t] = aux[t];
        i = i + L + 1;
    }
    cout << s;
    return 0;
}''',
     tests=['bca banana ana', 'a', 'z y x', 'abc', 'cba', 'baba abab', 'aaab aaba abaa baaa', 'mississippi', 'zzzzzzzza azzzzzzzz',
            ' '.join(rword(R.randint(1, 12), 'abc') for _ in range(18)), ' '.join(rword(R.randint(1, 8), 'ab') for _ in range(28)), rword(255, 'xyz'), ' '.join(rword(R.randint(3, 20), 'abcdefghijklmnopqrstuvwxyz') for _ in range(12))],
     brute=b_rotiri,
     quiz=[
         dict(q='Care este litera i a rotirii care începe la poziția k, într-un cuvânt de lungime L?', o=['w[(k + i) % L]', 'w[k + i]', 'w[(k − i) % L]', 'w[i % k]'], a=0,
              e='După ultima literă se revine la începutul cuvântului, de unde restul împărțirii la L.'),
         dict(q='În ce se transformă cuvântul cba?', o=['acb', 'abc', 'bac', 'cba'], a=0,
              e='Rotirile sunt cba, bac și acb; cea mai mică este acb (abc nu e o rotire a lui cba).'),
     ])


# 10 ----------------------------------------------------------------
def b_magice(inp):
    n, m, a = read_mat(inp)
    cnt = 0
    for k in range(2, min(n, m) + 1):
        for i in range(n - k + 1):
            for j in range(m - k + 1):
                sums = set()
                for x in range(k):
                    sums.add(sum(a[i + x][j:j + k]))
                    sums.add(sum(a[i + y][j + x] for y in range(k)))
                sums.add(sum(a[i + x][j + x] for x in range(k)))
                sums.add(sum(a[i + x][j + k - 1 - x] for x in range(k)))
                if len(sums) == 1:
                    cnt += 1
    return str(cnt)


def lo_shu(a, i, j, add=0, mul=1):
    sq = [[2, 7, 6], [9, 5, 1], [4, 3, 8]]
    for x in range(3):
        for y in range(3):
            a[i + x][j + y] = sq[x][y] * mul + add


def magic_mat(n, m, hi, plant):
    a = rmat(n, m, 0, hi)
    for (i, j, add, mul) in plant:
        lo_shu(a, i, j, add, mul)
    return a


prog(id='3069', title='Pătratele magice dintr-o matrice',
     cerinta='O zonă pătratică a unui tablou bidimensional (k linii consecutive și k coloane consecutive, k ≥ 2) este magică dacă sumele elementelor de pe fiecare dintre cele k linii, de pe fiecare dintre cele k coloane și de pe cele două diagonale ale zonei sunt toate egale.\n\nScrie un program care citește de la tastatură numerele naturale n și m (n, m ∈ [2, 30]) și elementele unui tablou bidimensional cu n linii și m coloane, numere naturale din intervalul [0, 100], și afișează pe ecran numărul zonelor pătratice magice ale tabloului, de orice latură k ≥ 2.',
     input='n și m, apoi cele n linii ale tabloului.', output='Numărul zonelor pătratice magice.',
     constraints=['2 ≤ n, m ≤ 30', 'elementele sunt din [0, 100]'],
     explicatie='În exemplu există o zonă magică de latură 3 (pătratul 2 7 6 / 9 5 1 / 4 3 8, cu toate sumele 15) și o zonă de latură 2 cu toate elementele 5 (sumele 10).',
     hint='Pentru fiecare latură k de la 2 la min(n, m) și fiecare colț (i, j), calculează suma primei linii a zonei, apoi compară cu ea suma fiecărei linii, a fiecărei coloane și a celor două diagonale; te oprești la prima diferență. Ajută sumele parțiale pe linii și pe coloane: suma unei bucăți de linie se află atunci dintr-o scădere.',
     motiv='Trebuie enumerate zonele de toate laturile, iar pentru fiecare verificate 2 · k + 2 sume, cu indicii diagonalei secundare a zonei (j + k − 1 − x) corecți; sumele parțiale fac programul mult mai rapid.',
     code=r'''#include <iostream>
using namespace std;
int a[31][31], sl[31][31], sc[31][31]; // sume parțiale pe linii și pe coloane
int main() {
    int n, m;
    cin >> n >> m;
    for (int i = 1; i <= n; i++)
        for (int j = 1; j <= m; j++) {
            cin >> a[i][j];
            sl[i][j] = sl[i][j - 1] + a[i][j];
            sc[i][j] = sc[i - 1][j] + a[i][j];
        }
    int nr = 0;
    for (int k = 2; k <= n && k <= m; k++)
        for (int i = 1; i + k - 1 <= n; i++)
            for (int j = 1; j + k - 1 <= m; j++) {
                int s = sl[i][j + k - 1] - sl[i][j - 1];
                bool ok = true;
                for (int x = 0; x < k && ok; x++) {
                    if (sl[i + x][j + k - 1] - sl[i + x][j - 1] != s) ok = false;
                    if (sc[i + k - 1][j + x] - sc[i - 1][j + x] != s) ok = false;
                }
                int d1 = 0, d2 = 0;
                for (int x = 0; x < k; x++) {
                    d1 += a[i + x][j + x];
                    d2 += a[i + x][j + k - 1 - x];
                }
                if (ok && d1 == s && d2 == s) nr++;
            }
    cout << nr;
    return 0;
}''',
     tests=['4 5\n2 7 6 0 1\n9 5 1 5 5\n4 3 8 5 5\n0 1 2 3 4', '2 2\n1 2\n3 4', '2 2\n7 7\n7 7', '3 3\n0 0 0\n0 0 0\n0 0 0', '2 5\n1 1 1 1 1\n1 1 1 1 2',
            mat_in(magic_mat(6, 6, 9, [(0, 0, 0, 1), (3, 3, 10, 2)])), mat_in(rmat(10, 10, 0, 1)), mat_in(rmat(30, 30, 0, 1)), mat_in(magic_mat(30, 30, 100, [(5, 5, 0, 1), (20, 7, 3, 10), (12, 25, 50, 5), (27, 0, 0, 3)])),
            mat_in([[5] * 30 for _ in range(30)]), mat_in(rmat(30, 25, 0, 2))],
     brute=b_magice,
     quiz=[
         dict(q='Câte sume trebuie să fie egale într-o zonă pătratică de latură k?', o=['2 · k + 2', 'k + 2', '2 · k', 'k²'], a=0,
              e='k linii, k coloane și 2 diagonale.'),
         dict(q='În zona cu colțul (i, j) și latura k, ce element al diagonalei secundare e pe linia i + x?', o=['a[i + x][j + k − 1 − x]', 'a[i + x][j + x]', 'a[i + x][k − x]', 'a[i + k − x][j + x]'], a=0,
              e='Diagonala secundară pornește din colțul din dreapta sus, (i, j + k − 1), și coboară spre stânga.'),
     ])
