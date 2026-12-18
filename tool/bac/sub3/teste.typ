// The ten papers: statements (p1, p2, p3) and their bareme. Code: sol/t<k>_<item>.cpp.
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
// ======================================================================= TESTUL 6
(
p1: [Subprogramul *putere* are trei parametri:
- *n*, prin care primește un număr natural ($n in [2, 10^9]$);
- *r* și *e*, prin care furnizează două numere naturale cu proprietatea că $n = r^e$, iar *e* este cel mai mare posibil.
Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $n=64$, după apel $r=2$ și $e=6$; dacă $n=216000$, după apel $r=60$ și $e=3$ ($216 thin 000 = 2^6 dot 3^3 dot 5^3 = 60^3$); dacă $n=72$, după apel $r=72$ și $e=1$. #h(1fr) *(10p.)*],

p2: [Scrieți un program C/C++ care citește de la tastatură două numere naturale *m* și *n* ($m, n in [2, 50]$) și elementele unui tablou bidimensional cu *m* linii și *n* coloane, numere naturale din intervalul $[0, 9]$. Liniile și coloanele se numerotează de la $1$. Programul afișează pe ecran, separate prin câte un spațiu, latura celui mai mare *pătrat* format din linii și coloane consecutive ale tabloului care are toate elementele egale, apoi linia și coloana colțului său stânga-sus. Dacă există mai multe astfel de pătrate, se afișează cel al cărui colț stânga-sus se întâlnește primul la parcurgerea tabloului linie cu linie, de sus în jos și de la stânga la dreapta.

#ex[*Exemplu:* pentru $m=5$, $n=6$ și tabloul alăturat, se afișează pe ecran `3 1 3` (pătratul de latură $3$ cu colțul pe linia $2$ și coloana $4$ se întâlnește mai târziu, iar elementele egale cu $3$ nu formează un pătrat de latură $3$).][#mat("1 1 2 2 2 0\n1 1 2 2 2 2\n3 3 2 2 2 2\n3 3 3 2 2 2\n3 3 3 0 2 2")]
#h(1fr) *(10p.)*],

p3: [Fișierul `bac.txt` conține cel mult $10^6$ numere naturale din intervalul $[1, 10^9]$, separate prin câte un spațiu, reprezentând prețul unei acțiuni în zile consecutive. Un investitor cumpără o acțiune într-o zi și o vinde într-o zi ulterioară, câștigând diferența dintre cele două prețuri. Se cere să se afișeze pe ecran, separate printr-un spațiu, câștigul maxim care se poate obține și numărul de perechi de zile (ziua cumpărării, ziua vânzării) pentru care se obține acest câștig. Dacă nu se poate obține un câștig strict pozitiv, se afișează pe ecran mesajul `fara profit`. Proiectați un algoritm eficient din punctul de vedere al timpului de executare și al spațiului de memorie utilizat.

*Exemplu:* dacă fișierul conține numerele #fis("7 3 9 3 12 5 3 12 8") \ se afișează pe ecran `9 5` (câștigul $12 - 3 = 9$, cu cumpărarea în ziua $2$, $4$ sau $7$ și vânzarea în ziua $5$ sau $8$, ziua cumpărării fiind înaintea celei a vânzării).
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valori determinate conform cerinței], retur: [atribuire a rezultatelor parametrilor de ieșire, conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametri de ieșire transmiși prin referință) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (algoritm de bază de descompunere în factori primi, exponentul fiecărui factor prim, calcul al cmmdc, cmmdc al tuturor exponenților, calcul al bazei *r*, tratare a unui ultim factor prim mai mare decât $sqrt(n)$) conform cerinței.],
  idee: [Dacă $n = p_1^(a_1) dot p_2^(a_2) dot dots dot p_k^(a_k)$, atunci $n = r^e$ exact când *e* divide fiecare exponent $a_i$, iar $r = p_1^(a_1 \/ e) dot dots dot p_k^(a_k \/ e)$. Cel mai mare *e* este deci cmmdc-ul exponenților.],
  capcane: [$1000 thin 000 thin 000 = 10^9$, nu $1000^3$; pentru $n = 72 = 2^3 dot 3^2$ exponentul este $1$, deși $72$ conține un cub și un pătrat; încercarea tuturor bazelor și exponenților cu `pow` dă erori de rotunjire.],
  cod: ("t6_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui tablou bidimensional], [pătrat determinat conform cerinței], [afișare a datelor conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (algoritm de parcurgere a tabloului, candidați pentru colțul stânga-sus, verificare a egalității tuturor elementelor unui pătrat, rămânere în interiorul tabloului, latură maximă, alegere a primului pătrat la latură egală) conform cerinței.],
  idee: [Fie $s[i][j]$ latura celui mai mare pătrat cu elemente egale care are colțul stânga-sus în $(i, j)$. Dacă elementul este egal cu vecinii din dreapta, de jos și de pe diagonală, atunci $s[i][j] = 1 + min(s[i+1][j], s[i][j+1], s[i+1][j+1])$, altfel $s[i][j] = 1$. Tabloul `s` se completează de jos în sus și de la dreapta la stânga, apoi se caută primul maxim strict, linie cu linie. (Pentru $m, n <= 50$ se punctează integral și verificarea directă a fiecărui pătrat.)],
  capcane: [la latură egală contează ordinea de parcurgere, de aceea maximul se actualizează doar la o valoare strict mai mare; un tablou fără două elemente vecine egale are răspunsul `1 1 1`.],
  cod: ("t6_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează șirul de prețuri.],
  idee: [Pentru vânzarea dintr-o zi, cel mai bun preț de cumpărare este minimul prețurilor din zilele anterioare. Pe măsura citirii se păstrează acest minim și de câte ori a apărut (`cmn`). Pentru fiecare preț nou, diferența față de minim este o candidată la câștigul maxim: dacă îl depășește, câștigul devine ea și numărul de perechi devine `cmn`; dacă îl egalează, la numărul de perechi se adaugă `cmn`. Abia apoi prețul curent actualizează minimul. Timp liniar, memorie constantă.],
  capcane: [numărul de perechi poate fi de ordinul $10^11$ (`long long`); o diferență nulă nu este câștig (`fara profit` pentru prețuri descrescătoare sau constante); actualizarea minimului *înainte* de calculul diferenței ar permite cumpărarea și vânzarea în aceeași zi.],
  cod: ("t6_3",)),
)),
// ======================================================================= TESTUL 7
(
p1: [Subprogramul *palindroame* are doi parametri, *a* și *b*, prin care primește două numere naturale ($1 <= a <= b <= 10^9$). Subprogramul returnează numărul de valori din intervalul $[a, b]$ care sunt palindroame. Un număr este palindrom dacă este egal cu numărul obținut prin scrierea cifrelor sale în ordine inversă. Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $a=1$ și $b=150$, subprogramul returnează $23$ (numerele $1, 2, dots, 9$, $11, 22, dots, 99$, $101$, $111$, $121$, $131$, $141$). #h(1fr) *(10p.)*],

p2: [Un cuvânt *x* este o *rotație* a unui cuvânt *y* dacă se poate obține mutând, de zero, una sau mai multe ori, prima literă a lui *y* la finalul său (de exemplu, `cab` este o rotație a lui `abc`).

Scrieți un program C/C++ care citește de la tastatură un text de cel mult $255$ de caractere, format din cuvinte separate prin câte un spațiu; cuvintele sunt formate numai din litere mici ale alfabetului englez. Programul afișează pe ecran numărul maxim de cuvinte ale textului (numărate cu repetiții) care sunt, oricare două, rotații unul al celuilalt.

*Exemplu:* pentru textul \ `abc bca ab ba cab bca acb ba` \ se afișează pe ecran `4` (cuvintele `abc`, `bca`, `cab`, `bca`; cuvântul `acb` nu este o rotație a lui `abc`). #h(1fr) *(10p.)*],

p3: [Un magazin are *n* modele de tricouri și *m* modele de pantaloni. Fișierul `bac.txt` conține pe prima linie numerele naturale *n*, *m* ($n, m in [1, 10^5]$) și *S* ($S in [1, 10^9]$), pe a doua linie *n* numere naturale din intervalul $[1, 10^9]$, ordonate crescător, reprezentând prețurile tricourilor, iar pe a treia linie *m* numere naturale din intervalul $[1, 10^9]$, ordonate descrescător, reprezentând prețurile pantalonilor; numerele de pe aceeași linie sunt separate prin câte un spațiu. Se cere să se afișeze pe ecran în câte moduri se pot cumpăra un tricou și o pereche de pantaloni plătind în total cel mult *S*. Proiectați un algoritm eficient din punctul de vedere al timpului de executare.

*Exemplu:* dacă fișierul conține numerele #fis("5 4 10\n2 3 3 6 9\n8 7 4 1") \ se afișează pe ecran `13` (cu pantalonii de preț $8$ se poate lua $1$ tricou, cu cei de preț $7$ se pot lua $3$, cu cei de preț $4$ se pot lua $4$, cu cei de preț $1$ se pot lua $5$).
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametri de intrare) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (generare a palindroamelor, construire a palindromului dintr-o jumătate, palindroame cu număr par de cifre, palindroame cu număr impar de cifre, evitare a depășirii, numărare a celor din interval) conform cerinței.],
  idee: [Un palindrom este determinat de prima lui jumătate *h* (cu cifra din mijloc, dacă are număr impar de cifre). Din fiecare $h in [1, 99 thin 999]$ se construiesc două palindroame: *h* urmat de oglinditul lui *h* și *h* urmat de oglinditul lui $[h \/ 10]$. Astfel se obțin, fiecare o singură dată, toate palindroamele de cel mult $10$ cifre (circa $2 dot 10^5$ valori), și se numără cele din $[a, b]$.],
  capcane: [verificarea fiecărui număr din interval înseamnă până la $10^9$ pași; din $h = 99 thin 999$ se obține $9 thin 999 thin 999 thin 999$, care nu încape în `int` (`long long`); între $1$ și $10^9$ sunt $109 thin 998$ palindroame.],
  cod: ("t7_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui șir de caractere], [număr determinat conform cerinței], [afișare a numărului conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (separare a cuvintelor textului, verificare a lungimii, verificare a proprietății de rotație, numărare a rotațiilor unui cuvânt, numărare a cuvintelor repetate, determinare a maximului) conform cerinței.],
  idee: [Cuvântul *x* este o rotație a lui *y* exact când au aceeași lungime și *x* apare în cuvântul obținut prin alipirea lui *y* cu el însuși (`strcat`, apoi `strstr`): de exemplu, `cab` apare în `abcabc`. Relația „este rotație a” grupează cuvintele, așa că pentru fiecare cuvânt se numără câte cuvinte ale textului sunt rotații ale lui și se reține maximul.],
  capcane: [oglinditul unui cuvânt nu este, în general, o rotație (`acb` față de `abc`); fără verificarea lungimii, `bc` ar fi considerat rotație a lui `abc`; tabloul în care se alipește cuvântul cu el însuși trebuie să aibă dublul lungimii.],
  cod: ("t7_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, în care un indice parcurge prețurile tricourilor o singură dată (memorarea prețurilor tricourilor este permisă).],
  idee: [Se memorează prețurile tricourilor. Prețurile pantalonilor se citesc pe rând și, fiind descrescătoare, suma disponibilă pentru tricou, $S - y$, crește. De aceea numărul `p` de tricouri cu prețul cel mult $S - y$ doar crește: indicele `p` avansează cât timp tricoul de pe poziția `p` se încadrează, iar la total se adaugă `p`. Fiecare tricou este trecut o singură dată: timp $O(n + m)$.],
  capcane: [numărul de moduri poate ajunge la $10^10$ (`long long`); $x + y$ poate depăși valoarea maximă pentru `int`, de aceea se compară $x <= S - y$; căutarea de la început a tricourilor pentru fiecare pereche de pantaloni ar face $10^10$ pași.],
  cod: ("t7_3",)),
)),
// ======================================================================= TESTUL 8
(
p1: [Subprogramul *fractie* are patru parametri:
- *a* și *b*, prin care primește două numere naturale ($1 <= a < b <= 10^6$);
- *x* și *y*, prin care furnizează numărul de cifre ale părții neperiodice, respectiv ale perioadei fracției zecimale egale cu $a / b$ (dacă fracția este finită, $y = 0$).
Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $a=3$ și $b=28$, după apel $x=2$ și $y=6$ ($3 / 28 = 0,10(714285)$); dacă $a=1$ și $b=6$, după apel $x=1$ și $y=1$ ($0,1(6)$); dacă $a=1$ și $b=4$, după apel $x=2$ și $y=0$ ($0,25$); dacă $a=1$ și $b=7$, după apel $x=0$ și $y=6$ ($0,(142857)$). #h(1fr) *(10p.)*],

p2: [Scrieți un program C/C++ care citește de la tastatură un cuvânt format din cel mult $100$ de litere mici ale alfabetului englez și afișează pe ecran cea mai lungă secvență de litere consecutive ale cuvântului care este palindrom (se citește la fel de la stânga la dreapta și de la dreapta la stânga). Dacă există mai multe astfel de secvențe, se afișează cea care începe cel mai aproape de începutul cuvântului.

*Exemplu:* pentru cuvântul `bacalaureat` se afișează pe ecran `aca` (și `ala` are trei litere, dar începe mai târziu), iar pentru cuvântul `capacitate` se afișează `capac`. #h(1fr) *(10p.)*],

p3: [O secvență de numere consecutive dintr-un șir este *în formă de munte* dacă are cel puțin trei termeni și se poate împărți într-o parte strict crescătoare, urmată de o parte strict descrescătoare, fiecare cu cel puțin doi termeni, cele două părți având în comun termenul cel mai mare (vârful).

Fișierul `bac.txt` conține un șir de cel mult $10^6$ numere naturale din intervalul $[1, 10^9]$, separate prin câte un spațiu. Se cere să se afișeze pe ecran numărul de termeni ai celei mai lungi secvențe în formă de munte, sau $0$ dacă șirul nu are nicio astfel de secvență. Proiectați un algoritm eficient din punctul de vedere al timpului de executare și al spațiului de memorie utilizat.

*Exemplu:* dacă fișierul conține numerele #fis("5 2 4 7 7 9 8 3 1 6 4 3 5") \ se afișează pe ecran `5` (secvența `7 9 8 3 1`; secvența `2 4 7 7 9` nu este strict crescătoare).
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valori determinate conform cerinței], retur: [atribuire a rezultatelor parametrilor de ieșire, conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametri de ieșire transmiși prin referință) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (aducere la fracție ireductibilă, exponentul lui $2$ în numitor, exponentul lui $5$ în numitor, lungime a părții neperiodice, lungime a perioadei, cazul fracției finite) conform cerinței; se punctează integral și simularea împărțirii cu memorarea pozițiilor resturilor.],
  idee: [După simplificare cu $"cmmdc"(a, b)$, fie $b = 2^p dot 5^q dot c$, cu $c$ prim cu $10$. Partea neperiodică are $max(p, q)$ cifre. Dacă $c = 1$, fracția este finită; altfel lungimea perioadei este cel mai mic $y >= 1$ pentru care $10^y$ dă restul $1$ la împărțirea cu $c$, calculat din rest în rest: $10 mod c$, $100 mod c$, ... (fără a calcula $10^y$).],
  capcane: [fără simplificare, $3 / 6$ ar părea periodică ($b = 6$ are factorul $3$), deși $3/6 = 0,5$; puterile lui $10$ nu se calculează direct, ci doar resturile lor; pentru $b = 999 thin 983$ perioada are $999 thin 982$ de cifre.],
  cod: ("t8_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui șir de caractere], [secvență determinată conform cerinței], [afișare a secvenței conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (parcurgere a tuturor secvențelor, verificare a proprietății de palindrom, comparare a literelor simetrice, lungime maximă, alegere a primei secvențe la lungime egală, extragere a secvenței din cuvânt) conform cerinței.],
  idee: [Pentru fiecare început `i` se încearcă sfârșiturile `j`, de la cel mai îndepărtat, numai cât timp secvența ar fi mai lungă decât cea mai bună de până atunci; secvența este palindrom dacă literele simetrice sunt egale. Pentru $100$ de litere, numărul de operații este mic. Secvența se afișează punând terminatorul `'\0'` după ea și afișând de la `s + i`.],
  capcane: [orice literă singură este palindrom, deci răspunsul există mereu; la lungime egală se păstrează secvența găsită prima (comparare strictă); secvențele de lungime pară, ca `abba`.],
  cod: ("t8_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează șirul.],
  idee: [Se citesc numerele pe rând, comparând fiecare cu cel anterior, și se păstrează doar două contoare: `urc`, numărul de termeni ai părții crescătoare care se termină în vârful curent, și `cob`, numărul de termeni de după vârf. La o creștere: dacă eram pe o coborâre, un munte nou începe din termenul anterior (`urc = 2`, `cob = 0`), altfel `urc` crește. La o scădere după cel puțin doi termeni crescători, `cob` crește și $"urc" + "cob"$ este o lungime candidată. La o egalitate sau la o scădere fără urcare, totul începe de la termenul curent. Timp liniar, memorie constantă.],
  capcane: [doi termeni egali rup muntele; termenul de la baza unei coborâri este și începutul muntelui următor (`9 1 5 2` are muntele `1 5 2`); un șir doar crescător sau doar descrescător are răspunsul `0`.],
  cod: ("t8_3",)),
)),
// ======================================================================= TESTUL 9
(
p1: [Se scriu, unul după altul, toate numerele naturale nenule, în ordine crescătoare, obținându-se șirul de cifre $123456789101112131415 dots$. Subprogramul *cifra* are un singur parametru, *k*, prin care primește un număr natural ($k in [1, 10^9]$). Subprogramul returnează cifra de pe poziția *k* a acestui șir (pozițiile se numerotează de la $1$). Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $k=11$, subprogramul returnează $0$ (cifra a doua a numărului $10$); dacă $k=15$, returnează $2$; dacă $k=190$, returnează $1$ (prima cifră a numărului $100$). #h(1fr) *(10p.)*],

p2: [Scrieți un program C/C++ care citește de la tastatură două numere naturale *m* și *n* ($m, n in [2, 20]$) și construiește în memorie un tablou bidimensional cu *m* linii și *n* coloane, completat cu numerele $1, 2, dots, m dot n$, în această ordine, pe diagonalele paralele cu diagonala secundară, în *zig-zag*: se începe din colțul stânga-sus, apoi fiecare diagonală se parcurge în sens opus celei dinaintea ei. A doua diagonală se completează de sus în jos (întâi elementul de pe linia $1$ și coloana $2$), a treia de jos în sus ș.a.m.d. Tabloul este afișat pe ecran, câte o linie a tabloului pe câte o linie a ecranului, elementele fiecărei linii fiind separate prin câte un spațiu.

#ex[*Exemplu:* pentru $m=3$ și $n=4$ se afișează pe ecran tabloul alăturat.][#mat("1 2 6 7\n3 5 8 11\n4 9 10 12")]
#h(1fr) *(10p.)*],

p3: [Fișierul `bac.txt` conține cel mult $10^6$ numere naturale din intervalul $[1, 10^3]$, separate prin câte un spațiu, reprezentând valorile monedelor dintr-o pușculiță. Se cere să se afișeze pe ecran cea mai mică sumă nenulă care *nu* se poate plăti exact cu monede din pușculiță, fiecare monedă putând fi folosită cel mult o dată. Proiectați un algoritm eficient din punctul de vedere al timpului de executare și al spațiului de memorie utilizat.

*Exemplu:* dacă fișierul conține numerele #fis("5 1 2 1 12 2") \ se afișează pe ecran `24` (sumele $1, 2, dots, 23$ se pot plăti, de exemplu $23 = 12 + 5 + 2 + 2 + 1 + 1$), iar dacă fișierul conține numerele `2 5 3` se afișează `1`.
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametru de intrare) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (număr de cifre ocupate de numerele cu același număr de cifre, determinare a numărului de cifre al numărului căutat, determinare a numărului care conține poziția *k*, determinare a poziției cifrei în acest număr, extragere a cifrei, evitare a depășirii) conform cerinței.],
  idee: [Numerele de o cifră ocupă $9$ poziții, cele de două cifre $2 dot 90 = 180$, cele de trei cifre $3 dot 900$ ș.a.m.d. Se scad aceste blocuri din *k* cât timp *k* este mai mare decât blocul curent. Rămâne poziția *k* în blocul numerelor de *L* cifre, care începe cu $10^(L-1)$: cifra este în numărul $10^(L-1) + [(k-1) \/ L]$, pe poziția $(k-1) mod L$ de la stânga.],
  capcane: [blocul numerelor de $9$ cifre are $8 thin 100 thin 000 thin 000$ de cifre (`long long`); scrierea efectivă a numerelor unul după altul face până la $10^8$ pași.],
  cod: ("t9_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui tablou bidimensional], [tablou construit conform cerinței], [afișare a tabloului conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (identificare a elementelor unei diagonale, parcurgere a diagonalelor în ordine, sens de parcurgere de sus în jos, sens de parcurgere de jos în sus, alternare a sensului, rămânere în interiorul tabloului) conform cerinței.],
  idee: [Elementele unei diagonale paralele cu diagonala secundară au aceeași sumă $i + j$ a indicilor (de la $0$, sumele sunt $0, 1, dots, m + n - 2$). Pe diagonala $d$ pară se merge de jos în sus: $i$ scade de la $min(d, m - 1)$, cât timp $j = d - i < n$; pe diagonala $d$ impară se merge de sus în jos: $j$ scade de la $min(d, n - 1)$, cât timp $i = d - j < m$.],
  capcane: [pentru $m != n$ diagonalele lungi sunt „tăiate” de ambele margini, de aceea punctul de plecare nu este mereu pe prima linie sau pe prima coloană; tabloul nu este simetric.],
  cod: ("t9_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează monedele, ci doar frecvența fiecărei valori.],
  idee: [Se construiește vectorul de frecvențe al valorilor. Se parcurg valorile crescător, păstrând suma *s* cu proprietatea că toate sumele $1, 2, dots, s$ se pot plăti cu monedele de până acum. O monedă de valoare $v <= s + 1$ face plătibile toate sumele până la $s + v$ (sumele vechi, plus $v$ adunat la ele), deci toate monedele de valoarea $v$ se adaugă la *s* deodată. Dacă $v > s + 1$, suma $s + 1$ nu se mai poate plăti nici cu monedele de valoare mai mare: răspunsul este $s + 1$. Timp liniar, memorie de $1000$ de contoare.],
  capcane: [verificarea tuturor submulțimilor de monede este imposibilă; ordinea crescătoare a valorilor este esențială, iar frecvențele o dau fără sortare; dacă nu există moneda $1$, răspunsul este `1`.],
  cod: ("t9_3",)),
)),
// ======================================================================= TESTUL 10
(
p1: [Subprogramul *interschimbare* are un singur parametru, *n*, prin care primește un număr natural ($n in [1, 10^9]$). Subprogramul returnează cel mai mare număr care se poate obține din *n* prin interschimbarea a cel mult două dintre cifrele sale (o singură interschimbare, sau niciuna). Scrieți definiția completă a subprogramului.

*Exemplu:* dacă $n=2736$, subprogramul returnează $7236$; dacă $n=1993$, returnează $9913$; dacă $n=9973$, returnează $9973$. #h(1fr) *(10p.)*],

p2: [Scrieți un program C/C++ care citește de la tastatură un text de cel mult $255$ de caractere, format din cuvinte separate prin câte un spațiu, cuvintele fiind formate numai din litere mici ale alfabetului englez, apoi un număr natural *k*, cel puțin egal cu numărul de litere ale celui mai lung cuvânt și cel mult $255$. Programul afișează textul *aliniat la ambele margini*, pe rânduri de lățime *k*:
- cuvintele se așază în ordine, pe fiecare rând câte cuvinte încap, cu cel puțin un spațiu între ele, astfel încât rândul să aibă cel mult *k* caractere;
- fiecare rând, cu excepția ultimului și a celor cu un singur cuvânt, are exact *k* caractere: spațiile se distribuie între cuvinte cât mai uniform, iar dacă nu se pot distribui în mod egal, intervalele din stânga au câte un spațiu în plus;
- ultimul rând și rândurile cu un singur cuvânt au câte un singur spațiu între cuvinte și nu au spații la final.

*Exemplu:* pentru textul `examenul de bacalaureat la informatica are loc in iunie` și $k=16$ se afișează rândurile de mai jos (punctele marchează spațiile). #h(1fr) *(10p.)*
#v(2pt)
#mat("examenul······de\nbacalaureat···la\ninformatica··are\nloc·in·iunie")],

p3: [Fișierul `bac.txt` conține cel mult $10^6$ cifre, separate prin câte un spațiu. Se cere să se afișeze pe ecran numărul maxim de cifre ale unei secvențe de cifre consecutive din fișier care, citite în ordine, formează un număr divizibil cu $3$ scris *fără zerouri nesemnificative* (secvența nu începe cu cifra $0$, cu excepția secvenței formate doar din cifra $0$). Dacă nu există nicio astfel de secvență, se afișează pe ecran mesajul `nu exista`. Proiectați un algoritm eficient din punctul de vedere al timpului de executare și al spațiului de memorie utilizat.

*Exemplu:* dacă fișierul conține cifrele #fis("0 0 2 0 5 1 1") \ se afișează pe ecran `5` (numărul $20511$; tot șirul are suma cifrelor $9$, dar începe cu $0$). Dacă fișierul conține cifrele `1 4 7`, se afișează `3`.
#enum(numbering: "a.", [Descrieți în limbaj natural algoritmul proiectat, justificând eficiența acestuia. #h(1fr) *(2p.)*], [Scrieți programul C/C++ corespunzător algoritmului proiectat. #h(1fr) *(8p.)*])],

bareme: (
 (titlu: [Pentru subprogram corect #h(1fr) 10p.],
  puncte: r1([antet], [valoare determinată conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect al antetului (structură, parametru de intrare) conform cerinței. (\*\*) Se acordă câte 1p. pentru fiecare aspect (memorare a cifrelor, prima poziție care poate fi îmbunătățită, cea mai mare cifră de după ea, alegere a ultimei apariții a acestei cifre, interschimbare, refacere a numărului) conform cerinței.],
  idee: [Se caută, de la stânga, prima cifră care are după ea o cifră strict mai mare. Ea se interschimbă cu cea mai mare cifră de după ea; dacă această cifră apare de mai multe ori, se alege *ultima* apariție, ca cifra mică să ajungă cât mai la dreapta. Dacă nu există o astfel de cifră (cifrele sunt în ordine descrescătoare), numărul rămâne neschimbat.],
  capcane: [pentru $1993$, interschimbarea cu primul $9$ dă $9193 < 9913$; interschimbarea cu prima cifră mai mare (nu cea mai mare) nu dă maximul ($2736 -> 7236$, nu $3726$).],
  cod: ("t10_1",)),
 (titlu: [Pentru program corect #h(1fr) 10p.],
  puncte: r2([variabilă care să permită memorarea unui șir de caractere], [rânduri determinate conform cerinței], [afișare a rândurilor conform cerinței]),
  note: [(\*) Se acordă câte 1p. pentru fiecare aspect (separare a cuvintelor, alegere a cuvintelor unui rând, lungime a rândului, număr de spații suplimentare, distribuire a spațiilor cu prioritate în stânga, tratare a ultimului rând și a rândurilor cu un cuvânt) conform cerinței.],
  idee: [Cuvintele se memorează într-un tablou. Un rând începe cu cuvântul `i` și se adaugă cuvinte cât timp lungimea, cu câte un spațiu între ele, rămâne cel mult *k*. Dacă rândul are $g >= 1$ intervale și lungimea $L$, mai sunt $"extra" = k - L$ spații de împărțit: fiecare interval primește $1 + ["extra" \/ g]$ spații, iar primele $"extra" mod g$ intervale încă unul.],
  capcane: [ultimul rând nu se aliniază; un rând cu un singur cuvânt nu are intervale (împărțire la $g = 0$); lungimea rândului se compară cu *k* înainte de adăugarea cuvântului următor, inclusiv spațiul dinaintea lui.],
  cod: ("t10_2",)),
 (titlu: [Pentru răspuns corect #h(1fr) 10p.],
  puncte: r3,
  note: n3[Se acordă punctajul numai pentru un algoritm liniar, care nu memorează cifrele.],
  idee: [Un număr se divide cu $3$ exact când suma cifrelor lui se divide cu $3$. Fie $r_i$ restul la $3$ al sumei primelor $i$ cifre; secvența cu cifrele $i+1, dots, j$ are suma divizibilă cu $3$ exact când $r_i = r_j$. Pentru o secvență cât mai lungă care se termină pe poziția $j$, se alege cel mai mic $i$ cu $r_i = r_j$ pentru care cifra $i+1$ este nenulă: pentru fiecare dintre cele trei resturi se reține această primă poziție, pe măsura citirii. Cifra $0$ singură se tratează separat. Timp liniar, memorie constantă.],
  capcane: [fără condiția de început nenul, răspunsul pentru exemplu ar fi $7$; prima poziție a unui rest se reține doar dacă după ea urmează o cifră nenulă; un fișier fără cifrele $0$, $3$, $6$, $9$ și fără secvențe potrivite are răspunsul `nu exista`.],
  cod: ("t10_3",)),
)),
)
