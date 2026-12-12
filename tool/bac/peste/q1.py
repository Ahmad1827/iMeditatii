# Chapter 8, Subiectul III.1: subprograms two steps above the papers, BAC material only
import calendar, datetime, itertools, math, random
from collections import deque

R = random.Random(3147)
P = []


def sub(**k):
    k['kind'] = 'sub'
    P.append(k)


def is_prime(n):
    if n < 2:
        return False
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1
    return True


# 1 ------------------------------------------------------------------
def b_cresc(inp):
    a, b = map(int, inp.split())
    allnums = [int(''.join(map(str, c))) for k in range(1, 10) for c in itertools.combinations(range(1, 10), k)]
    got = sum(1 for x in allnums if a <= x <= b)
    if b - a <= 100000:
        slow = sum(1 for x in range(a, b + 1) if all(p < q for p, q in zip(str(x), str(x)[1:])))
        assert slow == got
    return str(got)


sub(id='3147', title='Numerele cu cifre strict crescătoare dintr-un interval',
    antet='int crescatoare(int a, int b)',
    cerinta='Subprogramul crescatoare are doi parametri, a și b, prin care primește câte un număr natural din intervalul [1, 10⁹], a ≤ b. Subprogramul returnează câte numere din intervalul [a, b] au cifrele în ordine strict crescătoare (de exemplu 1, 37, 2589).\n\nProiectează un subprogram eficient: intervalul poate avea un miliard de numere.',
    input='Numerele a și b.', output='Valoarea returnată de crescatoare(a, b).',
    constraints=['1 ≤ a ≤ b ≤ 10⁹'],
    explicatie='Pentru a = 10 și b = 30 subprogramul returnează 15: 12, 13, …, 19 (opt numere), 23, 24, …, 29 (șapte numere). 10, 11, 20, 21, 22 și 30 nu au cifrele strict crescătoare.',
    hint='Un număr cu cifre strict crescătoare nu poate conține 0 (ar trebui să fie prima cifră) și nu repetă cifre: este determinat complet de mulțimea cifrelor lui, o submulțime nevidă a lui {1, …, 9}. Sunt doar 2⁹ − 1 = 511 astfel de numere. Parcurge m = 1, …, 511: bitul i al lui m spune dacă cifra i + 1 face parte din număr; construiește numărul punând cifrele în ordine crescătoare și numără-l dacă e în [a, b].',
    motiv='Parcurgerea intervalului e imposibilă; trebuie văzut că astfel de numere corespund submulțimilor lui {1, …, 9}, apoi generate cu biții unui număr.',
    code=r'''#include <iostream>
using namespace std;
int crescatoare(int a, int b) {
    int nr = 0;
    for (int m = 1; m < 512; m++) {
        int x = 0;
        for (int c = 1; c <= 9; c++)
            if ((m >> (c - 1)) & 1) x = x * 10 + c;
        if (x >= a && x <= b) nr++;
    }
    return nr;
}
''', main='int a, b;\n    cin >> a >> b;\n    cout << crescatoare(a, b);',
    tests=['10 30', '1 9', '1 1000000000', '123456789 123456789', '123456790 1000000000', '100 199', '1 100', '5000 6000', '45 45', '46 46', '13579 24680'] +
          [f'{x} {x + R.randint(0, 50000)}' for x in (R.randint(1, 10 ** 6) for _ in range(3))] + [f'{x} {y}' for x, y in (sorted([R.randint(1, 10 ** 9), R.randint(1, 10 ** 9)]) for _ in range(2))],
    brute=b_cresc,
    quiz=[
        dict(q='Câte numere cu cifre strict crescătoare există în total?', o=['511', '512', '9', '1023'], a=0,
             e='Câte unul pentru fiecare submulțime nevidă a lui {1, …, 9}: 2⁹ − 1 = 511. Cel mai mare este 123456789.'),
        dict(q='Ce număr corespunde lui m = 37 (în baza 2: 100101)?', o=['136', '631', '1036', '245'], a=0,
             e='Biții 0, 2 și 5 sunt 1, deci cifrele 1, 3 și 6, în ordine crescătoare: 136.'),
    ])


# 2 ------------------------------------------------------------------
def sdiv(n):
    s, d = 1, 2
    while d * d <= n:
        if n % d == 0:
            s += d
            if d != n // d:
                s += n // d
        d += 1
    return s if n > 1 else 0


