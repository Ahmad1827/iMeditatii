"""Grile: Divide et Impera (Informatică, clasa a X-a).

Each grilă: q (the question), cod (C++ shown under it, optional), o (the
options), a (the right one's index), e (why), n (ușoară / medie / grea) and,
for a question about what code prints or returns, main: the body of a main()
that build.py compiles with cod and runs; its output must be exactly o[a].
"""

TITLU = 'Divide et Impera'
DESCRIERE = ('Grile despre metoda divide et impera: ideea ei, urmărirea subprogramelor recursive, '
             'numărul de apeluri, căutarea binară, MergeSort și QuickSort, complexitatea, '
             'exponențierea rapidă, Turnurile din Hanoi și greșelile frecvente.')

S = []


def sec(titlu, descriere):
    S.append(dict(titlu=titlu, descriere=descriere, intrebari=[]))


def g(q, o, a, e, n='medie', cod=None, main=None):
    S[-1]['intrebari'].append(dict(q=q, o=o, a=a, e=e, n=n, cod=cod, main=main))


# =============================================================================
sec('Ideea metodei', 'Ce înseamnă divide et impera, când se poate aplica și din ce pași e făcută.')

g('Care sunt cele trei etape ale metodei divide et impera, în ordine?',
  ['Descompunerea problemei în subprobleme, rezolvarea subproblemelor, combinarea rezultatelor',
   'Rezolvarea subproblemelor, descompunerea, combinarea',
   'Sortarea datelor, căutarea, afișarea',
   'Citirea, prelucrarea, afișarea'], 0,
  'Divide (împarte), impera (stăpânește: rezolvă subproblemele, de obicei recursiv), apoi combină soluțiile parțiale.', 'ușoară')

g('Când se poate aplica metoda divide et impera?',
  ['Când problema se poate împărți în subprobleme de același tip, independente, mai mici',
   'Doar când datele sunt sortate',
   'Doar când n este o putere a lui 2',
   'Când subproblemele se suprapun mult și se rezolvă de mai multe ori'], 0,
  'Subproblemele trebuie să fie de același fel cu problema inițială și să nu depindă una de alta. Dacă se repetă mult, programarea dinamică e mai potrivită.', 'ușoară')

g('Ce este „cazul de bază” într-un subprogram divide et impera?',
  ['Subproblema suficient de mică pentru a fi rezolvată direct, fără o nouă împărțire',
   'Primul apel din main',
   'Subproblema cu cele mai multe elemente',
   'Ultima linie a subprogramului'], 0,
  'De exemplu, un interval cu un singur element. Fără el, recursia nu s-ar opri.', 'ușoară')

g('Care dintre următorii algoritmi NU folosește metoda divide et impera?',
  ['Căutarea secvențială', 'Căutarea binară', 'Sortarea prin interclasare (MergeSort)', 'Sortarea rapidă (QuickSort)'], 0,
  'Căutarea secvențială parcurge elementele unul câte unul, fără să împartă problema.', 'ușoară')

g('Care dintre următorii algoritmi folosește metoda divide et impera?',
  ['Turnurile din Hanoi', 'Sortarea prin selecție', 'Sortarea prin metoda bulelor', 'Ciurul lui Eratostene'], 0,
  'Mutarea a n discuri se reduce la două mutări de n − 1 discuri și o mutare a discului mare.', 'ușoară')

g('La sortarea prin interclasare, în ce etapă se face cea mai mare parte a muncii?',
  ['La combinare (interclasarea celor două jumătăți sortate)', 'La descompunere', 'În cazul de bază', 'La citirea datelor'], 0,
  'Împărțirea e doar calculul mijlocului; interclasarea parcurge toate elementele.', 'medie')

g('La sortarea rapidă (QuickSort), în ce etapă se face cea mai mare parte a muncii?',
  ['La descompunere (partiționarea în jurul pivotului)', 'La combinare', 'În cazul de bază', 'Nu se face nicio muncă'], 0,
  'După partiționare, cele două părți sortate stau deja la locul lor: combinarea nu mai cere nimic.', 'medie')

g('De ce, pentru calculul lui Fibonacci, recursia f(n) = f(n − 1) + f(n − 2) nu este un bun exemplu de divide et impera?',
  ['Subproblemele nu sunt independente: aceleași valori se calculează de foarte multe ori',
   'Pentru că nu are caz de bază', 'Pentru că n e prea mic', 'Pentru că folosește adunarea'], 0,
  'f(n − 1) calculează din nou f(n − 2). Numărul de apeluri crește exponențial.', 'medie')

g('Câte subprobleme se rezolvă la fiecare pas al căutării binare?',
  ['Una singură', 'Două', 'Trei', 'n'], 0,
  'Comparând cu elementul din mijloc, știm în care jumătate să continuăm; cealaltă se aruncă.', 'medie')

g('Un subprogram divide et impera pentru maximul unui vector împarte v[st..dr] în v[st..m] și v[m+1..dr]. Ce face etapa de combinare?',
  ['Alege cea mai mare dintre cele două valori întoarse', 'Adună cele două valori', 'Sortează vectorul', 'Afișează elementele'], 0,
  'max(st, dr) = maximul dintre max(st, m) și max(m + 1, dr).', 'ușoară')

g('Pentru suma elementelor unui vector, prin divide et impera, care este o variantă corectă de caz de bază?',
  ['Dacă st == dr, se întoarce v[st]', 'Dacă st == dr, se întoarce 0', 'Dacă st < dr, se întoarce v[st]', 'Dacă m == 0, se întoarce 1'], 0,
  'Un interval cu un singur element are suma egală cu acel element.', 'ușoară')

g('Ce condiție trebuie să îndeplinească împărțirea în subprobleme, ca recursia să se termine?',
  ['Fiecare subproblemă să fie strict mai mică decât problema din care provine',
   'Subproblemele să fie egale ca mărime',
   'Să fie exact două subprobleme',
   'Subproblemele să aibă un număr par de elemente'], 0,
  'Altfel s-ar putea ajunge la aceeași problemă la nesfârșit.', 'medie')

g('Ce tip de subprogram se folosește de obicei pentru a implementa metoda divide et impera?',
  ['Recursiv', 'Fără parametri', 'Care nu întoarce nicio valoare', 'Care citește datele'], 0,
  'Fiecare subproblemă se rezolvă prin același subprogram, cu alți parametri (de obicei capetele unui interval).', 'ușoară')

g('Care dintre afirmații despre metoda divide et impera este adevărată?',
  ['Subproblemele pot avea dimensiuni diferite (de exemplu la QuickSort)',
   'Subproblemele au mereu exact jumătate din dimensiune',
   'Se aplică doar vectorilor',
   'Nu se poate scrie decât recursiv'], 0,
  'La QuickSort pivotul poate împărți inegal. Metoda se aplică și numerelor (exponențiere), matricelor, figurilor; se poate scrie și iterativ (căutarea binară).', 'medie')

g('Un subprogram verifică prin divide et impera dacă un vector e sortat crescător: sortat(st, dr) = sortat(st, m) și sortat(m + 1, dr) și ... ce condiție mai trebuie?',
  ['v[m] ≤ v[m + 1]', 'v[st] ≤ v[dr]', 'v[m] ≥ v[m + 1]', 'Nicio altă condiție'], 0,
  'Cele două jumătăți pot fi sortate fiecare, dar „legătura” dintre ele (ultimul din stânga și primul din dreapta) trebuie verificată.', 'medie')

g('La numărarea inversiunilor prin MergeSort, inversiunile cu un element în fiecare jumătate se numără...',
  ['În timpul interclasării: când se ia un element din dreapta, se adaugă câte elemente au rămas în stânga',
   'În cazul de bază', 'Înainte de împărțire', 'Nu se pot număra așa'], 0,
  'Elementele rămase în stânga sunt mai mari decât cel luat din dreapta și se aflau înaintea lui.', 'grea')

g('Ce cerință face ca metoda să fie mai rapidă decât o rezolvare directă, în cazul MergeSort?',
  ['Combinarea a două părți sortate se face în timp liniar', 'Cazul de bază e rapid', 'Recursia e mai rapidă decât un for', 'Nu e mai rapidă'], 0,
  'Interclasarea e O(n), deci T(n) = 2T(n/2) + O(n) = O(n log n), față de O(n²) la sortările simple.', 'grea')

