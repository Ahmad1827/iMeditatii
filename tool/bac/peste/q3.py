# Chapter 8, Subiectul III.3: files and efficient algorithms two steps above the papers, BAC material only
import random
from collections import Counter

R = random.Random(3167)
P = []
NOTE = 'La examen datele sunt în fișierul bac.txt; aici le citești de la tastatură.'


def eff(**k):
    k['kind'] = 'eff'
    P.append(k)


def nums(a):
    return ' '.join(map(str, a))


def rl(n, lo, hi):
    return [R.randint(lo, hi) for _ in range(n)]


# 1 ------------------------------------------------------------------
def b_suma(inp):
    t = list(map(int, inp.split()))
    S, a = t[0], t[1:]
    c = Counter(a)
    tot = 0
    for x, f in c.items():
        y = S - x
        if y == x:
            tot += f * (f - 1)
        elif y in c:
            tot += f * c[y]
    return str(tot // 2)


eff(id='3167', title='Perechile cu suma dată',
    cerinta='Fișierul bac.txt conține pe prima linie un număr natural S din intervalul [0, 2 · 10⁶], iar pe a doua linie un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁶], separate prin câte un spațiu. Se cere să se afișeze pe ecran numărul de perechi de termeni ai șirului, aflați pe poziții diferite, a căror sumă este S.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare: verificarea tuturor perechilor este prea lentă.',
    input='S, apoi termenii șirului.', output='Numărul de perechi.',
    constraints=['0 ≤ S ≤ 2 · 10⁶', 'cel mult 10⁶ termeni, din [0, 10⁶]'],
    explicatie='Pentru S = 10 și șirul 3 7 5 5 7 5 2 se afișează 5: 3 + 7 (de două ori, cu fiecare 7) și 5 + 5 (oricare două dintre cei trei 5: trei perechi).',
    hint='Citește termenii pe rând și ține un vector f[0..10⁶]: f[v] = câți termeni egali cu v au fost citiți înainte. Un termen x nou formează pereche cu fiecare termen anterior egal cu S − x, deci adaugi f[S − x] la rezultat (doar dacă 0 ≤ S − x ≤ 10⁶), apoi crești f[x]. Rezultatul poate depăși int.',
    motiv='Numărarea perechilor „la citire”, cu termenul complementar S − x, verificarea ca S − x să fie în domeniu, cazul x = S − x și depășirea lui int.',
    code=r'''#include <iostream>
using namespace std;
int f[1000001];
int main() {
    int S, x;
    long long nr = 0;
    cin >> S;
    while (cin >> x) {
        int y = S - x;
        if (y >= 0 && y <= 1000000) nr = nr + f[y];
        f[x]++;
    }
    cout << nr;
    return 0;
}
''',
    tests=['10\n3 7 5 5 7 5 2', '0\n0', '0\n0 0 0', '5\n1 2 3', '2000000\n1000000 1000000 999999', '7\n7 0 0 7', '4\n2 2 2 2 2'] +
          [f'{s}\n{nums(rl(n, 0, v))}' for s, n, v in ((50, 100, 50), (1000, 5000, 1000), (1000000, 40000, 1000000), (10, 40000, 10), (1500000, 40000, 1000000))],
    brute=b_suma,
    quiz=[
        dict(q='S = 8, șirul 4 4 4 4. Câte perechi?', o=['6', '4', '12', '2'], a=0,
             e='Oricare două dintre cei patru 4: 4 · 3 / 2 = 6. La citire se adună 0 + 1 + 2 + 3 = 6.'),
        dict(q='De ce se verifică y ≤ 1000000 înainte de f[y]?', o=['Pentru x mic și S mare, S − x poate depăși vectorul', 'Pentru că y poate fi zecimal', 'Ca să fie mai rapid', 'Nu e necesar'], a=0,
             e='Pentru S = 2 · 10⁶ și x = 5, y = 1999995, în afara vectorului f.'),
    ])


# 2 ------------------------------------------------------------------
def b_major(inp):
    return Counter(inp.split()).most_common(1)[0][0]


def major_test(n, hi):
    m = R.randint(1, hi)
    k = n // 2 + 1 + R.randint(0, n // 10)
    a = [m] * k + rl(n - k, 1, hi)
    R.shuffle(a)
    return nums(a)


eff(id='3168', title='Valoarea majoritară',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [1, 10⁹], separate prin câte un spațiu. Se știe că o valoare apare în șir de mai mult de jumătate din numărul de termeni. Se cere să se afișeze pe ecran această valoare.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie, iar valorile sunt prea mari pentru un vector de apariții.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Valoarea majoritară.',
    constraints=['cel mult 10⁶ termeni, din [1, 10⁹]', 'o valoare apare de mai mult de jumătate din ori'],
    explicatie='Pentru șirul 4 9 4 4 2 4 9 4 se afișează 4 (de 5 ori din 8).',
    hint='Ține un „candidat” și un contor. La fiecare termen: dacă contorul e 0, termenul devine candidat cu contorul 1; altfel, dacă termenul e egal cu candidatul, contorul crește, iar dacă e diferit, scade. Gândește-te la el ca la perechi de termeni diferiți care se anulează: valoarea majoritară nu poate fi anulată de toate celelalte, deci rămâne candidat la final.',
    motiv='Nici sortarea, nici frecvențele nu încap în limite; trebuie găsită ideea „anulării în perechi”, cu doar două variabile.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    int x, cand = 0, cnt = 0;
    while (cin >> x) {
        if (cnt == 0) {
            cand = x;
            cnt = 1;
        } else if (x == cand) cnt++;
        else cnt--;
    }
    cout << cand;
    return 0;
}
''',
    tests=['4 9 4 4 2 4 9 4', '7', '1 2 1', '2 1 1', '5 5 5 5', '1 2 3 9 9 9 9', '9 9 9 9 1 2 3', '1000000000 1 1000000000'] +
          [major_test(n, v) for n, v in ((11, 5), (100, 1000), (1001, 1000000000), (40000, 1000000000), (40001, 3))],
    brute=b_major,
    quiz=[
        dict(q='Pentru șirul 2 2 3 3 3, care este candidatul final?', o=['3', '2', '0', 'Nu se poate ști'], a=0,
             e='Contorul: 1, 2, 1, 0, apoi 3 devine candidat cu contorul 1. Candidatul final este 3.'),
        dict(q='Funcționează metoda dacă nu există sigur o valoare majoritară?', o=['Nu: candidatul final ar trebui verificat cu o a doua parcurgere', 'Da, mereu', 'Da, dacă n e impar', 'Nu funcționează niciodată'], a=0,
             e='Pentru 1 2 3 candidatul final e 3, deși nu e majoritar. Aici enunțul garantează existența, deci nu e nevoie de verificare.'),
    ])


# 3 ------------------------------------------------------------------
def b_secv(inp):
    t = list(map(int, inp.split()))
    S, a = t[0], t[1:]
    seen, p, tot = Counter({0: 1}), 0, 0
    for x in a:
        p += x
        tot += seen[p - S]
        seen[p] += 1
    return str(tot)


eff(id='3169', title='Secvențele cu suma dată',
    cerinta='Fișierul bac.txt conține pe prima linie un număr natural S din intervalul [1, 10⁹], iar pe a doua linie un șir de cel mult 10⁶ numere naturale nenule din intervalul [1, 10⁴], separate prin câte un spațiu. Se cere să se afișeze pe ecran numărul de secvențe ale șirului (termeni aflați pe poziții consecutive) a căror sumă este exact S.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='S, apoi termenii șirului.', output='Numărul de secvențe.',
    constraints=['1 ≤ S ≤ 10⁹', 'cel mult 10⁶ termeni, din [1, 10⁴]'],
    explicatie='Pentru S = 6 și șirul 1 2 3 3 1 2 6 se afișează 4: secvențele 1 2 3 (pozițiile 1–3), 3 3 (3–4), 3 1 2 (4–6) și 6 (poziția 7).',
    hint='Termenii sunt pozitivi, deci suma unei secvențe crește când o prelungești la dreapta și scade când o scurtezi la stânga. Folosește doi indici st și dr și suma curentă: adaugi a[dr]; cât timp suma depășește S, scoți a[st] și st crește; dacă suma e exact S, ai găsit o secvență. Fiecare indice doar crește. Ai nevoie de șir în memorie pentru a[st].',
    motiv='Tehnica celor doi indici, valabilă doar pentru termeni pozitivi, cu justificarea că niciun indice nu trebuie să revină.',
    code=r'''#include <iostream>
using namespace std;
int a[1000000];
int main() {
    int S, n = 0, st = 0;
    long long suma = 0, nr = 0;
    cin >> S;
    while (cin >> a[n]) n++;
    for (int dr = 0; dr < n; dr++) {
        suma = suma + a[dr];
        while (suma > S) {
            suma = suma - a[st];
            st++;
        }
        if (suma == S) nr++;
    }
    cout << nr;
    return 0;
}
''',
    tests=['6\n1 2 3 3 1 2 6', '5\n5', '5\n4', '3\n1 1 1 1 1', '1000000000\n10000 10000', '2\n1 1 1 1', '10\n1 2 3 4'] +
          [f'{s}\n{nums(rl(n, 1, v))}' for s, n, v in ((7, 100, 3), (50, 2000, 10), (1000, 40000, 30), (20000, 40000, 10000), (15, 40000, 5))],
    brute=b_secv,
    quiz=[
        dict(q='S = 4, șirul 1 3 1 3. Câte secvențe au suma 4?', o=['3', '2', '4', '1'], a=0,
             e='1 3, 3 1 și 1 3 (pozițiile 3–4).'),
        dict(q='De ce metoda nu ar merge dacă șirul ar conține și 0 sau numere negative?', o=['Suma n-ar mai crește sigur la prelungire, deci scoaterea de la stânga ar putea rata secvențe', 'Pentru că 0 nu se poate citi', 'Ar merge la fel', 'Pentru că S e pozitiv'], a=0,
             e='Cu termeni 0, de exemplu, mai multe secvențe cu același dr au aceeași sumă, iar bucla le-ar număra doar pe una.'),
    ])


# 4 ------------------------------------------------------------------
def b_alt(inp):
    a = list(map(int, inp.split()))
    best = 1
    for i in range(len(a)):
        j = i + 1
        while j < len(a) and a[j] != a[j - 1] and (j - i < 2 or a[j] == a[j - 2]):
            j += 1
        best = max(best, j - i)
        if len(a) > 3000 and i > 0:
            break
    if len(a) > 3000:  # the long tests: the same rule, kept as a running length
        best, L = 1, 1
        for k in range(1, len(a)):
            if a[k] != a[k - 1] and (L == 1 or a[k] == a[k - 2]):
                L += 1
            elif a[k] != a[k - 1]:
                L = 2
            else:
                L = 1
            best = max(best, L)
    return str(best)


eff(id='3170', title='Cea mai lungă secvență alternantă',
    cerinta='O secvență este alternantă dacă are forma x y x y x …, cu x ≠ y: termenii de pe pozițiile impare ale secvenței sunt egali între ei, cei de pe pozițiile pare sunt egali între ei, iar oricare doi termeni vecini sunt diferiți. Un singur termen formează și el o secvență alternantă. Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹]. Se cere să se afișeze pe ecran lungimea maximă a unei secvențe alternante a șirului (termeni aflați pe poziții consecutive).\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Lungimea maximă.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru șirul 5 3 5 3 3 7 3 7 3 2 se afișează 5: secvența 3 7 3 7 3.',
    hint='Ține ultimii doi termeni citiți (a, penultimul, și b, ultimul) și lungimea L a secvenței alternante care se termină cu b. Când vine x: dacă x = b, L devine 1; altfel, dacă L = 1 sau x = a, secvența continuă (L crește); altfel, o secvență nouă începe cu b, x (L = 2). Apoi a = b, b = x.',
    motiv='Starea minimă care trebuie ținută (ultimii doi termeni și lungimea curentă) și cele trei cazuri la sosirea unui termen nou, ușor de amestecat.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    long long a = -1, b, x;
    int L = 1, mx = 1;
    cin >> b;
    while (cin >> x) {
        if (x == b) L = 1;
        else if (L == 1 || x == a) L++;
        else L = 2;
        if (L > mx) mx = L;
        a = b;
        b = x;
    }
    cout << mx;
    return 0;
}
''',
    tests=['5 3 5 3 3 7 3 7 3 2', '4', '4 4 4', '1 2', '1 2 1 2 1 2', '1 2 3 4 5', '1 2 1 3 1 3 1', '0 1000000000 0 1000000000 7 7'] +
          [nums(rl(n, 0, v)) for n, v in ((20, 2), (200, 3), (2000, 2))] + [nums(R.choice([1, 2]) if R.random() < 0.9 else 3 for _ in range(40000)), nums(rl(40000, 0, 1))],
    brute=b_alt,
    quiz=[
        dict(q='Pentru șirul 1 2 1 1 2 1 2, ce se afișează?', o=['4', '3', '7', '5'], a=0,
             e='1 2 1 se oprește la 1 1; apoi 1 2 1 2 are lungimea 4.'),
        dict(q='Ultimii doi termeni sunt 4 și 9, iar L = 5. Vine 6. Cât devine L?', o=['2', '1', '6', '3'], a=0,
             e='6 ≠ 9, dar 6 ≠ 4, deci alternanța 4 9 4 9 … se rupe; începe una nouă cu 9 6.'),
    ])


