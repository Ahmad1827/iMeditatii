#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Ce se întâmplă cu un singur număr

Enunțul vorbește despre un număr *minim* de operații, dar nu avem de fapt ce alege. Un element par se poate doar înjumătăți, iar unul impar se poate doar transforma în $2x + 2$. Fiecare element își urmează drumul lui, independent de celelalte. Așadar:

#obs[
  Numărul de operații al unui vector este suma numerelor de operații ale elementelor lui. Notăm cu $"ops"(x)$ numărul de operații prin care $x$ ajunge la $1$.
]

Elementele egale cu $1$ nu mai au nevoie de nimic. Dacă le-am aplica o operație, ar porni ciclul $1 -> 4 -> 2 -> 1$, care nu ajută. Deci $"ops"(1) = 0$. Să urmărim câteva numere:

#tabel(
  columns: 3,
  [*x*], [*drumul*], [*ops(x)*],
  [2], [2 → 1], [1],
  [3], [3 → 8 → 4 → 2 → 1], [4],
  [4], [4 → 2 → 1], [2],
  [5], [5 → 12 → 6 → 3 → 8 → 4 → 2 → 1], [7],
  [6], [6 → 3 → … → 1], [1 + ops(3) = 5],
  [7], [7 → 16 → 8 → 4 → 2 → 1], [5],
)

Pentru exemplu: vectorul $[4, 5]$ are nevoie de $2 + 7 = 9$ operații, iar $[1, 2, 3, 4]$ de $0 + 1 + 4 + 2 = 7$.

#obs(t: "Impar = două operații până la următorul număr.")[
  Pentru $x$ impar, $x > 1$: $x -> 2x + 2$, iar $2x + 2$ e par, deci urmează $x + 1$. Prin urmare $"ops"(x) = 2 + "ops"(x + 1)$. Pentru $x$ par, $"ops"(x) = 1 + "ops"(x / 2)$.
]

Deci, în cel mult trei operații, $x$ ajunge la aproximativ jumătate. Un număr până la $10^16$ are nevoie de cel mult $approx 3 log_2 10^16 approx 160$ de operații. În realitate sunt mai puține, sub $110$.

#capcana(t: "Capcană: mărimea rezultatului.")[
  Un vector poate avea $10^16$ elemente, fiecare cu până la $approx 100$ de operații, adică în jur de $10^18$ în total. Asta încape în `long long` (până la $9","2 dot 10^18$), dar nu în `int`.
]

= Soluția de 63 de puncte: simulare

== Ideea

Pentru fiecare vector, pentru fiecare număr din el, simulăm drumul până la $1$ și numărăm pașii.

== Codul, linie cu linie

#cod(g, "s63")

== Cât costă

$T dot D dot (approx 3 log D)$ pași: $1000 dot 1000 dot 30 = 3 dot 10^7$ la subtaskul 1, adică puțin.

#limita[
  La subtaskul 2, $T = 1000$ vectori de câte până la $10^6$ numere înseamnă $10^9$ numere simulate, fiecare cu zeci de pași. E mult peste limita de timp.
]

= Soluția de 79 de puncte: calculăm o dată, răspundem de multe ori

== Ideea

Aceleași numere apar în multe vectori: dacă $D <= 10^6$, toate vectorile sunt bucăți din $1, 2, dots, 10^6$. Calculăm o singură dată $"ops"(x)$ pentru fiecare $x$, iar suma pe un interval o luăm din *sume parțiale*:
$ P[x] = "ops"(1) + dots + "ops"(x), quad "suma pe" [S, D] = P[D] - P[S - 1] $

Ca să știm până unde calculăm, citim mai întâi toți vectorii și aflăm cel mai mare $D$.

== Codul, linie cu linie

#cod(g, "s79")

== Cât costă

$O(D log D)$ pentru calcul, apoi $O(1)$ pe vector: $10^6 dot 30 = 3 dot 10^7$, foarte repede.

#limita[
  Pentru $D = 10^7$, simularea fiecărui număr face $approx 3 dot 10^8$ pași. Asta trece de limita de 0,2 secunde.
]

= Soluția de 91 de puncte: fiecare număr în O(1)

== Ideea

Recurențele de mai sus calculează $"ops"(x)$ dintr-un singur număr deja știut, dar ordinea contează:

- $x$ par folosește $x / 2$, adică un număr mai mic;
- $x$ impar folosește $x + 1$, adică un număr *mai mare*.

Dacă mergem crescător $3, 4, 5, dots$, la $x = 3$ nu-l știm încă pe $4$. Soluția este să calculăm perechile $(x + 1, x)$ cu $x$ impar *invers*: întâi $4$ (din $2$), apoi $3$ (din $4$); apoi $6$ (din $3$), apoi $5$ (din $6$); apoi $8$, $7$ și așa mai departe.