g('Care afirmație despre căutarea binară este adevărată?',
  ['Se poate aplica doar pe un vector sortat (sau pe o funcție monotonă)', 'Se poate aplica pe orice vector', 'Găsește mereu prima apariție a valorii', 'Are complexitatea O(n)'], 0,
  'Decizia „caut la stânga sau la dreapta” se bazează pe ordine.', 'ușoară')

# =============================================================================
sec('Urmărește codul', 'Ce afișează sau ce valoare întoarce un subprogram recursiv. Răspunsurile au fost verificate rulând codul.')

g('Ce valoare are f(1, 5)?',
  ['15', '10', '5', '14'], 0, 'f(st, dr) este suma numerelor de la st la dr: 1 + 2 + 3 + 4 + 5 = 15.', 'ușoară',
  cod='''int f(int st, int dr) {
    if (st == dr) return st;
    int m = (st + dr) / 2;
    return f(st, m) + f(m + 1, dr);
}''', main='cout << f(1, 5);')

g('Ce valoare are f(1, 6)?',
  ['48', '720', '21', '36'], 0, 'f calculează produsul numerelor pare din interval: 2 · 4 · 6 = 48.', 'medie',
  cod='''int f(int st, int dr) {
    if (st == dr) return (st % 2 == 0) ? st : 1;
    int m = (st + dr) / 2;
    return f(st, m) * f(m + 1, dr);
}''', main='cout << f(1, 6);')

g('Pentru v = {3, 8, 1, 9, 4, 7} (indexat de la 0), ce valoare are f(0, 5)?',
  ['9', '8', '7', '32'], 0, 'f întoarce maximul din v[st..dr].', 'ușoară',
  cod='''int v[] = {3, 8, 1, 9, 4, 7};
int f(int st, int dr) {
    if (st == dr) return v[st];
    int m = (st + dr) / 2;
    int a = f(st, m), b = f(m + 1, dr);
    return a > b ? a : b;
}''', main='cout << f(0, 5);')

g('Pentru v = {2, 5, 4, 7, 6, 9} (indexat de la 0), ce valoare are f(0, 5)?',
  ['3', '6', '0', '2'], 0, 'f numără elementele impare: 5, 7, 9.', 'ușoară',
  cod='''int v[] = {2, 5, 4, 7, 6, 9};
int f(int st, int dr) {
    if (st == dr) return v[st] % 2;
    int m = (st + dr) / 2;
    return f(st, m) + f(m + 1, dr);
}''', main='cout << f(0, 5);')

g('Ce se afișează în urma apelului f(1, 7)?',
  ['4 2 1 3 6 5 7', '1 2 3 4 5 6 7', '4 6 7 5 2 3 1', '1 3 2 5 7 6 4'], 0,
  'Se afișează mijlocul, apoi tot ce e în stânga lui (la fel), apoi tot ce e în dreapta.', 'medie',
  cod='''void f(int st, int dr) {
    if (st > dr) return;
    int m = (st + dr) / 2;
    cout << m << ' ';
    f(st, m - 1);
    f(m + 1, dr);
}''', main='f(1, 7);')

g('Ce se afișează în urma apelului f(1, 7)?',
  ['1 3 2 5 7 6 4', '4 2 1 3 6 5 7', '1 2 3 4 5 6 7', '7 6 5 4 3 2 1'], 0,
  'Acum mijlocul se afișează după ambele apeluri: întâi tot ce ține de stânga, apoi de dreapta, apoi m.', 'grea',
  cod='''void f(int st, int dr) {
    if (st > dr) return;
    int m = (st + dr) / 2;
    f(st, m - 1);
    f(m + 1, dr);
    cout << m << ' ';
}''', main='f(1, 7);')

g('Ce se afișează în urma apelului f(1, 7)?',
  ['1 2 3 4 5 6 7', '4 2 1 3 6 5 7', '1 3 2 5 7 6 4', '4 2 6 1 3 5 7'], 0,
  'Mijlocul se afișează între cele două apeluri: ordinea crescătoare (ca parcurgerea în inordine).', 'medie',
  cod='''void f(int st, int dr) {
    if (st > dr) return;
    int m = (st + dr) / 2;
    f(st, m - 1);
    cout << m << ' ';
    f(m + 1, dr);
}''', main='f(1, 7);')

g('Ce se afișează în urma apelului f(1, 8)?',
  ['1 2 3 4 5 6 7 8', '8 7 6 5 4 3 2 1', '4 2 1 3 6 5 7 8', '1 8'], 0,
  'Fiecare număr se afișează în cazul de bază, iar stânga se tratează mereu înaintea dreptei.', 'ușoară',
  cod='''void f(int st, int dr) {
    if (st == dr) { cout << st << ' '; return; }
    int m = (st + dr) / 2;
    f(st, m);
    f(m + 1, dr);
}''', main='f(1, 8);')

g('Ce se afișează în urma apelului f(1, 8)?',
  ['8 7 6 5 4 3 2 1', '1 2 3 4 5 6 7 8', '5 6 7 8 1 2 3 4', '4 3 2 1 8 7 6 5'], 0,
  'Jumătatea dreaptă este tratată înaintea celei stângi, la fiecare nivel.', 'medie',
  cod='''void f(int st, int dr) {
    if (st == dr) { cout << st << ' '; return; }
    int m = (st + dr) / 2;
    f(m + 1, dr);
    f(st, m);
}''', main='f(1, 8);')

g('Ce valoare are f(2, 10)?',
  ['1024', '20', '512', '100'], 0, 'f(a, n) calculează aⁿ prin exponențiere rapidă: 2¹⁰ = 1024.', 'ușoară',
  cod='''long long f(long long a, int n) {
    if (n == 0) return 1;
    long long p = f(a, n / 2);
    if (n % 2 == 0) return p * p;
    return p * p * a;
}''', main='cout << f(2, 10);')

g('Ce valoare are f(3, 5)?',
  ['243', '15', '81', '125'], 0, '3⁵ = 243. Exponentul trece prin 5, 2, 1, 0.', 'ușoară',
  cod='''long long f(long long a, int n) {
    if (n == 0) return 1;
    long long p = f(a, n / 2);
    if (n % 2 == 0) return p * p;
    return p * p * a;
}''', main='cout << f(3, 5);')

g('Pentru v = {12, 18, 30, 42} (indexat de la 0), ce valoare are f(0, 3)?',
  ['6', '2', '12', '3'], 0, 'f calculează cel mai mare divizor comun al elementelor: cmmdc(12, 18, 30, 42) = 6.', 'medie',
  cod='''int v[] = {12, 18, 30, 42};
int cmmdc(int a, int b) { while (b) { int r = a % b; a = b; b = r; } return a; }
int f(int st, int dr) {
    if (st == dr) return v[st];
    int m = (st + dr) / 2;
    return cmmdc(f(st, m), f(m + 1, dr));
}''', main='cout << f(0, 3);')

g('Ce valoare are f(1, 20)?',
  ['6', '7', '20', '3'], 0, 'f numără multiplii lui 3 din interval: 3, 6, 9, 12, 15, 18.', 'medie',
  cod='''int f(int st, int dr) {
    if (st == dr) return st % 3 == 0;
    int m = (st + dr) / 2;
    return f(st, m) + f(m + 1, dr);
}''', main='cout << f(1, 20);')

g('Pentru v = {5, 1, 4, 1, 3} (indexat de la 0), ce afișează apelul f(0, 4)?',
  ['1', '3', '4', '0'], 0, 'f întoarce poziția primei apariții a minimului: v[1] = 1. La egalitate se păstrează poziția din stânga (comparație strictă).', 'medie',
  cod='''int v[] = {5, 1, 4, 1, 3};
int f(int st, int dr) {
    if (st == dr) return st;
    int m = (st + dr) / 2;
    int p = f(st, m), q = f(m + 1, dr);
    return v[q] < v[p] ? q : p;
}''', main='cout << f(0, 4);')

