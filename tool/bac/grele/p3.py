# Subiectul III.3: files and efficient algorithms, harder than the papers
import random
from collections import Counter

R = random.Random(1918)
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
def b_doua(inp):
    a = list(map(int, inp.split()))
    best, st, f = 0, 0, Counter()
    for dr, x in enumerate(a):
        f[x] += 1
        while len(f) > 2:
            f[a[st]] -= 1
            if f[a[st]] == 0:
                del f[a[st]]
            st += 1
        best = max(best, dr - st + 1)
    if len(a) <= 300:  # and the slow way
        slow = max(j - i + 1 for i in range(len(a)) for j in range(i, len(a)) if len(set(a[i:j + 1])) <= 2)
        assert slow == best
    return str(best)


eff(id='3070', title='Cea mai lungă secvență cu cel mult două valori',
    cerinta='Se citește un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran lungimea maximă a unei secvențe a șirului (termeni aflați pe poziții consecutive) în care apar cel mult două valori distincte.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate: șirul nu se păstrează în memorie.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Lungimea maximă.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru șirul 1 2 1 3 3 1 3 4 4 se afișează 5 (secvența 1 3 3 1 3, cu valorile 1 și 3).',
    hint='Ține minte ultima valoare citită, câți termeni egali cu ea sunt la rând la finalul șirului citit (run), cealaltă valoare a secvenței curente și lungimea ei. Când vine x: dacă e egal cu ultima valoare, run și lungimea cresc; dacă e cealaltă valoare, lungimea crește și run devine 1; altfel noua secvență este formată doar din ultimul bloc de valori egale plus x: lungimea devine run + 1.',
    motiv='Fără a păstra șirul, trebuie observat că, la apariția unei a treia valori, secvența nouă păstrează doar ultimul bloc de valori egale; e nevoie de patru variabile de stare actualizate corect.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    long long x, ultima = -1, alta = -1;
    int run = 0, lung = 0, maxim = 0;
    while (cin >> x) {
        if (x == ultima) {
            run++;
            lung++;
        } else {
            if (x == alta || alta == -1) lung++;
            else lung = run + 1;
            alta = ultima;
            ultima = x;
            run = 1;
        }
        if (lung > maxim) maxim = lung;
    }
    cout << maxim;
    return 0;
}''',
    tests=['1 2 1 3 3 1 3 4 4', '5', '7 7 7 7', '1 2', '1 2 3 4 5 6', '1 2 1 2 3 2 3 2 3 1', '0 1000000000 0 1000000000 5', '1 1 2 2 3 3 3 2 2 1 1',
           nums(rl(300, 1, 3)), nums(rl(300, 1, 4)), nums(rl(20000, 1, 3)), nums(R.choice([5, 6]) for _ in range(3000)) + ' 7 ' + nums(rl(20000, 1, 50)), nums(rl(50000, 0, 1000000000))],
    brute=b_doua,
    quiz=[
        dict(q='În șirul 1 2 2 1 2 3, care e lungimea secvenței curente după citirea lui 3?', o=['2 (2 3)', '1', '6', '3 (2 2 3)'], a=0,
            e='3 e o valoare nouă, deci rămâne doar ultimul bloc de valori egale (un singur 2) plus 3.'),
        dict(q='Ce reține run?', o=['Câți termeni egali cu ultimul sunt la rând la final', 'Numărul de valori distincte', 'Lungimea maximă', 'Poziția ultimului termen'], a=0,
            e='Este lungimea blocului de la sfârșit; din el pornește secvența nouă când apare o a treia valoare.'),
    ])


# 2 ------------------------------------------------------------------
def b_divk(inp):
    t = list(map(int, inp.split()))
    k, a = t[0], t[1:]
    if len(a) <= 400:
        c = 0
        for i in range(len(a)):
            s = 0
            for j in range(i, len(a)):
                s += a[j]
                c += s % k == 0
        return str(c)
    f, s, c = Counter({0: 1}), 0, 0
    for x in a:
        s += x
        c += f[s % k]
        f[s % k] += 1
    return str(c)


eff(id='3071', title='Secvențele cu suma divizibilă cu k',
    cerinta='Se citește un număr natural k din intervalul [1, 10⁵], apoi un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran numărul de secvențe ale șirului (termeni aflați pe poziții consecutive, cel puțin un termen) a căror sumă este divizibilă cu k.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='k, apoi termenii șirului.', output='Numărul de secvențe.',
    constraints=['1 ≤ k ≤ 10⁵', '1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru k = 3 și șirul 1 2 3 4 5 se afișează 7: 1 2, 3, 1 2 3, 4 5, 3 4 5, 2 3 4, 1 2 3 4 5.',
    hint='Fie S_j suma primilor j termeni (S₀ = 0). Secvența dintre pozițiile i + 1 și j are suma S_j − S_i, divizibilă cu k exact când S_j și S_i dau același rest la k. Ține un vector cate[r] = câte sume parțiale de până acum au restul r; la fiecare termen nou adună cate[S_j % k], apoi crește-l. Rezultatul poate ajunge la 5 · 10¹¹: long long.',
    motiv='Cele aproximativ n² / 2 secvențe nu pot fi verificate; trebuie trecut la sume parțiale și numărate perechile de resturi egale, iar rezultatul cere long long.',
    code=r'''#include <iostream>
