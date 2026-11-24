#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Când au $K$ intervale un punct comun

#obs[
  Intervalele $[s_1, d_1], dots, [s_K, d_K]$ au un punct comun $<=>$ $max(s_i) <= min(d_i)$. Punctul $max(s_i)$ e atunci în toate.
]

Pentru două intervale: se suprapun $<=>$ $max(s_1, s_2) <= min(d_1, d_2)$.

= Soluția de 25 de puncte: toate perechile

Pentru $K = 2$ și $N <= 1000$: încercăm toate perechile, $approx 5 dot 10^5$, și le numărăm pe cele cu culori diferite care se suprapun.

#cod(g, "s25")

= Soluția de 42 de puncte: prin stângaci

Pentru $K = 2$, fiecare echipă are exact un stângaci și un dreptaci. Cu cel mult 5 stângaci, pentru fiecare stângaci parcurgem toți copiii: $O(5 N)$.

#cod(g, "s42")

= Soluția de 75 de puncte: baleiere, cu triunghiul lui Pascal

== Ideea

Sortăm intervalele după capătul stâng. O echipă o numărăm o singură dată: la membrul ei care vine *ultimul* în această ordine (cel cu capătul stâng cel mai mare). Când ajungem la intervalul $i$:

- celelalte $K - 1$ trebuie să fie dintre cele de dinaintea lui (în ordinea sortată);
- și trebuie să se întindă până la $s_i$, adică $d_j >= s_i$. Atunci punctul $s_i$ e comun tuturor (după observația de mai sus).

Numim *active* intervalele de dinainte cu $d_j >= s_i$. Pe măsură ce $s_i$ crește, intervalele care s-au terminat înainte de $s_i$ nu mai revin niciodată. Le scoatem cu un *heap* (coadă de priorități) după capătul drept.

Câte echipe se termină la $i$? Alegem $K - 1$ dintre cele $c_0 + c_1$ active, dar fără cazurile în care toate au culoarea lui $i$:
$ C_(c_0 + c_1)^(K - 1) - C_(c_f)^(K - 1) $
unde $c_f$ e numărul de active cu aceeași culoare ca $i$.

Pentru $N <= 1000$, combinările vin din triunghiul lui Pascal.

== Pe exemplu

Sortat după start: $[0, 9]$ D, $[1, 8]$ S, $[2, 5]$ D, $[3, 7]$ S, $[6, 12]$ S. La $[1, 8]$ (stângaci) e activ $[0, 9]$ (dreptaci): $C_1^1 - C_0^1 = 1$. La $[2, 5]$ (D): active D, S, deci $C_2^1 - C_1^1 = 1$. La $[3, 7]$ (S): active D, S, D: $3 - 1 = 2$. La $[6, 12]$ (S): $[2, 5]$ s-a terminat, iar active sunt $[0, 9]$, $[1, 8]$, $[3, 7]$: $3 - 2 = 1$. Total $1 + 1 + 2 + 1 = 5$.

== Codul, linie cu linie

#cod(g, "s75")

= Soluția de 100 de puncte: combinări cu factoriale

Aceeași baleiere. Pentru $N$ până la $10^5$, combinările se calculează din factoriale: $C_n^k = n! / (k! (n - k)!)$, cu împărțirea făcută prin inversul modular ($10^9 + 9$ e prim, deci $a^(-1) = a^(10^9 + 7)$).

#cod(g, "s100")

== Cât costă

$O(N log N)$: sortarea și heap-ul.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s25")
#curat(g, "s42")
#curat(g, "s75")
#curat(g, "s100")
