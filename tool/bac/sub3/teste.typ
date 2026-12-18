// The five papers: statements (p1, p2, p3) and their bareme. Code: sol/t<k>_<item>.cpp.
#let fis(s) = box(stroke: 0.5pt + luma(150), inset: 6pt, radius: 2pt, raw(s))
#let mat(s) = box(inset: (x: 4pt), raw(s))
#let ex(st, dr) = grid(columns: (1fr, auto), column-gutter: 12pt, align(top, st), align(top, dr))

// Rows shared by every III.1, III.2, III.3 barem (official structure).
#let r1(antet, valoare, retur: [instrucțiune/instrucțiuni de returnare a rezultatului, conform cerinței]) = (
  ([#antet al subprogramului, conform cerinței (\*)], 2), ([#valoare (\*\*)], 6), (retur, 1),
  ([variabile locale declarate conform cerinței, corectitudine globală a subprogramului #super[1)]], 1))
#let r2(variabila, proprietate, afisare) = (
  ([#variabila, declarată conform cerinței], 1), ([date citite, conform cerinței], 1), ([#proprietate (\*)], 6),
  ([#afisare], 1), ([variabile simple declarate conform cerinței, corectitudine globală a programului #super[1)]], 1))
#let r3 = (
  ([*a.* descriere coerentă a algoritmului, conform cerinței (\*)], 1), ([*a.* elemente de eficiență justificate, conform cerinței], 1),
  ([*b.* operații cu fișiere: declarare, pregătire în vederea citirii, citire din fișier], 1),
  ([*b.* valori determinate, conform cerinței (\*\*), (\*\*\*)], 5), ([*b.* eficiență a algoritmului, conform cerinței (\*\*\*\*)], 1),
  ([*b.* variabile declarate, afișare a datelor conform cerinței, corectitudine globală a programului #super[1)]], 1))
#let n3(liniar) = [(\*) Se acordă punctajul chiar dacă algoritmul ales nu este eficient. (\*\*\*) Se acordă numai 3p. dacă algoritmul parcurge toți pașii necesari rezolvării, dar cu detalii care nu conduc la rezultatul cerut. (\*\*\*\*) #liniar]

#let teste = (
// ======================================================================= TESTUL 1
(
p1: [Subprogramul *urmator* are un singur parametru, *n*, prin care primește un număr natural ($n in [2, 10^6]$). Subprogramul returnează cel mai mic număr natural, strict mai mare decât *n*, care are exact aceiași divizori primi ca *n* (nici unul în plus, nici unul în minus). Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $n=12$, subprogramul returnează $18$ ($12 = 2^2 dot 3$, $18 = 2 dot 3^2$); dacă $n=36$, returnează $48$ ($48 = 2^4 dot 3$); dacă $n=7$, returnează $49$. #h(1fr) *(10p.)*],

p2: [Scrieți un program C/C++ care citește de la tastatură două numere naturale *m* și *n* ($m, n in [2, 50]$) și elementele unui tablou bidimensional cu *m* linii și *n* coloane, numere din mulțimea ${0, 1}$. Elementele egale cu $1$ formează *zone* dreptunghiulare pline, iar oricare două zone diferite nu au elemente vecine pe linie, pe coloană sau pe diagonală. Liniile și coloanele se numerotează de la $1$.

Programul afișează pe ecran, pentru fiecare zonă, câte o linie cu patru numere, separate prin câte un spațiu: linia și coloana colțului stânga-sus, apoi linia și coloana colțului dreapta-jos ale zonei. Zonele se afișează în ordinea descrescătoare a ariei (numărul de elemente), iar cele cu aceeași arie în ordinea în care se întâlnesc colțurile lor stânga-sus la parcurgerea tabloului linie cu linie, de sus în jos și de la stânga la dreapta. Dacă tabloul nu conține nicio valoare $1$, se afișează pe ecran mesajul `nu exista`.

#ex[*Exemplu:* pentru $m=5$, $n=7$ și tabloul alăturat, se afișează pe ecran liniile de mai jos (trei zone de arie $4$, una de arie $3$, una de arie $2$).
#v(2pt)
#mat("1 1 2 2\n2 4 3 5\n5 3 5 6\n1 7 3 7\n4 1 5 1")][#mat("1 1 0 0 0 0 1\n1 1 0 1 1 0 1\n0 0 0 1 1 0 1\n1 0 0 0 0 0 0\n1 0 1 1 1 1 0")]
#h(1fr) *(10p.)*],

p3: [*Indicele Hirsch* al unui cercetător este cel mai mare număr natural *h* cu proprietatea că cercetătorul are cel puțin *h* articole, fiecare dintre ele citat de cel puțin *h* ori.

Fișierul `bac.txt` conține cel mult $10^6$ numere naturale din intervalul $[0, 10^9]$, separate prin câte un spațiu, reprezentând numărul de citări ale fiecărui articol scris de un cercetător. Se cere să se afișeze pe ecran indicele Hirsch al cercetătorului. Proiectați un algoritm eficient din punctul de vedere al timpului de executare și al spațiului de memorie utilizat.

*Exemplu:* dacă fișierul conține numerele #fis("10 8 5 4 3 25 0 1 4") \ se afișează pe ecran `4` (șase articole au cel puțin $4$ citări, dar numai patru articole au cel puțin $5$ citări).
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet: tip `long long` al rezultatului, parametru], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametru de intrare); tipul rezultatului trebuie să poată memora $999 thin 966 thin 000 thin 289 = 999 thin 983^2$. (\*\*) Se acordă câte 1p. pentru fiecare aspect (determinare a divizorilor primi ai lui *n*, algoritm de bază de descompunere în factori primi a unui candidat, comparare a mulțimilor de divizori primi, candidați strict mai mari decât *n*, oprire la primul candidat potrivit, evitare a depășirii pentru *n* prim) conform cerinței.],
  idee: [Numărul căutat trebuie să fie multiplu al produsului $r$ al divizorilor primi ai lui *n*, deci are forma $r dot c$. Factorul $c$ nu poate avea alți divizori primi decât cei ai lui *n*. Se iau pe rând $c = [n / r] + 1, [n / r] + 2, dots$ și se împarte $c$ la fiecare divizor prim al lui *n* cât timp se poate: primul $c$ redus la $1$ dă răspunsul $r dot c$.],
  capcane: [pentru *n* prim răspunsul este $n^2$, care nu încape în `int` (de exemplu $999 thin 983^2$); încercarea tuturor numerelor $n+1, n+2, dots$ ar face aproape $10^12$ pași.],
  cod: ("t1_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui tablou bidimensional], [zone determinate și ordonate conform cerinței], [afișare a datelor/mesajului conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (algoritm de parcurgere a tabloului, identificare a colțului stânga-sus al unei zone, determinare a colțului dreapta-jos, calcul al ariei, ordonare descrescătoare după arie, păstrare a ordinii de parcurgere la arii egale) conform cerinței.],
  idee: [Un element $1$ este colț stânga-sus al unei zone exact când elementul de deasupra și cel din stânga lui sunt $0$ (bordarea tabloului cu zerouri scutește verificarea marginilor). De la el se merge în jos și la dreapta cât timp valorile sunt $1$. Zonele se memorează în ordinea parcurgerii și se ordonează cu o metodă *stabilă* (inserție), care nu schimbă ordinea celor cu arie egală.],
  capcane: [o ordonare prin interschimbare directă (selecție) poate schimba ordinea zonelor cu aceeași arie; mesajul `nu exista`.],
  cod: ("t1_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează șirul, ci doar un vector de frecvențe de dimensiune cel mult $10^6+1$.],
  idee: [Indicele este cel mult numărul de articole, deci cel mult $10^6$: orice valoare mai mare decât $10^6$ se poate număra ca $10^6$. Pe măsura citirii se construiește vectorul de frecvențe `f`, apoi se coboară cu `h` de la $10^6$, adunând în `s` câte articole au cel puțin `h+1` citări; primul `h` pentru care $s + f[h] >= h$ este răspunsul. Timp liniar, un singur vector de frecvențe, șirul nu se memorează.],
  capcane: [valorile de până la $10^9$ nu pot indexa un vector, de aceea se „taie” la $10^6$; dacă toate articolele au $0$ citări, se afișează `0`.],
  cod: ("t1_3",)),
)),
// ======================================================================= TESTUL 2
(
p1: [Subprogramul *rearanjari* are un singur parametru, *n*, prin care primește un număr natural ($n in [1, 10^9]$). Subprogramul returnează numărul de valori naturale distincte care se pot scrie folosind toate cifrele lui *n*, fiecare de câte ori apare în *n*, într-o ordine oarecare, fără ca scrierea să înceapă cu cifra $0$ (numărul *n* însuși se numără și el). Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $n=1020$, subprogramul returnează $6$ (numerele $1002$, $1020$, $1200$, $2001$, $2010$, $2100$); dacă $n=112$, returnează $3$; dacă $n=5$, returnează $1$. #h(1fr) *(10p.)*],

p2: [Un *cuvânt compus* al unui text este un cuvânt care se poate obține prin alipirea a două cuvinte ale aceluiași text (nu neapărat distincte), fiecare având cel puțin o literă.

Scrieți un program C/C++ care citește de la tastatură un text de cel mult $255$ de caractere, format din cuvinte separate prin câte un spațiu; cuvintele sunt formate numai din litere mici ale alfabetului englez. Programul afișează pe ecran, separate prin câte un spațiu, cuvintele compuse ale textului, în ordinea primei lor apariții, fiecare cuvânt compus fiind afișat o singură dată. Dacă textul nu conține niciun cuvânt compus, se afișează pe ecran mesajul `nu exista`.

*Exemplu:* pentru textul \ `port bal portbal ul balul portul bal balbal port` \ se afișează pe ecran `portbal balul portul balbal` #h(1fr) *(10p.)*],

p3: [La un concert, prețurile biletelor sunt diferite. Doi prieteni vor să cumpere împreună două bilete diferite, astfel încât prețul total să se poată plăti exact cu bancnote de valoare *k*.

Fișierul `bac.txt` conține pe prima linie un număr natural *k* ($k in [2, 10^3]$), iar pe a doua linie cel mult $10^6$ numere naturale din intervalul $[1, 10^9]$, separate prin câte un spațiu, reprezentând prețurile biletelor. Se cere să se afișeze pe ecran numărul de perechi de bilete pentru care suma prețurilor este divizibilă cu *k*. Proiectați un algoritm eficient din punctul de vedere al timpului de executare și al spațiului de memorie utilizat.

*Exemplu:* dacă fișierul conține numerele #fis("5\n12 3 8 7 20 15 23") \ se afișează pe ecran `7` (perechile $12+3$, $12+8$, $12+23$, $3+7$, $8+7$, $7+23$, $20+15$).
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametru de intrare) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (algoritm de bază de parcurgere a cifrelor unui număr, frecvență a fiecărei cifre, număr de cifre, calcul al numărului de aranjări, eliminare a aranjărilor care se repetă din cauza cifrelor egale, eliminare a celor care încep cu $0$) conform cerinței.],
  idee: [Cu $k$ cifre, din care cifra $c$ apare de $f_c$ ori, se pot scrie $k! / (f_0 ! dot f_1 ! dot dots dot f_9 !)$ șiruri distincte de cifre. Dintre ele, cele care încep cu $0$ (doar dacă $f_0 > 0$) sunt aranjările celorlalte $k-1$ cifre, cu $f_0$ micșorat cu $1$; ele se scad.],
  capcane: [$10! = 3 thin 628 thin 800$ încape în `int`; împărțirile se fac pe rând, fiecare exactă; pentru $n = 10^9$ răspunsul este $1$.],
  cod: ("t2_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui șir de caractere], [cuvinte compuse determinate conform cerinței], [afișare a cuvintelor/mesajului conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (separare a cuvintelor textului, încercare a fiecărei împărțiri a unui cuvânt în două părți nevide, identificare a primei părți printre cuvintele textului, identificare a celei de-a doua părți, acceptare a unor părți egale, afișare o singură dată a cuvintelor care se repetă) conform cerinței.],
  idee: [Cuvintele se memorează într-un tablou. Pentru fiecare cuvânt neîntâlnit anterior se caută un cuvânt `a` mai scurt care este prefixul lui (`strncmp`); restul cuvântului, care începe după acest prefix, trebuie să fie și el un cuvânt al textului (`strcmp`).],
  capcane: [`balbal` este compus (`bal` + `bal`); cuvântul `port`, care apare de două ori, nu este compus; un cuvânt compus care se repetă se afișează o singură dată.],
  cod: ("t2_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează prețurile, ci doar câte un contor pentru fiecare rest la împărțirea cu *k*.],
  idee: [Suma $x + y$ se divide cu $k$ exact când restul lui $y$ este $(k - x mod k) mod k$. Se numără, pe măsura citirii, câte prețuri anterioare au fiecare rest (`f[r]`); fiecare preț nou formează perechi cu toate prețurile anterioare de rest complementar. Restul $0$ are complementul $0$, iar pentru $k$ par restul $k/2$ are complementul $k/2$: formula le tratează pe amândouă fără cazuri separate. Timp liniar, memorie de $k$ contoare.],
  capcane: [numărul de perechi poate ajunge la aproape $5 dot 10^11$ (`long long`); o pereche nu se numără de două ori și nici un bilet cu el însuși.],
  cod: ("t2_3",)),
)),
// ======================================================================= TESTUL 3
(
p1: [Pornind de la un număr natural *n* se construiește un șir: primul termen este *n*, iar fiecare termen următor este suma pătratelor cifrelor termenului anterior. Subprogramul *distincti* are un singur parametru, *n*, prin care primește un număr natural ($n in [1, 10^9]$). Subprogramul returnează numărul de valori distincte care apar în șirul construit pornind de la *n*. Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $n=19$, subprogramul returnează $5$ (șirul este $19, 82, 68, 100, 1, 1, dots$); dacă $n=4$, returnează $8$ (șirul este $4, 16, 37, 58, 89, 145, 42, 20, 4, 16, dots$). #h(1fr) *(10p.)*],

p2: [Scrieți un program C/C++ care citește de la tastatură trei numere naturale *m*, *n* ($m, n in [2, 20]$) și *k* ($k in [0, 30]$), apoi *k* perechi de numere naturale, reprezentând linia și coloana unor elemente *blocate* ale unui tablou bidimensional cu *m* linii și *n* coloane, numerotate de la $1$; elementul de pe linia $1$ și coloana $1$ nu este blocat. Programul construiește în memorie tabloul în care fiecare element este egal cu numărul de trasee care pornesc din elementul de pe linia $1$ și coloana $1$, ajung în el și trec numai prin elemente neblocate, mutându-se la fiecare pas cu o poziție spre dreapta sau cu o poziție în jos. Elementele blocate au valoarea $0$. Tabloul este afișat pe ecran, câte o linie a tabloului pe câte o linie a ecranului, elementele fiecărei linii fiind separate prin câte un spațiu.

#ex[*Exemplu:* pentru $m=3$, $n=4$, $k=1$ și elementul blocat de pe linia $2$ și coloana $2$, se afișează pe ecran tabloul alăturat.][#mat("1 1 1 1\n1 0 1 2\n1 1 2 4")]
#h(1fr) *(10p.)*],

p3: [Fișierul `bac.txt` conține cel mult $10^6$ cifre, separate prin câte un spațiu. Se cere să se afișeze pe ecran cel mai mare număr natural divizibil cu $3$ care se poate scrie folosind unele dintre aceste cifre sau pe toate, fiecare cifră din fișier fiind folosită cel mult o dată. Numărul se afișează fără zerouri nesemnificative. Dacă nu se poate scrie niciun astfel de număr, se afișează pe ecran mesajul `nu exista`. Proiectați un algoritm eficient din punctul de vedere al timpului de executare și al spațiului de memorie utilizat.

*Exemplu:* dacă fișierul conține cifrele #fis("5 8 1 0 7 4") \ se afișează pe ecran `87540`. Dacă fișierul conține cifrele `1 0 0`, se afișează `0`, iar dacă fișierul conține doar cifra `7`, se afișează `nu exista`.
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametru de intrare) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (algoritm de bază de parcurgere a cifrelor, calcul al sumei pătratelor cifrelor, generare a termenilor șirului, memorare a valorilor întâlnite, oprire la prima valoare repetată, numărare corectă inclusiv a termenului *n*) conform cerinței.],
  idee: [Pentru orice număr cu cel mult $10$ cifre, suma pătratelor cifrelor este cel mult $10 dot 81 = 810$, deci de la al doilea termen încolo toate valorile sunt mai mici decât $1000$ și se pot marca într-un vector de apariții. Șirul se generează până la prima valoare deja marcată; *n* se marchează doar dacă este mai mic decât $1000$ (altfel nu mai poate reapărea).],
  capcane: [șirul poate reveni chiar la *n* (pentru $n=4$); pentru $n=1$ răspunsul este $1$.],
  cod: ("t3_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui tablou bidimensional], [valori determinate conform cerinței], [afișare a tabloului conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (memorare a elementelor blocate, valoare a elementului de pe linia $1$ și coloana $1$, valori de pe prima linie și prima coloană, relație de calcul a unui element din vecinii de sus și din stânga, valoare $0$ pentru elementele blocate, tip de date suficient pentru valori mari) conform cerinței.],
  idee: [Un traseu ajunge într-un element neblocat fie de sus, fie din stânga, deci valoarea lui este suma valorilor vecinului de sus și a vecinului din stânga. Bordarea cu $0$ (linia și coloana $0$) face ca prima linie și prima coloană să se calculeze cu aceeași formulă; dacă un element blocat întrerupe prima linie, toate elementele de după el primesc $0$.],
  capcane: [pentru $m = n = 20$ fără elemente blocate, ultimul element este $35 thin 345 thin 263 thin 800$, care nu încape în `int` (`long long`).],
  cod: ("t3_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează cifrele, ci doar frecvența fiecărei cifre.],
  idee: [Se numără aparițiile fiecărei cifre și se calculează suma lor. Dacă suma are restul $r != 0$ la împărțirea cu $3$, se elimină cea mai mică cifră cu restul $r$ (o singură cifră pierdută); dacă nu există, se elimină cele mai mici două cifre cu restul $3 - r$ (atunci sigur există). Cifrele rămase se afișează descrescător, direct din frecvențe. Dacă au rămas doar zerouri, se afișează `0`, iar dacă nu a rămas nicio cifră, `nu exista`. Timp liniar, memorie constantă (10 contoare).],
  capcane: [mai multe cifre înseamnă un număr mai mare, de aceea se elimină o cifră înaintea a două; numărul `000` se scrie `0`; rezultatul poate avea $10^6$ cifre, deci nu se poate memora într-o variabilă numerică.],
  cod: ("t3_3",)),
)),
// ======================================================================= TESTUL 4
(
p1: [Subprogramul *completare* are un singur parametru, *n*, prin care primește un număr natural ($n in [1, 10^9]$). Subprogramul returnează cel mai mic număr palindrom care se poate obține adăugând zero, una sau mai multe cifre la dreapta lui *n*. Un număr este palindrom dacă este egal cu numărul obținut prin scrierea cifrelor sale în ordine inversă. Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $n=1232$, subprogramul returnează $12321$; dacă $n=123$, returnează $12321$; dacă $n=10$, returnează $101$; dacă $n=7$, returnează $7$. #h(1fr) *(10p.)*],

p2: [Scrieți un program C/C++ care citește de la tastatură un cuvânt format din cel mult $100$ de litere mici ale alfabetului englez și un număr natural *k*, mai mic decât numărul de litere ale cuvântului, și afișează pe ecran cuvântul cel mai mic în ordine lexicografică (alfabetică) care se poate obține din cel citit prin ștergerea a exact *k* litere, celelalte litere păstrându-și ordinea.

*Exemplu:* pentru cuvântul `bacalaureat` și $k=4$ se afișează pe ecran `aaareat`, iar pentru cuvântul `informatica` și $k=5$ se afișează `fatica`. #h(1fr) *(10p.)*],

p3: [Fișierul `bac.txt` conține pe prima linie un număr natural *S* ($S in [1, 10^9]$), iar pe a doua linie cel mult $10^6$ numere naturale din intervalul $[1, 10^3]$, separate prin câte un spațiu, reprezentând cantitățile de energie produse de o centrală în zile consecutive. Se cere să se afișeze pe ecran numărul minim de zile consecutive în care centrala a produs în total cel puțin *S* unități de energie, sau valoarea $0$ dacă nu există nicio astfel de perioadă. Proiectați un algoritm eficient din punctul de vedere al timpului de executare.

*Exemplu:* dacă fișierul conține numerele #fis("15\n4 2 7 1 9 3 8") \ se afișează pe ecran `3` (de exemplu, $7 + 1 + 9 = 17$, iar nicio pereche de zile consecutive nu are suma cel puțin $15$).
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet: tip `long long` al rezultatului, parametru], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametru de intrare); rezultatul poate avea $17$ cifre. (\*\*) Se acordă câte 1p. pentru fiecare aspect (algoritm de bază de parcurgere a cifrelor, memorare a cifrelor, verificare a proprietății de palindrom pentru o secvență de cifre, determinare a celui mai lung sufix palindrom, alipire în ordine inversă a cifrelor dinaintea lui, construire a numărului rezultat) conform cerinței.],
  idee: [Cu cât se adaugă mai puține cifre, cu atât numărul obținut este mai mic, iar dacă se adaugă $j$ cifre, ele sunt obligatoriu primele $j$ cifre ale lui *n*, în ordine inversă. Se caută deci cel mai lung *sufix* al lui *n* care este palindrom; cifrele dinaintea lui se adaugă la dreapta, în ordine inversă.],
  capcane: [pentru $n = 123 thin 456 thin 789$ rezultatul este $12 thin 345 thin 678 thin 987 thin 654 thin 321$ (nu încape în `int`); un număr care este deja palindrom se returnează neschimbat.],
  cod: ("t4_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui șir de caractere], [cuvânt determinat conform cerinței], [afișare a cuvântului conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (lungime a cuvântului obținut, alegere a fiecărei litere din poziții permise, literă minimă dintr-o porțiune a cuvântului, alegere a primei apariții a minimului, continuare după poziția aleasă, păstrare a ordinii literelor) conform cerinței.],
  idee: [Rezultatul are $n - k$ litere. Litera de pe poziția $i$ (de la $0$) se alege cât mai mică, dar astfel încât după ea să mai rămână destule litere: dintre pozițiile $p, dots, k+i$, unde $p$ este poziția de după litera aleasă anterior. La egalitate se alege prima apariție, care lasă mai multe litere pentru continuare.],
  capcane: [ștergerea repetată a celei mai mari litere *nu* dă rezultatul corect (pentru `bacalaureat`, $k=4$, ar da `aalaeat`, mai mare decât `aaareat`).],
  cod: ("t4_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar (fiecare zi intră o dată și iese cel mult o dată din perioada curentă).],
  idee: [Toate cantitățile sunt pozitive, deci sunt suficienți *doi indici care avansează doar înainte*. Pentru fiecare zi citită, adăugată la finalul perioadei curente, se elimină zile de la începutul perioadei cât timp suma rămâne cel puțin $S$ și fără ele; dacă suma perioadei este cel puțin $S$, lungimea ei este o candidată la minim. Fiecare zi este adăugată o dată și eliminată cel mult o dată: timp liniar.],
  capcane: [încercarea tuturor perechilor de capete înseamnă circa $5 dot 10^11$ perioade pentru $10^6$ zile, mult prea lent; dacă suma totală este mai mică decât $S$, se afișează `0`.],
  cod: ("t4_3",)),
)),
// ======================================================================= TESTUL 5
(
p1: [Subprogramul *exact* are patru parametri, *a*, *b*, *x* și *y*, prin care primește patru numere naturale ($1 <= a <= b <= 10^9$, $x, y in [1, 10^9]$). Subprogramul returnează numărul de valori din intervalul $[a, b]$ care sunt divizibile cu exact unul dintre numerele *x* și *y*. Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $a=1$, $b=20$, $x=4$ și $y=6$, subprogramul returnează $6$ (numerele $4$, $6$, $8$, $16$, $18$, $20$; $12$ se divide cu amândouă). #h(1fr) *(10p.)*],

p2: [Pe o tablă pătratică cu *n* linii și *n* coloane doi jucători așază pe rând câte un simbol: primul jucător simbolul $1$, al doilea simbolul $2$, iar pozițiile libere au valoarea $0$. Un jucător *a câștigat* dacă are cel puțin *k* simboluri pe poziții consecutive pe aceeași linie, pe aceeași coloană sau pe aceeași diagonală (paralelă cu oricare dintre cele două diagonale ale tablei).

Scrieți un program C/C++ care citește de la tastatură numerele naturale *n* ($n in [5, 50]$) și *k* ($k in [3, n]$), apoi elementele tabloului bidimensional cu *n* linii și *n* coloane care descrie tabla, și afișează pe ecran `1` sau `2` dacă a câștigat doar jucătorul respectiv, mesajul `ambii` dacă au câștigat amândoi, respectiv mesajul `niciunul` dacă nu a câștigat niciun jucător.

#ex[*Exemplu:* pentru $n=6$, $k=4$ și tabloul alăturat se afișează pe ecran `1` (diagonala care începe pe linia $1$ și coloana $2$), deși jucătorul $1$ are pe ultima linie doar trei simboluri consecutive.][#mat("0 1 0 0 2 0\n0 0 1 2 0 0\n0 2 0 1 0 0\n2 0 0 0 1 0\n0 0 2 0 2 0\n1 1 1 0 0 0")]
#h(1fr) *(10p.)*],

p3: [Fișierul `bac.txt` conține pe prima linie un număr natural *M* ($M in [1, 10]$), iar pe a doua linie cel mult $10^5$ numere naturale din intervalul $[1, 10]$, separate prin câte un spațiu, reprezentând notele unui elev, în ordinea în care au fost primite. Se cere să se afișeze pe ecran numărul de secvențe de note (note primite consecutiv, cel puțin una) care au media aritmetică *exact* *M*. Proiectați un algoritm eficient din punctul de vedere al timpului de executare.

*Exemplu:* dacă fișierul conține numerele #fis("7\n7 9 5 8 6 7") \ se afișează pe ecran `10` (de exemplu, secvențele `7`, `9 5`, `7 9 5`, `8 6`, `9 5 8 6 7`).
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametri de intrare) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (număr de multipli ai unei valori dintr-un interval, multipli ai lui *x*, multipli ai lui *y*, calcul al cmmmc, evitare a depășirii la calculul cmmmc, excludere a valorilor divizibile cu ambele numere) conform cerinței.],
  idee: [În $[a, b]$ sunt $[b / d] - [(a-1) / d]$ multipli ai lui $d$. Un număr se divide cu amândouă exact când se divide cu $c = "cmmmc"(x, y)$. Numerele divizibile cu exact unul sunt cele divizibile cu *x* sau cu *y*, din care se scad de *două* ori cele divizibile cu $c$ (o dată numărate printre multiplii lui *x*, o dată printre ai lui *y*).],
  capcane: [$"cmmmc"(x, y)$ poate ajunge la $10^18$, deci se calculează ca $x / "cmmdc"(x, y) dot y$ în `long long`; parcurgerea intervalului, de până la $10^9$ numere, este prea lentă.],
  cod: ("t5_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui tablou bidimensional], [câștig determinat conform cerinței], [afișare a mesajului conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (algoritm de bază pentru verificarea unei proprietăți, secvențe pe linii, secvențe pe coloane, secvențe pe diagonale paralele cu diagonala principală, secvențe pe diagonale paralele cu diagonala secundară, rămânere în interiorul tablei) conform cerinței.],
  idee: [Pentru fiecare poziție și fiecare dintre cele patru direcții (dreapta, jos, dreapta-jos, stânga-jos) se numără câte simboluri ale jucătorului urmează consecutiv, fără a ieși de pe tablă; dacă se ajunge la *k*, jucătorul a câștigat. Verificarea se face pentru fiecare jucător, iar mesajul se alege din cele două rezultate.],
  capcane: [diagonalele paralele cu diagonala *secundară* (direcția stânga-jos); valoarea $0$ (poziție liberă) nu este un jucător; ambii jucători pot avea câte o linie câștigătoare.],
  cod: ("t5_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează notele.],
  idee: [O secvență are media exact $M$ dacă suma valorilor $"nota" - M$ pe ea este $0$. Fie $s$ suma acestor valori pe primele note citite (suma „prefix”); o secvență are suma $0$ exact când sumele prefix de la capetele ei sunt egale. Pe măsura citirii, se numără câte sume prefix anterioare (inclusiv suma vidă, $0$) sunt egale cu cea curentă. Sumele sunt între $-9 dot 10^5$ și $9 dot 10^5$, deci se folosesc ca indici într-un vector de frecvențe deplasat cu $9 dot 10^5$. Timp liniar.],
  capcane: [rezultatul poate fi aproape $5 dot 10^9$ (toate notele egale cu $M$), deci `long long`; suma prefix poate fi negativă, de aceea se deplasează indicele; nu se compară medii cu `double`.],
  cod: ("t5_3",)),
)),
)