using namespace std;
long long cate[100000];
int main() {
    int k;
    long long x, rest = 0, nr = 0;
    cin >> k;
    cate[0] = 1; // suma vidă
    while (cin >> x) {
        rest = (rest + x) % k;
        nr = nr + cate[rest];
        cate[rest]++;
    }
    cout << nr;
    return 0;
}''',
    tests=['3 1 2 3 4 5', '1 7', '2 1', '5 5 5 5 5', '7 1 1 1 1 1 1 1 1 1 1 1 1 1 1', '10 0 0 0', '100000 1000000000 1000000000 99999 1',
           '4 ' + nums(rl(400, 0, 20)), '13 ' + nums(rl(400, 0, 10 ** 9)), '1 ' + nums(rl(30000, 0, 10 ** 9)), '99991 ' + nums(rl(40000, 0, 10 ** 9)), '6 ' + nums(rl(50000, 0, 100))],
    brute=b_divk,
    quiz=[
        dict(q='Suma termenilor de la poziția i + 1 la j se scrie cu sume parțiale ca:', o=['S_j − S_i', 'S_j + S_i', 'S_j − S_(i+1)', 'S_i − S_j'], a=0,
            e='S_j cuprinde primii j termeni, S_i primii i; diferența lor sunt termenii i + 1 … j.'),
        dict(q='De ce cate[0] = 1 la început?', o=['Pentru suma vidă S₀ = 0, ca să se numere și secvențele de la începutul șirului', 'Ca să nu fie împărțire la 0', 'Pentru că 0 e divizibil cu orice', 'Nu e nevoie'], a=0,
            e='O secvență care începe pe poziția 1 are suma S_j − S₀; fără S₀ ar fi pierdută.'),
    ])


# 3 ------------------------------------------------------------------
def b_echil(inp):
    a = list(map(int, inp.split()))
    if len(a) <= 500:
        best = 0
        for i in range(len(a)):
            d = 0
            for j in range(i, len(a)):
                d += 1 if a[j] % 2 == 0 else -1
                if d == 0:
                    best = max(best, j - i + 1)
        return str(best)
    first, d, best = {0: 0}, 0, 0
    for j, x in enumerate(a, 1):
        d += 1 if x % 2 == 0 else -1
        if d in first:
            best = max(best, j - first[d])
        else:
            first[d] = j
    return str(best)


eff(id='3072', title='Cea mai lungă secvență echilibrată',
    cerinta='O secvență (termeni aflați pe poziții consecutive) a unui șir este echilibrată dacă are tot atâția termeni pari câți termeni impari. Se citește un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran lungimea maximă a unei secvențe echilibrate a șirului, sau 0 dacă nu există nicio astfel de secvență.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Lungimea maximă a unei secvențe echilibrate, sau 0.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru șirul 3 5 2 7 1 4 6 9 se afișează 6 (secvența 2 7 1 4 6 9).',
    hint='Înlocuiește fiecare termen par cu +1 și fiecare impar cu −1; o secvență e echilibrată când suma ei este 0, adică două sume parțiale sunt egale. Suma parțială d este între −n și n: ține într-un vector prima poziție la care a apărut fiecare valoare (deplasată cu n ca să fie indice valid). La poziția j, dacă d a mai apărut la poziția p, secvența p + 1 … j are lungimea j − p.',
    motiv='Cere transformarea în ±1, observarea că o secvență echilibrată înseamnă două sume parțiale egale, și păstrarea primei apariții a fiecărei sume, cu indici deplasați pentru valorile negative.',
    code=r'''#include <iostream>
