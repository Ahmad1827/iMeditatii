# Subiectul III.2: strings and matrices one step above the papers, BAC material only
import random

R = random.Random(3127)
P = []
VOC = 'aeiou'


def prog(**k):
    k['kind'] = 'prog'
    P.append(k)


def words(n, alphabet='abc', lo=1, hi=4):
    return [''.join(R.choice(alphabet) for _ in range(R.randint(lo, hi))) for _ in range(n)]


def text(ws):
    s = ' '.join(ws)
    return s[:255].rsplit(' ', 1)[0] if len(s) > 255 else s


def mat_in(a):
    return f'{len(a)} {len(a[0])}\n' + '\n'.join(' '.join(map(str, r)) for r in a)


def rmat(n, m, lo, hi):
    return [[R.randint(lo, hi) for _ in range(m)] for _ in range(n)]


def read_mat(inp):
    t = list(map(int, inp.split()))
    n, m = t[0], t[1]
    return n, m, [t[2 + i * m: 2 + (i + 1) * m] for i in range(n)]


# 1 ------------------------------------------------------------------
def b_rep(inp):
    w = inp.split()
    out = [x for i, x in enumerate(w) if w.count(x) >= 2 and x not in w[:i]]
    return ' '.join(out) if out else 'nu exista'


prog(id='3127', title='Cuvintele care se repetă',
     cerinta='Un text are cel mult 255 de caractere, iar cuvintele lui sunt formate din litere mici ale alfabetului englez și sunt separate prin câte un spațiu. Scrie un program C/C++ care citește de la tastatură un text de tipul precizat și afișează pe ecran, separate prin câte un spațiu, cuvintele care apar în text de cel puțin două ori, fiecare o singură dată, în ordinea primei lor apariții. Dacă nu există niciun astfel de cuvânt, se afișează mesajul nu exista.',
     input='Textul, pe o linie.', output='Cuvintele cerute sau mesajul nu exista.',
     constraints=['textul are cel mult 255 de caractere', 'cuvintele sunt separate prin câte un spațiu'],
     explicatie='Pentru textul „ana are mere si ana are pere” se afișează „ana are”: ambele apar de două ori, iar „ana” apare prima.',
     hint='Desparte textul în cuvinte (cu strtok sau parcurgând caracterele) și păstrează-le într-un tablou de șiruri. Pentru cuvântul de pe poziția i: îl afișezi dacă nu apare pe nicio poziție j < i (prima apariție) și apare pe cel puțin o poziție j > i. Ține minte dacă ai afișat ceva, pentru mesaj.',
     motiv='Un tablou de cuvinte, comparații cu strcmp și cele două condiții (prima apariție, încă o apariție mai târziu), plus mesajul pentru cazul fără rezultat.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[256], w[130][256];
    int n = 0, gasit = 0;
    cin.getline(s, 256);
    char *p = strtok(s, " ");
    while (p != NULL) {
        strcpy(w[n], p);
        n++;
        p = strtok(NULL, " ");
    }
    for (int i = 0; i < n; i++) {
        int primul = 1, inca = 0;
        for (int j = 0; j < i; j++)
            if (strcmp(w[j], w[i]) == 0) primul = 0;
        for (int j = i + 1; j < n; j++)
            if (strcmp(w[j], w[i]) == 0) inca = 1;
        if (primul == 1 && inca == 1) {
            if (gasit == 1) cout << " ";
            cout << w[i];
            gasit = 1;
        }
    }
    if (gasit == 0) cout << "nu exista";
    return 0;
}
''',
     tests=['ana are mere si ana are pere', 'un text fara repetari', 'a', 'a a a a', 'b a b a c', 'mare marea mare marea mare', 'ab abc ab abc abcd'] +
           [text(words(R.randint(10, 90), 'ab', 1, 3)) for _ in range(4)] + [text(words(R.randint(20, 60), 'abcdefgh', 2, 6)) for _ in range(2)],
     brute=b_rep,
     quiz=[
         dict(q='Ce se afișează pentru textul „x y x z y x”?', o=['x y', 'x y x', 'y x', 'z'], a=0,
              e='x și y apar de mai multe ori; x apare primul. Fiecare se afișează o singură dată.'),
         dict(q='Cum verifici că w[i] este prima apariție a cuvântului?', o=['Niciun w[j] cu j < i nu e egal cu w[i]', 'w[i] e diferit de w[i + 1]', 'i == 0', 'strlen(w[i]) > 0'], a=0,
              e='Dacă cuvântul a mai apărut înainte, a fost deja afișat (sau va fi tratat la prima apariție).'),
     ])


# 2 ------------------------------------------------------------------
def b_bord(inp):
    s = inp.strip()
    for k in range(len(s) - 1, 0, -1):
        if s[:k] == s[-k:]:
            return s[:k]
    return 'nu exista'


prog(id='3128', title='Prefixul care este și sufix',
     cerinta='Se citește de la tastatură un cuvânt format din cel mult 100 de litere mici ale alfabetului englez. Scrie un program C/C++ care afișează pe ecran cel mai lung prefix al cuvântului, diferit de cuvântul întreg, care este și sufix al cuvântului. Prefixul și sufixul se pot suprapune. Dacă nu există un astfel de prefix, se afișează mesajul nu exista.',
     input='Cuvântul.', output='Prefixul cerut sau mesajul nu exista.',
     constraints=['cuvântul are între 1 și 100 de litere mici'],
     explicatie='Pentru „abracadabra” se afișează „abra”. Pentru „aaaa” se afișează „aaa” (prefixul aaa și sufixul aaa se suprapun). Pentru „abc” se afișează „nu exista”.',
     hint='Încearcă lungimile k = n − 1, n − 2, …, 1, în această ordine: primul k pentru care primele k litere coincid cu ultimele k litere (s[i] == s[n − k + i] pentru i = 0, …, k − 1) dă răspunsul. Afișezi primele k caractere.',
     motiv='Comparații între poziții din același șir, ordinea descrescătoare a lungimilor ca să găsești direct cel mai lung, și cazul suprapunerii.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[101];
    cin >> s;
    int n = strlen(s);
    for (int k = n - 1; k >= 1; k--) {
        int bun = 1;
        for (int i = 0; i < k; i++)
            if (s[i] != s[n - k + i]) bun = 0;
        if (bun == 1) {
            for (int i = 0; i < k; i++) cout << s[i];
            return 0;
        }
    }
    cout << "nu exista";
    return 0;
}
''',
     tests=['abracadabra', 'aaaa', 'abc', 'a', 'abab', 'ababa', 'aabaaab', 'abcabcabc', 'xyzx', 'ba'] +
           [''.join(R.choice('ab') for _ in range(R.randint(5, 100))) for _ in range(3)] + ['ab' * 50, 'a' * 99 + 'b'],
     brute=b_bord,
     quiz=[
         dict(q='Ce se afișează pentru „ababab”?', o=['abab', 'ab', 'ababa', 'nu exista'], a=0,
              e='Primele patru litere, abab, sunt și ultimele patru; lungimea 5 nu merge (ababa ≠ babab).'),
         dict(q='De ce k începe de la n − 1 și scade?', o=['Primul k găsit este atunci cel mai lung', 'Ca să nu iasă din șir', 'Pentru că prefixul trebuie să fie scurt', 'Nu contează ordinea'], a=0,
              e='Încercând lungimile de la mare la mic, te poți opri la primul succes.'),
     ])


