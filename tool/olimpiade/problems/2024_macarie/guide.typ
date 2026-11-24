#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Cum arată șirul $D$

$D$ conține fiecare număr $d$ de atâtea ori câte elemente din $A$ se divid cu $d$. Notăm acest număr cu $"cnt"[d]$:
$ "cnt"[d] = \#{i : d "divide" A_i} $
Pe exemplul 1 ($A = 32, 42, 49, 21$): $"cnt"[1] = 4$, $"cnt"[2] = 2$ (32 și 42), $"cnt"[3] = 2$ (42 și 21), $"cnt"[7] = 3$ (42, 49, 21) și așa mai departe. Deci $D = 1, 1, 1, 1, 2, 2, 3, 3, 4, dots$

Șirul poate fi uriaș: un număr până la $10^6$ are până la 240 de divizori, deci $|D|$ ajunge la $2","4 dot 10^8$. Soluția completă nu îl construiește deloc.

= Soluția de 23 de puncte: construim $D$

Pentru fiecare $x$ de la 1 la valoarea maximă, în ordine, adăugăm $x$ o dată pentru fiecare element pe care îl divide. $D$ iese direct sortat. Costul este $O(V N) = 10^6$ pentru valori până la 1000.

#cod(g, "s23")

= Soluția de 41 de puncte: numere prime

Un număr prim $p$ are doar divizorii 1 și $p$. Dacă toate elementele sunt prime, $D$ are întâi $N$ de 1, apoi elementele lui $A$ sortate. Le sortăm cu un vector de frecvență, în $O(V)$, nu prin comparații.

Ca să știm că suntem în acest caz, verificăm primalitatea cu ciurul lui Eratostene.

#cod(g, "s41")

= Soluția de 64 de puncte: divizori până la radical

Pentru $N <= 10 thin 000$, găsim divizorii fiecărui element în $O(sqrt(a))$: dacă $d$ divide $a$, atunci divide și $a / d$, iar unul din ei e cel mult $sqrt(a)$. Îi numărăm în `cnt`, apoi scriem $D$, dar doar până la poziția $2 dot 10^6$: mai departe nu se întreabă.

#cod(g, "s64")

#limita[
  Pentru $N = 10^6$: $10^6 dot 1000 = 10^9$ împărțiri.
]

= Soluția de 79 de puncte: număr multiplii, nu divizorii

Schimbăm punctul de vedere. În loc să căutăm divizorii fiecărui element, pentru fiecare $d$ adunăm câte elemente sunt multipli ai lui:
$ "cnt"[d] = f[d] + f[2d] + f[3d] + dots $
unde $f[v]$ e frecvența valorii $v$ în $A$. Pentru toți $d$ de la 1 la $V$, numărul de pași este
$ V / 1 + V / 2 + V / 3 + dots + V / V approx V ln V approx 1","4 dot 10^7 $
exact ca la ciurul lui Eratostene. Costul nu mai depinde de $N$.

#cod(g, "s79")

= Soluția de 100 de puncte: sume parțiale și căutare binară

Nu mai scriem $D$. Facem sume parțiale pe `cnt`: $"cnt"[d]$ devine numărul de termeni din $D$ care sunt $<= d$, adică *ultima poziție* a lui $d$ în $D$. Termenul de pe poziția $p$ este cel mai mic $d$ cu $"cnt"[d] >= p$. Șirul sumelor e crescător, deci îl găsim prin căutare binară, în $approx 20$ de pași.

Pe exemplul 1: sumele încep cu $4, 6, 8, 9$ (pentru $d = 1, 2, 3, 4$). Pentru $p = 7$: $"cnt"[2] = 6 < 7 <= 8 = "cnt"[3]$, deci răspunsul este 3.

#cod(g, "s100")

#capcana(t: "Capcană: tipul sumelor.")[
  $|D|$ poate depăși $2^31$, deci sumele parțiale și pozițiile se țin în `long long`.
]

== Cât costă

$O(V log V + Q log V)$ timp, $O(V)$ memorie.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s23")
#curat(g, "s41")
#curat(g, "s64")
#curat(g, "s79")
#curat(g, "s100")