# 5 ------------------------------------------------------------------
def b_kmic(inp):
    t = list(map(int, inp.split()))
    k, a = t[0], t[1:]
    return str(sorted(a)[k - 1])


def kmic_test(k, n, hi):
    return f'{k}\n{nums(rl(max(n, k), 0, hi))}'


eff(id='3171', title='Al k-lea cel mai mic termen',
    cerinta='Fișierul bac.txt conține pe prima linie un număr natural k din intervalul [1, 100], iar pe a doua linie un șir de cel puțin k și cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu. Se cere să se afișeze pe ecran al k-lea cel mai mic termen al șirului (dacă șirul ar fi sortat crescător, termenul de pe poziția k; valorile egale se numără separat).\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie.',
    input='k, apoi termenii șirului.', output='Al k-lea cel mai mic termen.',
    constraints=['1 ≤ k ≤ 100', 'între k și 10⁶ termeni, din [0, 10⁹]'],
    explicatie='Pentru k = 3 și șirul 9 4 7 4 1 8 se afișează 4: sortat, șirul este 1 4 4 7 8 9.',
    hint='Nu e nevoie de tot șirul sortat: păstrează doar cei mai mici k termeni de până acum, într-un vector ordonat crescător v[0..k−1]. Un termen nou x intră doar dacă e mai mic decât v[k − 1] (cel mai mare dintre ei) sau dacă încă nu ai k termeni; îl inserezi la locul lui, mutând spre dreapta termenii mai mari, iar cel mai mare iese. La final răspunsul este v[k − 1]. Sunt cel mult 100 de mutări pe termen.',
    motiv='Observația că doar k ≤ 100 termeni contează la orice moment și menținerea lor ordonată prin inserare, fără a păstra tot șirul.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    int k, x, v[101], m = 0;
    cin >> k;
    while (cin >> x) {
        if (m < k || x < v[k - 1]) {
            int i = (m < k) ? m : k - 1;
            while (i > 0 && v[i - 1] > x) {
                v[i] = v[i - 1];
                i--;
            }
            v[i] = x;
            if (m < k) m++;
        }
    }
    cout << v[k - 1];
    return 0;
}
''',
    tests=['3\n9 4 7 4 1 8', '1\n5', '1\n7 3 9', '2\n5 5 5', '3\n3 2 1', '100\n' + nums(range(100, 0, -1)), '4\n1000000000 0 1000000000 0 7'] +
          [kmic_test(k, n, v) for k, n, v in ((5, 20, 10), (10, 500, 1000000000), (50, 5000, 100), (100, 40000, 1000000000), (100, 40000, 50), (1, 40000, 1000000000))],
    brute=b_kmic,
    quiz=[
        dict(q='Pentru k = 2, după termenii 8 3 6, vectorul v este 3 6. Vine 1. Ce devine v?', o=['1 3', '1 6', '3 6', '1 3 6'], a=0,
             e='1 < 6, deci intră: 6 iese, 3 se mută la dreapta, 1 se pune primul.'),
        dict(q='De ce nu se păstrează tot șirul și nu se sortează?', o=['Ar cere 10⁶ termeni în memorie, iar enunțul cere memorie puțină', 'Sortarea nu dă răspunsul', 'Pentru că k e mic', 'Pentru că șirul e deja sortat'], a=0,
             e='Cu k ≤ 100, ajung 100 de valori; restul nu pot fi niciodată printre cele mai mici k.'),
    ])


# 6 ------------------------------------------------------------------
def b_inter(inp):
    t = list(map(int, inp.split()))
    n = t[0]
    ev = []
    for i in range(n):
        a, b = t[1 + 2 * i], t[2 + 2 * i]
        ev.append((a, 0))
        ev.append((b, 1))
    ev.sort()
    cur = best = 0
    for _, typ in ev:
        cur += 1 if typ == 0 else -1
        best = max(best, cur)
    return str(best)


def inter_test(n, hi, maxlen):
    out = []
    for _ in range(n):
        a = R.randint(1, hi)
        out.append(f'{a} {min(hi, a + R.randint(0, maxlen))}')
    return f'{n}\n' + '\n'.join(out)


eff(id='3172', title='Cea mai mare suprapunere de intervale',
    cerinta='Fișierul bac.txt conține pe prima linie un număr natural n (n ∈ [1, 10⁵]), apoi n linii, fiecare cu două numere naturale a și b (1 ≤ a ≤ b ≤ 10⁶), reprezentând un interval închis [a, b]. Se cere să se afișeze pe ecran numărul maxim de intervale care au un punct comun (cel mai mare număr de intervale care conțin același număr natural).\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='n, apoi cele n intervale.', output='Numărul maxim de intervale cu un punct comun.',
    constraints=['1 ≤ n ≤ 10⁵', '1 ≤ a ≤ b ≤ 10⁶'],
    explicatie='Pentru intervalele [1, 4], [2, 6], [5, 8], [4, 5] se afișează 3: punctul 4 se află în [1, 4], [2, 6] și [4, 5] (la fel punctul 5, în [2, 6], [5, 8], [4, 5]).',
    hint='Ține un vector d[1..10⁶ + 1]: pentru fiecare interval [a, b], d[a] crește cu 1 (de aici intervalul începe să acopere) și d[b + 1] scade cu 1 (de aici nu mai acoperă). Suma d[1] + d[2] + … + d[x] este exact numărul de intervale care conțin punctul x. Parcurge x crescător, păstrând această sumă, și reține maximul.',
    motiv='Vectorul de diferențe („început +1, după sfârșit −1”) și suma parțială care dă acoperirea fiecărui punct, cu atenție la b + 1 pentru intervale închise.',
    code=r'''#include <iostream>