g('Pentru v = {5, 1, 4, 1, 3} (indexat de la 0), ce afișează apelul f(0, 4)? (comparația e acum ≤)',
  ['3', '1', '4', '0'], 0, 'Cu v[q] <= v[p], la egalitate câștigă poziția din dreapta, deci ultima apariție a minimului: 3.', 'grea',
  cod='''int v[] = {5, 1, 4, 1, 3};
int f(int st, int dr) {
    if (st == dr) return st;
    int m = (st + dr) / 2;
    int p = f(st, m), q = f(m + 1, dr);
    return v[q] <= v[p] ? q : p;
}''', main='cout << f(0, 4);')

g('Ce valoare are f(1, 100)?',
  ['5050', '100', '4950', '10100'], 0, 'f(st, dr) = st + … + dr, deci 1 + … + 100 = 5050.', 'ușoară',
  cod='''int f(int st, int dr) {
    if (st > dr) return 0;
    if (st == dr) return st;
    int m = (st + dr) / 2;
    return f(st, m) + f(m + 1, dr);
}''', main='cout << f(1, 100);')

g('Ce afișează secvența de mai jos?',
  ['13', '9', '15', '8'], 0, 'f(1) = 1, f(2) = 1 + 1 + 1 = 3, f(3) = f(1) + f(2) + 1 = 5, f(4) = f(2) + f(2) + 1 = 7, f(7) = f(3) + f(4) + 1 = 13.', 'grea',
  cod='''int f(int n) {
    if (n <= 1) return 1;
    return f(n / 2) + f(n - n / 2) + 1;
}''', main='cout << f(7);')

g('Ce valoare are f(10)?',
  ['4', '3', '10', '5'], 0, 'f(n) = 1 + f(n / 2), cu f(1) = 1: 10 → 5 → 2 → 1, deci 4 (numărul de cifre ale lui 10 în baza 2).', 'ușoară',
  cod='''int f(int n) {
    if (n == 1) return 1;
    return 1 + f(n / 2);
}''', main='cout << f(10);')

g('Ce se afișează în urma apelului f(13)?',
  ['1101', '1011', '13', '0111'], 0, 'Se afișează întâi cifrele lui n / 2, apoi n % 2: scrierea lui 13 în baza 2.', 'medie',
  cod='''void f(int n) {
    if (n == 0) return;
    f(n / 2);
    cout << n % 2;
}''', main='f(13);')

g('Pentru vectorul v = {1, 3, 5, 7, 9, 11, 13} (indexat de la 0), ce afișează apelul f(0, 6, 4)?',
  ['3 1 2', '3 1', '3 2', '3 1 2 -1'], 0, 'm = 3 (4 < 7, dr = 2), m = 1 (4 > 3, st = 2), m = 2 (4 < 5, dr = 1), apoi st > dr: valoarea nu există. Se afișează doar mijloacele: 3 1 2.', 'grea',
  cod='''int v[] = {1, 3, 5, 7, 9, 11, 13};
int f(int st, int dr, int x) {
    if (st > dr) return -1;
    int m = (st + dr) / 2;
    cout << m << ' ';
    if (v[m] == x) return m;
    if (x < v[m]) return f(st, m - 1, x);
    return f(m + 1, dr, x);
}''', main='f(0, 6, 4);')

g('Pentru v = {1, 3, 5, 7, 9, 11, 13} (indexat de la 0), ce valoare întoarce f(0, 6, 8)?',
  ['-1', '3', '4', '8'], 0, 'f este căutarea binară recursivă; 8 nu se află în vector.', 'ușoară',
  cod='''int v[] = {1, 3, 5, 7, 9, 11, 13};
int f(int st, int dr, int x) {
    if (st > dr) return -1;
    int m = (st + dr) / 2;
    if (v[m] == x) return m;
    if (x < v[m]) return f(st, m - 1, x);
    return f(m + 1, dr, x);
}''', main='cout << f(0, 6, 8);')

g('Ce valoare are f(0, 7) pentru v = {4, 4, 4, 2, 4, 4, 4, 4}?',
  ['0', '1', '7', '4'], 0, 'f întoarce 1 dacă toate elementele din interval sunt egale. Nu sunt (v[3] = 2).', 'medie',
  cod='''int v[] = {4, 4, 4, 2, 4, 4, 4, 4};
int f(int st, int dr) {
    if (st == dr) return 1;
    int m = (st + dr) / 2;
    return f(st, m) && f(m + 1, dr) && v[st] == v[m + 1];
}''', main='cout << f(0, 7);')

g('Ce valoare are f(1, 4)?',
  ['24', '10', '4', '64'], 0, 'Produsul numerelor de la 1 la 4: 4! = 24.', 'ușoară',
  cod='''long long f(int st, int dr) {
    if (st == dr) return st;
    int m = (st + dr) / 2;
    return f(st, m) * f(m + 1, dr);
}''', main='cout << f(1, 4);')

g('Ce se afișează în urma apelului f(3)?',
  ['1 2 1 3 1 2 1', '3 2 1 2 1 2 3', '1 2 3 2 1', '3 2 2 1 1 1 1'], 0,
  'f(n) afișează f(n − 1), apoi n, apoi din nou f(n − 1): f(1) = 1, f(2) = 1 2 1, f(3) = 1 2 1 3 1 2 1. Sunt chiar discurile mutate în Turnurile din Hanoi cu 3 discuri.', 'medie',
  cod='''void f(int n) {
    if (n == 0) return;
    f(n - 1);
    cout << n << ' ';
    f(n - 1);
}''', main='f(3);')

g('Ce afișează apelul f(1, 3, 2, 2) (Turnurile din Hanoi cu 2 discuri, de pe tija 1 pe tija 3)?',
  ['1-2 1-3 2-3', '1-3 1-2 3-2', '1-2 2-3 1-3', '1-3 2-3 1-2'], 0,
  'Discul mic pe tija auxiliară, discul mare pe destinație, apoi discul mic peste el.', 'ușoară',
  cod='''void f(int a, int b, int c, int n) {   // n discuri de pe a pe b, cu c auxiliar
    if (n == 0) return;
    f(a, c, b, n - 1);
    cout << a << '-' << b << ' ';
    f(c, b, a, n - 1);
}''', main='f(1, 3, 2, 2);')

g('Ce afișează apelul f(1, 3, 2, 3)?',
  ['1-3 1-2 3-2 1-3 2-1 2-3 1-3', '1-2 1-3 2-3 1-2 3-1 3-2 1-2', '1-3 1-2 2-3 1-3 2-1 3-2 1-3', '1-2 2-3 1-3 1-2 3-1 2-3 1-3'], 0,
  'Cu 3 discuri sunt 7 mutări; prima mută discul mic direct pe destinație (n impar).', 'medie',
  cod='''void f(int a, int b, int c, int n) {
    if (n == 0) return;
    f(a, c, b, n - 1);
    cout << a << '-' << b << ' ';
    f(c, b, a, n - 1);
}''', main='f(1, 3, 2, 3);')

g('Pentru v = {3, 1, 2} și apelul f(0, 2), ce afișează programul?',
  ['1 2 3', '3 1 2', '1 3 2', '2 1 3'], 0, 'f este MergeSort; după sortare se afișează vectorul.', 'ușoară',
  cod='''int v[] = {3, 1, 2}, aux[3];
void f(int st, int dr) {
    if (st >= dr) return;
    int m = (st + dr) / 2;
    f(st, m); f(m + 1, dr);
    int i = st, j = m + 1, k = st;
    while (i <= m && j <= dr) aux[k++] = v[i] <= v[j] ? v[i++] : v[j++];
    while (i <= m) aux[k++] = v[i++];
    while (j <= dr) aux[k++] = v[j++];
    for (k = st; k <= dr; k++) v[k] = aux[k];
}''', main='f(0, 2); for (int i = 0; i < 3; i++) cout << v[i] << " ";')

g('Ce valoare are f(5, 3)?',
  ['15', '8', '125', '53'], 0, 'f(a, b) înmulțește prin înjumătățirea lui b: a · b = 2 · (a · (b / 2)) + a · (b % 2). Deci 5 · 3 = 15.', 'medie',
  cod='''int f(int a, int b) {
    if (b == 0) return 0;
    int t = f(a, b / 2);
    return b % 2 ? t + t + a : t + t;
}''', main='cout << f(5, 3);')

g('Ce valoare are f(1, 16)?',
  ['5', '4', '16', '8'], 0, 'Fiecare apel adaugă 1 și coboară doar în jumătatea stângă: lungimile 16, 8, 4, 2, 1, adică 5 apeluri.', 'medie',
  cod='''int f(int st, int dr) {
    if (st == dr) return 1;
    int m = (st + dr) / 2;
    return 1 + f(st, m);
}''', main='cout << f(1, 16);')

