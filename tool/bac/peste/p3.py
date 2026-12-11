# Subiectul III.3: files and efficient algorithms one step above the papers, BAC material only
import random
from collections import Counter

R = random.Random(3137)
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
def b_cresc(inp):
    a = list(map(int, inp.split()))
    runs, L = [], 1
    for i in range(1, len(a)):
        if a[i] > a[i - 1]:
            L += 1
        else:
            runs.append(L)
            L = 1
    runs.append(L)
    mx = max(runs)
    return f'{mx} {runs.count(mx)}'


eff(id='3137', title='Cele mai lungi secvențe crescătoare',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu. Se cere să se afișeze pe ecran lungimea maximă a unei secvențe strict crescătoare a șirului (termeni aflați pe poziții consecutive) și numărul de secvențe strict crescătoare care au această lungime, separate printr-un spațiu. Se consideră doar secvențele care nu pot fi prelungite nici la stânga, nici la dreapta.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Lungimea maximă și numărul de secvențe cu această lungime.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru șirul 2 5 8 3 4 9 9 1 7 10 se afișează 3 3: secvențele 2 5 8, 3 4 9 și 1 7 10 au câte trei termeni.',
    hint='Ține termenul anterior și lungimea secvenței curente L. Dacă termenul nou e mai mare decât cel anterior, L crește; altfel secvența curentă s-a încheiat: o compari cu maximul (dacă e mai lungă, maximul devine L și contorul 1; dacă e egală, contorul crește) și L redevine 1. Nu uita să compari și ultima secvență, după terminarea citirii.',
    motiv='Un singur parcurs cu „termenul anterior”, un contor care se resetează când apare un maxim nou și secvența de la final, care se uită ușor.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    int x, ant, L = 1, mx = 0, nr = 0;
    cin >> ant;
    while (cin >> x) {
        if (x > ant) L++;
        else {
            if (L > mx) {
                mx = L;
                nr = 1;
            } else if (L == mx) nr++;
            L = 1;
        }
        ant = x;
    }
    if (L > mx) {
        mx = L;
        nr = 1;
    } else if (L == mx) nr++;
    cout << mx << " " << nr;
    return 0;
}
''',
    tests=['2 5 8 3 4 9 9 1 7 10', '5', '1 2 3 4 5', '5 4 3 2 1', '7 7 7', '1 2 1 2 1 2', '0 1000000000 0 1000000000 1', '3 1 2 3 0 1 2 3 4'] +
          [nums(rl(n, 0, v)) for n, v in ((50, 5), (1000, 3), (5000, 1000000000), (30000, 10), (40000, 1000000000))],
    brute=b_cresc,
    quiz=[
        dict(q='Pentru șirul 1 2 3 2 3 4 0, ce se afișează?', o=['3 2', '3 1', '6 1', '2 3'], a=0,
             e='Secvențele maximale sunt 1 2 3, 2 3 4 și 0: două de lungime 3.'),
        dict(q='Ce se întâmplă cu contorul când apare o secvență mai lungă decât maximul de până atunci?', o=['Devine 1', 'Crește cu 1', 'Rămâne la fel', 'Devine 0'], a=0,
             e='Secvențele numărate înainte erau de lungimea veche, care nu mai e maximă; noua lungime are deocamdată o singură secvență.'),
    ])


# 2 ------------------------------------------------------------------
def b_perechi(inp):
    c = Counter((s[0], s[-1]) for s in inp.split())
    return str(sum(v * (v - 1) // 2 for v in c.values()))


eff(id='3138', title='Perechi cu aceeași primă și ultimă cifră',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [1, 10⁹], separate prin câte un spațiu. Se cere să se afișeze pe ecran numărul de perechi de termeni ai șirului, aflați pe poziții diferite, care au aceeași primă cifră și aceeași ultimă cifră.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Numărul de perechi.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [1, 10⁹]'],
    explicatie='Pentru șirul 12 132 52 1002 7 77 152 se afișează 7: 12, 132, 1002 și 152 încep toate cu 1 și se termină cu 2, deci formează 4 · 3 / 2 = 6 perechi, iar 7 și 77 încă una. 52 nu are pereche: e singurul care începe cu 5.',
    hint='Un termen contează doar prin perechea (prima cifră, ultima cifră). Ține un tablou f[10][10]: f[p][u] = câți termeni citiți până acum au prima cifră p și ultima u. La citirea unui termen, adaugă f[p][u] la rezultat (formează câte o pereche cu fiecare termen de același tip citit înainte), apoi crește f[p][u]. Rezultatul poate ajunge la 5 · 10¹¹: long long.',
    motiv='Comprimarea fiecărui termen într-una din cele 90 de clase, numărarea perechilor la citire (fără două bucle) și depășirea lui int.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    long long f[10][10] = {{0}}, nr = 0;
    int x;
    while (cin >> x) {
        int u = x % 10;
        while (x >= 10) x = x / 10;
        nr = nr + f[x][u];
        f[x][u]++;
    }
    cout << nr;
    return 0;
}
''',
    tests=['12 132 52 1002 7 77 152', '5', '1 1', '10 20 30', '11 11 11 11', '1000000000 1000000000 10', '19 91 191 919'] +
          [nums(rl(n, 1, v)) for n, v in ((100, 99), (1000, 1000), (20000, 1000000000), (40000, 50), (40000, 1000000000))] + [nums([R.choice([7, 77, 707]) for _ in range(40000)])],
    brute=b_perechi,
    quiz=[
        dict(q='Pentru șirul 3 33 303 3003, câte perechi se numără?', o=['6', '4', '3', '12'], a=0,
             e='Toți patru încep și se termină cu 3, deci orice două formează o pereche: 4 · 3 / 2 = 6.'),
        dict(q='De ce nr se mărește cu f[p][u] înainte de f[p][u]++?', o=['Termenul formează câte o pereche cu fiecare termen de același tip citit înainte', 'Ca fiecare pereche să fie numărată de două ori', 'Pentru că așa se calculează media', 'Ordinea nu contează'], a=0,
             e='Dacă ai crește întâi f[p][u], termenul ar face pereche și cu el însuși.'),
    ])