using namespace std;
int d[1000002];
int main() {
    int n, a, b, s = 0, mx = 0;
    cin >> n;
    for (int i = 0; i < n; i++) {
        cin >> a >> b;
        d[a]++;
        d[b + 1]--;
    }
    for (int x = 1; x <= 1000000; x++) {
        s = s + d[x];
        if (s > mx) mx = s;
    }
    cout << mx;
    return 0;
}
''',
    tests=['4\n1 4\n2 6\n5 8\n4 5', '1\n5 5', '2\n1 2\n3 4', '2\n1 2\n2 3', '3\n1 1000000\n1 1000000\n1000000 1000000', '3\n1 1\n1 1\n1 1'] +
          [inter_test(n, h, l) for n, h, l in ((10, 20, 5), (100, 1000, 100), (5000, 1000000, 1000), (40000, 1000000, 500000), (40000, 100, 3), (30000, 1000000, 0))],
    brute=b_inter,
    quiz=[
        dict(q='Pentru intervalul [3, 7], ce se modifică în vectorul d?', o=['d[3] crește, d[8] scade', 'd[3] crește, d[7] scade', 'd[3..7] cresc toate', 'd[4] crește, d[7] scade'], a=0,
             e='Punctul 7 face parte din interval, deci scăderea vine abia la 8.'),
        dict(q='Au intervalele [1, 3] și [3, 5] un punct comun?', o=['Da, punctul 3', 'Nu', 'Doar dacă sunt deschise', 'Nu se poate ști'], a=0,
             e='Intervalele sunt închise, deci 3 aparține ambelor; d[4] scade abia după.'),
    ])


# 7 ------------------------------------------------------------------
def b_elim(inp):
    t = list(map(int, inp.split()))
    k, a = t[0], sorted(t[1:])
    best, j = 0, 0
    for i in range(len(a)):
        while a[i] - a[j] > k:
            j += 1
        best = max(best, i - j + 1)
    return str(len(a) - best)


eff(id='3173', title='Cele mai puține eliminări pentru o diferență mică',
    cerinta='Fișierul bac.txt conține pe prima linie un număr natural k din intervalul [0, 10⁶], iar pe a doua linie un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁶], separate prin câte un spațiu. Se cere să se afișeze pe ecran numărul minim de termeni care trebuie eliminați din șir astfel încât diferența dintre cel mai mare și cel mai mic dintre termenii rămași să fie cel mult k.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='k, apoi termenii șirului.', output='Numărul minim de termeni eliminați.',
    constraints=['0 ≤ k ≤ 10⁶', 'cel mult 10⁶ termeni, din [0, 10⁶]'],
    explicatie='Pentru k = 3 și șirul 10 1 4 2 7 5 3 9 se afișează 4: se pot păstra 1, 4, 2, 3 (diferența 4 − 1 = 3) sau 4, 2, 5, 3; cel mult se pot păstra 4 termeni, deci se elimină 8 − 4 = 4.',
    hint='Termenii păstrați au toate valorile într-un interval [v, v + k]. Deci trebuie găsit intervalul de valori de lungime k care conține cei mai mulți termeni. Numără aparițiile fiecărei valori în f[0..10⁶], calculează sumele parțiale sp[x] = f[0] + … + f[x], iar numărul de termeni din [v, v + k] este sp[min(v + k, 10⁶)] − sp[v − 1]. Răspunsul este n − maximul.',
    motiv='Reformularea „eliminări minime” ca „cel mai bogat interval de valori”, apoi frecvențe și sume parțiale pe domeniul valorilor.',
    code=r'''#include <iostream>