def b_prieten(inp):
    n = int(inp)
    m = sdiv(n)
    return str(m) if m != n and m > 1 and sdiv(m) == n else '-1'


sub(id='3148', title='Numerele prietene',
    antet='int prieten(int n)',
    cerinta='Două numere naturale distincte sunt prietene dacă fiecare este egal cu suma divizorilor celuilalt, mai mici decât el (divizorii proprii, inclusiv 1). De exemplu, 220 și 284: divizorii lui 220 mai mici decât el au suma 284, iar cei ai lui 284 au suma 220. Subprogramul prieten are un singur parametru, n, prin care primește un număr natural din intervalul [2, 10⁷]. Subprogramul returnează numărul prieten cu n, dacă există, sau −1 în caz contrar.\n\nProiectează un subprogram eficient din punctul de vedere al timpului de executare.',
    input='Numărul natural n.', output='Valoarea returnată de prieten(n).',
    constraints=['2 ≤ n ≤ 10⁷'],
    explicatie='Pentru n = 284 se returnează 220. Pentru n = 6 se returnează −1: suma divizorilor proprii ai lui 6 este 6 (6 e un număr perfect), dar un număr nu poate fi prieten cu el însuși. Pentru n = 10 se returnează −1: s(10) = 8, iar s(8) = 7 ≠ 10.',
    hint='Scrie o funcție auxiliară s(x) care calculează suma divizorilor proprii în √x pași: pentru fiecare d ≤ √x care divide x adaugi d și x/d (o singură dată dacă d = x/d), plus 1, fără x însuși. Candidatul este m = s(n); n are un prieten exact când m ≠ n și s(m) = n. Atenție: m poate fi mai mare decât n.',
    motiv='Două apeluri ale unei funcții de sumă a divizorilor scrise eficient, divizorul √x numărat o singură dată și capcana numerelor perfecte.',
    code=r'''#include <iostream>
using namespace std;
int s(int x) {
    if (x < 2) return 0;
    int suma = 1;
    for (int d = 2; d <= x / d; d++)
        if (x % d == 0) {
            suma = suma + d;
            if (d != x / d) suma = suma + x / d;
        }
    return suma;
}
int prieten(int n) {
    int m = s(n);
    if (m != n && s(m) == n) return m;
    return -1;
}
''', main='int n;\n    cin >> n;\n    cout << prieten(n);',
    tests=['284', '220', '6', '10', '1184', '1210', '2620', '5020', '28', '2', '6232', '10744', '17296', '1000000', '9363584', '9437056', '8128'] + [str(R.randint(2, 10 ** 7)) for _ in range(3)],
    brute=b_prieten,
    quiz=[
        dict(q='Care este suma divizorilor proprii ai lui 12?', o=['16', '28', '15', '12'], a=0,
             e='1 + 2 + 3 + 4 + 6 = 16 (12 nu se adună).'),
        dict(q='De ce se verifică m ≠ n?', o=['Pentru numerele perfecte, s(n) = n, dar un număr nu e prieten cu el însuși', 'Ca să nu se împartă la 0', 'Pentru că m e mereu mai mare', 'Nu e necesar'], a=0,
             e='Pentru n = 28, m = s(28) = 28 și s(m) = 28 = n, dar prietenele trebuie să fie distincte.'),
    ])


# 3 ------------------------------------------------------------------
def b_multiplu(inp):
    n = int(inp)
    # breadth-first over remainders: the smallest 0/1 number is found level by level
    seen = {1 % n: '1'}
    q = deque([1 % n])
    while q:
        r = q.popleft()
        if r == 0:
            return seen[r]
        for d in '01':
            nr = (r * 10 + int(d)) % n
            if nr not in seen:
                seen[nr] = seen[r] + d
                q.append(nr)
    raise AssertionError