# 3 ------------------------------------------------------------------
def b_compr(inp):
    out = []
    for w in inp.split():
        r, i = '', 0
        while i < len(w):
            j = i
            while j < len(w) and w[j] == w[i]:
                j += 1
            r += w[i] + (str(j - i) if j - i >= 2 else '')
            i = j
        out.append(r)
    return ' '.join(out)


prog(id='3129', title='Comprimarea literelor repetate',
     cerinta='Un text are cel mult 255 de caractere, iar cuvintele lui sunt formate din litere mici ale alfabetului englez și sunt separate prin câte un spațiu. Scrie un program C/C++ care citește de la tastatură un text de tipul precizat și îl transformă în memorie, înlocuind în fiecare cuvânt fiecare grup de cel puțin două litere egale aflate pe poziții consecutive prin litera respectivă urmată de numărul de litere din grup. Programul afișează pe ecran textul obținut.',
     input='Textul, pe o linie.', output='Textul transformat.',
     constraints=['textul are cel mult 255 de caractere', 'cuvintele sunt separate prin câte un spațiu'],
     explicatie='Pentru textul „aaab carte bbbbbbbbbbbb” se afișează „a3b carte b12”.',
     hint='Construiește rezultatul într-un al doilea șir. Parcurgi textul: pentru caracterul s[i] numeri câte caractere egale cu el urmează (j merge cât timp s[j] == s[i]). Copiezi litera, iar dacă grupul are cel puțin 2 litere adaugi și numărul, care poate avea două sau trei cifre. Spațiile se copiază ca atare (nu sunt două spații la rând).',
     motiv='Un al doilea șir construit caracter cu caracter, scrierea unui număr de mai multe cifre în șir și grupurile de lungime 1, care rămân neschimbate.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[256], t[512];
    int k = 0;
    cin.getline(s, 256);
    int n = strlen(s), i = 0;
    while (i < n) {
        int j = i;
        while (j < n && s[j] == s[i]) j++;
        int lung = j - i;
        if (s[i] == ' ' || lung == 1) {
            for (int q = i; q < j; q++) {
                t[k] = s[q];
                k++;
            }
        } else {
            t[k] = s[i];
            k++;
            char c[4];
            int nc = 0;
            while (lung > 0) {
                c[nc] = '0' + lung % 10;
                nc++;
                lung = lung / 10;
            }
            while (nc > 0) {
                nc--;
                t[k] = c[nc];
                k++;
            }
        }
        i = j;
    }
    t[k] = 0;
    cout << t;
    return 0;
}
''',
     tests=['aaab carte bbbbbbbbbbbb', 'carte', 'aa', 'a', 'abba accc xyz', 'z' * 255, 'mmmm nn o pppppppppp qq'] +
           [text(words(R.randint(10, 50), 'ab', 1, 8)) for _ in range(3)] + [text(words(30, 'aab', 3, 9)) for _ in range(2)] + [text(['a' * 120, 'b' * 100, 'c' * 30])],
     brute=b_compr,
     quiz=[
         dict(q='Ce devine cuvântul „mississippi”?', o=['mis2is2ip2i', 'mi2s2i2p2i', 'mis2is2ip2i1', 'mississippi'], a=0,
              e='Doar grupurile de cel puțin două litere se comprimă: ss → s2, ss → s2, pp → p2.'),
         dict(q='Cum scrii în șir numărul 12 ca două caractere?', o=['Cifrele lui, convertite cu \'0\' + cifră, în ordinea 1, 2', 't[k] = 12', 't[k] = \'12\'', 'cout << 12'], a=0,
              e='Un caracter ține o singură cifră; cifrele se obțin de la ultima, deci se păstrează și se pun apoi în ordine inversă.'),
     ])


# 4 ------------------------------------------------------------------
def b_spirala(inp):
    n, m, a = read_mat(inp)
    out, top, bot, l, r = [], 0, n - 1, 0, m - 1
    while top <= bot and l <= r:
        out += [a[top][j] for j in range(l, r + 1)]
        out += [a[i][r] for i in range(top + 1, bot + 1)]
        if top < bot:
            out += [a[bot][j] for j in range(r - 1, l - 1, -1)]
        if l < r:
            out += [a[i][l] for i in range(bot - 1, top, -1)]
        top, bot, l, r = top + 1, bot - 1, l + 1, r - 1
    return ' '.join(map(str, out))


prog(id='3130', title='Parcurgerea în spirală',
     cerinta='Scrie un program C/C++ care citește de la tastatură două numere naturale n și m (n, m ∈ [1, 50]) și elementele unui tablou bidimensional cu n linii și m coloane, numere naturale din intervalul [0, 10⁴]. Programul afișează pe ecran elementele tabloului, separate prin câte un spațiu, în ordinea unei parcurgeri în spirală: se pornește din colțul stânga-sus și se merge în sensul acelor de ceasornic pe chenarul exterior, apoi pe chenarul următor și așa mai departe. Fiecare element se afișează exact o dată.',
     input='n și m, apoi elementele tabloului, linie cu linie.', output='Elementele în ordinea parcurgerii în spirală.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt din [0, 10⁴]'],
     explicatie='Pentru tabloul cu liniile 1 2 3 4 / 5 6 7 8 / 9 10 11 12 se afișează 1 2 3 4 8 12 11 10 9 5 6 7.',
     hint='Ține patru margini: sus, jos, stânga, dreapta. La fiecare pas afișezi linia sus (de la stânga la dreapta), coloana dreapta (de sus în jos, fără primul element), apoi, doar dacă sus < jos, linia jos înapoi, și, doar dacă stânga < dreapta, coloana stânga în sus. Apoi strângi toate marginile cu 1. Fără cele două condiții, o linie sau o coloană rămasă singură s-ar afișa de două ori.',
     motiv='Indicii celor patru laturi, fără colțuri afișate de două ori, și cazurile în care în mijloc rămâne o singură linie sau o singură coloană.',
     code=r'''#include <iostream>
