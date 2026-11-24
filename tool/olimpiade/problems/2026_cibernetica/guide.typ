#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Problema are două cerințe ($C = 1$ și $C = 2$) și nouă subtaskuri. Aproape jumătate din puncte ($18 + 17 + 14 = 49$) se iau cu idei foarte simple. Pe acestea le scriem primele.

= Ce trebuie să numărăm

O fereastră e o secvență $a_i, dots, a_j$ cu $i <= j$. Pentru $N$ elemente sunt
$ N + (N - 1) + dots + 1 = (N (N + 1)) / 2 $
ferestre: $N$ de lungime 1, $N - 1$ de lungime 2 și așa mai departe. Pentru $N = 10^6$ sunt $approx 5 dot 10^11$, care nu încape în `int`. Răspunsul se ține deci în `long long`.

Pentru fiecare fereastră avem nevoie de două numere:

- *frecvența maximă*: de câte ori apare cea mai frecventă adresă. Fereastra e *suspectă* dacă ea este $>= K$;
- *numărul de valori distincte*. Fereastra e *legitimă* dacă el este $>= K$.

Pe exemplul 1 ($1, 1, 2, 3, 2$, $K = 2$), cu $i$ pe linii și $j$ pe coloane. Fiecare celulă arată (frecvența maximă, valori distincte):

#tabel(
  columns: 6,
  [i \\ j], [1], [2], [3], [4], [5],
  [1], [(1, 1)], [*(2, 1)*], [*(2, 2)*], [*(2, 3)*], [*(2, 3)*],
  [2], [], [(1, 1)], [(1, 2)], [(1, 3)], [*(2, 3)*],
  [3], [], [], [(1, 1)], [(1, 2)], [*(2, 2)*],
  [4], [], [], [], [(1, 1)], [(1, 2)],
  [5], [], [], [], [], [(1, 1)],
)

Celulele îngroșate sunt cele 6 ferestre suspecte (frecvența maximă $>= 2$). Celulele cu al doilea număr $>= 2$ sunt cele 9 ferestre legitime din exemplul 2.

#obs(t: "Observația care rezolvă totul.")[
  Pe fiecare linie a tabelului, odată ce o fereastră devine bună, rămân bune toate cele din dreapta ei. Dacă adăugăm elemente la o fereastră, frecvențele nu scad și nici numărul de valori distincte nu scade. Deci, pentru $i$ fixat, ferestrele bune sunt exact $(i, j_0), (i, j_0 + 1), dots, (i, N)$, unde $j_0$ e prima bună.
]

Ultimele două soluții se bazează pe această observație. Primele nu au nevoie de ea.

= Soluția de 18 puncte: $K = 1$

== Ideea

Pentru $K = 1$, orice fereastră are o adresă care apare „de cel puțin o dată” și cel puțin „o adresă distinctă”. Deci *toate* ferestrele sunt și suspecte, și legitime, iar răspunsul este $N(N + 1) / 2$ pentru ambele valori ale lui $C$. Exemplul 5 o confirmă: $5 dot 6 / 2 = 15$.

== Codul, linie cu linie

#cod(g, "s18")

#capcana(t: "Capcană: înmulțirea.")[
  Dacă $N$ ar fi `int`, produsul `N * (N + 1)` s-ar calcula în `int` și ar depăși limita pentru $N = 10^6$ ($10^12 > 2","1 dot 10^9$), chiar dacă rezultatul e scris apoi într-un `long long`. De aceea $N$ e citit direct ca `long long`.
]

= Soluția de 49 de puncte: forța brută

== Ideea

Luăm fiecare fereastră $(i, j)$ și o parcurgem element cu element. Ținem un vector de frecvență `f`: `f[v]` este numărul de apariții ale lui $v$ în fereastră. Când o valoare apare prima oară (frecvența devine 1), crește numărul de valori distincte. La fiecare pas actualizăm și frecvența maximă.

După fiecare fereastră, vectorul `f` trebuie golit. Are un milion de poziții și nu-l putem goli pe tot de $5050$ de ori. Golim doar pozițiile atinse, parcurgând încă o dată fereastra.

== Codul, linie cu linie

#cod(g, "s49")

== Cât costă

Numărul de ferestre e $approx N^2 / 2$, iar o fereastră are în medie $approx N / 3$ elemente: în total $approx N^3 / 6$ pași. Pentru $N = 100$ asta înseamnă $approx 1","7 dot 10^5$ pași, adică instantaneu. Se iau subtaskurile 2 și 6, plus subtaskul 1 din cazul special: $17 + 14 + 18 = 49$ de puncte.

