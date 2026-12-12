# Chapter 8, Subiectul III.2: strings and matrices two steps above the papers, BAC material only
import random

R = random.Random(3157)
P = []


def prog(**k):
    k['kind'] = 'prog'
    P.append(k)


def words(n, alphabet='abc', lo=1, hi=4):
    return [''.join(R.choice(alphabet) for _ in range(R.randint(lo, hi))) for _ in range(n)]


def text(ws, limit=255):
    s = ' '.join(ws)
    while len(s) > limit:
        s = s.rsplit(' ', 1)[0]
    return s


def mat_in(a):
    return f'{len(a)} {len(a[0])}\n' + '\n'.join(' '.join(map(str, r)) for r in a)


def rmat(n, m, lo, hi):
    return [[R.randint(lo, hi) for _ in range(m)] for _ in range(n)]


def read_mat(inp):
    t = list(map(int, inp.split()))
    n, m = t[0], t[1]
    return n, m, [t[2 + i * m: 2 + (i + 1) * m] for i in range(n)]


# 1 ------------------------------------------------------------------
def b_vig(inp):
    t, key = inp.split('\n')[:2]
    key, out, j = key.strip(), [], 0
    for c in t:
        if c == ' ':
            out.append(c)
        else:
            out.append(chr((ord(c) - 97 + ord(key[j % len(key)]) - 97) % 26 + 97))
            j += 1
    return ''.join(out)


