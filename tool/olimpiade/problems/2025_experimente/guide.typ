#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

#capcana(t: "Capcană: datele sunt codificate.")[
  Experimentul $i > 1$ nu e dat direct: $S_i = (R_(i-1) + A_i) mod N$. Asta împiedică citirea tuturor experimentelor de la început și obligă la răspunsuri pe rând. Fiecare sursă decodifică imediat ce citește. Dacă un răspuns e greșit, toate experimentele de după se decodifică greșit.
]

= Ce înseamnă un experiment

Un experiment păstrează doar șoarecii din arcul $(S, F)$. Altfel spus, îi scoate pe cei din *gol*, partea de cerc din afara arcului. Pe dreapta $0, 1, dots, N - 1$:
- dacă $S <= F$, golul e format din două bucăți: $[0, S - 1]$ și $[F + 1, N - 1]$;
- dacă $S > F$, arcul trece peste capăt ($dots, N - 1, 0, dots$), iar golul e o singură bucată: $[F + 1, S - 1]$.

Răspunsul după $i$ experimente este numărul de șoareci care n-au căzut în niciun gol.

Exemplul 2 ($N = 6$): primul arc e $4..1$, adică $4, 5, 0, 1$. Golul este $[2, 3]$ și rămân 4 șoareci. Al doilea arc, decodificat, e $0..3$. Golul este $[4, 5]$ și rămân $0, 1$: 2 șoareci.

= Soluția de 18 puncte: arcuri fără trecere peste capăt

Dacă toate arcurile sunt intervale obișnuite, intersecția lor este un interval: de la cel mai mare început la cel mai mic sfârșit.

#cod(g, "s18")

= Soluția de 60 de puncte: un vector de șoareci

Pentru $N <= 10^5$ ținem, pentru fiecare șoarece, dacă a participat la tot, și la fiecare experiment îi parcurgem pe toți: $O(N M)$, adică $10^8$ pentru subtaskul 3. Pentru $N$ mare, sursa folosește metoda de 18 puncte.

#cod(g, "s60")

#limita[
  La subtaskul 4, $N M = 10^10$.
]

= Soluția de 80 de puncte: fiecare șoarece iese o singură dată

Un șoarece care a lipsit de la un experiment nu mai revine niciodată. Dacă la fiecare experiment am atinge *doar* șoarecii care ies acum, am face în total cel mult $N$ ștergeri.

Ca să sărim peste cei deja ieșiți, ținem `urm[x]` = „un șoarece rămas $>= x$”. Pentru un șoarece ieșit, `urm[x]` trimite mai departe. Căutarea urmează aceste trimiteri și le scurtează pe parcurs (ca la union-find), deci sare repede peste zone lungi deja golite.

#cod(g, "s80")

#limita[
  La subtaskul 5, $N = 10^9$: nu putem ține un element pentru fiecare șoarece.
]

= Soluția de 100 de puncte: o mulțime de intervale

== Ideea

Nu ținem șoarecii unul câte unul, ci *intervalele* de șoareci rămași, disjuncte, într-un `set` sortat după început. La început e un singur interval, $[0, N - 1]$. Un gol $[a, b]$ face trei lucruri:

+ intervalele aflate în întregime în gol dispar;
+ cel mult două intervale, cele care încep înainte de $a$ sau se termină după $b$, sunt tăiate și își păstrează partea din afara golului;
+ restul rămân neschimbate.

Ținem și suma lungimilor, care e chiar răspunsul.

#dece(t: "De ce e rapid.")[
  Fiecare gol adaugă cel mult 2 intervale noi (bucățile tăiate), deci în total apar cel mult $1 + 4M$ intervale. Fiecare interval e șters cel mult o dată. Toate operațiile pe `set` costă $O(log M)$, deci totul e $O(M log M)$, indiferent de $N$.
]

== Pe exemplul 1

$N = 5$. Primul arc, $1..4$: golurile sunt $[0, 0]$ și $[5, 4]$ (al doilea e vid), deci rămâne $[1, 4]$, 4 șoareci. Al doilea arc, decodificat, e $2..4$: golul $[0, 1]$ taie din $[1, 4]$ și rămâne $[2, 4]$, 3 șoareci. Al treilea arc e $0..3$: golul $[4, 4]$ taie și rămâne $[2, 3]$, 2 șoareci.

== Codul, linie cu linie

#cod(g, "s100")

= Ce ia fiecare sursă

#rezultate(g)

Testele au fost construite pornind de la arcurile dorite și codificate cu răspunsurile calculate de un program separat, scris în Python. Soluția completă dă exact aceleași răspunsuri.

= Sursele complete

#curat(g, "s18")
#curat(g, "s60")
#curat(g, "s80")
#curat(g, "s100")