# =============================================================================
sec('Câte apeluri?', 'Numărul de apeluri, adâncimea recursiei și de câte ori se execută o instrucțiune. Răspunsurile au fost verificate rulând codul.')

g('De câte ori se apelează f (inclusiv apelul din main) pentru f(1, 8)?',
  ['15', '8', '16', '7'], 0, 'Arborele de apeluri are 8 frunze (intervalele cu un element) și 7 noduri interne: 2 · 8 − 1 = 15.', 'medie',
  cod='''int nr = 0;
void f(int st, int dr) {
    nr++;
    if (st == dr) return;
    int m = (st + dr) / 2;
    f(st, m);
    f(m + 1, dr);
}''', main='f(1, 8); cout << nr;')

g('De câte ori se apelează f (inclusiv primul apel) pentru f(1, 10)?',
  ['19', '10', '20', '9'], 0, 'Pentru orice n, împărțirea până la intervale de un element dă 2n − 1 apeluri: 2 · 10 − 1 = 19.', 'medie',
  cod='''int nr = 0;
void f(int st, int dr) {
    nr++;
    if (st == dr) return;
    int m = (st + dr) / 2;
    f(st, m);
    f(m + 1, dr);
}''', main='f(1, 10); cout << nr;')

g('De câte ori se apelează f (inclusiv primul apel) pentru f(1, 7)?',
  ['15', '7', '8', '13'], 0, 'Cu cazul de bază st > dr, fiecare dintre cele 7 numere e un apel, iar fiecare apel are 2 fii; plus 8 apeluri „goale”: 7 + 8 = 15.', 'grea',
  cod='''int nr = 0;
void f(int st, int dr) {
    nr++;
    if (st > dr) return;
    int m = (st + dr) / 2;
    f(st, m - 1);
    f(m + 1, dr);
}''', main='f(1, 7); cout << nr;')

g('Câte apeluri face căutarea binară recursivă f(0, 14, x) dacă x nu este în vectorul sortat de 15 elemente și este mai mare decât toate?',
  ['5', '4', '15', '8'], 0, 'Intervalele au 15, 7, 3, 1 elemente, apoi un apel cu st > dr: 5 apeluri.', 'medie',
  cod='''int v[15], nr = 0;
int f(int st, int dr, int x) {
    nr++;
    if (st > dr) return -1;
    int m = (st + dr) / 2;
    if (v[m] == x) return m;
    if (x < v[m]) return f(st, m - 1, x);
    return f(m + 1, dr, x);
}''', main='for (int i = 0; i < 15; i++) v[i] = 2 * i; f(0, 14, 1000); cout << nr;')

g('De câte ori se apelează f (inclusiv primul apel) pentru f(2, 13)?',
  ['5', '13', '4', '7'], 0, 'Exponentul trece prin 13, 6, 3, 1, 0: 5 apeluri.', 'ușoară',
  cod='''int nr = 0;
long long f(long long a, int n) {
    nr++;
    if (n == 0) return 1;
    long long p = f(a, n / 2);
    return n % 2 ? p * p * a : p * p;
}''', main='f(2, 13); cout << nr;')

g('De câte ori se apelează f (inclusiv primul apel) pentru f(2, 13) în varianta de mai jos?',
  ['31', '5', '13', '9'], 0, 'f(a, n / 2) e apelat de două ori: apeluri(n) = 1 + 2 · apeluri(n / 2), cu apeluri(0) = 1. Pentru 0, 1, 3, 6, 13 se obține 1, 3, 7, 15, 31: numărul de apeluri crește proporțional cu n, nu cu log n. De aceea rezultatul unui apel se păstrează într-o variabilă.', 'grea',
  cod='''int nr = 0;
long long f(long long a, int n) {
    nr++;
    if (n == 0) return 1;
    if (n % 2 == 0) return f(a, n / 2) * f(a, n / 2);
    return f(a, n / 2) * f(a, n / 2) * a;
}''', main='f(2, 13); cout << nr;')

g('Câte mutări face algoritmul Turnurilor din Hanoi pentru 5 discuri?',
  ['31', '32', '25', '10'], 0, 'M(n) = 2 · M(n − 1) + 1, cu M(1) = 1, deci M(n) = 2ⁿ − 1 = 31.', 'ușoară',
  cod='''int nr = 0;
void hanoi(int n, int a, int b, int c) {
    if (n == 0) return;
    hanoi(n - 1, a, c, b);
    nr++;
    hanoi(n - 1, c, b, a);
}''', main='hanoi(5, 1, 3, 2); cout << nr;')

g('De câte ori este mutat discul cel mai mic în Turnurile din Hanoi cu 4 discuri?',
  ['8', '1', '4', '15'], 0, 'Discul d se mută de 2ⁿ⁻ᵈ ori: discul 1 de 2³ = 8 ori, adică la fiecare a doua mutare.', 'medie',
  cod='''int nr = 0;
void hanoi(int n, int a, int b, int c) {
    if (n == 0) return;
    hanoi(n - 1, a, c, b);
    if (n == 1) nr++;
    hanoi(n - 1, c, b, a);
}''', main='hanoi(4, 1, 3, 2); cout << nr;')

g('Care este adâncimea maximă a recursiei (numărul de apeluri active simultan) pentru f(1, 16)?',
  ['5', '16', '4', '31'], 0, 'Lungimile intervalelor pe un drum: 16, 8, 4, 2, 1, adică 5 apeluri unul în altul.', 'medie',
  cod='''int ad = 0, maxim = 0;
void f(int st, int dr) {
    ad++;
    if (ad > maxim) maxim = ad;
    if (st < dr) {
        int m = (st + dr) / 2;
        f(st, m);
        f(m + 1, dr);
    }
    ad--;
}''', main='f(1, 16); cout << maxim;')

g('Câte apeluri face funcția de mai jos pentru f(5) (inclusiv primul)?',
  ['15', '5', '8', '9'], 0, 'Fibonacci recursiv: apeluri(n) = apeluri(n − 1) + apeluri(n − 2) + 1, cu 1 pentru n ≤ 1: 1, 1, 3, 5, 9, 15.', 'grea',
  cod='''int nr = 0;
int f(int n) {
    nr++;
    if (n <= 1) return n;
    return f(n - 1) + f(n - 2);
}''', main='f(5); cout << nr;')

g('De câte ori se execută instrucțiunea cout << "*" în urma apelului f(1, 8)?',
  ['7', '8', '15', '3'], 0, '"*" se afișează doar în apelurile care se împart (noduri interne): 8 − 1 = 7.', 'medie',
  cod='''void f(int st, int dr) {
    if (st == dr) return;
    cout << "*";
    int m = (st + dr) / 2;
    f(st, m);
    f(m + 1, dr);
}''', main='stringstream ss; auto vechi = cout.rdbuf(ss.rdbuf()); f(1, 8); cout.rdbuf(vechi); cout << ss.str().size();')

g('Câte caractere „*” se afișează în urma apelului f(1, 8)?',
  ['32', '8', '24', '64'], 0, 'Fiecare apel afișează câte o stea pentru fiecare element al intervalului său; pe fiecare dintre cele 4 niveluri ale arborelui de apeluri sunt 8 elemente în total: 4 · 8 = 32 (n log₂ n + n).', 'grea',
  cod='''void f(int st, int dr) {
    for (int i = st; i <= dr; i++) cout << "*";
    if (st == dr) return;
    int m = (st + dr) / 2;
    f(st, m);
    f(m + 1, dr);
}''', main='stringstream ss; auto vechi = cout.rdbuf(ss.rdbuf()); f(1, 8); cout.rdbuf(vechi); cout << ss.str().size();')

g('Câte apeluri face f(1, 27) (inclusiv primul)?',
  ['40', '27', '9', '81'], 0, 'Fiecare interval se împarte în trei. Pentru 27 = 3³: 1 + 3 + 9 + 27 = 40 apeluri.', 'grea',
  cod='''int nr = 0;
void f(int st, int dr) {
    nr++;
    if (st == dr) return;
    int t = (dr - st + 1) / 3;
    f(st, st + t - 1);
    f(st + t, st + 2 * t - 1);
    f(st + 2 * t, dr);
}''', main='f(1, 27); cout << nr;')