prog(id='3157', title='Cifrul cu cheie',
     cerinta='Un text are cel mult 255 de caractere, iar cuvintele lui sunt formate din litere mici ale alfabetului englez și sunt separate prin câte un spațiu. O cheie este un cuvânt de cel mult 20 de litere mici. Textul se criptează astfel: literele textului, luate în ordine și sărind peste spații, se pun în corespondență cu literele cheii, reluate de la început ori de câte ori e nevoie; fiecare literă a textului se înlocuiește cu litera aflată cu atâtea poziții mai departe în alfabet cât este poziția literei corespunzătoare din cheie (a = 0, b = 1, …, z = 25), alfabetul fiind considerat circular (după z urmează a). Spațiile rămân pe loc.\n\nScrie un program C/C++ care citește de la tastatură textul, apoi, pe rândul următor, cheia, și afișează pe ecran textul criptat.',
     input='Textul, pe o linie, apoi cheia, pe linia următoare.', output='Textul criptat.',
     constraints=['textul are cel mult 255 de caractere', 'cheia are între 1 și 20 de litere mici'],
     explicatie='Pentru textul „ana are mere” și cheia „bac”, literele a n a a r e m e r e se potrivesc cu b a c b a c b a c b; a + b = b, n + a = n, a + c = c, a + b = b, r + a = r, e + c = g, m + b = n, e + a = e, r + c = t, e + b = f. Se afișează „bnc brg netf”.',
     hint='Ține un indice j în cheie, separat de indicele din text, care crește doar când caracterul din text este literă; folosește j % lungimea cheii. Noua literă este \'a\' + (s[i] − \'a\' + cheie[j] − \'a\') % 26.',
     motiv='Doi indici independenți (în text și în cheie), unul circular, spațiile care nu consumă litere din cheie și aritmetica circulară pe alfabet.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[256], k[21];
    cin.getline(s, 256);
    cin >> k;
    int lk = strlen(k), j = 0;
    for (int i = 0; s[i]; i++)
        if (s[i] != ' ') {
            s[i] = 'a' + (s[i] - 'a' + k[j % lk] - 'a') % 26;
            j++;
        }
    cout << s;
    return 0;
}
''',
     tests=['ana are mere\nbac', 'z\nb', 'abc\na', 'xyz xyz\nzz', 'bacalaureat\nkey', 'a b c d e\nbc'] +
           [text(words(R.randint(10, 60), 'abcdefghijklmnopqrstuvwxyz', 1, 8)) + '\n' + ''.join(R.choice('abcdefghijklmnopqrstuvwxyz') for _ in range(R.randint(1, 20))) for _ in range(6)],
     brute=b_vig,
     quiz=[
         dict(q='Ce devine litera y cu litera de cheie d?', o=['b', 'c', 'z', 'a'], a=0,
              e='y are poziția 24, d are 3: (24 + 3) % 26 = 1, adică b.'),
         dict(q='De ce indicele în cheie nu este i % lungimea cheii?', o=['Spațiile nu consumă litere din cheie, deci j și i se decalează', 'Pentru că cheia e mai scurtă', 'Ca să nu iasă din șir', 'Ar fi același lucru'], a=0,
              e='După fiecare spațiu, i crește, dar j nu; de aceea e nevoie de un indice separat.'),
     ])


# 2 ------------------------------------------------------------------
def b_alin(inp):
    L, t = inp.split('\n')[:2]
    L = int(L)
    lines, cur = [], ''
    for w in t.split():
        if not cur:
            cur = w
        elif len(cur) + 1 + len(w) <= L:
            cur += ' ' + w
        else:
            lines.append(cur)
            cur = w
    lines.append(cur)
    return '\n'.join([str(len(lines))] + ['*' * (L - len(x)) + x for x in lines])


def alin_test():
    ws = words(R.randint(5, 50), 'abcdefgh', 1, 9)
    t = text(ws)
    return f'{R.randint(max(map(len, t.split())), 40)}\n{t}'


prog(id='3158', title='Textul aliniat la dreapta',
     cerinta='Se citește de la tastatură un număr natural L, apoi, pe rândul următor, un text de cel mult 255 de caractere, cu cuvinte formate din litere mici ale alfabetului englez, separate prin câte un spațiu. Niciun cuvânt nu are mai mult de L litere, iar L ≤ 100. Textul se așază pe rânduri de câte cel mult L caractere: se pun pe primul rând cât mai multe cuvinte (în ordinea din text, separate prin câte un spațiu), apoi pe al doilea rând și așa mai departe. Fiecare rând se aliniază la dreapta, completându-l la stânga cu caractere * până la exact L caractere.\n\nScrie un program C/C++ care afișează pe ecran numărul de rânduri, apoi rândurile obținute, fiecare pe câte o linie.',
     input='L, apoi textul.', output='Numărul de rânduri, apoi rândurile.',
     constraints=['1 ≤ L ≤ 100', 'niciun cuvânt nu are mai mult de L litere', 'textul are cel mult 255 de caractere'],
     explicatie='Pentru L = 10 și textul „ana are mere si pere multe” se afișează 3, apoi „***ana are”, „***mere si” și „pere multe”: „ana are mere” ar avea 12 caractere, la fel „mere si pere”, iar „pere multe” are exact 10.',
     hint='Construiește rândul curent într-un șir. Un cuvânt nou încape dacă lungimea rândului + 1 (spațiul) + lungimea cuvântului ≤ L; altfel rândul se termină, se păstrează (sau se afișează) și cuvântul începe un rând nou. Numărul de rânduri trebuie afișat primul, deci fie păstrezi rândurile într-un tablou de șiruri, fie faci o primă trecere doar pentru numărare.',
     motiv='Împărțirea greedy pe rânduri, condiția „încape” cu spațiul inclus, completarea la stânga și numărul de rânduri cerut înaintea rândurilor.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    int L, k = 0;
    char s[256], r[130][101];
    cin >> L;
    cin.get();
    cin.getline(s, 256);
    r[0][0] = 0;
    char *p = strtok(s, " ");
    while (p != NULL) {
        int lr = strlen(r[k]);
        if (lr == 0) strcpy(r[k], p);
        else if (lr + 1 + (int) strlen(p) <= L) {
            strcat(r[k], " ");
            strcat(r[k], p);
        } else {
            k++;
            strcpy(r[k], p);
        }
        p = strtok(NULL, " ");
    }
    cout << k + 1 << "\n";
    for (int i = 0; i <= k; i++) {
        for (int j = strlen(r[i]); j < L; j++) cout << '*';
        cout << r[i] << "\n";
    }
    return 0;
}
''',
     tests=['10\nana are mere si pere multe', '5\nabcde', '100\nun singur rand', '1\na b c', '3\nab c d ef', '7\nbac la info'] + [alin_test() for _ in range(6)] + [f'9\n{text(words(80, "abc", 1, 9))}'],
     brute=b_alin,
     quiz=[
         dict(q='Rândul curent are 7 caractere și L = 12. Încape cuvântul „mere”?', o=['Da: 7 + 1 + 4 = 12', 'Nu: 7 + 4 + 1 = 12 > 11', 'Nu: rândul e plin', 'Da, dar fără spațiu'], a=0,
              e='Rândul devine exact L = 12 caractere, ceea ce e permis.'),
         dict(q='Cu câte * se completează rândul „si pere” pentru L = 10?', o=['3', '2', '0', '7'], a=0,
              e='„si pere” are 7 caractere, deci lipsesc 3.'),
     ])


# 3 ------------------------------------------------------------------
def b_lcp(inp):
    w = inp.split()
    best = None
    for i in range(len(w)):
        for j in range(i + 1, len(w)):
            k = 0
            while k < min(len(w[i]), len(w[j])) and w[i][k] == w[j][k]:
                k += 1
            p = w[i][:k]
            if k and (best is None or k > len(best) or (k == len(best) and p < best)):
                best = p
    return f'{len(best)} {best}' if best else 'nu exista'