#tabel(
  columns: 9,
  [*ordinea*], [4], [3], [6], [5], [8], [7], [10], [9],
  [*din*], [2], [4], [3], [6], [4], [8], [5], [10],
  [*ops*], [2], [4], [5], [7], [3], [5], [8], [10],
)

Când calculăm numărul par $p$, $p / 2 <= p - 2$ (pentru $p >= 4$), deci a fost calculat la o pereche anterioară.

== Codul, linie cu linie

#cod(g, "s91")

== Cât costă

$O(D)$ pentru calcul. Memoria: $10^7$ octeți pentru `op` și $8 dot 10^7$ octeți pentru `P`, în total $approx 90$ MB din 256.

#limita[
  Pentru $D$ până la $10^16$ nu putem ține nici măcar un octet pe număr. Trebuie o idee care nu ia numerele unul câte unul.
]

= Soluția de 100 de puncte: tot intervalul deodată

== Ideea

Să privim vectorul $[9, 10, 11, dots, 200]$ ca întreg. Ca să fie simplu, vrem ca el să înceapă cu un impar și să se termine cu un par. Dacă nu e așa, scoatem primul și/sau ultimul element și le calculăm separat cu simularea.

#idee(t: "Pasul 1: impare → pare.")[
  Fiecare impar $x$ devine $x + 1$ în 2 operații. Din $[9, 10, 11, 12, dots, 199, 200]$ obținem $[10, 10, 12, 12, dots, 200, 200]$: fiecare număr par apare de 2 ori. Costul este $2 dot ("numărul de impare")$.
]

#idee(t: "Pasul 2: înjumătățim tot.")[
  Toate numerele sunt pare, deci fiecare se înjumătățește o dată. Costul este numărul de elemente. Obținem $[5, 5, 6, 6, dots, 100, 100]$: intervalul $[5, 100]$, fiecare număr de *2 ori*.
]

Am revenit la aceeași problemă, pe un interval de jumătate, unde fiecare număr apare de $m$ ori ($m$ se dublează la fiecare rundă). Repetăm până când intervalul se golește. Costul fiecărei operații se înmulțește cu $m$, pentru că se aplică pe toate cele $m$ copii.

În general, din $[s t, d r]$ cu $s t$ impar și $d r$ par se ajunge la $[(s t + 1) / 2, d r / 2]$. Elementele egale cu $1$ nu mai costă nimic și le scoatem din interval.

#dece[
  Fiecare rundă înjumătățește intervalul, deci sunt cel mult $log_2 10^16 approx 54$ de runde. În fiecare rundă se simulează separat cel mult două numere, fiecare în $O(log)$. În total sunt $O(log^2 D)$ pași pe vector, foarte puțin.

  Produsul $m dot "lungimea"$ nu crește de la o rundă la alta: $m$ se dublează, lungimea se înjumătățește. Rămâne deci cel mult numărul inițial de elemente ($<= 10^16$) și nu există pericol de depășire.
]

== Codul, linie cu linie

#cod(g, "s100")

== Pe vectorul $[1, 2, 3, 4]$ din exemplu

#tabel(
  columns: 5,
  [*interval, m*], [*ajustări*], [*impare*], [*înjumătățiri*], [*rez*],
  [[1, 4], 1], [1 se scoate → [2, 4]; 2 e par: +1·ops(2) = 1 → [3, 4]], [3: +2], [2 numere: +2], [5],
  [[2, 2], 2], [2 e par: +2·ops(2) = 2 → interval gol], [—], [—], [7],
)

Rezultatul este 7, ca în enunț. Pentru $[4, 5]$: $4$ e par, deci $+"ops"(4) = 2$, iar intervalul devine $[5, 5]$. $5$ e impar și e capătul drept, deci $+"ops"(5) = 7$. Intervalul se golește și rezultatul este $9$.

== Cât costă

$O(T log^2 D)$, practic instantaneu.

= Ce ia fiecare sursă

#rezultate(g)

Toate sursele dau aceleași răspunsuri pe testele pe care apucă să le termine. Cele trei metode lente verifică astfel metoda rapidă: primele trei soluții sunt simple și greu de greșit, iar a patra trebuie să coincidă cu ele.

#sfat[
  Când ai o soluție rapidă greu de verificat (ca intervalele de mai sus), scrie și soluția simplă. Compară-le pe multe intervale mici, generate aleator. În concurs, zece minute petrecute așa pot salva 100 de puncte.
]

= Sursele complete

#curat(g, "s63")
#curat(g, "s79")
#curat(g, "s91")
#curat(g, "s100")