using namespace std;
int main() {
    int n, m, a[51][51];
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) cin >> a[i][j];
    int sus = 0, jos = n - 1, st = 0, dr = m - 1;
    while (sus <= jos && st <= dr) {
        for (int j = st; j <= dr; j++) cout << a[sus][j] << " ";
        for (int i = sus + 1; i <= jos; i++) cout << a[i][dr] << " ";
        if (sus < jos)
            for (int j = dr - 1; j >= st; j--) cout << a[jos][j] << " ";
        if (st < dr)
            for (int i = jos - 1; i > sus; i--) cout << a[i][st] << " ";
        sus++;
        jos--;
        st++;
        dr--;
    }
    return 0;
}
''',
     tests=['3 4\n1 2 3 4\n5 6 7 8\n9 10 11 12', '1 1\n7', '1 5\n1 2 3 4 5', '5 1\n1\n2\n3\n4\n5', '2 2\n1 2\n3 4', '3 3\n1 2 3\n4 5 6\n7 8 9',
            mat_in([[i * 5 + j + 1 for j in range(5)] for i in range(4)]), mat_in([[i * 3 + j + 1 for j in range(3)] for i in range(6)])] +
           [mat_in(rmat(n, m, 0, 10000)) for n, m in ((7, 7), (8, 3), (2, 9), (50, 50), (49, 50), (1, 50))],
     brute=b_spirala,
     quiz=[
         dict(q='Pentru o matrice 3 × 1 cu elementele 1, 2, 3 (o coloană), ce se afișează?', o=['1 2 3', '1 2 3 2', '1 3 2', '1 2 3 2 1'], a=0,
              e='Linia de sus dă 1, coloana din dreapta dă 2 și 3. Linia de jos nu mai are elemente (ar porni de la dr − 1 = −1), iar coloana din stânga nu se parcurge, pentru că st == dr.'),
         dict(q='De ce linia de jos se parcurge doar dacă sus < jos?', o=['Altfel ar fi aceeași linie cu cea de sus, afișată de două ori', 'Ca să nu iasă din matrice', 'Pentru că ar fi goală', 'Nu e necesar'], a=0,
              e='Când în mijloc rămâne o singură linie, ea a fost deja parcursă ca linie de sus.'),
     ])


# 5 ------------------------------------------------------------------
def b_zone(inp):
    t = list(map(int, inp.split()))
    n, a = t[0], t[1:]
    s = {'N': 0, 'E': 0, 'S': 0, 'V': 0}
    for i in range(n):
        for j in range(n):
            x = a[i * n + j]
            if i < j and i + j < n - 1:
                s['N'] += x
            elif i < j and i + j > n - 1:
                s['E'] += x
            elif i > j and i + j > n - 1:
                s['S'] += x
            elif i > j and i + j < n - 1:
                s['V'] += x
    mx = max(s.values())
    return str(mx) + ' ' + ' '.join(z for z in 'NESV' if s[z] == mx)


def sq(n, lo, hi):
    return f'{n}\n' + '\n'.join(' '.join(str(R.randint(lo, hi)) for _ in range(n)) for _ in range(n))


prog(id='3131', title='Zonele dintre diagonale',
     cerinta='Diagonalele unui tablou bidimensional cu n linii și n coloane îl împart în patru zone (elementele de pe diagonale nu aparțin niciunei zone): zona de nord (deasupra ambelor diagonale), de est (la dreapta), de sud (dedesubt) și de vest (la stânga). Scrie un program C/C++ care citește de la tastatură un număr natural n ∈ [3, 100] și elementele unui astfel de tablou, numere naturale din intervalul [0, 10⁴]. Programul afișează pe ecran cea mai mare dintre sumele celor patru zone, urmată de literele zonelor care au această sumă, în ordinea N, E, S, V, separate prin câte un spațiu.',
     input='n, apoi elementele tabloului, linie cu linie.', output='Suma maximă și literele zonelor.',
     constraints=['3 ≤ n ≤ 100', 'elementele sunt din [0, 10⁴]'],
     explicatie='Pentru n = 4 și liniile 1 2 3 4 / 5 6 7 8 / 9 1 2 3 / 4 5 6 7, zona N are 2 + 3 = 5, zona E are 8 + 3 = 11, zona S are 5 + 6 = 11, zona V are 5 + 9 = 14. Se afișează 14 V.',
     hint='Cu indici de la 0: diagonala principală are i == j, cea secundară i + j == n − 1. Nord: i < j și i + j < n − 1. Est: i < j și i + j > n − 1. Sud: i > j și i + j > n − 1. Vest: i > j și i + j < n − 1. Ține sumele în patru variabile (sau un vector) și compară-le la final.',
     motiv='Condițiile pentru cele patru zone (o combinație de două inegalități), elementele de pe diagonale excluse și afișarea tuturor zonelor la egalitate.',
     code=r'''#include <iostream>