# 3 ------------------------------------------------------------------
def b_comune(inp):
    t = list(map(int, inp.split()))
    n, m = t[0], t[1]
    a, b = set(t[2:2 + n]), set(t[2 + n:2 + n + m])
    c = sorted(a & b)
    return nums(c) if c else 'nu exista'


def sorted_list(n, lo, hi, dup):
    a = sorted(rl(n, lo, hi))
    return a if dup else sorted(set(a))


def comune_test(n, m, hi):
    a, b = sorted_list(n, 0, hi, True), sorted_list(m, 0, hi, True)
    return f'{len(a)} {len(b)}\n{nums(a)}\n{nums(b)}'


eff(id='3139', title='Valorile comune a două șiruri ordonate',
    cerinta='Fișierul bac.txt conține pe prima linie două numere naturale n și m (n, m ∈ [1, 10⁶]), pe a doua linie un șir de n numere naturale din intervalul [0, 10⁹], ordonat crescător, iar pe a treia linie un șir de m numere naturale din același interval, ordonat crescător. Valorile se pot repeta în fiecare șir. Se cere să se afișeze pe ecran, în ordine strict crescătoare, separate prin câte un spațiu, valorile care apar în ambele șiruri, fiecare o singură dată. Dacă nu există nicio astfel de valoare, se afișează mesajul nu exista.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='n și m, apoi cele două șiruri.', output='Valorile comune sau mesajul nu exista.',
    constraints=['1 ≤ n, m ≤ 10⁶', 'valorile sunt din [0, 10⁹]', 'fiecare șir este ordonat crescător'],
    explicatie='Pentru șirurile 1 3 3 5 8 8 10 și 3 3 4 8 9 10 10 se afișează 3 8 10.',
    hint='Păstrează primul șir într-un tablou. Al doilea îl citești termen cu termen, cu un indice i în primul șir: cât timp a[i] < y, i crește. Dacă a[i] == y și y e diferit de ultima valoare afișată, îl afișezi. Fiecare indice doar crește, deci ambele șiruri se parcurg o singură dată (ca la interclasare).',
    motiv='Ideea de interclasare aplicată la intersecție, doi indici care doar cresc și eliminarea valorilor repetate.',
    code=r'''#include <iostream>
using namespace std;
int a[1000000];
int main() {
    int n, m, y, i = 0, ultim = -1, gasit = 0;
    cin >> n >> m;
    for (int k = 0; k < n; k++) cin >> a[k];
    for (int k = 0; k < m; k++) {
        cin >> y;
        while (i < n && a[i] < y) i++;
        if (i < n && a[i] == y && y != ultim) {
            cout << y << " ";
            ultim = y;
            gasit = 1;
        }
    }
    if (gasit == 0) cout << "nu exista";
    return 0;
}
''',
    tests=['7 7\n1 3 3 5 8 8 10\n3 3 4 8 9 10 10', '1 1\n5\n5', '1 1\n5\n6', '3 3\n1 2 3\n4 5 6', '4 2\n0 0 0 0\n0 0', '3 5\n10 20 30\n1 2 3 4 30', '5 1\n1 2 3 4 1000000000\n1000000000'] +
          [comune_test(n, m, v) for n, m, v in ((20, 30, 30), (500, 300, 1000), (10000, 20000, 50000), (20000, 20000, 1000000000), (30000, 10000, 60000))],
    brute=b_comune,
    quiz=[
        dict(q='Pentru șirurile 2 2 7 și 2 7 7 9, ce se afișează?', o=['2 7', '2 2 7 7', '2 7 9', 'nu exista'], a=0,
             e='Valorile comune sunt 2 și 7; fiecare se afișează o singură dată.'),
        dict(q='De ce indicele i din primul șir nu trebuie să revină niciodată înapoi?', o=['Termenii celui de-al doilea șir vin în ordine crescătoare, deci cei săriți nu mai pot fi egali cu ceva', 'Ca să nu iasă din tablou', 'Pentru că primul șir e mai scurt', 'Uneori trebuie să revină'], a=0,
             e='Dacă a[i] < y, atunci a[i] e mai mic și decât toți termenii care urmează după y.'),
    ])