using namespace std;
const int N = 1000000;
int prima[2 * N + 1]; // prima[d + N] = prima poziție cu suma parțială d, sau -1
int main() {
    for (int i = 0; i <= 2 * N; i++) prima[i] = -1;
    long long x;
    int d = 0, j = 0, maxim = 0;
    prima[N] = 0;
    while (cin >> x) {
        j++;
        if (x % 2 == 0) d++;
        else d--;
        if (prima[d + N] == -1) prima[d + N] = j;
        else if (j - prima[d + N] > maxim) maxim = j - prima[d + N];
    }
    cout << maxim;
    return 0;
}''',
    tests=['3 5 2 7 1 4 6 9', '4', '1 3 5', '1 2', '2 2 2 1', '1 1 1 1 2 2 2 2', '0 1000000000 999999999 1 7', nums(rl(500, 0, 9)), nums(rl(500, 0, 10 ** 9)),
           nums([2 * R.randint(0, 99) + (1 if R.random() < 0.7 else 0) for _ in range(30000)]), nums(rl(50000, 0, 10 ** 9)), nums([1] * 10000 + [2] * 7000)],
    brute=b_echil,
    quiz=[
        dict(q='Între ce valori poate fi suma parțială d, pentru n termeni?', o=['−n … n', '0 … n', '−1 … 1', '0 … 2n'], a=0,
            e='Fiecare termen adaugă +1 sau −1, deci după j termeni |d| ≤ j ≤ n. De aceea indicele în vector e d + n.'),
        dict(q='De ce se păstrează prima apariție a fiecărei sume, nu ultima?', o=['Ca secvența terminată la j să fie cât mai lungă', 'Ca să ocupe mai puțină memorie', 'E indiferent', 'Ca să nu se depășească int'], a=0,
            e='Lungimea este j − p: cu cât p e mai mic, cu atât secvența e mai lungă.'),
    ])


# 4 ------------------------------------------------------------------
def b_inv(inp):
    a = list(map(int, inp.split()))
    if len(a) <= 2000:
        return str(sum(1 for i in range(len(a)) for j in range(i + 1, len(a)) if a[i] > a[j]))
    # merge sort count
    def ms(v):
        if len(v) <= 1:
            return v, 0
        l, x = ms(v[:len(v) // 2])
        r, y = ms(v[len(v) // 2:])
        out, i, j, c = [], 0, 0, x + y
        while i < len(l) and j < len(r):
            if l[i] <= r[j]:
                out.append(l[i]); i += 1
            else:
                out.append(r[j]); j += 1; c += len(l) - i
        out += l[i:] + r[j:]
        return out, c
    return str(ms(a)[1])


eff(id='3073', title='Perechile în ordine inversă',
    cerinta='Se citește un șir de cel mult 10⁶ numere naturale din intervalul [0, 100], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran numărul de perechi de termeni ai șirului în care termenul aflat mai la stânga este strict mai mare decât cel aflat mai la dreapta (oricât de depărtați ar fi).\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Numărul de perechi.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 100]'],
    explicatie='Pentru șirul 3 1 2 3 0 se afișează 6: (3, 1), (3, 2), (3, 0), (1, 0), (2, 0) și (3, 0) cu al doilea 3.',
    hint='Valorile sunt puține (101). Ține frecv[v] = câți termeni egali cu v au fost citiți. Când citești x, fiecare termen citit anterior și mai mare decât x formează o pereche: adună frecv[x + 1] + … + frecv[100], apoi frecv[x]++. Sunt cel mult 100 de pași pe termen, iar rezultatul (până la 5 · 10¹¹) cere long long.',
    motiv='Numărul de inversiuni în n² este prea lent pentru 10⁶ termeni; observația că valorile sunt mici transformă problema într-o numărare cu vector de frecvență.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    long long frecv[101] = {0}, nr = 0;
    int x;
    while (cin >> x) {
        for (int v = x + 1; v <= 100; v++) nr = nr + frecv[v];
        frecv[x]++;
    }
    cout << nr;
    return 0;
}''',
    tests=['3 1 2 3 0', '5', '1 2 3 4', '4 3 2 1', '7 7 7', '100 0', nums(rl(2000, 0, 100)), nums(rl(2000, 0, 3)), nums(sorted(rl(5000, 0, 100))), nums(sorted(rl(5000, 0, 100), reverse=True)),
           nums(rl(60000, 0, 100)), nums(rl(60000, 40, 60))],
    brute=b_inv,
    quiz=[
        dict(q='Când citești x, cu ce termeni anteriori formează el perechi?', o=['Cu cei strict mai mari decât x', 'Cu cei mai mici decât x', 'Cu cei egali cu x', 'Cu toți'], a=0,
            e='În pereche termenul din stânga (citit mai devreme) trebuie să fie mai mare decât x.'),
        dict(q='Cât e cel mai mare rezultat posibil pentru 10⁶ termeni?', o=['Aproape 5 · 10¹¹', '10⁶', '10¹²', '100 · 10⁶'], a=0,
            e='Cel mult n(n − 1)/2 ≈ 5 · 10¹¹ perechi, peste limita lui int.'),
    ])


