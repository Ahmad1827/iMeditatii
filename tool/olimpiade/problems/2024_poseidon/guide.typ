#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Soluția de 41 de puncte: cerința 1, fill

Pornim un fill (cu o coadă) din zona lui Poseidon și vizităm toată insula: orice zonă care nu e apă și e vecină cu una vizitată. Numărăm zonele cu număr nenul.

#sfat(t: "Subtaskurile 1 și 2.")[
  Cu o singură insulă, răspunsul este numărul tuturor comorilor din hartă. Cu $n = 1$, insula e o secvență: mergem de la Poseidon la stânga și la dreapta până la apă. Fill-ul le acoperă pe amândouă.
]

Harta are până la un milion de zone. Un fill recursiv ar putea face un milion de apeluri unul într-altul, așa că folosim o coadă.

#cod(g, "s41")

= Cerința 2: deranjamente

Comorile unei insule se mută între ele, fiecare într-o zonă care a avut *altă* comoară. Pentru $k$ comori, asta înseamnă o permutare a celor $k$ zone fără niciun punct fix (nicio comoară nu rămâne pe loc). Numărul lor se notează $D(k)$ și se numește numărul de *deranjamente*. Insulele sunt independente, deci
$ "răspuns" = product_("insule") D(k_"insulă") $

Pe exemplul 2: insula de sus are 4 comori, cea de jos 3, iar $D(4) dot D(3) = 9 dot 2 = 18$.

#capcana(t: "Insulele cu o singură comoară.")[
  $D(1) = 0$: o singură comoară nu are unde să se mute. O asemenea insulă face tot produsul 0. Insulele fără comori au $D(0) = 1$ și nu schimbă nimic.
]

= Soluția de 54 de puncte: $D$ pe hârtie

Pentru cel mult 4 comori, valorile se numără de mână: $D(2) = 1$ (schimbă cele două), $D(3) = 2$ (cele două rotiri), $D(4) = 9$.

#cod(g, "s54")

= Soluția de 71 de puncte: backtracking

Pentru cel mult 8 comori, generăm toate permutările cu backtracking și le numărăm pe cele fără puncte fixe: cel mult $8! = 40 thin 320$ pentru fiecare insulă.

#cod(g, "s71")

= Soluția de 100 de puncte: recurența

#dece(t: "D(k) = (k − 1)(D(k − 1) + D(k − 2)).")[
  Comoara 1 ajunge pe o poziție $j != 1$: $k - 1$ alegeri. Apoi două cazuri:
  - comoara $j$ ajunge pe poziția 1. Cele două au făcut schimb, iar celelalte $k - 2$ formează un deranjament oarecare: $D(k - 2)$;
  - comoara $j$ *nu* ajunge pe poziția 1. Atunci comorile $2..k$ trebuie așezate pe pozițiile $1..k$ fără $j$, cu interdicțiile „$i$ nu pe $i$” și „$j$ nu pe 1”. Dacă redenumim poziția 1 drept „poziția lui $j$”, e exact un deranjament de $k - 1$ elemente: $D(k - 1)$.
]

Cu $D(0) = 1$, $D(1) = 0$, calculăm toate valorile până la numărul total de zone, modulo $10^9 + 7$, în $O(n m)$.

Verificare: $D(2) = 1 dot (0 + 1) = 1$, $D(3) = 2 dot (1 + 0) = 2$, $D(4) = 3 dot (2 + 1) = 9$.

#cod(g, "s100")

== Cât costă

$O(n m)$ pentru fill-uri și pentru tabelul $D$.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s41")
#curat(g, "s54")
#curat(g, "s71")
#curat(g, "s100")