# 4 ------------------------------------------------------------------
def b_dublu(inp):
    s = set(map(int, inp.split()))
    c = [x for x in s if 2 * x in s]
    return str(max(c)) if c else 'nu exista'


eff(id='3140', title='Valoarea și dublul ei',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [1, 10⁶], separate prin câte un spațiu. Se cere să se afișeze pe ecran cea mai mare valoare x din șir pentru care și 2x apare în șir. Dacă nu există o astfel de valoare, se afișează mesajul nu exista.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Valoarea x sau mesajul nu exista.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [1, 10⁶]'],
    explicatie='Pentru șirul 3 14 6 9 12 18 5 7 se afișează 9: 9 și 18 apar amândouă. Și 3 (cu 6), 6 (cu 12) și 7 (cu 14) au dublul în șir, dar 9 este cel mai mare.',
    hint='Valorile sunt cel mult 10⁶, deci poți marca într-un vector apare[1..10⁶] ce valori au fost citite. Apoi parcurgi x de la 500000 în jos (2x trebuie să fie ≤ 10⁶) și te oprești la primul x cu apare[x] și apare[2x].',
    motiv='Vectorul caracteristic peste domeniul valorilor, limita 10⁶ / 2 a căutării și parcurgerea descrescătoare, ca primul găsit să fie răspunsul.',
    code=r'''#include <iostream>
using namespace std;
bool apare[1000001];
int main() {
    int x;
    while (cin >> x) apare[x] = 1;
    for (x = 500000; x >= 1; x--)
        if (apare[x] && apare[2 * x]) {
            cout << x;
            return 0;
        }
    cout << "nu exista";
    return 0;
}
''',
    tests=['3 14 6 9 12 18 5 7', '1', '1 2', '2 1', '3 5 7 9', '500000 1000000', '1000000 999999 499999', '4 4 8 8 2'] +
          [nums(rl(n, 1, v)) for n, v in ((20, 100), (1000, 1000000), (40000, 1000000), (40000, 300))] + [nums(R.choice([1, 3, 5, 7]) * 2 * R.randint(1, 100) + 1 for _ in range(30000))],
    brute=b_dublu,
    quiz=[
        dict(q='Pentru șirul 4 8 16 3, ce se afișează?', o=['8', '4', '16', '3'], a=0,
             e='4 are dublul 8 și 8 are dublul 16 în șir; cel mai mare dintre ele este 8.'),
        dict(q='De ce căutarea pornește de la 500000?', o=['Pentru x > 500000, 2x depășește 10⁶ și nu poate apărea în șir', 'Pentru că e mijlocul șirului', 'Ca să fie mai rapid de citit', 'Pentru că 500000 apare mereu'], a=0,
             e='Termenii sunt cel mult 10⁶, deci 2x ≤ 10⁶ înseamnă x ≤ 500000. Pornind de sus, primul x găsit e cel mai mare.'),
    ])