# 5 ------------------------------------------------------------------
def b_lungk(inp):
    t = list(map(int, inp.split()))
    k, a = t[0], t[1:]
    n = len(a)
    S = [0]
    for x in a:
        S.append(S[-1] + x)
    if n <= 400:
        return str(max(S[j] - S[i] for i in range(n + 1) for j in range(i + k, n + 1)))
    best, mn = None, None
    for j in range(k, n + 1):
        mn = S[j - k] if mn is None else min(mn, S[j - k])
        best = S[j] - mn if best is None else max(best, S[j] - mn)
    return str(best)


eff(id='3074', title='Secvența de sumă maximă cu cel puțin k termeni',
    cerinta='Se citește un număr natural k din intervalul [1, 10⁶], apoi un șir de cel puțin k și cel mult 10⁶ numere întregi din intervalul [-10⁴, 10⁴], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran cea mai mare sumă a unei secvențe a șirului (termeni aflați pe poziții consecutive) care are cel puțin k termeni.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='k, apoi termenii șirului.', output='Suma maximă.',
    constraints=['1 ≤ k ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [-10⁴, 10⁴]'],
    explicatie='Pentru k = 3 și șirul 5 -9 4 -1 3 -8 6 se afișează 6 (secvența 4 -1 3). Termenul 6 singur are și el suma 6, iar 5 are suma 5, dar au mai puțin de 3 termeni.',
    hint='Cu sumele parțiale S, o secvență i + 1 … j are suma S_j − S_i și cel puțin k termeni dacă i ≤ j − k. Pentru fiecare j ≥ k vrei cel mai mic S_i cu i ≤ j − k: ține minimul acestor sume pe măsură ce j crește (la fiecare pas intră S_(j−k)). Ai nevoie de S_(j−k), deci păstrează sumele parțiale într-un vector.',
    motiv='Kadane nu se aplică direct din cauza lungimii minime; trebuie formulat cu sume parțiale și un minim „întârziat” cu k poziții.',
    code=r'''#include <iostream>
using namespace std;
long long S[1000001];
int main() {
    int k, n = 0;
    long long x;
    cin >> k;
    while (cin >> x) {
        n++;
        S[n] = S[n - 1] + x;
    }
    long long minim = S[0], maxim = S[k] - S[0];
    for (int j = k; j <= n; j++) {
        if (S[j - k] < minim) minim = S[j - k];
        if (S[j] - minim > maxim) maxim = S[j] - minim;
    }
    cout << maxim;
    return 0;
}''',
    tests=['3 5 -9 4 -1 3 -8 6', '1 -7', '1 3 -1 4', '2 -5 -1 -3', '4 1 2 3 4', '1 -3 -2 -9', '2 10 -100 10', '5 ' + nums(rl(400, -10000, 10000)), '1 ' + nums(rl(400, -10000, 10000)),
           '400 ' + nums(rl(400, -100, 100)), '1000 ' + nums(rl(50000, -10000, 10000)), '7 ' + nums(rl(50000, -10000, 9000)), '25000 ' + nums(rl(50000, -10000, 10000))],
    brute=b_lungk,
    quiz=[
        dict(q='Secvența i + 1 … j are cel puțin k termeni dacă:', o=['i ≤ j − k', 'i ≥ j − k', 'j ≤ k', 'i + j ≥ k'], a=0,
            e='Are j − i termeni, iar j − i ≥ k înseamnă i ≤ j − k.'),
        dict(q='Pentru k = 1, la ce problemă se reduce aceasta?', o=['La secvența de sumă maximă obișnuită', 'La suma tuturor termenilor', 'La cel mai mare termen', 'La nimic cunoscut'], a=0,
            e='Orice secvență nevidă are cel puțin un termen.'),
    ])


# 6 ------------------------------------------------------------------
def b_dif(inp):
    a = sorted(map(int, inp.split()))
    return str(min(b - x for x, b in zip(a, a[1:])))


