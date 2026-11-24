#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Ce veghează o santinelă

O santinelă pe vârful $i$ veghează un interval $[s t_i, d r_i]$ în jurul lui: la stânga merge cel mult $K$ vârfuri și se oprește înaintea primului vârf strict mai înalt decât $h_i$; la dreapta, la fel. Pe exemplul 1 ($K = 2$, înălțimi $6, 10, 5, 7, 8, dots$), santinela de pe vârful 2 (înălțimea 10) veghează vârfurile $1..4$.

#obs(t: "Unde pui prima santinelă.")[
  Vârful 1 trebuie vegheat de o santinelă la distanță cel mult $K$, adică printre vârfurile $1..K + 1$. Ca să-l vegheze, ea trebuie să fie cel puțin la fel de înaltă ca toate vârfurile până la ea. Dintre candidați, *cel mai din dreapta maxim* al ferestrei $1..K + 1$ e cel mai bun: veghează tot până la el și ajunge cel mai departe spre dreapta. Orice santinelă la dreapta lui ar fi mai joasă și n-ar vedea peste el.
]

= Soluția de 14 puncte: cerința 1

Exact observația de mai sus: găsim cel mai din dreapta maxim printre primele $K + 1$ vârfuri, apoi mergem spre dreapta cât se poate. Răspunsul este ultimul vârf vegheat.

#cod(g, "s14")

= Soluțiile de 28, 44 și 57 de puncte: formule pentru cazuri speciale

- *Subtaskul 2* ($K = N / 2$): o santinelă pe poziția $N / 2$ sau $N / 2 + 1$ ajunge la ambele capete. Dacă acolo e cel mai înalt vârf, ajunge una. Altfel, două: una pentru fiecare jumătate.
- *Subtaskul 3* (strict crescător): o santinelă nu vede nimic spre dreapta (totul e mai înalt), dar vede $K$ vârfuri spre stânga. Fiecare acoperă $K + 1$ vârfuri: $ceil(N / (K + 1)) = (N + K) / (K + 1)$.
- *Subtaskul 4* (urcare până la $p$, apoi coborâre): partea $1..p$ se acoperă ca la subtaskul 3, cu ultima santinelă chiar pe $p$. Aceasta mai veghează $K$ vârfuri din coborâre. Celelalte $N - p - K$ vârfuri, descrescătoare, cer încă $ceil((N - p - K) / (K + 1))$ santinele.

#sfat(t: "Despre formula din descrierea oficială.")[
  Descrierea oficială scrie formula pentru subtaskul 4 în două variante care diferă cu 1. Pe un caz mic, $1, 3, 2$ cu $K = 0$ (trebuie 3 santinele), varianta finală, cu „$- 1$”, dă 2. Formula de aici a fost verificată pe testele subtaskului 4, comparând-o cu soluția completă.
]

#cod(g, "s28")
#cod(g, "s44")
#cod(g, "s57")

= Soluția de 71 de puncte: programare dinamică

Fără nicio observație, putem calcula $v_j$ = numărul minim de santinele care veghează vârfurile $1..j$. Vârful $j$ e vegheat de o santinelă $i$ cu $s t_i <= j <= d r_i$, iar înaintea lui $s t_i$ totul trebuie vegheat de celelalte:
$ v_j = min_(i : s t_i <= j <= d r_i) (v_(s t_i - 1) + 1) $
Calculăm $v_j$ în ordinea lui $j$: valoarea $v_(s t_i - 1)$, cu $s t_i - 1 < j$, e deja finală. Costul este $O(N K)$.

#cod(g, "s71")

= Soluția de 100 de puncte: greedy

Aplicăm observația iar și iar. Primul vârf nevegheat, $j$, trebuie acoperit de o santinelă din fereastra $[j, j + K]$. Punem santinela pe cel mai din dreapta maxim al ferestrei, vedem până unde veghează și reluăm de la primul vârf nevegheat. Cerința 1 e chiar primul pas al acestui algoritm.

#dece(t: "De ce e liniar.")[
  Santinela pusă pe maximul ferestrei $[j, j + K]$ veghează spre dreapta cel puțin până la $j + K$: niciun vârf din fereastră nu e mai înalt, iar ea vede $K$ vârfuri. Deci următoarea fereastră începe după $j + K$, ferestrele nu se suprapun și fiecare vârf e privit de un număr constant de ori.
]

Greedy-ul a fost comparat cu programarea dinamică (care e exactă) pe 1500 de cazuri mici. A dat de fiecare dată același număr.

#cod(g, "s100")

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s14")
#curat(g, "s28")
#curat(g, "s44")
#curat(g, "s57")
#curat(g, "s71")
#curat(g, "s100")
