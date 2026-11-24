#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Numerele Fibonacci până la $2^31$

Sunt doar 46 de numere Fibonacci distincte sub $2^31$: $1, 2, 3, 5, 8, dots, "fib"[46] = 1 thin 836 thin 311 thin 903$. Le precalculăm, iar pentru fiecare valoare citită căutăm binar dacă e în listă. Dacă nu e, aflăm cel mai apropiat număr Fibonacci (la egalitate, cel mai mic): cei doi vecini din listă.

#capcana(t: "Capcană: memoria de 6 MB.")[
  Matricea poate avea $1500^2 = 2","25 dot 10^6$ elemente. Ca `int`, asta înseamnă 9 MB, peste limită. Dar nu ne trebuie valorile, ci doar *care* număr Fibonacci reprezintă fiecare element: un indice între 1 și 46, care încape într-un `char`. Semnul spune dacă elementul era deja Fibonacci (pozitiv) sau trebuie transformat (negativ). Așa, 2,25 MB ajung.

  Testele din aplicație nu măsoară memoria. O sursă cu `int` le-ar trece pe toate, dar la OJI ar fi pierdut ultimul subtask (15 puncte).
]

= Soluția de 21 de puncte: cerința 1

Numărăm elementele cu indice pozitiv. Sursa folosește deja reprezentarea compactă de mai sus.

#cod(g, "s21")

= Soluția de 41 de puncte: încercări

Parcurgerea snek merge pe coloane: elementul $(i, j)$ ajunge pe poziția $j dot n + i$ în șir. Apoi, pentru fiecare secvență maximală ne-Fibonacci, o considerăm transformată și căutăm cea mai lungă secvență Fibonacci din tot șirul. Comparăm lungimile, iar la egalitate păstrăm secvența care începe mai devreme. Costul este $O(L^2)$ în cel mai rău caz ($L = n m$): pentru $100 times 100$ e în regulă, pentru $1000 times 1000$ nu.

#cod(g, "s41")

= Soluția de 100 de puncte: secvențe alternante

== Ideea

Împărțim șirul în secvențe maximale, alternativ Fibonacci (F) și ne-Fibonacci (N). Dacă transformăm o secvență N întreagă, ea se lipește de secvențele F vecine, dacă există. Cea mai lungă secvență obținută este deci, pentru un N ales, $F_"stânga" + N + F_"dreapta"$:

- a transforma doar o parte din N nu ajută (s-ar lipi doar de un vecin);
- o secvență F singură e mai scurtă decât ea împreună cu N-ul de lângă ea.

Excepție: dacă nu există nicio secvență N, tot șirul e Fibonacci.

Pentru fiecare N calculăm lungimea și suma tripletului, iar dintre lungimile maxime alegem primul triplet (comparăm cu `>`, nu cu `>=`). Tripletele apar în ordinea începutului lor.

== Pe exemplul 2

Șirul snek este $1, 2, 4, 5, 8, 2, 3, 1, 9, 11, 13, 8$. Secvențele: F$(1, 2)$, N$(4)$, F$(5, 8, 2, 3, 1)$, N$(9, 11)$, F$(13, 8)$. Primul N dă $2 + 1 + 5 = 8$ termeni. Al doilea dă $5 + 2 + 2 = 9$ termeni: $5, 8, 2, 3, 1$, apoi $9 -> 8$ și $11 -> 13$, apoi $13, 8$. Suma este $19 + 21 + 21 = 61$.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(n m log 46)$ pentru citire și coduri, apoi $O(n m)$ pentru secvențe.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s21")
#curat(g, "s41")
#curat(g, "s100")