eff(id='3075', title='Cei mai apropiați doi termeni',
    cerinta='Se citește un șir de cel puțin două și cel mult 10⁶ numere naturale din intervalul [0, 10⁶], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran cea mai mică diferență, în valoare absolută, dintre doi termeni ai șirului aflați pe poziții diferite.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Diferența minimă.',
    constraints=['2 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁶]'],
    explicatie='Pentru șirul 40 17 92 31 55 20 se afișează 3 (20 − 17).',
    hint='Cei mai apropiați doi termeni sunt vecini în șirul ordonat. Nu e nevoie de o sortare propriu-zisă: valorile sunt cel mult 10⁶, deci marchează într-un vector valorile care apar. Dacă o valoare apare de două ori, răspunsul e 0. Altfel parcurge valorile de la 0 la 10⁶ și ia cea mai mică diferență dintre două valori marcate consecutive.',
    motiv='Compararea tuturor perechilor e prea lentă; trebuie observat că minimul e între vecini în ordinea crescătoare și obținută această ordine cu un vector de apariții, în timp liniar.',
    code=r'''#include <iostream>
using namespace std;
const int V = 1000000;
int frecv[V + 1];
int main() {
    int x;
    while (cin >> x) frecv[x]++;
    int minim = V + 1, ant = -1;
    for (int v = 0; v <= V; v++)
        if (frecv[v] > 0) {
            if (frecv[v] > 1) minim = 0;
            if (ant != -1 && v - ant < minim) minim = v - ant;
            ant = v;
        }
    cout << minim;
    return 0;
}''',
    tests=['40 17 92 31 55 20', '0 1000000', '5 5', '1000000 0 500000', '1 3 6 10 15', '9 8 7 6 5', '7 100 7', nums(R.sample(range(0, 10 ** 6 + 1, 1000), 500)), nums(R.sample(range(10 ** 6 + 1), 2000)),
           nums(rl(60000, 0, 10 ** 6)), nums(R.sample(range(0, 10 ** 6 + 1, 37), 20000)), nums(R.sample(range(0, 10 ** 6 + 1, 37), 20000) + [5])],
    brute=b_dif,
    quiz=[
        dict(q='Dacă șirul ar fi ordonat crescător, unde s-ar găsi cei mai apropiați doi termeni?', o=['Pe poziții vecine', 'La capete', 'Oriunde', 'Primul și al doilea'], a=0,
            e='Dacă a ≤ b ≤ c, atunci c − a ≥ c − b, deci o pereche ne-vecină nu e niciodată mai bună decât una vecină.'),
        dict(q='Ce răspuns dai dacă o valoare apare de două ori?', o=['0', '1', 'Valoarea', '-1'], a=0,
            e='Cei doi termeni egali, aflați pe poziții diferite, au diferența 0.'),
    ])


# 7 ------------------------------------------------------------------
def b_triplete(inp):
    a = list(map(int, inp.split()))
    n = len(a)
    if n <= 150:
        return str(sum(1 for i in range(n) for j in range(i + 1, n) for k in range(j + 1, n) if a[i] < a[j] < a[k]))
    # for each middle term: (smaller on the left) * (larger on the right)
    left, right = [0] * 101, Counter(a)
    tot = 0
    for x in a:
        right[x] -= 1
        tot += sum(left[:x]) * sum(right[v] for v in range(x + 1, 101))
        left[x] += 1
    return str(tot)