using namespace std;
int main() {
    int n, a[100][100];
    cin >> n;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++) cin >> a[i][j];
    int s[4] = {0, 0, 0, 0};
    char z[4] = {'N', 'E', 'S', 'V'};
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++) {
            if (i < j && i + j < n - 1) s[0] += a[i][j];
            if (i < j && i + j > n - 1) s[1] += a[i][j];
            if (i > j && i + j > n - 1) s[2] += a[i][j];
            if (i > j && i + j < n - 1) s[3] += a[i][j];
        }
    int mx = s[0];
    for (int k = 1; k < 4; k++)
        if (s[k] > mx) mx = s[k];
    cout << mx;
    for (int k = 0; k < 4; k++)
        if (s[k] == mx) cout << " " << z[k];
    return 0;
}
''',
     tests=['4\n1 2 3 4\n5 6 7 8\n9 1 2 3\n4 5 6 7', '3\n1 2 3\n4 5 6\n7 8 9', '3\n0 0 0\n0 0 0\n0 0 0', '5\n' + '\n'.join(' '.join('1' for _ in range(5)) for _ in range(5)),
            '5\n0 1 1 1 0\n1 0 1 0 1\n1 1 0 1 1\n1 0 1 0 1\n0 1 1 1 0'] + [sq(n, 0, 10000) for n in (3, 4, 6, 7, 10, 99, 100)] + [sq(8, 0, 1) for _ in range(2)],
     brute=b_zone,
     quiz=[
         dict(q='Într-un tablou 5 × 5 (indici de la 0), cărei zone aparține elementul a[1][3]?', o=['Niciuneia: e pe diagonala secundară', 'Nord', 'Est', 'Sud'], a=0,
              e='1 + 3 = 4 = n − 1, deci este pe diagonala secundară.'),
         dict(q='Care este condiția pentru zona de est?', o=['i < j și i + j > n − 1', 'i > j și i + j > n − 1', 'i < j și i + j < n − 1', 'j > n / 2'], a=0,
              e='Est: deasupra diagonalei principale (i < j) și dedesubtul celei secundare (i + j > n − 1).'),
     ])


# 6 ------------------------------------------------------------------
def b_elim(inp):
    n, m, a = read_mat(inp)
    mx = max(max(r) for r in a)
    rows = [i for i in range(n) if mx not in a[i]]
    cols = [j for j in range(m) if all(a[i][j] != mx for i in range(n))]
    if not rows or not cols:
        return 'matrice vida'
    return '\n'.join(' '.join(str(a[i][j]) for j in cols) for i in rows)


prog(id='3132', title='Eliminarea liniilor și coloanelor maximului',
     cerinta='Scrie un program C/C++ care citește de la tastatură două numere naturale n și m (n, m ∈ [1, 50]) și elementele unui tablou bidimensional cu n linii și m coloane, numere naturale din intervalul [0, 10⁴]. Programul transformă tabloul în memorie, eliminând toate liniile și toate coloanele pe care apare cel puțin o dată valoarea maximă din tablou, apoi afișează pe ecran tabloul obținut, câte o linie a tabloului pe câte o linie a ecranului, cu elementele separate prin câte un spațiu. Dacă nu rămâne niciun element, se afișează mesajul matrice vida.',
     input='n și m, apoi elementele tabloului, linie cu linie.', output='Tabloul rămas sau mesajul matrice vida.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt din [0, 10⁴]'],
     explicatie='Pentru tabloul cu liniile 1 9 3 / 4 5 6 / 9 8 7 / 2 2 2, maximul 9 apare pe pozițiile (1, 2) și (3, 1). Se elimină liniile 1 și 3 și coloanele 1 și 2; rămân liniile 4 5 6 și 2 2 2, doar cu coloana 3: se afișează 6, apoi 2.',
     hint='Nu elimina imediat ce găsești maximul: întâi marchează, în doi vectori, liniile și coloanele care trebuie eliminate (după ce ai aflat maximul). Apoi fie afișezi doar elementele de pe linii și coloane nemarcate, fie muți efectiv elementele rămase la începutul tabloului. Tabloul e vid dacă toate liniile sau toate coloanele sunt marcate.',
     motiv='Maximul poate apărea de mai multe ori; eliminarea trebuie făcută după marcarea tuturor liniilor și coloanelor, nu din mers, altfel se pierd poziții.',
     code=r'''#include <iostream>