#limita[
  Pentru $N = 1000$ sunt $approx 1","7 dot 10^8$ pași, de două ori (o dată numărăm, o dată golim). Asta durează câteva zecimi de secundă, peste limita de 0,15 s. Subtaskurile 3 și 7 cad din cauza timpului.
]

= Soluția de 71 de puncte: lărgim fereastra din mers

== Ideea

Pentru $i$ fixat, ferestrele $(i, i), (i, i + 1), dots, (i, N)$ se obțin una din alta adăugând un singur element. Nu are rost să le numărăm pe fiecare de la zero: păstrăm frecvențele și le actualizăm.

Ce trebuie să știm după fiecare adăugare? Ținem un singur număr $X$:

- $C = 1$: $X$ = câte valori au frecvența $>= K$. Când adăugăm $a_j$, doar frecvența lui $a_j$ se schimbă. Dacă devine *exact* $K$, $X$ crește. Fereastra e suspectă $<=>$ $X > 0$;
- $C = 2$: $X$ = câte valori distincte sunt. Dacă frecvența lui $a_j$ devine *exact* 1, $X$ crește. Fereastra e legitimă $<=>$ $X >= K$.

#obs(t: "De ce == și nu >=.")[
  Dacă am scrie `f[a[j]] >= K`, o valoare care apare de $K + 3$ ori ar fi numărată de 4 ori în $X$. Pentru $C = 1$ asta n-ar strica rezultatul (ne interesează doar dacă $X > 0$), dar pentru $C = 2$ ar strica numărul de valori distincte. Cu `==`, fiecare valoare e numărată o singură dată, în momentul în care trece pragul.
]

== Codul, linie cu linie

#cod(g, "s71")

== Pe exemplul 1

Pentru $i = 1$, $K = 2$, $C = 1$:

#tabel(
  columns: 5,
  [*j*], [*$a_j$*], [*frecvența lui $a_j$*], [*X*], [*ans*],
  [1], [1], [1], [0], [0],
  [2], [1], [2 = K, deci X crește], [1], [1],
  [3], [2], [1], [1], [2],
  [4], [3], [1], [1], [3],
  [5], [2], [2 = K, deci X crește], [2], [4],
)

Pentru $i = 2$ (după golire): $X$ devine 1 abia la $j = 5$, deci `ans` = 5. Pentru $i = 3$, la fel la $j = 5$, deci `ans` = 6. Pentru $i = 4, 5$ nu se adaugă nimic. Rezultatul este 6.

== Cât costă

$O(N^2)$: pentru fiecare $i$, o trecere la dreapta și una de golire. Pentru $N = 1000$ sunt $approx 10^6$ pași. Se adaugă subtaskurile 3 și 7: $49 + 12 + 10 = 71$.

#limita[
  La subtaskurile 4, 5, 8 și 9, $N$ ajunge la $10^6$: $10^12 / 2$ pași, imposibil.
]

= Soluția de 86 de puncte: valori doar 1 și 2

== Ideea

Când șirul conține doar $1$ și $2$, o fereastră se descrie prin două numere: câți de $1$ și câți de $2$ conține. Cu sume parțiale (`s[p]` = câți de $2$ sunt printre primele $p$ elemente), le aflăm în $O(1)$ pentru orice fereastră:
$ "doi" = s_j - s_(i - 1), quad "unu" = (j - i + 1) - "doi" $

- $C = 1$: suspectă $<=>$ $"doi" >= K$ sau $"unu" >= K$;
- $C = 2$: numărul de valori distincte e $[ "doi" > 0 ] + [ "unu" > 0 ]$. Legitimă $<=>$ acest număr e $>= K$. Pentru $K >= 3$ nicio fereastră nu e legitimă, iar pentru $K = 2$ trebuie să apară ambele valori.

Acum folosim observația de la început: pentru $i$ fixat, ferestrele bune formează un „sufix” $j_0, dots, N$, deci $j_0$ se găsește prin *căutare binară*. Adunăm $N - j_0 + 1$ la răspuns.

== Codul, linie cu linie

#cod(g, "s86")

== Pe exemplul 3

Șirul $2, 2, 1, 2$, $K = 3$, $C = 1$. Sumele parțiale de $2$ sunt $s = (0, 1, 2, 2, 3)$. Pentru $i = 1$, căutarea binară verifică $"mij" = 2$: $"doi" = 2 < 3$, $"unu" = 0 < 3$, nu e bună. Apoi $"mij" = 3$: $"doi" = 2$, $"unu" = 1$, tot nu. Apoi $"mij" = 4$: $"doi" = 3 >= 3$, e bună. Deci $j_0 = 4$ și adunăm $4 - 4 + 1 = 1$. Pentru $i = 2, 3, 4$ nu există $j_0$ și adunăm 0. Răspunsul este 1.