g('Câte comparații între elemente face interclasarea vectorilor {1, 3, 5} și {2, 4, 6}?',
  ['5', '6', '3', '9'], 0, 'Se compară până se golește unul dintre vectori: 1-2, 3-2, 3-4, 5-4, 5-6, apoi 6 se copiază fără comparație.', 'medie',
  cod='''int nr = 0;
void interclasare(int a[], int n, int b[], int m, int c[]) {
    int i = 0, j = 0, k = 0;
    while (i < n && j < m) {
        nr++;
        if (a[i] <= b[j]) c[k++] = a[i++];
        else c[k++] = b[j++];
    }
    while (i < n) c[k++] = a[i++];
    while (j < m) c[k++] = b[j++];
}''', main='int a[] = {1, 3, 5}, b[] = {2, 4, 6}, c[6]; interclasare(a, 3, b, 3, c); cout << nr;')

g('Câte comparații între elemente face interclasarea vectorilor {1, 2, 3} și {7, 8, 9}?',
  ['3', '5', '6', '1'], 0, 'Elementele din primul vector se termină după 3 comparații (fiecare cu 7); restul se copiază.', 'medie',
  cod='''int nr = 0;
void interclasare(int a[], int n, int b[], int m, int c[]) {
    int i = 0, j = 0, k = 0;
    while (i < n && j < m) {
        nr++;
        if (a[i] <= b[j]) c[k++] = a[i++];
        else c[k++] = b[j++];
    }
    while (i < n) c[k++] = a[i++];
    while (j < m) c[k++] = b[j++];
}''', main='int a[] = {1, 2, 3}, b[] = {7, 8, 9}, c[6]; interclasare(a, 3, b, 3, c); cout << nr;')

# =============================================================================
sec('Căutarea binară', 'Mijlocul, intervalele, numărul de pași, prima și ultima apariție, căutarea pe rezultat.')

g('În vectorul sortat 2 5 8 12 16 23 38 56 72 91 (poziții de la 1) se caută binar valoarea 23, cu m = (st + dr) / 2. Ce poziții se verifică, în ordine?',
  ['5 8 6', '5 6', '6', '5 7 6'], 0, 'm = 5 (16 < 23), st = 6; m = 8 (56 > 23), dr = 7; m = 6 (23, găsit).', 'medie',
  cod='''int v[] = {0, 2, 5, 8, 12, 16, 23, 38, 56, 72, 91};
void cauta(int x) {
    int st = 1, dr = 10;
    while (st <= dr) {
        int m = (st + dr) / 2;
        cout << m;
        if (v[m] == x) return;
        cout << ' ';
        if (x < v[m]) dr = m - 1; else st = m + 1;
    }
}''', main='cauta(23);')

g('Care este numărul maxim de comparații cu elemente ale vectorului făcute de căutarea binară într-un vector sortat cu 1000 de elemente?',
  ['10', '500', '1000', '100'], 0, '2¹⁰ = 1024 ≥ 1000: după cel mult 10 înjumătățiri intervalul se golește.', 'medie')

g('Care este numărul maxim de elemente pe care îl poate avea un vector sortat dacă vrem ca orice căutare binară să facă cel mult 5 comparații cu elementele lui?',
  ['31', '32', '25', '16'], 0, 'Cu k comparații se pot distinge cel mult 2ᵏ − 1 poziții: 2⁵ − 1 = 31.', 'grea')

g('Într-un vector sortat cu 100 de elemente, căutarea binară a unei valori care nu există face cel puțin câte comparații?',
  ['6', '1', '7', '50'], 0, 'Intervalele scad, în cel mai fericit caz, ca 100, 49, 24, 11, 5, 2 și 0: cel puțin 6 comparații. În cel mai rău caz sunt 7.', 'grea',
  cod='''int minim = 100;
void cauta(int st, int dr, int k) {
    if (st > dr) { if (k < minim) minim = k; return; }
    int m = (st + dr) / 2;
    cauta(st, m - 1, k + 1);
    cauta(m + 1, dr, k + 1);
}''', main='cauta(1, 100, 0); cout << minim;')

g('Pentru vectorul sortat 1 2 2 2 3 5 (poziții de la 1), ce întoarce funcția pentru x = 2?',
  ['2', '3', '4', '1'], 0, 'Când v[m] ≥ x, dr = m (rămânem cu m în interval); funcția găsește prima poziție cu v[p] ≥ x, adică prima apariție a lui 2.', 'medie',
  cod='''int v[] = {0, 1, 2, 2, 2, 3, 5};
int f(int x) {
    int st = 1, dr = 6;
    while (st < dr) {
        int m = (st + dr) / 2;
        if (v[m] >= x) dr = m;
        else st = m + 1;
    }
    return st;
}''', main='cout << f(2);')

g('Pentru vectorul sortat 1 2 2 2 3 5 (poziții de la 1), ce întoarce funcția pentru x = 2?',
  ['4', '2', '3', '5'], 0, 'Funcția caută ultima poziție cu v[p] ≤ x (m rotunjit în sus), adică ultima apariție a lui 2.', 'grea',
  cod='''int v[] = {0, 1, 2, 2, 2, 3, 5};
int f(int x) {
    int st = 1, dr = 6;
    while (st < dr) {
        int m = (st + dr + 1) / 2;
        if (v[m] <= x) st = m;
        else dr = m - 1;
    }
    return st;
}''', main='cout << f(2);')

g('În bucla while (st < dr) { m = (st + dr) / 2; if (cond(m)) st = m; else dr = m - 1; }, ce se poate întâmpla?',
  ['Bucla poate să nu se mai termine, de exemplu pentru st = 4, dr = 5 și cond(4) adevărat', 'Nimic, e corectă', 'Se poate depăși vectorul', 'Găsește mereu prima poziție'], 0,
  'm = (4 + 5) / 2 = 4, iar st = m nu schimbă intervalul. Când se folosește st = m, mijlocul trebuie rotunjit în sus: m = (st + dr + 1) / 2.', 'grea')

g('Ce face „căutarea binară pe rezultat”?',
  ['Caută cea mai mică (sau cea mai mare) valoare a răspunsului pentru care o condiție monotonă e îndeplinită', 'Caută rezultatul într-un vector sortat', 'Sortează rezultatele', 'Verifică toate valorile posibile ale răspunsului, una câte una'], 0,
  'De exemplu, capacitatea minimă a unui camion: dacă merge cu C, merge și cu orice C mai mare.', 'medie')

g('Pentru rădăcina pătrată întreagă a lui n = 10¹⁸ prin căutare binară între 0 și 10⁹, aproximativ câți pași se fac?',
  ['30', '10⁹', '60', '1000'], 0, 'log₂ 10⁹ ≈ 30.', 'medie')

g('De ce se scrie uneori m = st + (dr − st) / 2 în loc de m = (st + dr) / 2?',
  ['Ca st + dr să nu depășească tipul int când capetele sunt foarte mari', 'Ca să se rotunjească în sus', 'E mai rapid', 'Ca m să fie par'], 0,
  'Pentru st, dr aproape de 2·10⁹, suma lor depășește int; diferența nu.', 'medie')

g('Ce valoare întoarce funcția pentru n = 50?',
  ['7', '8', '25', '6'], 0, 'Funcția caută ultimul r cu r · r ≤ n (rădăcina pătrată întreagă): 7 · 7 = 49 ≤ 50, dar 8 · 8 = 64 > 50.', 'medie',
  cod='''int f(int n) {
    int st = 0, dr = n;
    while (st < dr) {
        int m = (st + dr + 1) / 2;
        if ((long long)m * m <= n) st = m;
        else dr = m - 1;
    }
    return st;
}''', main='cout << f(50);')

g('Pentru vectorul crescător și apoi descrescător 1 3 7 12 9 4 (poziții de la 1), ce întoarce funcția?',
  ['4', '3', '12', '5'], 0, 'Funcția caută vârful: dacă v[m] < v[m + 1] suntem pe urcare. Vârful 12 este pe poziția 4.', 'medie',
  cod='''int v[] = {0, 1, 3, 7, 12, 9, 4};
int f() {
    int st = 1, dr = 6;
    while (st < dr) {
        int m = (st + dr) / 2;
        if (v[m] < v[m + 1]) st = m + 1;
        else dr = m;
    }
    return st;
}''', main='cout << f();')

