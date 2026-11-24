#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Fiecare subtask adaugă o unealtă: forța brută, sumele parțiale pe vector, apoi pe matrice, o formulă pentru suma șirului și, la sfârșit, observația că valorile se schimbă rar.

= Șirul și valorile lui

Valoarea $v$ apare de $2^(v-1)$ ori, deci ocupă pozițiile
$ 2^(v-1), 2^(v-1) + 1, dots, 2^v - 1 $
De exemplu, $4$ ocupă pozițiile $8..15$. Termenul de pe poziția $p$ este numărul de cifre ale lui $p$ în baza 2: $p = 13 = 1101_2$ are 4 cifre, deci termenul e $4$.

#obs(t: "Cât de mari sunt valorile.")[
  Matricea are cel mult $M N <= 10^16$ elemente, iar $2^54 > 10^16$. Deci nicio valoare nu trece de $55$, iar suma oricărei submatrice e sub $55 dot 10^16$. Încape în `long long`.
]

= Soluția de 24 de puncte: matricea, element cu element

Generăm șirul cu un contor: valoarea curentă și câte apariții îi mai rămân. La fiecare întrebare adunăm submatricea. Costul este $O(Q M N) = 10^5 dot 400$, adică puțin.

#cod(g, "s24")

= Soluția de 38 de puncte: sume parțiale pe o linie

Pentru $M = 1$ matricea e un șir de până la $10^5$ termeni. Cu $S_k$ = suma primilor $k$ termeni, suma termenilor $c_1..c_2$ este $S_(c_2) - S_(c_1 - 1)$, calculată în $O(1)$.

#cod(g, "s38")

= Soluția de 57 de puncte: sume parțiale pe matrice

$S_(i,j)$ = suma tuturor elementelor din dreptunghiul cu colțurile $(1, 1)$ și $(i, j)$. Se calculează din vecini:
$ S_(i,j) = A_(i,j) + S_(i-1,j) + S_(i,j-1) - S_(i-1,j-1) $
Colțul $S_(i-1,j-1)$ apare și în $S_(i-1,j)$, și în $S_(i,j-1)$, deci îl scădem o dată. Pentru o submatrice:
$ "suma" = S_(l_2,c_2) - S_(l_1-1,c_2) - S_(l_2,c_1-1) + S_(l_1-1,c_1-1) $

Pe exemplu, prima întrebare ($1, 1, 2, 4$): dreptunghiul $(1, 1)-(2, 4)$ are suma $1 + 2 + 2 + 3 + 4 + 4 + 4 + 4 = 24$. Rândul și coloana 0 sunt 0, deci formula dă direct $S_(2","4) = 24$.

#cod(g, "s57")

#limita[
  Matricea trebuie să încapă în memorie: $10^6$ valori `long long` înseamnă 8 MB. La subtaskul 4, $N$ ajunge la $10^8$, deci nu mai merge.
]

= Soluția de 68 de puncte: suma șirului fără șir

Suma primilor $k$ termeni se calculează pe blocuri: blocul lui $v$ are $2^(v-1)$ termeni egali cu $v$. Adunăm blocuri întregi cât încap în $k$ și apoi o bucată din următorul. Sunt cel mult 55 de blocuri, deci `Sum(k)` costă $approx 55$ de pași.

Exemplu: $"Sum"(10) = 1 dot 1 + 2 dot 2 + 4 dot 3 + 3 dot 4 = 1 + 4 + 12 + 12 = 29$ (din blocul lui 4 luăm doar 3 termeni: pozițiile 8, 9, 10).

#cod(g, "s68")

= Soluția de 83 de puncte: linie cu linie

Linia $i$ a matricei conține termenii de pe pozițiile $(i - 1) N + 1, dots, i N$. Deci suma ei pe coloanele $c_1..c_2$ este
$ "Sum"((i-1) N + c_2) - "Sum"((i-1) N + c_1 - 1) $
Adunăm această valoare pentru toate liniile $l_1..l_2$. La subtaskul 5 sunt cel mult 101 linii și 1000 de întrebări: $approx 10^5 dot 110$ pași.

#cod(g, "s83")

#limita[
  Fără restricții, o submatrice poate avea $10^8$ linii. $10^5$ astfel de întrebări înseamnă mult prea multe apeluri.
]

= Soluția de 100 de puncte: liniile se repetă

== Ideea

Pe exemplul $5 times 8$, liniile 3 și 5 sunt pline cu aceeași valoare. Pentru matrice mari, e și mai pronunțat: valoarea $v$ ocupă $2^(v-1)$ poziții consecutive, adică foarte multe linii întregi. O valoare nouă începe doar pe *liniile de start*, cele cu
$ x_v = (2^(v-1) - 1) / N + 1, quad v = 1, 2, dots $
(cel mult 55 de linii). Pe orice altă linie nu începe nicio valoare. O linie cu toate elementele egale, *plus* toate liniile de după ea până la următoarea linie de start, au aceeași valoare.

#idee(t: "Algoritmul pentru o întrebare.")[
  + Liniile „speciale”: $l_1$, $l_2$ și liniile de start dintre ele, sortate și fără dubluri.
  + Fiecare linie specială o calculăm cu `Sum` (ca în sursa de 83 de puncte).
  + Între două linii speciale consecutive $a < b$, liniile $a + 1, dots, b - 1$ sunt pline cu aceeași valoare $v$ = termenul de pe poziția $a N + 1$. Contribuie cu $(b - a - 1)(c_2 - c_1 + 1) dot v$.
]

== Pe exemplu, a doua întrebare ($2, 3, 5, 7$)

$N = 8$, deci liniile de start sunt: $v = 1$ la poziția 1, linia 1; $v = 2$ la 2, linia 1; $v = 3$ la 4, linia 1; $v = 4$ la 8, linia 1; $v = 5$ la 16, linia 2; $v = 6$ la 32, linia 4. Speciale în $[2, 5]$: $2, 4, 5$.

- linia 2, coloanele 3–7: $4 dot 5 = 20$;
- banda dintre 2 și 4 este linia 3, plină cu termenul de pe poziția $2 dot 8 + 1 = 17$, adică $5$: $1 dot 5 dot 5 = 25$;
- linia 4: termenii de pe pozițiile 27–31 sunt toți $5$ (poziția 32, primul $6$, e în coloana 8): $25$;
- linia 5: $6 dot 5 = 30$.

Total: $20 + 25 + 25 + 30 = 100$, ca în enunț.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

Fiecare întrebare: cel mult $approx 57$ de linii speciale, fiecare cu `Sum` de $approx 55$ de pași: $O(Q dot 55^2)$, adică puțin.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s24")
#curat(g, "s38")
#curat(g, "s57")
#curat(g, "s68")
#curat(g, "s83")
#curat(g, "s100")