prog(id='3159', title='Cel mai lung prefix comun a două cuvinte',
     cerinta='Un text are cel mult 255 de caractere, iar cuvintele lui sunt formate din litere mici ale alfabetului englez și sunt separate prin câte un spațiu. Scrie un program C/C++ care citește de la tastatură un text de tipul precizat și afișează pe ecran lungimea celui mai lung prefix comun a două cuvinte aflate pe poziții diferite în text și prefixul însuși, separate printr-un spațiu. Dacă există mai multe astfel de prefixe de lungime maximă, se afișează cel mai mic în ordine alfabetică. Dacă nicio pereche de cuvinte nu are un prefix comun nevid, se afișează mesajul nu exista.',
     input='Textul, pe o linie.', output='Lungimea și prefixul, sau mesajul nu exista.',
     constraints=['textul are cel mult 255 de caractere', 'cuvintele sunt separate prin câte un spațiu'],
     explicatie='Pentru textul „informatica matematica info inform mate” se afișează „6 inform”: informatica și inform au prefixul comun inform (6 litere); matematica și mate au doar 4, iar info și inform 4.',
     hint='Pune cuvintele într-un tablou. Pentru fiecare pereche (i, j), i < j, numără câte litere de la început coincid. Păstrează lungimea maximă și prefixul (copiezi primele k caractere și pui terminatorul); la egalitate de lungime compară prefixele cu strcmp.',
     motiv='Toate perechile de cuvinte, prefixul comun calculat caracter cu caracter, copierea unui prefix cu terminator și departajarea alfabetică.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[256], w[130][256], best[256] = "", p[256];
    int n = 0, lmax = 0;
    cin.getline(s, 256);
    char *t = strtok(s, " ");
    while (t != NULL) {
        strcpy(w[n], t);
        n++;
        t = strtok(NULL, " ");
    }
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++) {
            int k = 0;
            while (w[i][k] && w[i][k] == w[j][k]) k++;
            for (int c = 0; c < k; c++) p[c] = w[i][c];
            p[k] = 0;
            if (k > 0 && (k > lmax || (k == lmax && strcmp(p, best) < 0))) {
                lmax = k;
                strcpy(best, p);
            }
        }
    if (lmax == 0) cout << "nu exista";
    else cout << lmax << " " << best;
    return 0;
}
''',
     tests=['informatica matematica info inform mate', 'a', 'abc def ghi', 'ab ab', 'ca cb ab ac', 'bac bacalaureat bacterie bacon', 'x xy xyz xyzw', 'zz zy yz yy'] +
           [text(words(R.randint(8, 60), 'ab', 1, 8)) for _ in range(4)] + [text(words(40, 'abcdefghij', 2, 6))],
     brute=b_lcp,
     quiz=[
         dict(q='Pentru textul „cal car cap mac mal” ce se afișează?', o=['2 ca', '2 ma', '3 cal', 'nu exista'], a=0,
              e='Perechile cu prefix de lungime 2 sunt din ca… și din ma…; alfabetic, ca < ma.'),
         dict(q='De ce, după ce se copiază primele k caractere în p, se scrie p[k] = 0?', o=['Ca șirul p să se termine după cele k caractere', 'Ca să șteargă prefixul', 'Pentru că k e 0', 'Nu e necesar'], a=0,
              e='Fără terminator, p ar continua cu ce a rămas în memorie de la un prefix mai lung, copiat înainte.'),
     ])


# 4 ------------------------------------------------------------------
def b_rot(inp):
    n, m, a = read_mat(inp)
    return '\n'.join(' '.join(str(a[n - 1 - i][j]) for i in range(n)) for j in range(m))


prog(id='3160', title='Rotirea unei matrice cu 90°',
     cerinta='Scrie un program C/C++ care citește de la tastatură două numere naturale n și m (n, m ∈ [1, 50]) și elementele unui tablou bidimensional cu n linii și m coloane, numere naturale din intervalul [0, 10⁴]. Programul construiește în memorie tabloul obținut prin rotirea celui inițial cu 90° în sensul acelor de ceasornic (acesta are m linii și n coloane) și îl afișează pe ecran, câte o linie a tabloului pe câte o linie a ecranului, cu elementele separate prin câte un spațiu.',
     input='n și m, apoi elementele tabloului, linie cu linie.', output='Tabloul rotit.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt din [0, 10⁴]'],
     explicatie='Pentru tabloul cu liniile 1 2 3 / 4 5 6 se afișează 4 1 / 5 2 / 6 3: prima coloană, citită de jos în sus, devine prima linie.',
     hint='În tabloul rotit b, linia j este coloana j a lui a citită de jos în sus: b[j][i] = a[n − 1 − i][j], pentru j de la 0 la m − 1 și i de la 0 la n − 1. Echivalent, elementul a[i][j] ajunge în b[j][n − 1 − i]. Verifică formula pe un colț, de exemplu a[n − 1][0] trebuie să ajungă în b[0][0].',
     motiv='Formula de transformare a indicilor pentru o rotire, cu dimensiunile schimbate (m linii, n coloane), unde o greșeală dă rotirea în sens invers sau o oglindire.',
     code=r'''#include <iostream>