g('Care dintre vectori NU permite căutarea binară a unei valori (în forma obișnuită)?',
  ['5 3 8 1 9', '1 3 5 8 9', '9 8 5 3 1 (cu comparațiile inversate)', '1 1 1 1 1'], 0,
  'Vectorul trebuie să fie sortat; o ordonare descrescătoare merge dacă se inversează comparațiile.', 'ușoară')

g('Funcția lower_bound(v, v + n, x) din biblioteca algorithm întoarce...',
  ['Un pointer la prima poziție cu v[i] ≥ x (sau v + n dacă nu există)', 'Poziția ultimei apariții a lui x', 'Valoarea minimă din vector', 'true dacă x există'], 0,
  'upper_bound întoarce prima poziție cu v[i] > x; diferența lor numără aparițiile lui x.', 'medie')

g('Câte apariții are x = 7 în vectorul sortat 1 3 7 7 7 9 11, calculat cu upper_bound − lower_bound?',
  ['3', '2', '5', '4'], 0, 'lower_bound dă poziția 2 (de la 0), upper_bound dă poziția 5: 5 − 2 = 3.', 'ușoară',
  cod='''#include <algorithm>
int v[] = {1, 3, 7, 7, 7, 9, 11};''', main='cout << upper_bound(v, v + 7, 7) - lower_bound(v, v + 7, 7);')

# =============================================================================
sec('MergeSort și QuickSort', 'Interclasarea, partiționarea, stabilitatea, cazul cel mai rău.')

g('Ce operație stă la baza sortării prin interclasare?',
  ['Interclasarea a doi vectori sortați într-unul sortat', 'Alegerea unui pivot', 'Interschimbarea elementelor vecine', 'Căutarea minimului'], 0,
  'Vectorul se împarte în două, fiecare jumătate se sortează recursiv, apoi se interclasează.', 'ușoară')

g('Care este complexitatea sortării prin interclasare în cel mai rău caz?',
  ['O(n log n)', 'O(n²)', 'O(n)', 'O(log n)'], 0, 'T(n) = 2T(n/2) + O(n), oricum ar fi datele.', 'ușoară')

g('Care este complexitatea sortării rapide (QuickSort) în cel mai rău caz?',
  ['O(n²)', 'O(n log n)', 'O(n)', 'O(n³)'], 0, 'Dacă pivotul e mereu cel mai mic sau cel mai mare element, o parte are n − 1 elemente.', 'medie')

g('Când apare cel mai rău caz pentru QuickSort cu pivotul ales mereu primul element?',
  ['Când vectorul e deja sortat (crescător sau descrescător)', 'Când elementele sunt distincte', 'Când n e par', 'Când vectorul e amestecat aleator'], 0,
  'Primul element e atunci minimul (sau maximul), iar împărțirea e cea mai dezechilibrată.', 'medie')

g('Ce memorie suplimentară folosește MergeSort pe un vector cu n elemente, în varianta obișnuită?',
  ['Un vector auxiliar de n elemente', 'Nimic în plus', 'O matrice n × n', 'Un singur element'], 0,
  'Interclasarea scrie rezultatul într-un vector auxiliar, apoi îl copiază înapoi.', 'medie')

g('Ce înseamnă că o sortare este stabilă?',
  ['Elementele egale își păstrează ordinea relativă de dinainte', 'Are mereu aceeași complexitate', 'Nu folosește recursivitate', 'Nu modifică vectorul'], 0,
  'De exemplu, elevii cu aceeași medie rămân în ordinea alfabetică dinainte.', 'medie')

g('De ce MergeSort este stabil dacă la interclasare se scrie if (a[i] <= b[j])?',
  ['La egalitate se ia întâi elementul din stânga, care era înainte în vector', 'Pentru că folosește un vector auxiliar', 'Pentru că împarte în jumătăți egale', 'Nu este stabil'], 0,
  'Cu < în loc de <=, la egalitate s-ar lua întâi elementul din dreapta.', 'grea')

g('Se interclasează 1 4 9 și 2 3 10. Care este al patrulea element scris în vectorul rezultat?',
  ['4', '3', '9', '2'], 0, 'Rezultatul este 1 2 3 4 9 10.', 'ușoară')

g('MergeSort pentru 5 2 4 7 1 3 2 6: care sunt cele două jumătăți sortate, chiar înainte de ultima interclasare?',
  ['2 4 5 7 și 1 2 3 6', '2 5 4 7 și 1 3 2 6', '1 2 2 3 și 4 5 6 7', '5 2 4 7 și 1 3 2 6'], 0,
  'Fiecare jumătate a fost sortată recursiv: 5 2 4 7 → 2 4 5 7 și 1 3 2 6 → 1 2 3 6.', 'medie',
  cod='''int v[] = {5, 2, 4, 7, 1, 3, 2, 6}, aux[8];
void sorteaza(int st, int dr) {
    if (st >= dr) return;
    int m = (st + dr) / 2;
    sorteaza(st, m); sorteaza(m + 1, dr);
    if (st == 0 && dr == 7) {
        for (int i = 0; i <= 3; i++) cout << v[i] << ' ';
        cout << "și";
        for (int i = 4; i <= 7; i++) cout << ' ' << v[i];
    }
    int i = st, j = m + 1, k = st;
    while (i <= m && j <= dr) aux[k++] = v[i] <= v[j] ? v[i++] : v[j++];
    while (i <= m) aux[k++] = v[i++];
    while (j <= dr) aux[k++] = v[j++];
    for (k = st; k <= dr; k++) v[k] = aux[k];
}''', main='sorteaza(0, 7);')

g('Câte niveluri de interclasări are MergeSort pentru un vector cu 16 elemente?',
  ['4', '16', '8', '5'], 0, 'Se interclasează bucăți de 1 în bucăți de 2, apoi de 4, de 8 și de 16: 4 niveluri (log₂ 16).', 'medie')

g('QuickSort: pivotul ales este primul element. După partiționarea vectorului 6 2 9 1 7 3, care elemente sunt în stânga pivotului?',
  ['2 1 3 (în ordinea dată de partiționare)', '9 7', '1 2 3 6', 'Niciunul'], 0,
  'În stânga pivotului 6 ajung elementele mai mici decât el, 2, 1 și 3; în dreapta, 9 și 7.', 'ușoară')

g('Ce afișează programul (partiționare Lomuto, pivot ultimul element)?',
  ['2 1 3 6 7 9 4', '1 2 3 4 6 7 9', '2 1 3 4 7 9 6', '4 2 1 3 6 7 9'], 0,
  'Pivotul este 4. Fiecare element mai mic decât el (2, 1, 3) este schimbat cu primul element de după zona „mici”: 6 2 9 1 7 3 → 2 6 9 1 7 3 → 2 1 9 6 7 3 → 2 1 3 6 7 9. Funcția afișează vectorul înainte ca pivotul să fie mutat la locul lui (poziția 3, în locul lui 6).', 'grea',
  cod='''int v[] = {6, 2, 9, 1, 7, 3, 4};
void partitie(int st, int dr) {
    int p = v[dr], i = st - 1;
    for (int j = st; j < dr; j++)
        if (v[j] < p) { i++; int t = v[i]; v[i] = v[j]; v[j] = t; }
    for (int k = 0; k < 7; k++) cout << v[k] << ' ';
}''', main='partitie(0, 6);')

g('După o partiționare QuickSort, pivotul se află...',
  ['Pe poziția lui finală din vectorul sortat', 'Pe prima poziție', 'Pe ultima poziție', 'La mijlocul vectorului'], 0,
  'Toate elementele din stânga sunt mai mici sau egale, toate din dreapta mai mari sau egale.', 'medie')

g('Care dintre sortări folosește divide et impera și NU are nevoie de etapa de combinare?',
  ['QuickSort', 'MergeSort', 'Sortarea prin inserție', 'Sortarea prin numărare'], 0,
  'După partiționare, cele două părți sortate formează deja vectorul sortat.', 'medie')