eff(id='3076', title='Tripletele crescătoare',
    cerinta='Se citește un șir de cel mult 10⁶ numere naturale din intervalul [1, 100], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran numărul de triplete de termeni ai șirului, aflați pe poziții p < q < r (nu neapărat consecutive), pentru care termenul de pe poziția p este strict mai mic decât cel de pe poziția q, iar acesta este strict mai mic decât cel de pe poziția r.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare și al memoriei utilizate.',
    input='Termenii șirului, până la sfârșitul datelor.', output='Numărul de triplete.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [1, 100]'],
    explicatie='Pentru șirul 2 1 3 2 4 se afișează 3: pozițiile (1, 3, 5) cu valorile 2 3 4, (2, 3, 5) cu 1 3 4 și (2, 4, 5) cu 1 2 4. Pozițiile (1, 4, 5) nu sunt bune: 2 < 2 e fals.',
    hint='Ține două tablouri de 101 elemente: unu[v] = câți termeni egali cu v au fost citiți, doi[v] = câte perechi crescătoare (p < q) au fost citite care se termină cu valoarea v. Când citești x: tripletele noi sunt doi[1] + … + doi[x − 1]; perechile noi care se termină în x sunt unu[1] + … + unu[x − 1], adunate la doi[x]; apoi unu[x]++. Rezultatul ajunge la 10¹⁷: long long.',
    motiv='Trebuie gândit în trepte: numărarea perechilor crescătoare care se termină în fiecare valoare, apoi a tripletelor din ele, cu ordinea corectă a actualizărilor pentru termenul curent.',
    code=r'''#include <iostream>
using namespace std;
int main() {
    long long unu[101] = {0}, doi[101] = {0}, nr = 0;
    int x;
    while (cin >> x) {
        long long s1 = 0, s2 = 0;
        for (int v = 1; v < x; v++) {
            s1 = s1 + unu[v];
            s2 = s2 + doi[v];
        }
        nr = nr + s2;
        doi[x] = doi[x] + s1;
        unu[x]++;
    }
    cout << nr;
    return 0;
}''',
    tests=['2 1 3 2 4', '5', '1 2 3', '3 2 1', '1 1 2 2 3 3', '1 2 3 4 5 6 7 8 9 10', '100 1 50 2 99', nums(rl(150, 1, 100)), nums(rl(150, 1, 5)), nums(rl(5000, 1, 100)), nums(sorted(rl(30000, 1, 100))), nums(rl(60000, 1, 100))],
    brute=b_triplete,
    quiz=[
        dict(q='Ce reține doi[v]?', o=['Câte perechi crescătoare citite se termină cu valoarea v', 'Câte valori v s-au citit', 'Câte triplete se termină în v', 'Dacă v apare de două ori'], a=0,
            e='Un triplet care se termină în x se obține dintr-o pereche care se termină într-o valoare mai mică decât x.'),
        dict(q='Pentru șirul 1 2 3, cât este doi[3] după citirea lui 3?', o=['2', '1', '3', '0'], a=0,
            e='Perechile crescătoare care se termină în 3 sunt (1, 3) și (2, 3): doi[3] = unu[1] + unu[2] = 2.'),
    ])


# 8 ------------------------------------------------------------------
def b_suma(inp):
    a = list(map(int, inp.split()))
    if len(a) <= 15:
        sums = {0}
        for x in a:
            sums |= {s + x for s in sums}
        r = 1
        while r in sums:
            r += 1
        return str(r)
    r = 1
    for x in sorted(a):
        if x > r:
            break
        r += x
    return str(r)


eff(id='3077', title='Cea mai mică sumă care nu se poate forma',
    cerinta='Se citește un șir de cel mult 10⁶ numere naturale din intervalul [1, 10⁶], separate prin câte un spațiu, până la sfârșitul datelor; ele reprezintă valorile unor monede (pot exista mai multe monede cu aceeași valoare). Se cere să se afișeze pe ecran cea mai mică sumă, număr natural nenul, care nu poate fi plătită exact folosind o parte dintre aceste monede, fiecare monedă cel mult o dată.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='Valorile monedelor, până la sfârșitul datelor.', output='Cea mai mică sumă imposibil de plătit.',
    constraints=['1 ≤ numărul de monede ≤ 10⁶', 'valorile sunt din [1, 10⁶]'],
    explicatie='Pentru monedele 1 2 2 14 5 se afișează 11: cu 1, 2, 2 și 5 se pot plăti toate sumele de la 1 la 10, dar nu și 11, pentru că monedele mici fac împreună doar 10, iar moneda de 14 e prea mare.',
    hint='Ia monedele în ordine crescătoare și ține r: toate sumele 1 … r − 1 se pot plăti cu monedele de până acum (la început r = 1). Dacă următoarea monedă are valoarea v ≤ r, sumele posibile devin 1 … r + v − 1, deci r = r + v. Dacă v > r, suma r nu se mai poate plăti niciodată (monedele rămase sunt toate prea mari): ăsta e răspunsul. Ordinea crescătoare se obține cu un vector de frecvență, fără sortare.',
    motiv='Este o idee greedy deloc evidentă (invariantul „toate sumele mai mici decât r se pot plăti”), plus ordonarea prin vector de frecvență și long long pentru r.',
    code=r'''#include <iostream>
using namespace std;
const int V = 1000000;
int frecv[V + 1];
int main() {
    int x;
    while (cin >> x) frecv[x]++;
    long long r = 1; // toate sumele 1 .. r - 1 se pot plăti
    for (int v = 1; v <= V && v <= r; v++) r = r + (long long)v * frecv[v];
    cout << r;
    return 0;
}''',
    tests=['1 2 2 14 5', '1 2 2 9 5', '1', '2', '1 1 1 1', '1 3', '1 2 4 8 16 32', '1 2 4 8 16 33', '5 1 1 1 1 1', '3 1 1', '1000000 1000000', nums(rl(12, 1, 10)), nums(rl(15, 1, 30)), nums(rl(15, 2, 8)),
           nums([1] + rl(30000, 1, 100)), nums(rl(50000, 1, 10 ** 6) + [1, 2, 3]), nums([1] * 1000 + [1001] + [3000] + [6000]), nums(rl(60000, 1, 50))],
    brute=b_suma,
    quiz=[
        dict(q='Monedele 1, 2, 4 permit toate sumele de la 1 la 7. Ce se întâmplă dacă se adaugă o monedă de 9?', o=['Suma 8 rămâne imposibilă', 'Se pot plăti toate sumele până la 16', 'Se pot plăti 8 și 9', 'Nimic nu se schimbă'], a=0,
            e='9 > 8, deci cu orice combinație nu se poate ajunge exact la 8.'),
        dict(q='Ce răspuns dai dacă nu există nicio monedă de valoare 1?', o=['1', '0', '2', 'Cea mai mică monedă'], a=0,
            e='Fără moneda de 1, suma 1 nu se poate plăti.'),
    ])


