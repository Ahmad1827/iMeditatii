#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Câte teleportări: o formulă

Áles vizitează camerele în ordinea numerelor: toate camerele cu 1, apoi toate cu 2 și așa mai departe. Între camerele cu același număr se mută gratis, prin tunel. Problema apare doar la trecerea de la $x$ la $x + 1$.

#obs[
  Trecerea de la $x$ la $x + 1$ se face fără teleportor $<=>$ există o cameră cu $x$ *vecină* cu o cameră cu $x + 1$. Áles vizitează toate camerele cu $x$ (prin tuneluri), terminând cu cea de lângă un $x + 1$, apoi trece pe ușă. Altfel, teleportarea e obligatorie.
]

Sunt $K - 1$ treceri. Fie $P$ numărul de valori $x$ (între 1 și $K - 1$) care au o pereche de camere vecine $(x, x + 1)$. Atunci
$ "teleportări" = K - 1 - P $

Pe exemplu, configurația inițială `2 1 1 / 1 2 1 / 3 1 3`: perechi vecine $(1, 2)$ există (de exemplu $(1, 1) = 2$ lângă $(1, 2) = 1$). Perechi $(2, 3)$ nu există: cele două camere cu 2, $(1, 1)$ și $(2, 2)$, nu sunt vecine cu niciun 3. Deci $P = 1$ și răspunsul este $3 - 1 - 1 = 1$. După prima transformare, $(3, 2) = 3$ e vecin cu $(2, 2) = 2$, deci $P = 2$ și răspunsul devine 0.

= Soluția de 29 de puncte: pentru fiecare $x$, toată matricea

Pentru fiecare configurație și fiecare $x$ de la 1 la $K - 1$, căutăm în toată matricea o cameră cu $x$ care are un vecin cu $x + 1$. Costul este $O(Q dot K dot N^2)$: pentru $N, K, Q <= 50$, aproximativ $50 dot 50 dot 2500 = 6 dot 10^6$.

#cod(g, "s29")

= Soluția de 52 de puncte: o trecere prin matrice

În loc să căutăm separat fiecare $x$, parcurgem matricea *o dată* și, pentru fiecare cameră cu valoarea $x$ care are un vecin $x + 1$, bifăm $x$. $P$ este numărul de valori bifate. Costul este $O(N^2)$ pe configurație, deci $O(Q N^2)$ în total: pentru $N, Q <= 100$, $10^6$ pași.

#cod(g, "s52")

#limita[
  Pentru $N = 1000$ și $Q = 250 thin 000$ ar fi $2","5 dot 10^11$ pași.
]

= Subtaskul 3, pe scurt

Când $K = N^2 - 1$, fiecare valoare apare o dată, în afară de una singură, $b$, care apare de două ori. O transformare poate schimba doar una din camerele cu $b$, pentru că altfel o valoare ar dispărea. Descrierea oficială calculează $P$ fără cele două camere cu $b$ și adaugă separat contribuția lor. Ideea de mai jos e la fel de rapidă și merge pentru orice $K$, deci nu o mai scriem separat.

= Soluția de 100 de puncte: perechile, numărate și actualizate

== Ideea

Ținem pentru fiecare $x$ numărul de perechi de camere vecine cu valorile $x$ și $x + 1$:
$ F_x = \#{"perechi vecine" (x, x + 1)}, quad P = \#{x : F_x > 0} $

O transformare a camerei $(i, j)$ schimbă doar perechile în care intră această cameră: cel mult 4, cu vecinii ei.

+ pentru fiecare vecin, *scoatem* perechea (valoare veche, vecin). Dacă un $F_x$ scade la 0, $P$ scade;
+ schimbăm valoarea;
+ pentru fiecare vecin, *adăugăm* perechea (valoare nouă, vecin). Dacă un $F_x$ crește de la 0, $P$ crește.

La început numărăm fiecare pereche o singură dată, uitându-ne doar la vecinul din dreapta și la cel de jos.

#capcana(t: "Capcană: ordinea în pereche.")[
  Perechea poate fi $(x, x + 1)$ sau $(x + 1, x)$, după care cameră e „a noastră”. Funcția `pereche` le tratează pe amândouă: contează valoarea mai mică dintre cele două, dacă sunt consecutive.
]

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N^2)$ pentru numărarea inițială, apoi $O(1)$ (8 perechi) pe transformare: $O(N^2 + Q)$.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s29")
#curat(g, "s52")
#curat(g, "s100")
