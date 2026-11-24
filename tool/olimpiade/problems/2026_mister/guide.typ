#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Problema are mai multe răspunsuri corecte. Orice șir $A$ care, dat algoritmului, produce exact $B$ primește punctele. În aplicație, ieșirea ta nu e comparată cu un răspuns fix: e verificată rulând algoritmul pe șirul tău.

= Ce face algoritmul misterios

Algoritmul ține un șir $T_x, T_(x+1), dots, T_y$, pe care îl numim *coada*. La fiecare pas $i$:

+ (rândurile 4–6) scoate din *spate* toate valorile mai mici decât $A_i$;
+ (rândurile 7–9) dacă valoarea din *față* este $A_(i - K)$, elementul care tocmai iese din fereastra ultimelor $K$ poziții, o scoate;
+ (rândurile 10–11) adaugă $A_i$ în spate;
+ (rândul 12) $B_i$ este câte valori are acum coada.

#idee(t: "E o structură cunoscută.")[
  Este *maximul pe fereastră glisantă* cu o coadă cu două capete (deque). Coada păstrează, în ordine descrescătoare, valorile din ultimele $K$ poziții care mai pot deveni maxime: cele care nu au în dreapta lor (în fereastră) o valoare mai mare. În față stă maximul ferestrei $[i - K + 1, i]$. $B_i$ spune câți „candidați la maxim” are fereastra.
]

Să urmărim exemplul 2 cu răspunsul din enunț, $A = (5, 2, 4, 3, 5)$, $K = 3$:

#tabel(
  columns: 5,
  [*i*], [*$A_i$*], [*ce se scoate*], [*coada după pas*], [*$B_i$*],
  [1], [5], [—], [5], [1],
  [2], [2], [—], [5 2], [2],
  [3], [4], [2 din spate (2 < 4)], [5 4], [2],
  [4], [3], [5 din față ($A_1 = 5$ iese din fereastră)], [4 3], [2],
  [5], [5], [3 și 4 din spate], [5], [1],
)

La $i = 5$, fereastra este $A_3, A_4, A_5$, iar $A_2 = 2$ nu mai e în coadă, deci rândul 7 nu scoate nimic.

#capcana(t: "Capcană: valori egale.")[
  Rândul 7 compară *valori*, nu poziții: scoate fața dacă e egală cu $A_(i - K)$. Cu valori care se repetă, s-ar putea scoate un element care nu e cel care iese din fereastră. Ca să nu ne încurce asta, construim $A$ cu *toate valorile diferite* (o permutare a numerelor $1..N$). Atunci „valoarea $A_(i - K)$” înseamnă exact „poziția $i - K$”.
]

= Soluția de 15 puncte: toate șirurile, pentru $N = 4$

Șirurile cu 4 valori între 1 și 4 sunt $4^4 = 256$. Le încercăm pe toate, rulăm algoritmul pe fiecare și afișăm primul care produce $B$. Ca să le generăm pe toate, numărăm de la 0 la 255 și scriem fiecare număr în baza 4: cele 4 cifre (plus 1) sunt valorile.

#cod(g, "s15")

= Soluția de 65 de puncte: $B_i = 1$

Dacă $A$ e strict crescător, fiecare valoare nouă e mai mare decât tot ce e în coadă. Rândurile 4–6 golesc coada, apoi se adaugă $A_i$, deci $B_i = 1$. Șirul $1, 2, dots, N$ e bun pentru orice $K$. Exemplul 1 confirmă asta.

#cod(g, "s65")

#sfat[
  50 de puncte din 100 pentru două linii de cod. La o problemă cu un enunț greu de înțeles, merită citit tabelul de punctaj înainte de toate: uneori un caz special e aproape gratuit.
]

= Soluția de 77 de puncte: $K = N$, adică doar o stivă

== Ideea

Cu $K = N$, condiția $i - K >= 1$ nu e niciodată adevărată, deci nimic nu iese prin față. Coada e o *stivă*: elementele intră și ies doar prin spate.

Gândim invers. Nu alegem valorile și apoi rulăm algoritmul, ci rulăm „stiva” pe *poziții* și decidem din mers ce se întâmplă:

- la pasul $i$, stiva trebuie să aibă exact $B_i$ elemente după ce îl adăugăm pe $i$. Deci scoatem din vârf până rămân $B_i - 1$, apoi îl punem pe $i$;
- fiecare poziție scoasă de $i$ trebuie să aibă valoarea *mai mică* decât $A_i$;
- fiecare poziție rămasă sub $i$ trebuie să aibă valoarea *cel puțin* $A_i$ (altfel ar fi fost scoasă).