using namespace std;
int sp[1000001];
int main() {
    int k, x, n = 0, mx = 0;
    cin >> k;
    while (cin >> x) {
        sp[x]++;
        n++;
    }
    for (int v = 1; v <= 1000000; v++) sp[v] = sp[v] + sp[v - 1];
    for (int v = 0; v <= 1000000; v++) {
        int dr = v + k;
        if (dr > 1000000) dr = 1000000;
        int cate = sp[dr] - (v > 0 ? sp[v - 1] : 0);
        if (cate > mx) mx = cate;
    }
    cout << n - mx;
    return 0;
}
''',
    tests=['3\n10 1 4 2 7 5 3 9', '0\n5', '0\n5 5 6', '1000000\n0 1000000 5', '0\n1 2 3 4', '2\n1 1 4 4 4 9', '5\n1000000 999995 0 999999'] +
          [f'{k}\n{nums(rl(n, 0, v))}' for k, n, v in ((2, 30, 20), (10, 1000, 1000), (1000, 40000, 1000000), (0, 40000, 300), (500000, 30000, 1000000))],
    brute=b_elim,
    quiz=[
        dict(q='k = 2, șirul 1 2 3 6 7. Câți termeni se elimină, minim?', o=['2', '3', '1', '0'], a=0,
             e='Se pot păstra 1 2 3 (diferența 2); se elimină 6 și 7.'),
        dict(q='Ce dă sp[8] − sp[4]?', o=['Numărul de termeni cu valori între 5 și 8', 'Numărul de termeni între pozițiile 4 și 8', 'Numărul de termeni egali cu 8', 'Suma termenilor'], a=0,
             e='sp e calculat pe valori, nu pe poziții: sp[8] numără valorile ≤ 8, sp[4] pe cele ≤ 4.'),
    ])


# 8 ------------------------------------------------------------------
def b_query(inp):
    lines = inp.split('\n')
    n, q, k = map(int, lines[0].split())
    a = list(map(int, lines[1].split()))
    out = []
    for i in range(q):
        st, dr = map(int, lines[2 + i].split())
        out.append(str(sum(1 for x in a[st - 1:dr] if x % k == 0)))
    return '\n'.join(out)


def query_test(n, q, k, hi):
    a = rl(n, 0, hi)
    qs = []
    for _ in range(q):
        x, y = sorted([R.randint(1, n), R.randint(1, n)])
        qs.append(f'{x} {y}')
    return f'{n} {q} {k}\n{nums(a)}\n' + '\n'.join(qs)


eff(id='3174', title='Întrebări despre termenii divizibili cu k',
    cerinta='Fișierul bac.txt conține pe prima linie trei numere naturale n, q și k (n, q ∈ [1, 10⁵], k ∈ [1, 10⁹]), pe a doua linie un șir de n numere naturale din intervalul [0, 10⁹], iar pe fiecare dintre următoarele q linii câte două numere naturale st și dr (1 ≤ st ≤ dr ≤ n). Pentru fiecare pereche (st, dr), se cere să se afișeze pe ecran, pe câte o linie, câți dintre termenii aflați pe pozițiile st, st + 1, …, dr ale șirului sunt divizibili cu k (pozițiile se numerotează de la 1).\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare: parcurgerea fiecărei zone, pentru fiecare întrebare, este prea lentă.',
    input='n, q, k, apoi șirul, apoi cele q întrebări.', output='Câte un răspuns pe linie.',
    constraints=['1 ≤ n, q ≤ 10⁵', '1 ≤ k ≤ 10⁹', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru k = 3, șirul 6 4 9 3 5 12 și întrebările (1, 3), (2, 2), (3, 6) se afișează 2, 0, 3.',
    hint='Construiește, la citirea șirului, vectorul de sume parțiale c[i] = câți dintre primii i termeni sunt divizibili cu k (c[0] = 0, c[i] = c[i − 1] + 1 dacă al i-lea termen se împarte la k, altfel c[i − 1]). Răspunsul pentru (st, dr) este c[dr] − c[st − 1], calculat într-un singur pas.',
    motiv='Sumele parțiale aplicate unei proprietăți (divizibilitatea), răspunsul în O(1) la fiecare întrebare și indicele st − 1.',
    code=r'''#include <iostream>
