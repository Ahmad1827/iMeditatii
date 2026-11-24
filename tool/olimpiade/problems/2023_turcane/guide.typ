#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Observația de bază

Toate săriturile merg spre dreapta și/sau în jos. Deci, dacă parcurgem celulele pe linii, de sus în jos și de la stânga la dreapta, orice celulă din care se poate sări în $(i, j)$ vine înaintea ei. Asta permite programarea dinamică.

În $(i, j)$ se poate ajunge din:
- $(i, j - k)$, $1 <= k <= P$: o bucată de cel mult $P$ celule din stânga, pe aceeași linie;
- $(i - k, j)$, $1 <= k <= Q$: o bucată de deasupra, pe coloană;
- $(i - k, j - k)$, $1 <= k <= R$: o bucată de pe diagonală;
- $(i - 1, j - 2)$ și $(i - 2, j - 1)$: săriturile calului.

= Soluția de 26 de puncte: o singură linie

Pe o linie se poate sări doar la dreapta, cel mult $P$ deodată. Pentru $N - 1$ pași trebuie $ceil((N - 1) / P)$ sărituri.

#cod(g, "s26")

= Soluția de 55 de puncte: programare dinamică directă

$d_(i,j)$ = numărul minim de sărituri până în $(i, j)$. Din fiecare celulă încercăm toate săriturile și îmbunătățim celulele de destinație. Costul este $O(M N (P + Q + R))$, adică $approx 200^2 dot 600$ pentru subtaskul 4. Pentru 2 sau 3 linii e la fel de rapid, deci se iau și subtaskurile 2 și 3, fără formulele speciale din descrierea oficială.

#cod(g, "s55")

= Soluția de 63 de puncte: minime pe fereastră

Pentru $1000 times 1000$, cele $O(P + Q + R)$ încercări pe celulă sunt prea multe. Întoarcem calculul: $d_(i,j) = 1 + min$ dintre minimul pe ultimele $P$ celule ale liniei, minimul pe ultimele $Q$ ale coloanei, minimul pe ultimele $R$ ale diagonalei și cele două celule de cal.

Minimul pe o fereastră care alunecă se ține cu o *coadă monotonă*: când adăugăm o valoare, scoatem din spate valorile mai mari sau egale (nu vor mai fi niciodată minimul), iar din față scoatem celulele ieșite din fereastră. Minimul e mereu în față. Ținem câte o coadă pentru linia curentă, pentru fiecare coloană și pentru fiecare diagonală.

#cod(g, "s63")

= Soluția de 86 de puncte: numărul de moduri, direct

$w_(i,j)$ = numărul de moduri de a ajunge în $(i, j)$. Fiecare celulă își adaugă valoarea la toate celulele în care poate sări. Costul este $O(M N (P + Q + R))$, bun pentru $200 times 200$.

Pe exemplul 2 ($2 times 3$, $P = 2$, $Q = 1$, $R = 1$) se obțin cele 8 moduri din enunț.

#cod(g, "s86")

= Soluția de 100 de puncte: sume parțiale

Și numărul de moduri se poate „trage”: $w_(i,j)$ este suma pe trei bucăți (linie, coloană, diagonală), plus două celule de cal. O sumă pe o bucată vine din sume parțiale: pe linie $L_(i,j) = L_(i,j-1) + w_(i,j)$, pe coloană și pe diagonală la fel. Suma pe celulele $(i, j - P), dots, (i, j - 1)$ este $L_(i,j-1) - L_(i,j-1-P)$. Totul e $O(M N)$.

#capcana(t: "Capcană: scăderea modulo.")[
  $L_(i,j-1) - L_(i,j-1-P)$ poate ieși negativ după reducerile modulo $10^9 + 7$. Adunăm `MOD` înainte de ultimul `% MOD`.
]

#cod(g, "s100")

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s26")
#curat(g, "s55")
#curat(g, "s63")
#curat(g, "s86")
#curat(g, "s100")
