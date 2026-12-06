#import "tpl.typ": *

= Bonus (P5, P6): idei care pot apărea

#problema[Practic: cel mai mic APD][
  Câte stări îți trebuie pentru ${w | |w|_a = |w|_b}$? Dar pentru ${a}$?
][
  O stare (cap. 5). Pentru ${a}$: două; cu o stare ea ar fi inițială și finală, deci ar accepta și $e$.
]

#problema[Teoretic: oglinditul][
  Arătați că LIC sunt închise la oglindire.
][
  Din $G = (V, Sigma, R, S)$ construim $G^R$ cu regulile $A -> x^R$. Prin inducție pe numărul de pași: $A =>^* w$ în $G$ $<=>$ $A =>^* w^R$ în $G^R$ (arborele se oglindește).
]

#problema[Teoretic: $2 n - 1$][
  Demonstrați că în FNC orice derivare a unui cuvânt de lungime $n$ are $2 n - 1$ pași.
][
  Arborele are $n$ frunze, fiecare sub un nod $A -> a$ ($n$ pași), iar nodurile $A -> B C$ formează un arbore binar strict cu $n$ frunze, deci $n - 1$ noduri interne. Total $2 n - 1$.
]

#problema[Teoretic: stivă mărginită][
  Un APD a cărui stivă nu depășește niciodată $k$ simboluri acceptă un limbaj regulat. De ce?
][
  Conținuturile posibile ale stivei sunt finit multe; perechile (stare, stivă) devin stările unui AFN.
]

#problema[Practic: o gramatică pentru expresii][
  Gramatică neambiguă pentru expresii cu $+$, $*$, paranteze și $a$, cu $*$ mai prioritar.
][
  $E -> E + T | T$, $T -> T * F | F$, $F -> a | ( E )$ (cap. 2).
]