# 5 ------------------------------------------------------------------
def b_trei(inp):
    a = list(map(int, inp.split()))
    first, s, best = {0: -1}, 0, 0
    for i, x in enumerate(a):
        s = (s + x) % 3
        if s in first:
            best = max(best, i - first[s])
        else:
            first[s] = i
    if len(a) <= 300:
        slow = max([j - i for i in range(len(a)) for j in range(i + 1, len(a) + 1) if sum(a[i:j]) % 3 == 0] + [0])
        assert slow == best
    return str(best)


eff(id='3141', title='Cea mai lungă secvență cu suma divizibilă cu 3',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [1, 10⁹], separate prin câte un spațiu. Se cere să se afișeze pe ecran lungimea maximă a unei secvențe (termeni aflați pe poziții consecutive) a cărei sumă este divizibilă cu 3. Dacă nu există nicio astfel de secvență, se afișează 0.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Lungimea maximă.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [1, 10⁹]'],
    explicatie='Pentru șirul 4 2 7 5 1 se afișează 4: secvența 2 7 5 1 are suma 15. Sumele parțiale dau resturile la împărțirea la 3: 1, 0, 1, 0, 1, iar suma de la poziția 2 la 5 este suma parțială 5 minus suma parțială 1, care au același rest.',
    hint='Fie S(k) suma primilor k termeni (S(0) = 0). Secvența de la poziția i + 1 la j are suma S(j) − S(i), divizibilă cu 3 exact când S(i) și S(j) au același rest. Pentru fiecare rest r ∈ {0, 1, 2} reține prima poziție k la care S(k) % 3 == r (pentru restul 0, poziția 0). La fiecare termen nou, lungimea candidată este poziția curentă minus prima poziție a restului curent.',
    motiv='Trebuie văzut că o secvență cu sumă divizibilă cu 3 corespunde la două sume parțiale cu același rest, apoi reținute doar trei „prime poziții”, fără a păstra șirul.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    int prima[3] = {0, -1, -1}, r = 0, k = 0, mx = 0;
    long long x;
    while (cin >> x) {
        k++;
        r = (r + x % 3) % 3;
        if (prima[r] == -1) prima[r] = k;
        else if (k - prima[r] > mx) mx = k - prima[r];
    }
    cout << mx;
    return 0;
}
''',
    tests=['4 2 7 5 1', '3', '1', '1 1', '1 1 1', '2 2 2 2', '1 2', '5 5 5 1', '1000000000 1000000000 1000000000'] +
          [nums(rl(n, 1, v)) for n, v in ((10, 10), (200, 100), (300, 1000000000), (5000, 7), (40000, 1000000000))] + [nums(R.choice([1, 4, 7]) for _ in range(40000))],
    brute=b_trei,
    quiz=[
        dict(q='Sumele parțiale ale unui șir dau resturile 2, 0, 2, 1, 2 (după 1, 2, …, 5 termeni). Care e lungimea maximă cerută?', o=['4', '2', '5', '3'], a=0,
             e='Restul 2 apare prima dată la poziția 1 și ultima dată la 5: 5 − 1 = 4. Restul 0 (poziția 0 și 2) dă doar 2.'),
        dict(q='De ce prima[0] = 0 de la început?', o=['Suma vidă S(0) = 0 are restul 0, ca să fie numărate și secvențele care încep cu primul termen', 'Ca să nu fie −1', 'Pentru că primul termen e 0', 'Nu e necesar'], a=0,
             e='O secvență de la poziția 1 la j are suma S(j) − S(0), deci restul 0 trebuie să aibă „prima poziție” 0.'),
    ])


# 6 ------------------------------------------------------------------
def b_oglinda(inp):
    s = set(map(int, inp.split()))
    out = [x for x in range(99, 9, -1) if x not in s and x % 10 != 0 and (x % 10) * 10 + x // 10 in s]
    return nums(out) if out else 'nu exista'


eff(id='3142', title='Numerele lipsă cu oglinditul prezent',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale de exact două cifre, separate prin câte un spațiu. Se cere să se afișeze pe ecran, în ordine strict descrescătoare, separate prin câte un spațiu, numerele naturale de exact două cifre care nu apar în șir, dar al căror oglindit este un număr de două cifre care apare în șir. Dacă nu există niciun astfel de număr, se afișează mesajul nu exista.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Numerele cerute sau mesajul nu exista.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii au exact două cifre'],
    explicatie='Pentru șirul 12 30 45 54 21 76 se afișează 67: 67 nu apare, iar oglinditul lui, 76, apare. 3 (oglinditul lui 30) nu are două cifre, iar 21, 12, 54 și 45 apar toate.',
    hint='Marchează într-un vector ap[10..99] numerele citite. Apoi parcurge x de la 99 la 10: oglinditul lui x este (x % 10) · 10 + x / 10 și are două cifre doar dacă x nu se termină cu 0. Afișezi x dacă nu apare, dar oglinditul lui are două cifre și apare.',
    motiv='Vectorul de apariții pe un domeniu mic, condiția ca oglinditul să aibă două cifre (x nu se termină cu 0) și ordinea descrescătoare a afișării.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    int ap[100] = {0}, x, gasit = 0;
    while (cin >> x) ap[x] = 1;
    for (x = 99; x >= 10; x--)
        if (ap[x] == 0 && x % 10 != 0) {
            int o = (x % 10) * 10 + x / 10;
            if (ap[o] == 1) {
                cout << x << " ";
                gasit = 1;
            }
        }
    if (gasit == 0) cout << "nu exista";
    return 0;
}
''',
    tests=['12 30 45 54 21 76', '10', '11', '12', '21 12', '90 80 70', '19 29 39 49 59 69 79 89 99', nums(range(10, 100))] +
          [nums(rl(n, 10, 99)) for n in (5, 20, 60, 40000)] + [nums(R.choice([10, 20, 31, 42, 53, 64, 75, 86, 97]) for _ in range(30000))],
    brute=b_oglinda,
    quiz=[
        dict(q='Pentru șirul 13 31 40 59, ce se afișează?', o=['95', '95 4', '04 95', 'nu exista'], a=0,
             e='13 și 31 apar amândouă; oglinditul lui 40 este 4, care nu are două cifre; 95 lipsește și oglinditul lui, 59, apare.'),
        dict(q='De ce se sar numerele x care se termină cu 0?', o=['Oglinditul lor are o singură cifră', 'Pentru că nu apar în șir', 'Pentru că sunt pare', 'Nu se sar'], a=0,
             e='Oglinditul lui 50 este 05 = 5, care nu este un număr de două cifre.'),
    ])