using namespace std;
int main() {
    int n, m, a[50][50], b[50][50];
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) cin >> a[i][j];
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) b[j][n - 1 - i] = a[i][j];
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) cout << b[i][j] << " ";
        cout << "\n";
    }
    return 0;
}
''',
     tests=['2 3\n1 2 3\n4 5 6', '1 1\n9', '1 4\n1 2 3 4', '4 1\n1\n2\n3\n4', '3 3\n1 2 3\n4 5 6\n7 8 9'] + [mat_in(rmat(n, m, 0, 10000)) for n, m in ((2, 5), (5, 2), (7, 7), (50, 50), (13, 41), (50, 1))],
     brute=b_rot,
     quiz=[
         dict(q='Unde ajunge a[0][0] după rotire, pentru un tablou cu n = 4 linii?', o=['b[0][3]', 'b[0][0]', 'b[3][0]', 'b[3][3]'], a=0,
              e='a[i][j] ajunge în b[j][n − 1 − i]: b[0][3], colțul din dreapta sus.'),
         dict(q='Câte linii are tabloul rotit al unui tablou cu 3 linii și 5 coloane?', o=['5', '3', '15', '8'], a=0,
              e='Coloanele devin linii: 5 linii a câte 3 elemente.'),
     ])


# 5 ------------------------------------------------------------------
def b_com(inp):
    n, m, a = read_mat(inp)
    s = set(a[0])
    for r in a[1:]:
        s &= set(r)
    return ' '.join(map(str, sorted(s))) if s else 'nu exista'


prog(id='3161', title='Valorile comune tuturor liniilor',
     cerinta='Scrie un program C/C++ care citește de la tastatură două numere naturale n și m (n, m ∈ [1, 100]) și elementele unui tablou bidimensional cu n linii și m coloane, numere naturale din intervalul [0, 10⁴]. Programul afișează pe ecran, în ordine strict crescătoare, separate prin câte un spațiu, valorile care apar pe fiecare linie a tabloului. Dacă nu există nicio astfel de valoare, se afișează mesajul nu exista.\n\nProiectează o soluție eficientă din punctul de vedere al timpului de executare.',
     input='n și m, apoi elementele tabloului, linie cu linie.', output='Valorile comune sau mesajul nu exista.',
     constraints=['1 ≤ n, m ≤ 100', 'elementele sunt din [0, 10⁴]'],
     explicatie='Pentru tabloul cu liniile 3 5 3 8 / 8 3 1 1 / 7 3 8 2 se afișează 3 8.',
     hint='Ține un vector nr[0..10⁴]: nr[v] = pe câte linii a apărut v. Ca o valoare care apare de mai multe ori pe aceeași linie să nu fie numărată de mai multe ori, ține și ultim[v] = ultima linie pe care a fost numărată. La final, afișezi valorile v cu nr[v] = n, de la 0 la 10⁴, deci deja în ordine crescătoare.',
     motiv='Un vector de frecvență pe linii, nu pe apariții, cu marcajul „ultima linie numărată” care evită dublurile de pe aceeași linie; ordinea crescătoare vine gratis.',
     code=r'''#include <iostream>