# 9 ------------------------------------------------------------------
def b_kpare(inp):
    t = list(map(int, inp.split()))
    k, a = t[0], t[1:]
    n = len(a)
    if n <= 400:
        c = 0
        for i in range(n):
            e = 0
            for j in range(i, n):
                e += a[j] % 2 == 0
                c += e == k
        return str(c)
    f, e, c = Counter({0: 1}), 0, 0
    for x in a:
        e += x % 2 == 0
        c += f[e - k]
        f[e] += 1
    return str(c)


eff(id='3078', title='Secvențele cu exact k termeni pari',
    cerinta='Se citește un număr natural k din intervalul [0, 10⁶], apoi un șir de cel mult 10⁶ numere naturale din intervalul [0, 10⁹], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se afișeze pe ecran numărul de secvențe ale șirului (termeni aflați pe poziții consecutive, cel puțin un termen) care conțin exact k termeni pari.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='k, apoi termenii șirului.', output='Numărul de secvențe.',
    constraints=['0 ≤ k ≤ 10⁶', '1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [0, 10⁹]'],
    explicatie='Pentru k = 2 și șirul 1 2 3 4 5 6 se afișează 6: 2 3 4, 1 2 3 4, 2 3 4 5, 1 2 3 4 5, 4 5 6 și 3 4 5 6.',
    hint='Fie P_j numărul de termeni pari dintre primii j termeni (P₀ = 0). Secvența i + 1 … j are P_j − P_i termeni pari, deci pentru fiecare j trebuie numărate pozițiile i < j cu P_i = P_j − k. Ține cate[v] = câte sume parțiale anterioare sunt egale cu v; P_j crește cu cel mult 1 la fiecare pas, deci cate are cel mult 10⁶ + 1 elemente. Pentru k = 0 se numără secvențele formate numai din termeni impari.',
    motiv='Cere sume parțiale pe paritate și numărarea perechilor P_i = P_j − k cu un vector de frecvență, inclusiv cazul k = 0 și rezultate de ordinul 5 · 10¹¹.',
    code=r'''#include <iostream>
using namespace std;
int cate[1000001]; // cate[v] = câte sume parțiale de până acum sunt egale cu v
int main() {
    int k, p = 0;
    long long x, nr = 0;
    cin >> k;
    cate[0] = 1;
    while (cin >> x) {
        if (x % 2 == 0) p++;
        if (p >= k) nr = nr + cate[p - k];
        cate[p]++;
    }
    cout << nr;
    return 0;
}''',
    tests=['2 1 2 3 4 5 6', '0 1', '0 2', '1 2', '3 1 2 3', '0 1 3 5 7', '1 2 2 2 2', '0 2 1 1 2 1', '5 ' + nums(rl(400, 0, 9)), '0 ' + nums(rl(400, 0, 9)), '3 ' + nums(rl(400, 0, 10 ** 9)),
           '0 ' + nums([2 * R.randint(0, 50) + 1 for _ in range(40000)]), '100 ' + nums(rl(50000, 0, 10 ** 9)), '1000000 ' + nums(rl(1000, 0, 10)), '1 ' + nums(rl(50000, 0, 10 ** 9))],
    brute=b_kpare,
    quiz=[
        dict(q='Câte termeni pari are secvența i + 1 … j, cu P = numărul de pari dintre primii termeni?', o=['P_j − P_i', 'P_j + P_i', 'j − i', 'P_j'], a=0,
            e='Parii dintre primii j termeni, minus cei dintre primii i.'),
        dict(q='Pentru k = 0 și șirul 1 3 5 (trei termeni impari), câte secvențe se numără?', o=['6', '3', '1', '0'], a=0,
            e='Toate secvențele: 3 de un termen, 2 de doi termeni și una de trei, adică 3 · 4 / 2 = 6.'),
    ])