== Cât costă

$O(N log N)$ pe subtaskurile 4 și 8: $10^6 dot 20 = 2 dot 10^7$ pași. Total: $71 + 7 + 8 = 86$.

#limita[
  Rămân subtaskurile 5 și 9: valori oarecare, cu $N$ mare. Acolo nu mai putem verifica o fereastră în $O(1)$, deci nici căutarea binară nu ajută direct.
]

= Soluția de 100 de puncte: doi indici (two pointers)

== Ideea

Continuăm observația. Fie $j(i)$ prima fereastră bună care începe la $i$. Când trecem de la $i$ la $i + 1$:

#dece(t: "De ce capătul drept nu se întoarce.")[
  Fereastra $(i + 1, j)$ e conținută în $(i, j)$. Dacă $(i + 1, j)$ ar fi bună, ar fi bună și $(i, j)$ (are cel puțin aceleași frecvențe și aceleași valori). Deci, pentru orice $j < j(i)$, $(i + 1, j)$ nu e bună. Rezultă $j(i + 1) >= j(i)$.
]

Așa că nu căutăm $j(i + 1)$ de la zero: pornim de unde a rămas $j$. Ținem fereastra curentă $[i, j]$ cu frecvențele ei și cu $X$, ca în soluția de 71 de puncte. Avem două operații:

- *adăugăm* $a_(j + 1)$ la dreapta: $X$ crește dacă frecvența devine $K$ ($C = 1$) sau 1 ($C = 2$);
- *scoatem* $a_i$ din stânga: $X$ scade dacă frecvența era $K$ (și devine $K - 1$), respectiv dacă era 1 (și devine 0).

Fiecare indice face cel mult $N$ pași înainte, deci totul e $O(N)$.

#obs(t: "De ce putem scoate mereu a_i.")[
  După bucla `while`, fie fereastra e bună (deci nevidă, deci $j >= i$), fie $j = N >= i$. În ambele cazuri $a_i$ e în fereastră, iar frecvența lui e cel puțin 1. Dacă $j = N$ și fereastra tot nu e bună, nicio fereastră care începe la $i$ sau mai târziu nu va fi bună. Bucla continuă până la capăt, dar nu mai adaugă nimic.
]

== Codul, linie cu linie

#cod(g, "s100")

== Pe exemplul 2

$C = 2$, $K = 2$, șirul $1, 1, 2, 3, 2$:

#tabel(
  columns: 5,
  [*i*], [*j după while*], [*fereastra*], [*X (distincte)*], [*se adaugă*],
  [1], [3], [1 1 2], [2], [5 − 3 + 1 = 3],
  [2], [3], [1 2], [2], [3],
  [3], [4], [2 3], [2], [2],
  [4], [5], [3 2], [2], [1],
  [5], [5], [2], [1], [0],
)

Total: $3 + 3 + 2 + 1 + 0 = 9$, ca în enunț. Pentru $i = 2$, $j$ nu se mișcă deloc: după ce am scos primul $1$, fereastra $[2, 3]$ (valorile $1, 2$) e încă bună.

== Cât costă

$O(N)$ timp și $O(N + V)$ memorie, unde $V = 10^6$ e cea mai mare valoare.

#capcana(t: "Capcană: condiția din while.")[
  Bucla e `while (j < N && fereastra nu e bună)`. Dacă am scrie `j <= N`, $j$ ar ajunge la $N + 1$ și am citi `a[N + 1]`, un element care nu există.
]

= Ce ia fiecare sursă

Testele unui subtask respectă restricțiile lui, iar numărul lor e aproximativ proporțional cu punctele subtaskului.

#rezultate(g)

O sursă trece uneori și câteva teste din subtaskuri pe care nu le rezolvă, de exemplu când răspunsul e 0. Asta nu aduce puncte la OJI, pentru că un subtask se punctează doar dacă trec toate testele lui.

#sfat[
  Într-o problemă cu multe subtaskuri, citește tabelul de punctaj înainte să te apuci de lucru. Aici, cazul $K = 1$ (18 puncte, două linii de cod) și forța brută (încă 31 de puncte) se scriu în zece minute. Apoi fiecare idee nouă se adaugă peste sursa veche, pe cazuri, ca în sursa de 86 de puncte.
]

= Sursele complete

#curat(g, "s18")
#curat(g, "s49")
#curat(g, "s71")
#curat(g, "s86")
#curat(g, "s100")