using namespace std;
int nr[10001], ultim[10001];
int main() {
    int n, m, x, gasit = 0;
    cin >> n >> m;
    for (int v = 0; v <= 10000; v++) ultim[v] = -1;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) {
            cin >> x;
            if (ultim[x] != i) {
                ultim[x] = i;
                nr[x]++;
            }
        }
    for (int v = 0; v <= 10000; v++)
        if (nr[v] == n) {
            cout << v << " ";
            gasit = 1;
        }
    if (gasit == 0) cout << "nu exista";
    return 0;
}
''',
     tests=['3 4\n3 5 3 8\n8 3 1 1\n7 3 8 2', '1 1\n0', '1 5\n5 5 4 4 3', '2 2\n1 2\n3 4', '3 2\n7 7\n7 7\n7 7', '2 3\n10000 0 5\n0 10000 6'] +
           [mat_in(rmat(n, m, 0, v)) for n, m, v in ((4, 6, 8), (10, 10, 20), (30, 50, 40), (100, 100, 150), (100, 100, 10000), (5, 100, 30))],
     brute=b_com,
     quiz=[
         dict(q='Pentru liniile 2 2 4 / 2 4 4 / 4 5 6, ce se afișează?', o=['4', '2 4', '2', 'nu exista'], a=0,
              e='2 lipsește de pe linia a treia; doar 4 apare pe toate.'),
         dict(q='Ce s-ar întâmpla fără vectorul ultim?', o=['O valoare repetată pe aceeași linie ar fi numărată de mai multe ori', 'Programul n-ar compila', 'Valorile n-ar fi în ordine', 'Nimic'], a=0,
              e='De exemplu, pe 2 linii, valoarea 5 de două ori pe prima linie ar ajunge la nr = 2 fără să apară pe a doua.'),
     ])


# 6 ------------------------------------------------------------------
def primes(k):
    p, x = [], 2
    while len(p) < k:
        if all(x % q for q in p if q * q <= x):
            p.append(x)
        x += 1
    return p


def b_spir(inp):
    n, m = map(int, inp.split())
    a = [[0] * m for _ in range(n)]
    pr = iter(primes(n * m))
    top, bot, l, r = 0, n - 1, 0, m - 1
    while top <= bot and l <= r:
        for j in range(l, r + 1):
            a[top][j] = next(pr)
        for i in range(top + 1, bot + 1):
            a[i][r] = next(pr)
        if top < bot:
            for j in range(r - 1, l - 1, -1):
                a[bot][j] = next(pr)
        if l < r:
            for i in range(bot - 1, top, -1):
                a[i][l] = next(pr)
        top, bot, l, r = top + 1, bot - 1, l + 1, r - 1
    return '\n'.join(' '.join(map(str, row)) for row in a)


prog(id='3162', title='Spirala numerelor prime',
     cerinta='Scrie un program C/C++ care citește de la tastatură două numere naturale n și m (n, m ∈ [1, 20]) și construiește în memorie un tablou bidimensional cu n linii și m coloane, completat în spirală cu numerele prime, în ordine crescătoare: 2 în colțul din stânga sus, apoi spre dreapta pe prima linie, în jos pe ultima coloană, spre stânga pe ultima linie, în sus pe prima coloană, apoi la fel pe chenarul următor, până se completează tot tabloul. Programul afișează tabloul, câte o linie a tabloului pe câte o linie a ecranului, cu elementele separate prin câte un spațiu.',
     input='n și m.', output='Tabloul completat.',
     constraints=['1 ≤ n, m ≤ 20'],
     explicatie='Pentru n = 3 și m = 4 se afișează 2 3 5 7 / 29 31 37 11 / 23 19 17 13: chenarul exterior primește 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, iar în mijloc rămân două poziții, pentru 31 și 37.',
     hint='Combină două lucruri cunoscute: generarea numerelor prime pe rând (o funcție prim(x) și un x care crește până la următorul prim) și completarea în spirală cu patru margini (sus, jos, stânga, dreapta), cu verificările sus < jos și stânga < dreapta, ca o linie sau o coloană rămasă singură să nu fie completată de două ori.',
     motiv='Parcurgerea în spirală la scriere, nu la citire, cu toate cazurile de margine, combinată cu un generator de numere prime.',
     code=r'''#include <iostream>
using namespace std;
int prim(int x) {
    if (x < 2) return 0;
    for (int d = 2; d * d <= x; d++)
        if (x % d == 0) return 0;
    return 1;
}
int x = 1;
int urmator() {
    x++;
    while (!prim(x)) x++;
    return x;
}
int main() {
    int n, m, a[20][20];
    cin >> n >> m;
    int sus = 0, jos = n - 1, st = 0, dr = m - 1;
    while (sus <= jos && st <= dr) {
        for (int j = st; j <= dr; j++) a[sus][j] = urmator();
        for (int i = sus + 1; i <= jos; i++) a[i][dr] = urmator();
        if (sus < jos)
            for (int j = dr - 1; j >= st; j--) a[jos][j] = urmator();
        if (st < dr)
            for (int i = jos - 1; i > sus; i--) a[i][st] = urmator();
        sus++;
        jos--;
        st++;
        dr--;
    }
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}
''',
     tests=['3 4', '1 1', '1 5', '5 1', '2 2', '3 3', '4 4', '20 20', '20 1', '1 20', '7 13', '13 7', '5 6'],
     brute=b_spir,
     quiz=[
         dict(q='Ce număr se află în colțul din dreapta jos pentru n = m = 2?', o=['5', '7', '3', '11'], a=0,
              e='Ordinea e 2 (stânga sus), 3 (dreapta sus), 5 (dreapta jos), 7 (stânga jos).'),
         dict(q='De ce variabila x a generatorului e globală?', o=['Ca următorul apel să continue de unde a rămas cel anterior', 'Ca să fie mai rapid', 'Pentru că main o citește', 'Nu e necesar'], a=0,
              e='O variabilă locală s-ar reinițializa la fiecare apel și ar da mereu 2.'),
     ])


# 7 ------------------------------------------------------------------
def b_mult(inp):
    n, m, a = read_mat(inp)
    s = [frozenset(r) for r in a]
    return str(sum(1 for i in range(n) for j in range(i + 1, n) if s[i] == s[j]))


def mult_test(n, m, v):
    base = [rmat(1, m, 0, v)[0] for _ in range(max(1, n // 3))]
    rows = []
    for _ in range(n):
        b = list(R.choice(base))
        R.shuffle(b)
        if R.random() < 0.3:
            b[R.randrange(m)] = R.randint(0, v)
        rows.append(b)
    return mat_in(rows)


prog(id='3163', title='Liniile cu aceeași mulțime de valori',
     cerinta='Scrie un program C/C++ care citește de la tastatură două numere naturale n și m (n, m ∈ [1, 50]) și elementele unui tablou bidimensional cu n linii și m coloane, numere naturale din intervalul [0, 100]. Programul afișează pe ecran numărul de perechi de linii ale tabloului care conțin exact aceleași valori (fără a ține cont de ordine și de câte ori apare fiecare valoare).',
     input='n și m, apoi elementele tabloului, linie cu linie.', output='Numărul de perechi de linii.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt din [0, 100]'],
     explicatie='Pentru tabloul cu liniile 1 2 2 / 2 1 1 / 1 1 2 / 1 3 2 se afișează 3: primele trei linii conțin toate valorile {1, 2}, deci formează 3 perechi; a patra conține {1, 2, 3}.',
     hint='Pentru fiecare linie construiește vectorul caracteristic al valorilor ei: ap[i][v] = 1 dacă v apare pe linia i (v de la 0 la 100). Două linii au aceeași mulțime exact când vectorii lor coincid pe toate cele 101 poziții. Compară apoi fiecare pereche de linii.',
     motiv='Trecerea de la „aceleași valori, în orice ordine și repetate oricât” la vectori caracteristici, apoi compararea tuturor perechilor de linii.',
     code=r'''#include <iostream>
