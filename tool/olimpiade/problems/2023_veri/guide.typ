#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

La cerința 2 se acceptă orice triplet corect de valoare minimă. În aplicație, drumurile tale sunt verificate: muchii existente, primul nod repetat chiar la capătul drumului comun și valoarea minimă.

= Forma soluției

Drumul comun pornește din $S$ și se oprește la *primul* nod repetat, $Z$. Deci arată așa: un drum fără repetări $S -> dots -> Z$, apoi un ciclu care se întoarce în $Z$. Apoi fiecare văr merge din $Z$ la destinația lui, iar cel mai bine e pe drumul cel mai scurt.

#obs(t: "Valoarea pentru un nod Z = i fixat.")[
  $ d(S, i) + "ciclu"(i) + max(d(i, A), d(i, B)) $
  unde $"ciclu"(i)$ e lungimea celui mai scurt ciclu prin $i$. Răspunsul de la cerința 1 e minimul după toate nodurile $i$.
]

Am verificat formula comparând-o cu o căutare a tuturor plimbărilor posibile, pe aproape 1500 de grafuri mici aleatoare. A dat de fiecare dată același minim.

= Soluția de 30 de puncte: un singur ciclu

Graful e $1 -> 2 -> dots -> n -> 1$. Plimbarea din $S$ repetă primul nod abia după ce trece pe la toate, deci $Z = S$ și $t = n$. Apoi fiecare merge înainte pe ciclu: $(A - S) mod n$, respectiv $(B - S) mod n$ pași.

#cod(g, "s30")

= Soluția de 100 de puncte: BFS din fiecare nod

== Distanțele

- $d(S, i)$: un BFS din $S$.
- $d(i, A)$, $d(i, B)$: câte un BFS din $A$ și din $B$ *pe graful transpus* (cu muchiile întoarse). O distanță spre $A$ în graful original e o distanță de la $A$ în cel transpus.
- $"ciclu"(i)$: un BFS din $i$. Cel mai scurt ciclu prin $i$ se închide cu o muchie $u -> i$, deci are lungimea $min(d_i (u) + 1)$ după muchiile care intră în $i$.

Cu un BFS din fiecare nod, costul e $O(n (n + m))$: pentru $n = 500$ și $m$ până la $250 thin 000$, sau pentru $n = 5000$ și $m <= 4n$, cam $10^8$ pași.

Descrierea oficială folosește Roy-Floyd pentru $n <= 500$ ($O(n^3)$) și BFS-urile pentru restul. BFS-urile merg peste tot.

== Refacerea drumurilor: o capcană

#capcana(t: "Drumul și ciclul se pot atinge.")[
  Pentru nodul $i$ ales, drumul cel mai scurt $S -> i$ și ciclul cel mai scurt prin $i$ se pot întâlni într-un nod $x$ de *dinaintea* lui $i$. Atunci plimbarea repetă întâi nodul $x$, deci verii ciclează în $x$, nu în $i$, iar tripletul scris cu $Z = i$ ar fi greșit. Testând cu un verificator, prima variantă a acestei surse a greșit așa pe 178 din 1658 de grafuri mici.

  Soluția: încercăm nodurile $i$ care dau valoarea optimă, construim plimbarea, o tăiem la primul nod repetat $x$ și o păstrăm dacă valoarea pentru $Z = x$ e tot optimă. După această corectură, toate cele 1658 de triplete au fost corecte.
]

Drumurile spre $A$ și $B$ se refac din părinții BFS-urilor pe graful transpus: părintele lui $x$ e chiar următorul nod spre $A$.

== Codul, linie cu linie

#cod(g, "s100")

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s30")
#curat(g, "s100")
