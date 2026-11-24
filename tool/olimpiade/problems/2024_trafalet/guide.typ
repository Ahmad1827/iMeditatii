#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Punctajul, rescris

Dacă vopsim o submatrice în alb, celulele albe își păstrează culoarea (se adună), iar cele negre și-o schimbă (se scad). Punctajul este $"albe" - "negre"$. Dacă o vopsim în negru, punctajul este $"negre" - "albe"$. Alegem culoarea mai bună, deci punctajul submatricei este
$ |"albe" - "negre"| $

#idee(t: "Semnele puse o dată.")[
  Înmulțim cu $-1$ valorile de pe o culoare a tablei de șah, de exemplu celulele cu $i + j$ impar. Atunci $"albe" - "negre"$ e pur și simplu suma submatricei, iar punctajul este *modulul sumei*. Care culoare primește minus nu contează, pentru că luăm modulul.
]

Răspunsul este cea mai mare sumă în modul a unei submatrice. Sumele ajung la $500^2 dot 10^9 = 2","5 dot 10^14$, deci folosim `long long`.

= Soluția de 40 de puncte: toate submatricele

Patru bucle pentru colțuri și două pentru adunare: $O(N^3 M^3)$. Pentru $N = M = 50$ sunt $approx 50^6 / 4 approx 4 dot 10^9$ operații simple în cel mai rău caz; în practică mult mai puțin, pentru că submatricele mari sunt puține.

#cod(g, "s40")

= Soluția de 68 de puncte: sume parțiale pe matrice

Suma oricărei submatrice se obține în $O(1)$ din sume parțiale (vezi problema Summat). Rămân $O(N^2 M^2)$ submatrice: pentru $150$, $approx 1","3 dot 10^8$.

#cod(g, "s68")

#limita[
  Pentru $N = M = 500$, $N^2 M^2 / 4 approx 1","6 dot 10^10$.
]

= Soluția de 100 de puncte: două linii fixate și o secvență

== Ideea

Fixăm linia de sus $l_1$ și linia de jos $l_2$. O submatrice între ele e determinată doar de coloanele $c_1..c_2$, iar suma ei e suma unei secvențe din șirul
$ "col"_j = sum_(i = l_1)^(l_2) a_(i,j) $
Când $l_2$ crește cu 1, fiecare $"col"_j$ crește cu o valoare, deci șirul se actualizează în $O(M)$.

#obs(t: "Cea mai mare secvență în modul.")[
  Cu sumele parțiale $P_0 = 0, P_1, dots, P_M$, suma secvenței $c_1..c_2$ este $P_(c_2) - P_(c_1 - 1)$. Modulul ei e cea mai mare diferență dintre două sume parțiale, *în orice ordine*. Cea mai mare diferență în modul e $max P - min P$.
]

Nu e nevoie de algoritmul lui Kadane: o singură trecere, cu maximul și minimul sumelor parțiale (inclusiv $P_0 = 0$).

== Pe exemplul 1

După semne (minus pe $i + j$ impar), matricea devine

#tabel(
  columns: 3,
  [1], [−2], [1],
  [−3], [5], [−2],
  [1], [−2], [4],
)

Pentru $l_1 = 2$, $l_2 = 3$: $"col" = (-2, 3, 2)$, iar sumele parțiale sunt $0, -2, 1, 3$. Maximul e 3, minimul e $-2$, deci $3 - (-2) = 5$: secvența coloanelor 2–3, adică $5 - 2 - 2 + 4 = 5$, ca în enunț.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N^2 M)$: $500^3 / 2 approx 6 dot 10^7$ pași.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s40")
#curat(g, "s68")
#curat(g, "s100")