g('Cum se poate evita, în practică, cel mai rău caz al lui QuickSort?',
  ['Alegând pivotul aleator sau mediana a trei elemente', 'Alegând mereu primul element', 'Sortând întâi vectorul', 'Folosind un vector auxiliar'], 0,
  'Un pivot aleator face foarte puțin probabilă împărțirea dezechilibrată la fiecare pas.', 'medie')

g('Care este complexitatea lui QuickSort în cazul mediu?',
  ['O(n log n)', 'O(n²)', 'O(n)', 'O(log n)'], 0, 'În medie, pivotul împarte vectorul în părți comparabile.', 'ușoară')

g('Ce sortare se folosește prin sort din biblioteca algorithm?',
  ['O variantă de QuickSort combinată cu alte metode (introsort), O(n log n) în cel mai rău caz', 'Sortarea prin metoda bulelor', 'Sortarea prin selecție', 'MergeSort pur, stabil'], 0,
  'Pentru o sortare stabilă există stable_sort, bazat pe MergeSort.', 'grea')

g('Pentru ce problemă se folosește în mod obișnuit MergeSort „modificat”?',
  ['Numărarea inversiunilor dintr-un vector', 'Căutarea unui element', 'Calculul cmmdc', 'Aflarea maximului'], 0,
  'La interclasare, fiecare element luat din dreapta formează inversiuni cu toate elementele rămase în stânga.', 'medie')

g('Câte inversiuni are vectorul 3 1 2?',
  ['2', '1', '3', '0'], 0, 'Perechile (3, 1) și (3, 2).', 'ușoară',
  cod='''int v[] = {3, 1, 2};''', main='int c = 0; for (int i = 0; i < 3; i++) for (int j = i + 1; j < 3; j++) c += v[i] > v[j]; cout << c;')

g('Câte inversiuni are vectorul 5 4 3 2 1?',
  ['10', '5', '4', '20'], 0, 'Orice pereche e inversată: 5 · 4 / 2 = 10.', 'medie',
  cod='''int v[] = {5, 4, 3, 2, 1};''', main='int c = 0; for (int i = 0; i < 5; i++) for (int j = i + 1; j < 5; j++) c += v[i] > v[j]; cout << c;')

# =============================================================================
sec('Complexitate', 'Recurențe, numărul de operații și comparația cu rezolvările directe.')

g('Ce complexitate are un algoritm cu T(n) = 2T(n/2) + O(n)?',
  ['O(n log n)', 'O(n)', 'O(n²)', 'O(log n)'], 0, 'Pe fiecare dintre cele log n niveluri se face O(n) muncă. Așa e MergeSort.', 'medie')

g('Ce complexitate are un algoritm cu T(n) = T(n/2) + O(1)?',
  ['O(log n)', 'O(n)', 'O(1)', 'O(n log n)'], 0, 'O singură subproblemă de jumătate, muncă constantă: căutarea binară, exponențierea rapidă.', 'medie')

g('Ce complexitate are un algoritm cu T(n) = 2T(n/2) + O(1)?',
  ['O(n)', 'O(log n)', 'O(n log n)', 'O(n²)'], 0, 'Arborele de apeluri are aproximativ 2n noduri, fiecare cu muncă constantă: de exemplu maximul prin divide et impera.', 'grea')

g('Ce complexitate are un algoritm cu T(n) = T(n − 1) + O(n)?',
  ['O(n²)', 'O(n log n)', 'O(n)', 'O(2ⁿ)'], 0, 'n + (n − 1) + … + 1 = n(n + 1)/2. Așa e QuickSort în cel mai rău caz.', 'grea')

g('Ce complexitate are un algoritm cu T(n) = 2T(n − 1) + O(1)?',
  ['O(2ⁿ)', 'O(n)', 'O(n²)', 'O(n log n)'], 0, 'Numărul de apeluri se dublează la fiecare nivel: Turnurile din Hanoi.', 'grea')

g('Ce complexitate are calculul maximului unui vector cu n elemente prin divide et impera?',
  ['O(n)', 'O(n log n)', 'O(log n)', 'O(n²)'], 0, 'Fiecare element e privit o singură dată, iar combinarea e O(1). Nu e mai rapid decât parcurgerea simplă.', 'medie')

g('Ce complexitate are exponențierea rapidă pentru aⁿ?',
  ['O(log n)', 'O(n)', 'O(√n)', 'O(n log n)'], 0, 'Exponentul se înjumătățește la fiecare apel.', 'ușoară')

g('Câte înmulțiri face, cel mult, exponențierea rapidă pentru a¹⁰⁰⁰?',
  ['Aproximativ 20 (cel mult două pe fiecare dintre cele 10 înjumătățiri)', '1000', '500', '100'], 0,
  'log₂ 1000 ≈ 10 niveluri, la fiecare un pătrat și uneori o înmulțire cu a.', 'medie')

g('Dacă un algoritm O(n log n) sortează 10⁶ numere în aproximativ 2·10⁷ operații, câte operații ar face o sortare O(n²)?',
  ['Aproximativ 10¹²', 'Aproximativ 4·10⁷', 'Aproximativ 10⁸', 'Aproximativ 2·10⁹'], 0,
  '(10⁶)² = 10¹² — mii de secunde, față de o fracțiune de secundă.', 'medie')

g('Care dintre aceste funcții crește cel mai încet?',
  ['log n', '√n', 'n', 'n log n'], 0, 'log₂ 10⁶ ≈ 20, pe când √10⁶ = 1000.', 'ușoară')

g('Câte comparații face căutarea binară, cel mult, într-un vector sortat cu 10⁹ elemente?',
  ['Aproximativ 30', 'Aproximativ 10⁹', 'Aproximativ 1000', 'Aproximativ 500 000 000'], 0, '2³⁰ ≈ 1,07·10⁹.', 'ușoară')

g('Problema celor mai apropiate două puncte, rezolvată prin divide et impera, are complexitatea...',
  ['O(n log n)', 'O(n²)', 'O(n)', 'O(n³)'], 0, 'Față de O(n²) dacă se compară toate perechile.', 'grea')

g('Care este complexitatea căutării binare într-o matrice n × m sortată în întregime (citită linie cu linie)?',
  ['O(log(n · m))', 'O(n · m)', 'O(n + m)', 'O(n log m)'], 0, 'Matricea se tratează ca un vector cu n · m elemente.', 'medie')

g('Numărarea inversiunilor cu două for-uri are complexitatea O(n²). Cu MergeSort are...',
  ['O(n log n)', 'O(n)', 'O(n²)', 'O(log n)'], 0, 'Inversiunile se numără în timpul interclasărilor, fără muncă în plus semnificativă.', 'medie')

# =============================================================================
sec('Exponențiere, Hanoi, fractali', 'Aplicații clasice ale metodei.')

g('Pe ce relație se bazează exponențierea rapidă pentru n par?',
  ['aⁿ = (aⁿᐟ²)²', 'aⁿ = a · aⁿ⁻¹', 'aⁿ = n · a', 'aⁿ = aⁿᐟ² + aⁿᐟ²'], 0, 'O singură putere de jumătate, ridicată la pătrat.', 'ușoară')

g('Prin ce valori trece exponentul la calculul lui a²⁵ prin exponențiere rapidă recursivă (n → n / 2)?',
  ['25, 12, 6, 3, 1, 0', '25, 24, 12, 6, 3, 2, 1', '25, 5, 1', '25, 13, 7, 4, 2, 1'], 0, 'Împărțire întreagă la 2 până la 0.', 'medie')

g('De ce se ia restul la fiecare înmulțire când se calculează aⁿ mod 1 000 000 007?',
  ['Ca valorile intermediare să nu depășească long long', 'Ca rezultatul să fie par', 'Ca să fie mai puține înmulțiri', 'Nu e nevoie'], 0,
  '(x · y) mod M = ((x mod M) · (y mod M)) mod M. Două resturi mai mici decât 10⁹ + 7 au produsul sub aproximativ 1,0·10¹⁸, care încape în long long; fără resturi, aⁿ ar depăși repede orice tip.', 'medie')

g('Care este numărul minim de mutări pentru Turnurile din Hanoi cu n discuri?',
  ['2ⁿ − 1', '2n − 1', 'n²', '2ⁿ'], 0, 'M(n) = 2M(n − 1) + 1, M(1) = 1.', 'ușoară')