using namespace std;
int c[100001];
int main() {
    int n, q, k, x, st, dr;
    cin >> n >> q >> k;
    for (int i = 1; i <= n; i++) {
        cin >> x;
        c[i] = c[i - 1] + (x % k == 0);
    }
    for (int i = 0; i < q; i++) {
        cin >> st >> dr;
        cout << c[dr] - c[st - 1] << "\n";
    }
    return 0;
}
''',
    tests=['6 3 3\n6 4 9 3 5 12\n1 3\n2 2\n3 6', '1 1 1\n7\n1 1', '3 2 5\n0 5 10\n1 3\n2 2', '4 1 1000000000\n1000000000 999999999 0 1\n1 4'] +
          [query_test(n, q, k, v) for n, q, k, v in ((10, 10, 2, 20), (100, 100, 7, 1000), (1000, 1000, 3, 1000000000), (20000, 20000, 11, 1000000000), (20000, 20000, 1, 5), (5000, 15000, 1000, 100000), (10, 30, 13, 26))],
    brute=b_query,
    quiz=[
        dict(q='c = 0, 1, 1, 2, 3, 3, 4 (pentru i = 0, …, 6). Câți termeni divizibili sunt între pozițiile 3 și 5?', o=['2', '3', '1', '4'], a=0,
             e='c[5] − c[2] = 3 − 1 = 2.'),
        dict(q='De ce răspunsul folosește c[st − 1], nu c[st]?', o=['Termenul de pe poziția st face parte din zonă și trebuie numărat', 'Ca să nu iasă din vector', 'Pentru că pozițiile încep de la 0', 'E indiferent'], a=0,
             e='c[dr] − c[st] ar număra doar pozițiile st + 1, …, dr.'),
    ])


# 9 ------------------------------------------------------------------
def b_masca(inp):
    c = Counter(frozenset(s) for s in inp.split())
    return str(sum(v * (v - 1) // 2 for v in c.values()))


eff(id='3175', title='Perechi cu aceleași cifre',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu. Se cere să se afișeze pe ecran numărul de perechi de termeni ai șirului, aflați pe poziții diferite, care sunt scriși cu exact aceleași cifre (fără a ține cont de ordinea cifrelor și de câte ori apare fiecare).\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Numărul de perechi.',
    constraints=['cel mult 10⁶ termeni, din [0, 10⁹]'],
    explicatie='Pentru șirul 112 21 1221 30 3003 7 se afișează 4: 112, 21 și 1221 sunt scrise cu cifrele {1, 2} (trei perechi), iar 30 și 3003 cu {0, 3} (o pereche).',
    hint='Mulțimea cifrelor unui număr se poate coda ca un număr între 0 și 1023: bitul c este 1 dacă cifra c apare (cod = cod | (1 << c)). Doi termeni au aceleași cifre exact când au același cod. Ține f[0..1023] = câți termeni cu fiecare cod au fost citiți și adaugă f[cod] la rezultat înainte de a-l crește. Atenție la 0, care are cifra 0.',
    motiv='Codificarea unei mulțimi de cifre într-un număr pe 10 biți, numărarea perechilor la citire și cazul termenului 0.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    long long f[1024] = {0}, nr = 0;
    int x;
    while (cin >> x) {
        int cod = 0;
        do {
            cod = cod | (1 << (x % 10));
            x = x / 10;
        } while (x > 0);
        nr = nr + f[cod];
        f[cod]++;
    }
    cout << nr;
    return 0;
}
''',
    tests=['112 21 1221 30 3003 7', '5', '0 0', '0 10', '10 100 1000 1', '123 321 213 132 312 231', '1000000000 10 1'] +
          [nums(rl(n, 0, v)) for n, v in ((50, 100), (1000, 1000), (40000, 1000000000), (40000, 300))] + [nums(R.choice([12, 21, 112, 2211, 3, 33, 333]) for _ in range(40000))],
    brute=b_masca,
    quiz=[
        dict(q='Ce cod are numărul 305?', o=['41 (biții 0, 3 și 5)', '305', '8', '35'], a=0,
             e='1 + 8 + 32 = 41: bitul 0 pentru cifra 0, bitul 3 pentru 3, bitul 5 pentru 5.'),
        dict(q='De ce se folosește do … while și nu while (x > 0)?', o=['Pentru x = 0, while n-ar executa nimic și codul ar rămâne 0, ca pentru niciun număr', 'Ca să fie mai rapid', 'Pentru numere negative', 'E indiferent'], a=0,
             e='Numărul 0 are cifra 0, deci codul lui trebuie să fie 1, nu 0.'),
    ])