using namespace std;
int main() {
    int n, m, x, ap[50][101] = {{0}}, nr = 0;
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) {
            cin >> x;
            ap[i][x] = 1;
        }
    for (int i = 0; i < n; i++)
        for (int k = i + 1; k < n; k++) {
            int la_fel = 1;
            for (int v = 0; v <= 100; v++)
                if (ap[i][v] != ap[k][v]) la_fel = 0;
            nr = nr + la_fel;
        }
    cout << nr;
    return 0;
}
''',
     tests=['4 3\n1 2 2\n2 1 1\n1 1 2\n1 3 2', '1 1\n5', '2 2\n1 2\n2 1', '2 2\n1 1\n1 2', '3 1\n0\n0\n0', '2 3\n100 0 100\n0 0 100'] +
           [mult_test(n, m, v) for n, m, v in ((6, 4, 3), (10, 5, 4), (20, 8, 10), (50, 50, 100), (50, 10, 3), (30, 2, 2))],
     brute=b_mult,
     quiz=[
         dict(q='Au liniile 4 4 7 și 7 4 7 aceeași mulțime de valori?', o=['Da, {4, 7}', 'Nu, au alte frecvențe', 'Nu, ordinea diferă', 'Doar dacă sunt sortate'], a=0,
              e='Contează doar ce valori apar, nu de câte ori și în ce ordine.'),
         dict(q='Dacă 5 linii au aceeași mulțime și celelalte sunt toate diferite, câte perechi se numără?', o=['10', '5', '4', '25'], a=0,
              e='Orice două dintre cele 5: 5 · 4 / 2 = 10.'),
     ])


# 8 ------------------------------------------------------------------
def b_dist(inp):
    s = inp.strip()
    best = ''
    for i in range(len(s)):
        seen = set()
        j = i
        while j < len(s) and s[j] not in seen:
            seen.add(s[j])
            j += 1
        if j - i > len(best):
            best = s[i:j]
    return best


prog(id='3164', title='Cea mai lungă secvență de litere distincte',
     cerinta='Se citește de la tastatură un cuvânt format din cel mult 255 de litere mici ale alfabetului englez. Scrie un program C/C++ care afișează pe ecran cea mai lungă secvență a cuvântului (litere aflate pe poziții consecutive) în care toate literele sunt distincte. Dacă există mai multe secvențe de lungime maximă, se afișează prima dintre ele.\n\nProiectează o soluție eficientă: pentru fiecare poziție, ultima poziție pe care a apărut fiecare literă.',
     input='Cuvântul.', output='Secvența cerută.',
     constraints=['cuvântul are între 1 și 255 de litere mici'],
     explicatie='Pentru cuvântul „bacalaureat” se afișează „laure”: are 5 litere distincte, iar „ureat” are tot 5, dar apare mai târziu.',
     hint='Ține începutul st al secvenței curente și un vector ultim[26] cu ultima poziție a fiecărei litere. Când ajungi la poziția i cu litera c: dacă ultim[c] ≥ st, litera se repetă în secvență, deci st devine ultim[c] + 1. Apoi ultim[c] = i, iar secvența curentă este s[st..i]; păstrează-o dacă e strict mai lungă decât cea mai bună.',
     motiv='O „fereastră” care se mută doar înainte, cu poziția ultimei apariții a fiecărei litere, și condiția ultim[c] ≥ st, fără de care o literă din afara ferestrei o strică.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[256];
    int ultim[26], st = 0, bst = 0, blung = 0;
    cin >> s;
    for (int c = 0; c < 26; c++) ultim[c] = -1;
    int n = strlen(s);
    for (int i = 0; i < n; i++) {
        int c = s[i] - 'a';
        if (ultim[c] >= st) st = ultim[c] + 1;
        ultim[c] = i;
        if (i - st + 1 > blung) {
            blung = i - st + 1;
            bst = st;
        }
    }
    for (int i = bst; i < bst + blung; i++) cout << s[i];
    return 0;
}
''',
     tests=['bacalaureat', 'a', 'aaaa', 'abcdefghijklmnopqrstuvwxyz', 'abcabcbb', 'pwwkew', 'abba', 'dvdf', 'tmmzuxt'] +
           [''.join(R.choice(a) for _ in range(R.randint(20, 255))) for a in ('ab', 'abcde', 'abcdefghij', 'abcdefghijklmnopqrstuvwxyz')],
     brute=b_dist,
     quiz=[
         dict(q='Pentru cuvântul „abba”, când i = 3 (a doua literă a), cât devine st?', o=['Rămâne 2', 'Devine 1', 'Devine 0', 'Devine 3'], a=0,
              e='După al doilea b, st = 2. Ultimul a e pe poziția 0 < st, deci e în afara ferestrei și st rămâne 2.'),
         dict(q='Ce se afișează pentru „abcabcbb”?', o=['abc', 'bca', 'cab', 'abcabc'], a=0,
              e='Lungimea maximă e 3; prima secvență de lungime 3 cu litere distincte este abc.'),
     ])