# 7 ------------------------------------------------------------------
def b_fereastra(inp):
    t = list(map(int, inp.split()))
    n, k, a = t[0], t[1], t[2:]
    s = [sum(a[i:i + k]) for i in range(n - k + 1)] if n <= 300 else None
    if s is None:
        s, cur = [], sum(a[:k])
        s.append(cur)
        for i in range(k, n):
            cur += a[i] - a[i - k]
            s.append(cur)
    mx = max(s)
    return f'{mx} {s.count(mx)}'


def fer_test(n, k, hi):
    return f'{n} {k}\n' + nums(rl(n, 0, hi))


eff(id='3143', title='Suma maximă a k termeni consecutivi',
    cerinta='Fișierul bac.txt conține pe prima linie două numere naturale n și k (1 ≤ k ≤ n ≤ 10⁶), iar pe a doua linie un șir de n numere naturale din intervalul [0, 10⁹]. Se cere să se afișeze pe ecran suma maximă a k termeni aflați pe poziții consecutive în șir și numărul de secvențe de k termeni consecutivi care au această sumă, separate printr-un spațiu.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare: recalcularea fiecărei sume de la zero este prea lentă.',
    input='n și k, apoi cei n termeni.', output='Suma maximă și numărul de secvențe care o ating.',
    constraints=['1 ≤ k ≤ n ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru n = 7, k = 3 și șirul 4 1 5 2 3 5 2 se afișează 10 4: sumele celor cinci secvențe de câte trei termeni sunt 4 + 1 + 5 = 10, 1 + 5 + 2 = 8, 5 + 2 + 3 = 10, 2 + 3 + 5 = 10 și 3 + 5 + 2 = 10, deci maximul 10 se obține de 4 ori.',
    hint='Calculează suma primilor k termeni. Apoi, la fiecare termen nou a[i], suma următoarei secvențe este suma precedentă + a[i] − a[i − k]: un singur pas, nu k. Pentru a[i − k] ai nevoie de șir în memorie (sau de ultimii k termeni). Suma poate ajunge la 10¹⁵: long long.',
    motiv='„Fereastra glisantă”: actualizarea sumei în O(1), păstrarea termenilor ca să știi ce iese din fereastră, contorul de maxime și depășirea lui int.',
    code=r'''#include <iostream>
using namespace std;
int a[1000000];
int main() {
    int n, k;
    cin >> n >> k;
    for (int i = 0; i < n; i++) cin >> a[i];
    long long s = 0;
    for (int i = 0; i < k; i++) s = s + a[i];
    long long mx = s;
    int nr = 1;
    for (int i = k; i < n; i++) {
        s = s + a[i] - a[i - k];
        if (s > mx) {
            mx = s;
            nr = 1;
        } else if (s == mx) nr++;
    }
    cout << mx << " " << nr;
    return 0;
}
''',
    tests=['7 3\n4 1 5 2 3 5 2', '1 1\n5', '5 5\n1 2 3 4 5', '5 1\n3 9 9 2 9', '4 2\n0 0 0 0', '3 2\n1000000000 1000000000 1000000000'] +
          [fer_test(n, k, v) for n, k, v in ((10, 3, 5), (100, 7, 3), (300, 50, 1000000000), (1000, 1, 10), (40000, 1000, 1000000000), (40000, 20000, 2), (30000, 37, 5))],
    brute=b_fereastra,
    quiz=[
        dict(q='Suma termenilor de pe pozițiile 3, 4, 5 este 20, iar a[3] = 7 și a[6] = 2. Care este suma termenilor de pe pozițiile 4, 5, 6?', o=['15', '29', '25', '20'], a=0,
             e='Iese a[3] și intră a[6]: 20 − 7 + 2 = 15.'),
        dict(q='De ce suma trebuie ținută în long long?', o=['k termeni de până la 10⁹ pot da până la 10¹⁵', 'Pentru că n e mare', 'Pentru că termenii sunt negativi', 'Nu e necesar'], a=0,
             e='Pentru k = 10⁶ termeni egali cu 10⁹, suma este 10¹⁵, mult peste limita lui int.'),
    ])


# 8 ------------------------------------------------------------------
def b_mex(inp):
    s = set(map(int, inp.split()))
    x = 0
    while x in s:
        x += 1
    return str(x)


eff(id='3144', title='Cel mai mic număr care lipsește',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu. Se cere să se afișeze pe ecran cel mai mic număr natural care nu apare în șir.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: valorile sunt prea mari pentru un vector de apariții de 10⁹ elemente.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Cel mai mic număr natural care nu apare.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru șirul 5 0 1000000 3 1 2 se afișează 4: 0, 1, 2, 3 apar, iar 4 nu.',
    hint='Dacă șirul are n termeni, numerele 0, 1, …, n nu pot apărea toate (sunt n + 1 numere), deci răspunsul este cel mult n. De aceea contează doar termenii mai mici sau egali cu 10⁶: îi marchezi într-un vector ap[0..10⁶], iar pe cei mai mari îi ignori. Răspunsul este primul x cu ap[x] == 0.',
    motiv='Observația că răspunsul nu depășește numărul de termeni, care reduce domeniul valorilor de la 10⁹ la 10⁶.',
    code=r'''#include <iostream>
using namespace std;
bool ap[1000002];
int main() {
    int x;
    while (cin >> x)
        if (x <= 1000000) ap[x] = 1;
    x = 0;
    while (ap[x] == 1) x++;
    cout << x;
    return 0;
}
''',
    tests=['5 0 1000000 3 1 2', '0', '1', '1000000000', '0 1 2 3 4', '0 0 0 1 1', '2 1 0 4'] +
          [nums(R.sample(range(n + 1), n)) for n in (10, 1000, 40000)] + [nums(rl(n, 0, v)) for n, v in ((50, 60), (30000, 1000000000), (40000, 50000))] +
          [nums(list(range(40000)) + [1000000000] * 10)],
    brute=b_mex,
    quiz=[
        dict(q='Un șir are 5 termeni. Care e cea mai mare valoare posibilă a răspunsului?', o=['5', '4', '10⁹', '6'], a=0,
             e='Dacă termenii sunt exact 0, 1, 2, 3, 4, răspunsul este 5; altfel lipsește un număr mai mic.'),
        dict(q='De ce termenii mai mari de 10⁶ pot fi ignorați?', o=['Răspunsul este cel mult numărul de termeni, deci cel mult 10⁶', 'Pentru că nu încap în int', 'Pentru că sunt rari', 'Nu pot fi ignorați'], a=0,
             e='Cu n ≤ 10⁶ termeni, unul dintre numerele 0, 1, …, 10⁶ lipsește sigur, iar acolo e răspunsul.'),
    ])


# 9 ------------------------------------------------------------------
def b_dif(inp):
    t = list(map(int, inp.split()))
    n, k, a = t[0], t[1], t[2:]
    s = set(a)
    return str(sum(1 for x in a if x + k in s))


def dif_test(n, k, hi):
    a = sorted(R.sample(range(hi), n))
    return f'{n} {k}\n{nums(a)}'


eff(id='3145', title='Perechi cu diferența k',
    cerinta='Fișierul bac.txt conține pe prima linie două numere naturale n și k (n ∈ [1, 10⁶], k ∈ [1, 10⁹]), iar pe a doua linie un șir de n numere naturale din intervalul [0, 10⁹], ordonat strict crescător. Se cere să se afișeze pe ecran numărul de perechi de termeni ai șirului a căror diferență este exact k.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare: verificarea tuturor perechilor este prea lentă.',
    input='n și k, apoi cei n termeni.', output='Numărul de perechi.',
    constraints=['1 ≤ n ≤ 10⁶', '1 ≤ k ≤ 10⁹', 'termenii sunt din [0, 10⁹], în ordine strict crescătoare'],
    explicatie='Pentru n = 7, k = 3 și șirul 1 2 4 5 7 8 10 se afișează 5: perechile (1, 4), (2, 5), (4, 7), (5, 8), (7, 10).',
    hint='Folosește doi indici, i și j, care pornesc de la începutul șirului. Dacă a[j] − a[i] < k, crește j; dacă e mai mare, crește i; dacă e egal, ai găsit o pereche și crești amândoi indicii. Fiecare indice doar crește, deci sunt cel mult 2n pași.',
    motiv='Tehnica celor doi indici pe un șir ordonat: trebuie justificat de ce niciun indice nu trebuie să revină înapoi.',
    code=r'''#include <iostream>
using namespace std;
int a[1000000];
int main() {
    int n, k, nr = 0;
    cin >> n >> k;
    for (int i = 0; i < n; i++) cin >> a[i];
    int i = 0, j = 0;
    while (j < n) {
        if (a[j] - a[i] < k) j++;
        else if (a[j] - a[i] > k) i++;
        else {
            nr++;
            i++;
            j++;
        }
    }
    cout << nr;
    return 0;
}
''',
    tests=['7 3\n1 2 4 5 7 8 10', '1 1\n5', '2 1\n5 6', '2 2\n5 6', '5 1\n1 2 3 4 5', '4 1000000000\n0 1 2 1000000000', '6 4\n0 4 8 12 16 20'] +
          [dif_test(n, k, v) for n, k, v in ((10, 2, 30), (500, 5, 2000), (1000, 1, 1100), (30000, 7, 120000), (40000, 1000, 1000000000), (40000, 3, 45000))],
    brute=b_dif,
    quiz=[
        dict(q='Pentru k = 2 și șirul 1 3 5 6 8, câte perechi există?', o=['3', '2', '4', '1'], a=0,
             e='(1, 3), (3, 5), (6, 8).'),
        dict(q='Dacă a[j] − a[i] > k, de ce crește i și nu j?', o=['Pentru a micșora diferența: i crescut dă un a[i] mai mare', 'Pentru că j a ajuns la final', 'Ca să mărească diferența', 'E indiferent'], a=0,
             e='Creșterea lui j ar mări și mai mult diferența; doar mutarea lui i o poate micșora.'),
    ])


# 10 -----------------------------------------------------------------
def b_singur(inp):
    c = Counter(inp.split())
    return next(k for k, v in c.items() if v == 1)


def singur_test(n, hi):
    vals = R.sample(range(1, hi + 1), n + 1)
    a = vals[:n] * 2 + [vals[n]]
    R.shuffle(a)
    return nums(a)


eff(id='3146', title='Valoarea fără pereche',
    cerinta='Fișierul bac.txt conține un șir de cel mult 10⁶ numere naturale din intervalul [1, 10⁹], separate prin câte un spațiu. Fiecare valoare din șir apare de exact două ori, cu excepția uneia singure, care apare o singură dată. Se cere să se afișeze pe ecran această valoare.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie, iar valorile sunt prea mari pentru un vector de apariții.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Valoarea care apare o singură dată.',
    constraints=['numărul de termeni este impar, cel mult 10⁶', 'termenii sunt din [1, 10⁹]'],
    explicatie='Pentru șirul 7 3 1000 7 5 1000 3 se afișează 5.',
    hint='Operatorul ^ (sau exclusiv pe biți) are proprietățile x ^ x = 0 și x ^ 0 = x și nu depinde de ordine. Dacă faci ^ între toți termenii, perechile de valori egale se anulează, iar rezultatul este valoarea fără pereche. O singură variabilă, un singur parcurs.',
    motiv='Nici sortarea, nici vectorul de apariții nu se potrivesc limitelor; soluția vine din proprietățile operatorului ^, care e în programa de C++, dar rar folosit.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    int x, r = 0;
    while (cin >> x) r = r ^ x;
    cout << r;
    return 0;
}
''',
    tests=['7 3 1000 7 5 1000 3', '42', '1 1 2', '2 1 1', '1000000000 5 1000000000', '6 7 6 8 7'] +
          [singur_test(n, v) for n, v in ((5, 20), (50, 1000), (1000, 1000000000), (20000, 1000000000), (20000, 1000000))],
    brute=b_singur,
    quiz=[
        dict(q='Cât face 6 ^ 3 ^ 6?', o=['3', '6', '0', '15'], a=0,
             e='6 ^ 6 = 0, iar 0 ^ 3 = 3; ordinea nu contează.'),
        dict(q='De ce nu merge un vector de apariții?', o=['Valorile ajung la 10⁹, prea multe pentru memorie', 'Pentru că valorile se repetă', 'Pentru că șirul e prea scurt', 'Merge'], a=0,
             e='Un vector cu 10⁹ elemente ar ocupa cel puțin 1 GB.'),
    ])