sub(id='3149', title='Cel mai mic multiplu scris doar cu 0 și 1',
    antet='long long multiplu(int n)',
    cerinta='Subprogramul multiplu are un singur parametru, n, prin care primește un număr natural din intervalul [1, 100]. Subprogramul returnează cel mai mic număr natural nenul, multiplu al lui n, care se scrie în baza 10 doar cu cifrele 0 și 1.',
    input='Numărul natural n.', output='Valoarea returnată de multiplu(n).',
    constraints=['1 ≤ n ≤ 100'],
    explicatie='Pentru n = 6 se returnează 1110: numerele scrise cu 0 și 1, în ordine crescătoare, sunt 1, 10, 11, 100, 101, 110, 111, 1000, 1001, 1010, 1011, 1100, 1101, 1110, iar primul care se împarte la 6 este 1110. Pentru n = 99 rezultatul are 18 cifre de 1.',
    hint='Numerele scrise cu 0 și 1, în ordine crescătoare, sunt chiar numerele 1, 2, 3, … scrise în baza 2 și citite apoi ca numere în baza 10. Deci, pentru k = 1, 2, 3, …, construiește x = scrierea binară a lui k citită zecimal și oprește-te la primul x divizibil cu n. Rezultatul poate avea 18 cifre: long long.',
    motiv='Legătura dintre numerele scrise cu 0 și 1 și scrierea în baza 2, care dă o enumerare în ordine crescătoare; depășirea lui int.',
    code=r'''#include <iostream>
using namespace std;
long long multiplu(int n) {
    for (int k = 1; ; k++) {
        long long x = 0, p = 1;
        int y = k;
        while (y > 0) {
            x = x + (y % 2) * p;
            p = p * 10;
            y = y / 2;
        }
        if (x % n == 0) return x;
    }
}
''', main='int n;\n    cin >> n;\n    cout << multiplu(n);',
    tests=['6', '1', '2', '3', '7', '9', '99', '98', '81', '100', '63', '27', '49', '72', '45', '89'],
    brute=b_multiplu,
    quiz=[
        dict(q='Ce număr x construiește subprogramul pentru k = 6?', o=['110', '6', '011', '111'], a=0,
             e='6 în baza 2 este 110, citit în baza 10: o sută zece.'),
        dict(q='Care e cel mai mic multiplu al lui 3 scris doar cu 0 și 1?', o=['111', '1101', '1011', '30'], a=0,
             e='Suma cifrelor trebuie să se împartă la 3, deci sunt necesare trei cifre de 1; cel mai mic este 111.'),
    ])


# 4 ------------------------------------------------------------------
def b_ultimele(inp):
    a, b, k = map(int, inp.split())
    return str(pow(a, b, 10 ** k))


sub(id='3150', title='Ultimele cifre ale unei puteri',
    antet='int ultimele(int a, int b, int k)',
    cerinta='Subprogramul ultimele are trei parametri, a, b și k, prin care primește numere naturale: a ∈ [1, 10⁹], b ∈ [0, 10⁹] și k ∈ [1, 4]. Subprogramul returnează numărul format din ultimele k cifre ale lui aᵇ (fără zerourile de la început, dacă acestea există).\n\nProiectează un subprogram eficient: b poate fi un miliard.',
    input='Numerele a, b și k.', output='Valoarea returnată de ultimele(a, b, k).',
    constraints=['1 ≤ a ≤ 10⁹', '0 ≤ b ≤ 10⁹', '1 ≤ k ≤ 4'],
    explicatie='Pentru a = 2, b = 10 și k = 2 se returnează 24 (2¹⁰ = 1024). Pentru a = 7, b = 4, k = 4 se returnează 2401, iar pentru a = 10, b = 3, k = 3 se returnează 0 (1000 se termină cu 000).',
    hint='Ultimele k cifre sunt restul împărțirii la m = 10ᵏ, iar restul unui produs se poate calcula din resturile factorilor. Folosește exponențierea rapidă: dacă b e par, aᵇ = (a²)^(b/2); dacă e impar, aᵇ = a · aᵇ⁻¹, și reduci modulo m după fiecare înmulțire. Sunt cel mult vreo 60 de pași. Produsele încap în long long.',
    motiv='Calculul modulo pe parcurs (fără a calcula aᵇ) și exponențierea rapidă, cu b de până la un miliard.',
    code=r'''#include <iostream>
using namespace std;
int ultimele(int a, int b, int k) {
    long long m = 1, r = 1, x;
    for (int i = 0; i < k; i++) m = m * 10;
    x = a % m;
    r = r % m;
    while (b > 0) {
        if (b % 2 == 1) r = r * x % m;
        x = x * x % m;
        b = b / 2;
    }
    return r;
}
''', main='int a, b, k;\n    cin >> a >> b >> k;\n    cout << ultimele(a, b, k);',
    tests=['2 10 2', '7 4 4', '10 3 3', '5 0 1', '1 1000000000 4', '999999999 1000000000 4', '2 1000000000 4', '123456789 987654321 3', '3 1 1', '10 1 1', '9999 2 4', '625 5 4'] +
          [f'{R.randint(1, 10 ** 9)} {R.randint(0, 10 ** 9)} {R.randint(1, 4)}' for _ in range(4)],
    brute=b_ultimele,
    quiz=[
        dict(q='Care e ultima cifră a lui 3¹⁰⁰?', o=['1', '3', '9', '7'], a=0,
             e='Ultimele cifre ale puterilor lui 3 se repetă din 4 în 4: 3, 9, 7, 1. 100 se împarte la 4, deci 1.'),
        dict(q='Câte înmulțiri face exponențierea rapidă pentru b = 10⁹, aproximativ?', o=['Cam 60', 'Un miliard', 'Cam 30000', '1000'], a=0,
             e='b se înjumătățește la fiecare pas: log₂(10⁹) ≈ 30 de pași, cu cel mult două înmulțiri fiecare.'),
    ])