# 9 ------------------------------------------------------------------
def b_inloc(inp):
    t, a, b = inp.split('\n')[:3]
    return ' '.join(b.strip() if w == a.strip() else w for w in t.split())


def inloc_test():
    ws = words(R.randint(5, 50), 'ab', 1, 3)
    a = R.choice(ws)
    b = ''.join(R.choice('xyz') for _ in range(R.randint(1, 20)))
    return f'{text(ws)}\n{a}\n{b}'


prog(id='3165', title='Înlocuirea unui cuvânt',
     cerinta='Se citesc de la tastatură, pe rânduri separate: un text de cel mult 255 de caractere, cu cuvinte formate din litere mici ale alfabetului englez separate prin câte un spațiu, un cuvânt a și un cuvânt b, fiecare de cel mult 20 de litere mici. Scrie un program C/C++ care transformă textul în memorie, înlocuind fiecare apariție a cuvântului a ca un cuvânt întreg (nu ca parte a altui cuvânt) cu cuvântul b, apoi afișează textul obținut.',
     input='Textul, cuvântul a și cuvântul b, pe trei linii.', output='Textul obținut.',
     constraints=['textul are cel mult 255 de caractere', 'a și b au între 1 și 20 de litere mici'],
     explicatie='Pentru textul „mere si pere si prune”, a = „si” și b = „sau” se afișează „mere sau pere sau prune”. Pentru a = „ere” textul rămâne neschimbat: „ere” apare doar în interiorul cuvintelor.',
     hint='Cel mai sigur este să construiești textul nou într-un alt șir, suficient de mare (textul poate crește: b poate fi mai lung decât a). Desparte textul în cuvinte; la fiecare cuvânt adaugi la rezultat fie b (dacă strcmp(cuvânt, a) == 0), fie cuvântul însuși, cu un spațiu între ele.',
     motiv='Diferența dintre o apariție ca subșir și una ca un cuvânt întreg, textul care poate depăși 255 de caractere după înlocuire și construcția într-un șir nou cu strcat.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[256], a[21], b[21], r[3000] = "";
    cin.getline(s, 256);
    cin >> a >> b;
    char *p = strtok(s, " ");
    while (p != NULL) {
        if (r[0] != 0) strcat(r, " ");
        if (strcmp(p, a) == 0) strcat(r, b);
        else strcat(r, p);
        p = strtok(NULL, " ");
    }
    cout << r;
    return 0;
}
''',
     tests=['mere si pere si prune\nsi\nsau', 'mere si pere si prune\nere\nx', 'a\na\nbbbbbbbbbbbbbbbbbbbb', 'a a a\na\nb', 'ab abc abcd\nabc\nz', 'bac\nbacalaureat\nx', ('a ' * 127).strip() + '\na\nxxxxxxxxxxxxxxxxxxxx'] + [inloc_test() for _ in range(6)],
     brute=b_inloc,
     quiz=[
         dict(q='Pentru textul „ana are mere”, a = „a”, b = „o”, ce se afișează?', o=['ana are mere', 'ono ore mere', 'ona ore mere', 'o'], a=0,
              e='„a” nu apare ca un cuvânt întreg, doar ca literă în alte cuvinte.'),
         dict(q='De ce rezultatul se construiește într-un șir mai mare decât 256?', o=['Înlocuind un cuvânt scurt cu unul lung, textul crește', 'Pentru că textul are 255 de cuvinte', 'Pentru spații', 'Nu e necesar'], a=0,
              e='De exemplu, 128 de cuvinte „a” înlocuite cu cuvinte de 20 de litere dau peste 2500 de caractere.'),
     ])


# 10 -----------------------------------------------------------------
def b_regine(inp):
    t = list(map(int, inp.split()))
    n, a = t[0], t[1:]
    q = [(i, j) for i in range(n) for j in range(n) if a[i * n + j]]
    c = 0
    for i in range(n):
        for j in range(n):
            if a[i * n + j] == 0 and not any(i == x or j == y or i - j == x - y or i + j == x + y for x, y in q):
                c += 1
    return str(c)


def regine_test(n, p):
    return f'{n}\n' + '\n'.join(' '.join('1' if R.random() < p else '0' for _ in range(n)) for _ in range(n))


prog(id='3166', title='Pozițiile neatacate de regine',
     cerinta='O tablă pătrată cu n linii și n coloane este memorată ca tablou bidimensional: 1 înseamnă că pe poziție se află o regină, 0 că poziția e liberă. O regină atacă toate pozițiile de pe linia ei, de pe coloana ei și de pe cele două diagonale care trec prin ea (oricât de departe, chiar dacă între ele se află alte regine). Scrie un program C/C++ care citește de la tastatură n (n ∈ [1, 100]) și elementele tabloului și afișează pe ecran numărul de poziții libere care nu sunt atacate de nicio regină.\n\nProiectează o soluție eficientă: o parcurgere a celor patru direcții pentru fiecare regină sau pentru fiecare poziție este prea lentă când sunt multe regine.',
     input='n, apoi elementele tabloului, linie cu linie.', output='Numărul de poziții libere neatacate.',
     constraints=['1 ≤ n ≤ 100', 'elementele sunt 0 sau 1'],
     explicatie='Pentru n = 4 și tabla cu liniile 0 0 0 0 / 0 1 0 0 / 0 0 0 0 / 0 0 0 0 se afișează 4: regina de pe linia 2, coloana 2 atacă linia 2, coloana 2 și cele două diagonale ale ei; rămân neatacate pozițiile (1, 4), (3, 4), (4, 1) și (4, 3).',
     hint='O poziție (i, j) e atacată dacă pe linia i, pe coloana j, pe diagonala cu i − j constant sau pe diagonala cu i + j constant se află o regină. Marchează, într-o primă parcurgere, liniile, coloanele și cele 2n − 1 diagonale de fiecare tip care au regine (pentru i − j adaugă n − 1, ca indicele să nu fie negativ). Apoi o poziție liberă e neatacată dacă niciuna dintre cele patru marcaje nu e pus.',
     motiv='Descrierea diagonalelor prin i − j și i + j constante, cu deplasarea indicelui negativ, și marcarea în patru vectori în loc de parcurgeri pe direcții.',
     code=r'''#include <iostream>