using namespace std;
int main() {
    int n, m, a[50][50], lin[50] = {0}, col[50] = {0};
    cin >> n >> m;
    int mx = -1;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) {
            cin >> a[i][j];
            if (a[i][j] > mx) mx = a[i][j];
        }
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++)
            if (a[i][j] == mx) {
                lin[i] = 1;
                col[j] = 1;
            }
    int k = 0;
    for (int i = 0; i < n; i++)
        if (lin[i] == 0) {
            int q = 0;
            for (int j = 0; j < m; j++)
                if (col[j] == 0) {
                    a[k][q] = a[i][j];
                    q++;
                }
            k++;
        }
    int q = 0;
    for (int j = 0; j < m; j++)
        if (col[j] == 0) q++;
    if (k == 0 || q == 0) cout << "matrice vida";
    for (int i = 0; i < k && q > 0; i++) {
        for (int j = 0; j < q; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}
''',
     tests=['4 3\n1 9 3\n4 5 6\n9 8 7\n2 2 2', '1 1\n5', '2 2\n1 2\n3 4', '2 2\n4 4\n1 2', '3 3\n1 1 1\n1 1 1\n1 1 1', '3 4\n1 2 3 4\n5 6 7 8\n9 10 11 12', '3 3\n5 1 1\n1 5 1\n1 1 5', '1 4\n3 7 2 7'] +
           [mat_in(rmat(n, m, 0, v)) for n, m, v in ((4, 5, 3), (6, 6, 5), (10, 8, 20), (50, 50, 10000), (50, 50, 2), (30, 20, 9))],
     brute=b_elim,
     quiz=[
         dict(q='Tabloul 2 × 3 are liniile 7 1 7 / 2 3 4. Ce rămâne?', o=['3', '2 4', '1', 'matrice vida'], a=0,
              e='7 apare pe linia 1, coloanele 1 și 3. Rămâne linia 2, doar coloana 2: elementul 3.'),
         dict(q='De ce se marchează întâi liniile și coloanele, în loc să le ștergi imediat?', o=['O ștergere mută elementele și strică pozițiile celorlalte apariții ale maximului', 'Pentru că e mai rapid', 'Pentru că nu se pot șterge linii', 'Pentru că maximul apare o singură dată'], a=0,
              e='Dacă ștergi din mers, indicii se schimbă, iar o apariție a maximului de pe o linie mutată poate fi ratată.'),
     ])


# 7 ------------------------------------------------------------------
def b_sa(inp):
    n, m, a = read_mat(inp)
    out = [f'{i + 1} {j + 1}' for i in range(n) for j in range(m) if a[i][j] == min(a[i]) and a[i][j] == max(a[k][j] for k in range(n))]
    return '\n'.join(out) if out else 'nu exista'


prog(id='3133', title='Punctele șa ale unei matrice',
     cerinta='Un element al unui tablou bidimensional este punct șa dacă este cel mai mic de pe linia sa și, în același timp, cel mai mare de pe coloana sa (pot exista și alte elemente egale cu el pe linie sau pe coloană). Scrie un program C/C++ care citește de la tastatură două numere naturale n și m (n, m ∈ [1, 50]) și elementele unui tablou bidimensional cu n linii și m coloane, numere naturale din intervalul [0, 10⁴]. Programul afișează pe ecran pozițiile (linia și coloana, numerotate de la 1) tuturor punctelor șa, câte o poziție pe un rând, în ordinea liniilor și, pe aceeași linie, a coloanelor. Dacă nu există niciun punct șa, se afișează mesajul nu exista.',
     input='n și m, apoi elementele tabloului, linie cu linie.', output='Pozițiile punctelor șa sau mesajul nu exista.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt din [0, 10⁴]'],
     explicatie='Pentru tabloul cu liniile 5 6 7 / 1 2 3 / 4 9 0, elementul 5, de pe linia 1, coloana 1, este cel mai mic de pe linia lui și cel mai mare de pe coloana lui: se afișează 1 1.',
     hint='Calculează întâi minimul fiecărei linii (vector mnl) și maximul fiecărei coloane (vector mxc). Apoi a[i][j] e punct șa dacă a[i][j] == mnl[i] și a[i][j] == mxc[j]. Așa faci n · m verificări rapide, nu câte o parcurgere a liniei și a coloanei pentru fiecare element.',
     motiv='Precalcularea minimelor pe linii și a maximelor pe coloane și tratarea valorilor egale, când pot exista mai multe puncte șa.',
     code=r'''#include <iostream>
using namespace std;
int main() {
    int n, m, a[50][50], mnl[50], mxc[50];
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) cin >> a[i][j];
    for (int i = 0; i < n; i++) {
        mnl[i] = a[i][0];
        for (int j = 1; j < m; j++)
            if (a[i][j] < mnl[i]) mnl[i] = a[i][j];
    }
    for (int j = 0; j < m; j++) {
        mxc[j] = a[0][j];
        for (int i = 1; i < n; i++)
            if (a[i][j] > mxc[j]) mxc[j] = a[i][j];
    }
    int gasit = 0;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++)
            if (a[i][j] == mnl[i] && a[i][j] == mxc[j]) {
                cout << i + 1 << " " << j + 1 << "\n";
                gasit = 1;
            }
    if (gasit == 0) cout << "nu exista";
    return 0;
}
''',
     tests=['3 3\n5 6 7\n1 2 3\n4 9 0', '1 1\n4', '2 2\n1 2\n2 1', '2 2\n3 3\n3 3', '3 4\n1 2 3 4\n5 6 7 8\n9 10 11 12', '1 4\n3 1 1 2', '4 1\n3\n8\n8\n2'] +
           [mat_in(rmat(n, m, 0, v)) for n, m, v in ((3, 3, 2), (5, 5, 3), (4, 6, 1), (8, 8, 100), (50, 50, 10000), (50, 50, 1), (20, 30, 2))] +
           [mat_in([[i * 10 + R.randint(0, 2) for _ in range(6)] for i in range(6)])],
     brute=b_sa,
     quiz=[
         dict(q='În tabloul cu liniile 1 2 / 3 4, care e punctul șa?', o=['3, pe poziția 2 1', '1, pe poziția 1 1', '4, pe poziția 2 2', 'nu există'], a=0,
              e='3 e minimul liniei 2 și maximul coloanei 1 (3 > 1).'),
         dict(q='De ce se calculează întâi vectorii mnl și mxc?', o=['Ca fiecare element să fie verificat în timp constant', 'Pentru că altfel nu se poate', 'Ca să nu se citească de două ori', 'Pentru a sorta matricea'], a=0,
              e='Altfel, pentru fiecare element ar trebui parcursă toată linia și toată coloana: n · m · (n + m) pași.'),
     ])


# 8 ------------------------------------------------------------------
def b_mine(inp):
    n, m, a = read_mat(inp)
    rows = []
    for i in range(n):
        r = []
        for j in range(m):
            if a[i][j] == 1:
                r.append('-1')
            else:
                r.append(str(sum(a[x][y] for x in range(max(0, i - 1), min(n, i + 2)) for y in range(max(0, j - 1), min(m, j + 2)))))
        rows.append(' '.join(r))
    return '\n'.join(rows)


prog(id='3134', title='Harta cu obstacole',
     cerinta='Un teren dreptunghiular este împărțit în n × m parcele, memorate într-un tablou bidimensional: 1 înseamnă o parcelă cu obstacol, 0 o parcelă liberă. Două parcele sunt vecine dacă au o latură sau un colț comun. Scrie un program C/C++ care citește de la tastatură n și m (n, m ∈ [1, 50]) și elementele tabloului și transformă tabloul în memorie astfel: fiecare parcelă liberă primește numărul de parcele vecine cu obstacol, iar fiecare parcelă cu obstacol primește valoarea −1. Programul afișează tabloul obținut, câte o linie a tabloului pe câte o linie a ecranului, cu elementele separate prin câte un spațiu.',
     input='n și m, apoi elementele tabloului (0 sau 1), linie cu linie.', output='Tabloul transformat.',
     constraints=['1 ≤ n, m ≤ 50', 'elementele sunt 0 sau 1'],
     explicatie='Pentru tabloul cu liniile 1 0 0 / 0 0 1 / 0 0 0 se afișează −1 2 1 / 1 2 −1 / 0 1 1.',
     hint='Nu poți scrie rezultatul direct peste tablou în timp ce numeri: o parcelă liberă transformată în număr ar fi confundată cu un obstacol (valoarea 1). Fie calculezi totul într-un al doilea tablou, fie marchezi întâi obstacolele cu −1 și numeri apoi valorile −1. Pentru vecini, folosește doi vectori de deplasări dx, dy cu cele 8 direcții și verifică să nu ieși din tablou.',
     motiv='Cele opt direcții cu vectori de deplasare, verificarea marginilor și capcana transformării „pe loc”, unde un 1 nou se confundă cu un obstacol.',
     code=r'''#include <iostream>