# 10 -----------------------------------------------------------------
def b_castig(inp):
    a = list(map(int, inp.split()))
    best, mn = None, a[0]
    for x in a[1:]:
        d = x - mn
        best = d if best is None or d > best else best
        mn = min(mn, x)
    if len(a) <= 300:
        assert best == max(a[j] - a[i] for i in range(len(a)) for j in range(i + 1, len(a)))
    return str(best)


eff(id='3176', title='Cea mai mare creștere între două zile',
    cerinta='Fișierul bac.txt conține un șir de cel puțin 2 și cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu, reprezentând prețul unui produs în zile consecutive. Se cere să se afișeze pe ecran cea mai mare valoare a diferenței dintre prețul dintr-o zi și prețul dintr-o zi anterioară ei (diferența poate fi și negativă, dacă prețul doar scade).\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie.',
    input='Prețurile, până la sfârșitul datelor.', output='Cea mai mare diferență.',
    constraints=['între 2 și 10⁶ termeni, din [0, 10⁹]'],
    explicatie='Pentru șirul 7 1 5 3 6 4 se afișează 5 (cumpărat la 1, vândut la 6). Pentru 9 7 4 1 se afișează −2 (7 − 9): prețul doar scade, iar cea mai mică scădere este de 2.',
    hint='Pentru fiecare zi, cea mai bună zi anterioară este cea cu prețul minim de până atunci. Ține minimul prețurilor citite înainte și, la fiecare preț nou x, compară x − minim cu maximul de până acum; abia apoi actualizezi minimul. Răspunsul inițial nu poate fi 0 (poate fi negativ): pornește de la diferența primelor două zile.',
    motiv='Minimul prefixului ținut din mers, ordinea „întâi compar, apoi actualizez minimul” și răspunsul care poate fi negativ.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    long long x, mn, best;
    cin >> mn >> x;
    best = x - mn;
    if (x < mn) mn = x;
    while (cin >> x) {
        if (x - mn > best) best = x - mn;
        if (x < mn) mn = x;
    }
    cout << best;
    return 0;
}
''',
    tests=['7 1 5 3 6 4', '9 7 4 1', '5 5', '1 2', '2 1', '1000000000 0', '0 1000000000', '3 3 3 3', '5 1 9 2 8 0 7'] +
          [nums(rl(n, 0, v)) for n, v in ((20, 50, ), (300, 1000), (40000, 1000000000))] + [nums(range(40000, 0, -1)), nums(rl(2, 0, 10))],
    brute=b_castig,
    quiz=[
        dict(q='Pentru șirul 4 8 2 5, ce se afișează?', o=['4', '6', '3', '−6'], a=0,
             e='8 − 4 = 4; 5 − 2 = 3; 8 − 2 nu e permis, pentru că 2 vine după 8.'),
        dict(q='De ce minimul se actualizează după comparație?', o=['Ziua curentă nu poate fi și ziua de cumpărare, și cea de vânzare', 'Ca să fie mai rapid', 'Pentru că minimul e mereu primul', 'E indiferent'], a=0,
             e='Dacă ai actualiza întâi, x − mn ar putea fi x − x = 0, o diferență între aceeași zi.'),
    ])