# 5 ------------------------------------------------------------------
def b_sterge(inp):
    s = inp.strip()
    c = [int(s[:i] + s[i + 1:]) for i in range(len(s))]
    p = [x for x in c if is_prime(x)]
    return str(max(p)) if p else '-1'


sub(id='3151', title='Cel mai mare prim obținut prin ștergerea unei cifre',
    antet='int sterge(int n)',
    cerinta='Subprogramul sterge are un singur parametru, n, prin care primește un număr natural din intervalul [10, 10⁹]. Subprogramul returnează cel mai mare număr prim care se poate obține ștergând exact o cifră din scrierea lui n (dacă după ștergere numărul începe cu 0, zerourile de la început se ignoră). Dacă niciun număr obținut astfel nu este prim, subprogramul returnează −1.',
    input='Numărul natural n.', output='Valoarea returnată de sterge(n).',
    constraints=['10 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 2371 se obțin 371, 271, 231 și 237; dintre ele, doar 271 este prim (371 = 7 · 53, 231 = 3 · 7 · 11, 237 = 3 · 79), deci se returnează 271. Pentru n = 103 se obțin 3 (din 03), 13 și 10, iar cel mai mare prim este 13.',
    hint='Ștergerea cifrei de pe poziția cu valoarea p (p = 1, 10, 100, …) dă (n / (p · 10)) · p + n % p: partea din stânga cifrei, „lipită” de partea din dreapta. Încearcă toate pozițiile, verifică primalitatea în √x pași și reține maximul. Atenție la p · 10, care pentru n de 10 cifre trece de int.',
    motiv='Formula ștergerii unei cifre cu puteri ale lui 10, combinată cu un test de primalitate eficient și cu cazurile cu zerouri.',
    code=r'''#include <iostream>
using namespace std;
int prim(int x) {
    if (x < 2) return 0;
    for (int d = 2; d <= x / d; d++)
        if (x % d == 0) return 0;
    return 1;
}
int sterge(int n) {
    int best = -1;
    for (long long p = 1; p <= n; p = p * 10) {
        int x = n / (p * 10) * p + n % p;
        if (prim(x) && x > best) best = x;
    }
    return best;
}
''', main='int n;\n    cin >> n;\n    cout << sterge(n);',
    tests=['2371', '103', '10', '22', '1000000000', '999999999', '113', '200', '987654321', '777777773', '11', '307'] + [str(R.randint(10, 10 ** 9)) for _ in range(5)],
    brute=b_sterge,
    quiz=[
        dict(q='Pentru n = 4721 și p = 10 (se șterge cifra zecilor), ce număr se obține?', o=['471', '421', '472', '721'], a=0,
             e='n / 100 = 47, înmulțit cu 10 dă 470, plus n % 10 = 1: 471. Cifra 2 a dispărut.'),
        dict(q='Ce returnează sterge(40)?', o=['−1', '4', '0', '2'], a=0,
             e='Se obțin 0 și 4, niciunul prim.'),
    ])


# 6 ------------------------------------------------------------------
def b_pal(inp):
    s = inp.strip()
    if len(s) <= 7:
        best = -1
        for p in set(itertools.permutations(s)):
            if p[0] != '0' and p == p[::-1]:
                best = max(best, int(''.join(p)))
        return str(best)
    f = [s.count(str(d)) for d in range(10)]
    odd = [d for d in range(10) if f[d] % 2]
    if len(odd) > 1:
        return '-1'
    half = ''.join(str(d) * (f[d] // 2) for d in range(9, -1, -1))
    if half and half[0] == '0':
        return '-1'
    return str(int(half + (str(odd[0]) if odd else '') + half[::-1]))


sub(id='3152', title='Cel mai mare palindrom din cifrele unui număr',
    antet='long long palindrom(int n)',
    cerinta='Subprogramul palindrom are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează cel mai mare număr palindrom care se poate scrie folosind toate cifrele lui n, fiecare de câte ori apare în n, fără ca scrierea să înceapă cu 0. Dacă nu se poate scrie niciun astfel de palindrom, subprogramul returnează −1.',
    input='Numărul natural n.', output='Valoarea returnată de palindrom(n).',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 1322113 se returnează 3211123. Pentru n = 123 se returnează −1 (trei cifre apar de un număr impar de ori). Pentru n = 100 se returnează −1: singurul palindrom ar fi 010, care începe cu 0.',
    hint='Un palindrom folosește cifrele în perechi, simetric, plus cel mult o cifră la mijloc: deci cel mult o cifră poate apărea de un număr impar de ori. Ca palindromul să fie cât mai mare, prima jumătate conține cifrele de la 9 spre 0 (fiecare de f[c] / 2 ori), urmează cifra impară (dacă există), apoi prima jumătate în oglindă. Dacă prima jumătate începe cu 0, nu există soluție (doar zerourile sunt în perechi).',
    motiv='Condiția de existență prin paritatea frecvențelor, construcția simetrică cu cifrele mari în exterior și cazul în care palindromul ar începe cu 0.',
    code=r'''#include <iostream>
using namespace std;
long long palindrom(int n) {
    int f[10] = {0}, impar = -1, nimp = 0;
    while (n > 0) {
        f[n % 10]++;
        n = n / 10;
    }
    for (int c = 0; c <= 9; c++)
        if (f[c] % 2 == 1) {
            impar = c;
            nimp++;
        }
    if (nimp > 1) return -1;
    int h[10], k = 0;
    for (int c = 9; c >= 0; c--)
        for (int i = 0; i < f[c] / 2; i++) {
            h[k] = c;
            k++;
        }
    if (k > 0 && h[0] == 0) return -1;
    long long r = 0;
    for (int i = 0; i < k; i++) r = r * 10 + h[i];
    if (impar != -1) r = r * 10 + impar;
    for (int i = k - 1; i >= 0; i--) r = r * 10 + h[i];
    return r;
}
''', main='int n;\n    cin >> n;\n    cout << palindrom(n);',
    tests=['1322113', '123', '100', '1', '1000000000', '10', '1001', '900009', '112233445', '555555555', '987789', '200', '2002', '100100', '7700', '9898989'] + [str(R.randint(1, 10 ** 7)) for _ in range(3)],
    brute=b_pal,
    quiz=[
        dict(q='Ce returnează palindrom(55441)?', o=['54145', '45154', '−1', '55144'], a=0,
             e='Perechile 5 5 și 4 4, iar 1 la mijloc: jumătatea mare 54, apoi 1, apoi 45.'),
        dict(q='Câte cifre pot apărea de un număr impar de ori, ca palindromul să existe?', o=['Cel mult una', 'Niciuna', 'Exact două', 'Oricâte'], a=0,
             e='Cifrele se folosesc simetric, în perechi; doar cifra din mijloc (dacă lungimea e impară) poate rămâne fără pereche.'),
    ])


# 7 ------------------------------------------------------------------
def b_fractii(inp):
    n = int(inp)
    phi = list(range(n + 1))
    for i in range(2, n + 1):
        if phi[i] == i:
            for j in range(i, n + 1, i):
                phi[j] -= phi[j] // i
    got = sum(phi[2:])
    if n <= 60:
        assert got == sum(1 for b in range(2, n + 1) for a in range(1, b) if math.gcd(a, b) == 1)
    return str(got)


sub(id='3153', title='Fracțiile ireductibile subunitare',
    antet='long long fractii(int n)',
    cerinta='Subprogramul fractii are un singur parametru, n, prin care primește un număr natural din intervalul [2, 10⁵]. Subprogramul returnează câte fracții a/b, cu 1 ≤ a < b ≤ n, sunt ireductibile (cmmdc(a, b) = 1).\n\nProiectează un subprogram eficient: verificarea cmmdc-ului pentru fiecare pereche (a, b) este prea lentă pentru n = 10⁵.',
    input='Numărul natural n.', output='Valoarea returnată de fractii(n).',
    constraints=['2 ≤ n ≤ 10⁵'],
    explicatie='Pentru n = 5 se returnează 9: 1/2, 1/3, 2/3, 1/4, 3/4, 1/5, 2/5, 3/5, 4/5.',
    hint='Pentru un numitor b fixat, numărătorii buni sunt numerele mai mici decât b și prime cu b. Numărul lor, φ(b), se calculează din descompunerea lui b în factori primi: pornești de la φ = b și, pentru fiecare prim p care divide b, faci φ = φ / p · (p − 1). Rezultatul este φ(2) + φ(3) + … + φ(n), care poate depăși int.',
    motiv='Trecerea de la perechi la „câți numărători are fiecare numitor” și calculul lui φ(b) din factorii primi, în loc de n² calcule de cmmdc.',
    code=r'''#include <iostream>
using namespace std;
long long fractii(int n) {
    long long total = 0;
    for (int b = 2; b <= n; b++) {
        int x = b, phi = b;
        for (int d = 2; d * d <= x; d++)
            if (x % d == 0) {
                phi = phi / d * (d - 1);
                while (x % d == 0) x = x / d;
            }
        if (x > 1) phi = phi / x * (x - 1);
        total = total + phi;
    }
    return total;
}
''', main='int n;\n    cin >> n;\n    cout << fractii(n);',
    tests=['5', '2', '3', '10', '30', '60', '100', '1000', '12345', '99991', '100000', '65536', '50000'] + [str(R.randint(2, 10 ** 5)) for _ in range(3)],
    brute=b_fractii,
    quiz=[
        dict(q='Câte fracții ireductibile subunitare au numitorul 12?', o=['4', '11', '6', '5'], a=0,
             e='Numărătorii primi cu 12: 1, 5, 7, 11. φ(12) = 12 · (1 − 1/2) · (1 − 1/3) = 4.'),
        dict(q='De ce rezultatul se ține în long long?', o=['Pentru n = 10⁵ sunt peste 3 miliarde de fracții', 'Pentru că φ e mare', 'Pentru că b e long long', 'Nu e necesar'], a=0,
             e='Suma crește cam ca 3n²/π² ≈ 3 · 10⁹ pentru n = 10⁵, peste limita lui int.'),
    ])


# 8 ------------------------------------------------------------------
def b_patrate(inp):
    n = int(inp)
    c, x = 0, 0
    while 2 * x * x <= n:
        y = math.isqrt(n - x * x)
        if y * y == n - x * x:
            c += 1
        x += 1
    return str(c)


sub(id='3154', title='Scrierea ca sumă de două pătrate',
    antet='int patrate(int n)',
    cerinta='Subprogramul patrate are un singur parametru, n, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează numărul de perechi de numere naturale (x, y), cu x ≤ y, pentru care x² + y² = n.\n\nProiectează un subprogram eficient din punctul de vedere al timpului de executare.',
    input='Numărul natural n.', output='Valoarea returnată de patrate(n).',
    constraints=['1 ≤ n ≤ 10⁹'],
    explicatie='Pentru n = 50 se returnează 2: 1² + 7² = 5² + 5² = 50. Pentru n = 25 se returnează 2: 0² + 5² și 3² + 4². Pentru n = 3 se returnează 0.',
    hint='Pentru x ≤ y avem 2x² ≤ n, deci x merge doar până la √(n / 2). Pentru fiecare x, y trebuie să fie rădăcina pătrată exactă a lui n − x². Calculează y = (int) sqrt(n − x²), apoi corectează-l (cât timp y · y > n − x², y scade; cât timp (y + 1)² ≤ n − x², y crește), pentru că sqrt lucrează cu numere reale și poate greși cu o unitate. Folosește long long pentru pătrate.',
    motiv='Reducerea la o singură buclă până la √(n/2), verificarea de pătrat perfect sigură (sqrt cu corecție) și perechile cu x = y sau x = 0.',
    code=r'''#include <iostream>
#include <cmath>
using namespace std;
int patrate(int n) {
    int nr = 0;
    for (long long x = 0; 2 * x * x <= n; x++) {
        long long r = n - x * x;
        long long y = (long long) sqrt((double) r);
        while (y * y > r) y--;
        while ((y + 1) * (y + 1) <= r) y++;
        if (y * y == r) nr++;
    }
    return nr;
}
''', main='int n;\n    cin >> n;\n    cout << patrate(n);',
    tests=['50', '25', '3', '1', '2', '1000000000', '999999999', '5525', '1105', '65', '325', '999950884', '4', '8', '442225', '612243125'] + [str(R.randint(1, 10 ** 9)) for _ in range(3)],
    brute=b_patrate,
    quiz=[
        dict(q='În câte moduri se scrie 65 ca x² + y², x ≤ y?', o=['2', '1', '4', '0'], a=0,
             e='1² + 8² = 4² + 7² = 65.'),
        dict(q='De ce y se corectează după sqrt?', o=['sqrt calculează cu numere reale și poate da cu o unitate mai puțin sau mai mult', 'Pentru că y poate fi negativ', 'Ca să fie mai rapid', 'Nu e necesar'], a=0,
             e='De exemplu, sqrt(25) poate da 4.9999999, iar conversia la întreg ar da 4.'),
    ])


# 9 ------------------------------------------------------------------
def b_dupa(inp):
    z, l, a, k = map(int, inp.split())
    d = datetime.date(a, l, z) + datetime.timedelta(days=k)
    return f'{d.day} {d.month} {d.year}'


def dupa_test():
    a = R.randint(1900, 2100)
    l = R.randint(1, 12)
    z = R.randint(1, calendar.monthrange(a, l)[1])
    return f'{z} {l} {a} {R.choice([R.randint(0, 400), R.randint(0, 100000)])}'


sub(id='3155', title='Data de peste k zile',
    antet='void dupa(int &z, int &l, int &a, int k)',
    cerinta='Subprogramul dupa are patru parametri:\n• z, l și a, prin care primește o dată calendaristică corectă (ziua, luna, anul, cu a ∈ [1900, 2100]) și prin care furnizează data care urmează după k zile;\n• k, un număr natural din intervalul [0, 10⁵].\nUn an este bisect dacă se împarte exact la 4 și nu la 100, sau dacă se împarte exact la 400.',
    input='Numerele z, l, a, k.', output='Data obținută: ziua, luna și anul, separate prin câte un spațiu.',
    constraints=['data este corectă, a ∈ [1900, 2100]', '0 ≤ k ≤ 10⁵'],
    explicatie='Pentru 28 2 2024 și k = 2 se obține 1 3 2024 (2024 e bisect: 29 februarie, apoi 1 martie). Pentru 31 12 2099 și k = 60 se obține 1 3 2100: anul 2100 nu e bisect.',
    hint='Mergi zi cu zi nu e greșit (10⁵ pași), dar e mai curat să sari luni întregi: cât timp k depășește zilele rămase din luna curentă (zilele lunii − z), treci la ziua 1 a lunii următoare, scăzând zilele sărite, și treci și la anul următor după decembrie. Recalculează februarie pentru fiecare an nou. La final z = z + k.',
    motiv='Trei parametri prin referință actualizați împreună, trecerea peste luni și ani și regula completă a anilor bisecți, recalculată la fiecare an.',
    code=r'''#include <iostream>
using namespace std;
int zileLuna(int l, int a) {
    if (l == 2) {
        if ((a % 4 == 0 && a % 100 != 0) || a % 400 == 0) return 29;
        return 28;
    }
    if (l == 4 || l == 6 || l == 9 || l == 11) return 30;
    return 31;
}
void dupa(int &z, int &l, int &a, int k) {
    while (k > zileLuna(l, a) - z) {
        k = k - (zileLuna(l, a) - z + 1);
        z = 1;
        l++;
        if (l == 13) {
            l = 1;
            a++;
        }
    }
    z = z + k;
}
''', main='int z, l, a, k;\n    cin >> z >> l >> a >> k;\n    dupa(z, l, a, k);\n    cout << z << " " << l << " " << a;',
    tests=['28 2 2024 2', '31 12 2099 60', '1 1 2000 0', '1 1 2000 365', '1 1 2001 365', '28 2 1900 1', '28 2 2000 1', '31 1 2023 29', '15 8 1999 100000', '1 3 2100 100000', '31 12 2100 1'] +
          [dupa_test() for _ in range(5)],
    brute=b_dupa,
    quiz=[
        dict(q='Ce dată urmează la 3 zile după 30 decembrie 2023?', o=['2 1 2024', '33 12 2023', '3 1 2024', '1 1 2024'], a=0,
             e='31 decembrie, 1 ianuarie, 2 ianuarie 2024.'),
        dict(q='De ce zileLuna primește și anul?', o=['Februarie are 28 sau 29 de zile, după an', 'Pentru că lunile au nume', 'Ca să se poată schimba anul', 'Nu e necesar'], a=0,
             e='Fără an nu se poate ști dacă februarie are 29 de zile.'),
    ])


# 10 -----------------------------------------------------------------
def b_fara0(inp):
    k = int(inp)
    if k <= 3000:
        c, x = 0, 0
        while c < k:
            x += 1
            if '0' not in str(x):
                c += 1
        return str(x)
    d = ''
    while k > 0:
        d = str((k - 1) % 9 + 1) + d
        k = (k - 1) // 9
    return d


sub(id='3156', title='Al k-lea număr fără cifra 0',
    antet='long long fara0(int k)',
    cerinta='Se consideră șirul numerelor naturale nenule care nu conțin cifra 0, în ordine crescătoare: 1, 2, …, 9, 11, 12, …, 19, 21, … Subprogramul fara0 are un singur parametru, k, prin care primește un număr natural din intervalul [1, 10⁹]. Subprogramul returnează al k-lea termen al acestui șir.\n\nProiectează un subprogram eficient: parcurgerea numerelor unul câte unul este prea lentă pentru k mare.',
    input='Numărul natural k.', output='Valoarea returnată de fara0(k).',
    constraints=['1 ≤ k ≤ 10⁹'],
    explicatie='Pentru k = 10 se returnează 11, pentru k = 18 se returnează 19, iar pentru k = 91 se returnează 111: înaintea lui sunt 9 numere de o cifră și 81 de două cifre.',
    hint='Este o scriere „în baza 9” cu cifrele 1, …, 9 în loc de 0, …, 8. Ultima cifră a termenului k este (k − 1) % 9 + 1, iar restul cifrelor sunt cele ale termenului (k − 1) / 9 (dacă acesta e nenul). Construiește numărul de la ultima cifră spre prima, cu un multiplicator p = 1, 10, 100, … Rezultatul are cel mult 10 cifre: long long.',
    motiv='Recunoașterea unei numerații în baza 9 cu cifre de la 1 la 9 și corecția k − 1 la fiecare pas, fără de care rezultatul ar conține 0.',
    code=r'''#include <iostream>
using namespace std;
long long fara0(int k) {
    long long r = 0, p = 1;
    while (k > 0) {
        r = r + ((k - 1) % 9 + 1) * p;
        p = p * 10;
        k = (k - 1) / 9;
    }
    return r;
}
''', main='int k;\n    cin >> k;\n    cout << fara0(k);',
    tests=['10', '18', '82', '1', '9', '90', '91', '2000', '820', '1000000000', '387420489', '43046721', '999999999', '2999'] + [str(R.randint(1, 10 ** 9)) for _ in range(4)],
    brute=b_fara0,
    quiz=[
        dict(q='Care este al 20-lea număr fără cifra 0?', o=['22', '21', '20', '29'], a=0,
             e='Primele 9 sunt 1–9, apoi 11–19 (9 numere): al 18-lea e 19, al 19-lea 21, al 20-lea 22.'),
        dict(q='Câte numere de trei cifre nu conțin cifra 0?', o=['729', '900', '648', '999'], a=0,
             e='Fiecare dintre cele trei cifre are 9 variante: 9³ = 729.'),
    ])