g('Care este a 4-a mutare (din 7) pentru Turnurile din Hanoi cu 3 discuri, de pe tija 1 pe tija 3?',
  ['Discul 3, de pe tija 1 pe tija 3', 'Discul 1, de pe tija 1 pe tija 3', 'Discul 2, de pe tija 1 pe tija 2', 'Discul 1, de pe tija 3 pe tija 2'], 0,
  'Mutarea discului mare este exact la mijloc: mutarea 2ⁿ⁻¹ = 4.', 'medie')

g('În algoritmul Turnurilor din Hanoi, ce disc se mută la mutarea cu numărul 12?',
  ['Discul 3', 'Discul 1', 'Discul 2', 'Discul 4'], 0, '12 = 1100 în baza 2 are două zerouri la sfârșit: se mută discul 2 + 1 = 3.', 'grea')

g('Covorul lui Sierpinski de ordin n are 3ⁿ × 3ⁿ pătrățele. Câte sunt pline pentru n = 2?',
  ['64', '72', '81', '8'], 0, '8² = 64: fiecare pătrat plin devine 8 pătrate pline.', 'medie')

g('Triunghiul lui Sierpinski se poate obține din triunghiul lui Pascal colorând...',
  ['Numerele impare', 'Numerele prime', 'Numerele pare', 'Ultimul număr de pe fiecare linie'], 0, 'Combinări de i luate câte j este impar exact când (j & i) == j.', 'grea')

g('Într-o tablă 2ⁿ × 2ⁿ parcursă în „curba Z” (cadranele în ordinea stânga-sus, dreapta-sus, stânga-jos, dreapta-jos, recursiv), ce număr are celula din colțul dreapta-jos?',
  ['4ⁿ', '2ⁿ', '4ⁿ − 1', '2ⁿ⁺¹'], 0, 'Este ultima celulă vizitată, din 4ⁿ (numerotând de la 1).', 'medie')

g('În curba Z pe o tablă 4 × 4 (numerotare de la 1), ce număr are celula de pe linia 1, coloana 3 (numerotare de la 1)?',
  ['5', '3', '9', '6'], 0, 'Celula e în cadranul dreapta-sus (numerele 5–8), în colțul lui stânga-sus: 5.', 'grea',
  cod='''int z(int n, int lin, int col) {     // tabla 2^n x 2^n, totul de la 1
    if (n == 0) return 1;
    int h = 1 << (n - 1), cadran = 0;
    if (lin > h) { cadran += 2; lin -= h; }
    if (col > h) { cadran += 1; col -= h; }
    return cadran * h * h + z(n - 1, lin, col);
}''', main='cout << z(2, 1, 3);')

g('Ce se calculează eficient prin ridicarea la putere a matricei [[1, 1], [1, 0]]?',
  ['Termenii șirului lui Fibonacci', 'Factorialul', 'Numerele prime', 'cmmdc'], 0, 'Puterea n a matricei conține F(n + 1), F(n) și F(n − 1), calculată în O(log n).', 'medie')

# =============================================================================
sec('Greșeli frecvente', 'Ce merge prost în subprogramele divide et impera și de ce.')

g('Ce se întâmplă cu acest subprogram pentru f(1, 2)?',
  ['Se autoapelează la nesfârșit (până la depășirea stivei)', 'Întoarce 3', 'Întoarce 1', 'Întoarce 2'], 0,
  'Pentru st = 1, dr = 2: m = 1, iar apelul f(m, dr) = f(1, 2) este chiar apelul inițial. Corect: f(st, m) și f(m + 1, dr).', 'medie',
  cod='''int f(int st, int dr) {
    if (st == dr) return st;
    int m = (st + dr) / 2;
    return f(st, m - 1) + f(m, dr);
}''')

g('Ce lipsește din subprogramul de mai jos, care ar trebui să calculeze suma din v[st..dr]?',
  ['Cazul de bază (st == dr)', 'Calculul lui m', 'Apelul pentru jumătatea dreaptă', 'Nimic'], 0,
  'Fără oprire, recursia continuă și cu intervale fără elemente.', 'ușoară',
  cod='''int suma(int st, int dr) {
    int m = (st + dr) / 2;
    return suma(st, m) + suma(m + 1, dr);
}''')

g('Subprogramul de mai jos ar trebui să numere elementele pare din v[st..dr]. Ce greșeală are?',
  ['Elementul v[m] este numărat de două ori', 'Nu are caz de bază', 'Împarte greșit intervalul', 'Nu are nicio greșeală'], 0,
  'Intervalele [st, m] și [m, dr] se suprapun în m. Corect: [st, m] și [m + 1, dr].', 'medie',
  cod='''int pare(int st, int dr) {
    if (st == dr) return v[st] % 2 == 0;
    int m = (st + dr) / 2;
    return pare(st, m) + pare(m, dr);
}''')

g('De ce exponențierea de mai jos nu e „rapidă”, deși împarte exponentul la 2?',
  ['putere(a, n / 2) se calculează de două ori, deci numărul de apeluri este proporțional cu n', 'Pentru că folosește long long', 'Pentru că nu are caz de bază', 'Este rapidă'], 0,
  'Rezultatul lui putere(a, n / 2) trebuie păstrat într-o variabilă și folosit de două ori.', 'medie',
  cod='''long long putere(long long a, int n) {
    if (n == 0) return 1;
    if (n % 2 == 0) return putere(a, n / 2) * putere(a, n / 2);
    return a * putere(a, n - 1);
}''')

g('Bucla de căutare binară de mai jos ce problemă are pentru st = 3, dr = 4 și v[3] < x?',
  ['Nu se termină: st rămâne 3', 'Depășește vectorul', 'Întoarce poziția greșită', 'Nicio problemă'], 0,
  'm = 3, iar st = m nu schimbă nimic. Trebuie st = m + 1 (când v[m] < x, m sigur nu e răspunsul).', 'medie',
  cod='''while (st < dr) {
    int m = (st + dr) / 2;
    if (v[m] < x) st = m;
    else dr = m;
}''')

g('Ce se întâmplă dacă interclasarea din MergeSort uită buclele care copiază elementele rămase (while (i <= m) ... și while (j <= dr) ...)?',
  ['Elementele rămase într-una dintre jumătăți se pierd (vectorul auxiliar rămâne incomplet)', 'Nimic', 'Sortarea devine descrescătoare', 'Programul devine mai lent'], 0,
  'Prima buclă se oprește când una dintre jumătăți s-a terminat; cealaltă mai are elemente.', 'medie')

g('Pentru un vector cu 10⁶ elemente deja sortat, un QuickSort recursiv cu pivotul primul element poate...',
  ['Să depășească stiva, recursia ajungând la adâncimea 10⁶', 'Să fie cel mai rapid', 'Să nu sorteze', 'Să facă O(n log n) operații'], 0,
  'Fiecare partiție scoate doar pivotul, deci adâncimea recursiei este n.', 'grea')

g('Ce greșeală are acest subprogram care ar trebui să întoarcă poziția maximului din v[st..dr]?',
  ['Compară pozițiile p și q în loc de valorile v[p] și v[q]', 'Nu are caz de bază', 'Împarte greșit', 'Nicio greșeală'], 0,
  'Corect: return v[p] >= v[q] ? p : q;', 'ușoară',
  cod='''int pozMax(int st, int dr) {
    if (st == dr) return st;
    int m = (st + dr) / 2;
    int p = pozMax(st, m), q = pozMax(m + 1, dr);
    return p >= q ? p : q;
}''')

g('De ce m = (st + dr) / 2 poate da un rezultat greșit pentru st = 1 500 000 000 și dr = 2 000 000 000, de tip int?',
  ['Suma depășește valoarea maximă a tipului int (~2,1·10⁹)', 'Pentru că împărțirea rotunjește', 'Pentru că m ar fi negativ întotdeauna', 'Nu poate da un rezultat greșit'], 0,
  'Soluția: m = st + (dr − st) / 2 sau capete de tip long long.', 'medie')

g('Un subprogram divide et impera întoarce corect maximul, dar e apelat f(0, n) pentru un vector v[0..n−1]. Ce se întâmplă?',
  ['Se citește și v[n], care nu face parte din vector', 'Nimic, rezultatul e corect', 'Se pierde v[0]', 'Recursia nu se termină'], 0,
  'Capetele sunt incluse: apelul corect este f(0, n − 1).', 'ușoară')