using namespace std;
int main() {
    int n, m, a[50][50];
    int dx[8] = {-1, -1, -1, 0, 0, 1, 1, 1}, dy[8] = {-1, 0, 1, -1, 1, -1, 0, 1};
    cin >> n >> m;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) {
            cin >> a[i][j];
            if (a[i][j] == 1) a[i][j] = -1;
        }
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++)
            if (a[i][j] != -1) {
                int nr = 0;
                for (int d = 0; d < 8; d++) {
                    int x = i + dx[d], y = j + dy[d];
                    if (x >= 0 && x < n && y >= 0 && y < m && a[x][y] == -1) nr++;
                }
                a[i][j] = nr;
            }
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}
''',
     tests=['3 3\n1 0 0\n0 0 1\n0 0 0', '1 1\n0', '1 1\n1', '3 3\n1 1 1\n1 0 1\n1 1 1', '2 4\n0 1 0 1\n1 0 1 0', '1 6\n0 1 0 0 1 0', '4 1\n1\n0\n0\n1'] +
           [mat_in(rmat(n, m, 0, 1)) for n, m in ((5, 5), (6, 8), (10, 10), (50, 50), (50, 1), (1, 50))] + [mat_in([[1 if R.random() < 0.15 else 0 for _ in range(40)] for _ in range(30)])],
     brute=b_mine,
     quiz=[
         dict(q='Câți vecini are o parcelă din colțul tabloului (n, m ≥ 2)?', o=['3', '8', '4', '2'], a=0,
              e='Un colț are doi vecini pe latură și unul pe colț.'),
         dict(q='De ce obstacolele se marchează întâi cu −1?', o=['Ca un număr 1 nou calculat să nu fie confundat cu un obstacol', 'Pentru că −1 e mai mic', 'Pentru a afișa mai ușor', 'Pentru că cerința o spune'], a=0,
              e='Transformarea se face în același tablou; fără marcaj, o parcelă cu un singur vecin obstacol ar deveni 1 și ar arăta ca un obstacol.'),
     ])


# 9 ------------------------------------------------------------------
def b_subsir(inp):
    a, b = inp.split('\n')[:2]
    a, b = a.strip(), b.strip()
    pos, j = [], 0
    for i, c in enumerate(a):
        if j < len(b) and c == b[j]:
            pos.append(i + 1)
            j += 1
    return ' '.join(map(str, pos)) if j == len(b) else 'nu'


def subsir_test():
    a = ''.join(R.choice('abc') for _ in range(R.randint(5, 100)))
    if R.random() < 0.5:
        idx = sorted(R.sample(range(len(a)), R.randint(1, min(10, len(a)))))
        b = ''.join(a[i] for i in idx)
    else:
        b = ''.join(R.choice('abc') for _ in range(R.randint(1, 12)))
    return a + '\n' + b


prog(id='3135', title='Cuvânt obținut prin ștergerea literelor',
     cerinta='Se citesc de la tastatură două cuvinte, a și b, pe rânduri separate, fiecare format din cel mult 100 de litere mici ale alfabetului englez. Scrie un program C/C++ care verifică dacă b se poate obține din a ștergând zero sau mai multe litere (fără a le schimba ordinea pe celelalte). În caz afirmativ, programul afișează pe ecran pozițiile din a (numerotate de la 1) ale literelor păstrate, separate prin câte un spațiu, alegând pentru fiecare literă a lui b cea mai din stânga poziție posibilă; altfel afișează mesajul nu.',
     input='Cuvântul a, apoi cuvântul b.', output='Pozițiile literelor păstrate sau mesajul nu.',
     constraints=['a și b au între 1 și 100 de litere mici'],
     explicatie='Pentru a = „bacalaureat” și b = „bat” se afișează 1 2 11: b de pe poziția 1, primul a de după el (poziția 2), primul t de după acesta (poziția 11). Pentru b = „tab” se afișează nu.',
     hint='Parcurge a o singură dată cu indicele i și ține în j litera din b pe care o cauți. Când a[i] == b[j], reții poziția i + 1 și treci la j + 1. La final, b s-a găsit dacă j a ajuns la lungimea lui b. Pozițiile le păstrezi într-un vector, pentru că mesajul nu se poate afla doar la sfârșit.',
     motiv='Doi indici care avansează în ritmuri diferite, alegerea „cât mai devreme” care e și corectă, și păstrarea pozițiilor până se știe rezultatul.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char a[101], b[101];
    int poz[101], j = 0;
    cin >> a >> b;
    int na = strlen(a), nb = strlen(b);
    for (int i = 0; i < na && j < nb; i++)
        if (a[i] == b[j]) {
            poz[j] = i + 1;
            j++;
        }
    if (j < nb) cout << "nu";
    else
        for (int k = 0; k < nb; k++) cout << poz[k] << " ";
    return 0;
}
''',
     tests=['bacalaureat\nbat', 'bacalaureat\ntab', 'a\na', 'a\nb', 'abc\nabcd', 'aaaa\naa', 'abcabc\ncab', 'informatica\nfrica', 'mama\nmama'] + [subsir_test() for _ in range(6)],
     brute=b_subsir,
     quiz=[
         dict(q='Pentru a = „abab” și b = „bb”, ce se afișează?', o=['2 4', '1 3', '4 2', 'nu'], a=0,
              e='Primul b e pe poziția 2, următorul b de după el pe poziția 4.'),
         dict(q='De ce alegerea celei mai din stânga poziții nu strică găsirea restului lui b?', o=['Lasă cât mai multe litere ale lui a pentru restul lui b', 'Pentru că a e sortat', 'Pentru că b e scurt', 'Uneori o strică'], a=0,
              e='Dacă b se poate obține cu o alegere oarecare, atunci se poate obține și alegând mereu cât mai devreme: rămâne un sufix cel puțin la fel de lung din a.'),
     ])