# 10 -----------------------------------------------------------------
def b_consec(inp):
    a = list(map(int, inp.split()))
    n = len(a)
    if n <= 14:
        best = (0, 0)
        for mask in range(1, 1 << n):
            s = [a[i] for i in range(n) if mask >> i & 1]
            if all(y == x + 1 for x, y in zip(s, s[1:])):
                if len(s) > best[0] or (len(s) == best[0] and s[0] < best[1]):
                    best = (len(s), s[0])
        return f'{best[0]} {best[1]}'
    d = {}
    for x in a:
        d[x] = max(d.get(x, 0), d.get(x - 1, 0) + 1)
    L = max(d.values())
    return f'{L} {min(v - L + 1 for v, l in d.items() if l == L)}'


eff(id='3079', title='Cel mai lung subșir de valori consecutive',
    cerinta='Se citește un șir de cel mult 10⁶ numere naturale din intervalul [1, 10⁶], separate prin câte un spațiu, până la sfârșitul datelor. Se cere să se determine cea mai mare lungime L a unui subșir al șirului (termeni aflați în ordinea din șir, nu neapărat pe poziții consecutive) de forma x, x + 1, x + 2, …, x + L − 1. Se afișează pe ecran L și cea mai mică valoare x cu care poate începe un astfel de subșir de lungime L, separate printr-un spațiu.\n\nProiectează un algoritm eficient din punctul de vedere al timpului de executare.',
    input='Termenii șirului, până la sfârșitul datelor.', output='L și x.',
    constraints=['1 ≤ numărul de termeni ≤ 10⁶', 'termenii sunt din [1, 10⁶]'],
    explicatie='Pentru șirul 3 10 4 11 1 5 12 2 13 6 se afișează 4 3: subșirurile 3 4 5 6 și 10 11 12 13 au lungimea 4, iar 3 < 10.',
    hint='Fie lung[v] = lungimea celui mai lung subșir de forma …, v − 1, v format din termenii citiți până acum. Când citești v, îl poți pune după cel mai bun subșir care se termină în v − 1: lung[v] = max(lung[v], lung[v − 1] + 1). La final, L este maximul lui lung, iar x = v − L + 1 pentru cea mai mică valoare v cu lung[v] = L.',
    motiv='Este o programare dinamică pe valori, nu pe poziții, care cere observația că ultimul termen al subșirului e singurul care contează; ordinea din șir face problema mult mai grea decât varianta „valori consecutive oriunde”.',
    code=r'''#include <iostream>
using namespace std;
const int V = 1000000;
int lung[V + 1];
int main() {
    int v;
    while (cin >> v)
        if (lung[v - 1] + 1 > lung[v]) lung[v] = lung[v - 1] + 1;
    int L = 0, x = 0;
    for (int w = 1; w <= V; w++)
        if (lung[w] > L) {
            L = lung[w];
            x = w - L + 1;
        }
    cout << L << " " << x;
    return 0;
}''',
    tests=['3 10 4 11 1 5 12 2 13 6', '7', '5 4 3 2 1', '1 2 3 4 5', '2 1 2 3 1 2 3 4', '1000000 999999 1000000', '4 1 5 2 6 3 7', nums(rl(14, 1, 6)), nums(rl(14, 1, 10)), nums(rl(13, 3, 6)),
           nums(rl(20000, 1, 200)), nums(rl(60000, 1, 10 ** 6)), nums(rl(50000, 1, 5000)), nums(list(range(500000, 520000)) + list(range(1, 15000)))],
    brute=b_consec,
    quiz=[
        dict(q='Când citești v, de ce valoare a lui lung ai nevoie?', o=['lung[v − 1]', 'lung[v + 1]', 'lung[v]', 'Toate valorile mai mici decât v'], a=0,
            e='v poate continua doar un subșir care se termină în v − 1, iar cel mai bun dintre acestea are lungimea lung[v − 1].'),
        dict(q='În șirul 2 1, care e cel mai lung subșir de valori consecutive?', o=['De lungime 1', '1 2, lungime 2', '2 1, lungime 2', 'Nu există'], a=0,
            e='1 apare după 2, deci 1, 2 nu e un subșir în ordinea din șir; răspunsul e 1 1.'),
    ])