#idee(t: "Cum dăm valorile.")[
  Pozițiile scoase primesc, *în ordinea în care sunt scoase*, valorile mici $1, 2, 3, dots$ Cele rămase în stivă la sfârșit primesc valori mari, $N, N - 1, dots$, de la bază spre vârf.
]

#dece[
  - Dacă $i$ scoate poziția $j$: $j$ primește acum o valoare mică $m$. Mai târziu, $i$ primește fie o valoare mică mai mare decât $m$ (e scos după $j$), fie o valoare mare, deci $A_i > A_j$.
  - Dacă $j$ rămâne sub $i$: $i$ e deasupra lui $j$, deci, dacă vor fi scoși, $i$ va fi scos primul și va primi o valoare mică mai mică decât a lui $j$. Dacă $j$ rămâne până la sfârșit, primește o valoare mare mai mare decât a lui $i$. În ambele cazuri $A_i < A_j$, deci $i$ nu îl scoate.

  Fiecare poziție primește o singură valoare, toate diferite, între 1 și $N$.
]

== Codul, linie cu linie

#cod(g, "s77")

= Soluția de 100 de puncte: coada cu fereastră

== Ideea

Pentru $K$ oarecare apare și ieșirea prin față. Ținem coada pe poziții și, la pasul $i$:

+ dacă poziția din față este $i - K$, ea iese din fereastră. Îi dăm o valoare *mare*, următoarea din $N, N - 1, dots$, ca să fim siguri că nu ar fi fost scoasă de nimeni din spate;
+ scoatem din spate până rămân $B_i - 1$ elemente. Fiecare primește o valoare *mică*, următoarea din $1, 2, dots$;
+ adăugăm poziția $i$.

La sfârșit, cele rămase primesc valori mari, din față spre spate.

#dece(t: "De ce iese din față exact ce trebuie.")[
  Poziția $i - K$, aflată în față, primește o valoare mare $M$. Toate elementele care intră după ea (inclusiv $i$) primesc mai târziu o valoare mică sau o valoare mare mai mică decât $M$, deci niciunul nu o scoate din spate. Algoritmul ajunge la rândul 7 cu ea încă în față, iar valoarea din față este $A_(i - K)$, deci o scoate. Celelalte argumente sunt cele de la $K = N$.

  Ordinea contează puțin: algoritmul scoate întâi din spate, apoi din față, iar noi invers. Elementul din față primește însă o valoare mai mare decât $A_i$, deci nu ar fi fost scos din spate. Rezultatul e același.
]

== Pe exemplul 2

$N = 5$, $K = 3$, $B = (1, 2, 2, 2, 1)$:

#tabel(
  columns: 4,
  [*i*], [*ce facem*], [*coada (poziții)*], [*valori date*],
  [1], [adăugăm 1], [1], [—],
  [2], [adăugăm 2], [1 2], [—],
  [3], [$B_3 - 1 = 1$: scoatem 2 din spate], [1 3], [$A_2 = 1$],
  [4], [poziția $4 - 3 = 1$ e în față: iese], [3 4], [$A_1 = 5$],
  [5], [$B_5 - 1 = 0$: scoatem 4, apoi 3], [5], [$A_4 = 2$, $A_3 = 3$],
  [sfârșit], [rămâne 5], [], [$A_5 = 4$],
)

Rezultatul este $A = (5, 1, 3, 2, 4)$, un al treilea răspuns corect. Pe el, algoritmul dă $B = (1, 2, 2, 2, 1)$.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

Fiecare poziție intră o dată și iese o dată din coadă: $O(N)$.

#obs(t: "Subtaskurile 3, 5 și 6.")[
  Descrierea oficială nu are soluții separate pentru $K = 2$, $N <= 2000$ sau $K <= 100$. Toate cer, de fapt, ideea completă: să înțelegi că algoritmul e o coadă de maxime și să construiești $A$ invers. Cine are ideea are și cele 100 de puncte.
]

= Ce ia fiecare sursă

Răspunsurile au fost verificate rulând algoritmul din enunț pe șirul afișat, la fel ca în aplicație.

#rezultate(g)

= Sursele complete

#curat(g, "s15")
#curat(g, "s65")
#curat(g, "s77")
#curat(g, "s100")