# 10 -----------------------------------------------------------------
def b_voc(inp):
    w = inp.split()
    return ' '.join(sorted(w, key=lambda x: sum(c in VOC for c in x)))


prog(id='3136', title='Cuvintele ordonate după numărul de vocale',
     cerinta='Un text are cel mult 255 de caractere, iar cuvintele lui sunt formate din litere mici ale alfabetului englez și sunt separate prin câte un spațiu. Vocalele sunt a, e, i, o, u. Scrie un program C/C++ care citește de la tastatură un text de tipul precizat și afișează pe ecran cuvintele textului, separate prin câte un spațiu, în ordinea crescătoare a numărului lor de vocale; cuvintele cu același număr de vocale se afișează în ordinea în care apar în text.',
     input='Textul, pe o linie.', output='Cuvintele, în ordinea cerută.',
     constraints=['textul are cel mult 255 de caractere', 'cuvintele sunt separate prin câte un spațiu'],
     explicatie='Pentru textul „examenul de bacalaureat este la iunie” se afișează „de la este examenul iunie bacalaureat” (1, 1, 2, 4, 4, 6 vocale; examenul și iunie au câte 4 și rămân în ordinea din text).',
     hint='Pune cuvintele într-un tablou de șiruri și numărul de vocale al fiecăruia într-un vector. Sortează după numărul de vocale cu o metodă care nu schimbă ordinea elementelor egale: de exemplu metoda bulelor, care interschimbă doar vecini strict în ordine greșită. Interschimbarea cuvintelor se face cu strcpy, printr-un șir auxiliar.',
     motiv='Sortarea unui tablou de șiruri după o cheie calculată, cu păstrarea ordinii la egalitate (stabilitate) și interschimbări cu strcpy.',
     code=r'''#include <iostream>
#include <cstring>
using namespace std;
int main() {
    char s[256], w[130][256], aux[256];
    int v[130], n = 0;
    cin.getline(s, 256);
    char *p = strtok(s, " ");
    while (p != NULL) {
        strcpy(w[n], p);
        v[n] = 0;
        for (int i = 0; w[n][i]; i++)
            if (strchr("aeiou", w[n][i])) v[n]++;
        n++;
        p = strtok(NULL, " ");
    }
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < n - 1 - i; j++)
            if (v[j] > v[j + 1]) {
                int t = v[j];
                v[j] = v[j + 1];
                v[j + 1] = t;
                strcpy(aux, w[j]);
                strcpy(w[j], w[j + 1]);
                strcpy(w[j + 1], aux);
            }
    for (int i = 0; i < n; i++) cout << w[i] << " ";
    return 0;
}
''',
     tests=['examenul de bacalaureat este la iunie', 'a', 'xyz', 'aeiou bcd a b', 'unu doi trei patru cinci sase', 'zzz yyy xxx'] +
           [text(words(R.randint(10, 60), 'abeiotx', 1, 7)) for _ in range(6)] + [text(words(120, 'ab', 1, 1))],
     brute=b_voc,
     quiz=[
         dict(q='Pentru textul „oaie cal rac” ce se afișează?', o=['cal rac oaie', 'rac cal oaie', 'oaie cal rac', 'cal oaie rac'], a=0,
              e='cal și rac au câte o vocală și rămân în ordinea din text; oaie are patru.'),
         dict(q='De ce metoda bulelor păstrează ordinea cuvintelor cu același număr de vocale?', o=['Interschimbă doar vecini cu v[j] > v[j + 1], niciodată egali', 'Pentru că e lentă', 'Pentru că parcurge de la stânga', 'Nu o păstrează'], a=0,
              e='Două cuvinte egale ca cheie nu se interschimbă niciodată direct, deci nici nu-și pot schimba ordinea relativă.'),
     ])