using namespace std;
int a[100][100], lin[100], col[100], d1[199], d2[199];
int main() {
    int n, nr = 0;
    cin >> n;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++) {
            cin >> a[i][j];
            if (a[i][j] == 1) {
                lin[i] = 1;
                col[j] = 1;
                d1[i - j + n - 1] = 1;
                d2[i + j] = 1;
            }
        }
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            if (a[i][j] == 0 && !lin[i] && !col[j] && !d1[i - j + n - 1] && !d2[i + j]) nr++;
    cout << nr;
    return 0;
}
''',
     tests=['4\n0 0 0 0\n0 1 0 0\n0 0 0 0\n0 0 0 0', '1\n0', '1\n1', '3\n0 0 0\n0 0 0\n0 0 0', '3\n0 0 0\n0 1 0\n0 0 0', '5\n1 0 0 0 0\n0 0 0 0 0\n0 0 0 0 0\n0 0 0 0 0\n0 0 0 0 0'] +
           [regine_test(n, p) for n, p in ((6, 0.05), (8, 0.03), (10, 0.02), (30, 0.003), (100, 0.0005), (100, 0.0002), (100, 0.3))],
     brute=b_regine,
     quiz=[
         dict(q='Pozițiile (2, 5) și (4, 3) sunt pe aceeași diagonală?', o=['Da: au aceeași sumă i + j = 7', 'Da: au aceeași diferență', 'Nu', 'Doar dacă n = 7'], a=0,
              e='2 + 5 = 4 + 3 = 7, deci sunt pe aceeași diagonală paralelă cu diagonala secundară.'),
         dict(q='De ce la indicele d1 se adaugă n − 1?', o=['i − j poate fi negativ, până la −(n − 1)', 'Pentru că sunt n diagonale', 'Ca să fie diferit de d2', 'Nu e necesar'], a=0,
              e='i − j ia valori de la −(n − 1) la n − 1; adunând n − 1 devin 0, …, 2n − 2.'),
     ])
