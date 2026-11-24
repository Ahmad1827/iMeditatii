#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Structura traseului

Notăm cu $d = i + j$ diagonala secundară a biroului $(i, j)$.

- mutările la dreapta și în jos cresc $d$ cu 1;
- mutările oblice $(i + 1, j - 1)$ și $(i - 1, j + 1)$ păstrează $d$.

#obs(t: "Pe fiecare diagonală, o bucată continuă.")[
  $d$ nu scade niciodată, deci Boris trece prin diagonalele $2, 3, dots, 2N$, în ordine, fiecare *o singură dată*. Pe o diagonală poate merge oblic, dar nu se poate întoarce (ar intra într-un birou din care a ieșit). Deci pe fiecare diagonală parcurge o bucată continuă, într-un singur sens: intră într-un birou, merge oblic câțiva pași și iese spre diagonala următoare (la dreapta sau în jos).
]

Traseul e determinat de câte o bucată continuă pe fiecare diagonală, iar bucățile trebuie să se lege: din ultimul birou al unei bucăți se trece la dreapta sau în jos în primul birou al bucății următoare.

= Soluțiile pentru cazuri speciale (12 și 39 de puncte)

- *Toate pozitive* (subtaskul 1): luăm tot. Se poate: fiecare diagonală se parcurge cap-coadă, șerpuind.
- *Toate egale și negative* (subtaskul 2): cel puțin un birou pe fiecare din cele $2N - 1$ diagonale, deci $(2N - 1) dot B$.
- *Egale pe fiecare diagonală* (subtaskul 3): diagonalele pozitive se iau întregi, celelalte cu un singur birou.

#cod(g, "s12")
#cod(g, "s39")

#sfat(t: "Subtaskurile 4 și 5.")[
  Descrierea oficială dă formule și pentru chenar negativ/interior pozitiv și pentru chenar pozitiv/interior negativ. Ele cer o analiză atentă a colțurilor și a diagonalelor scurte. Programarea dinamică de mai jos le rezolvă fără nicio analiză, deci nu le mai scriem separat.
]

= Soluția de 81 de puncte: programare dinamică, $O(N^3)$

== Ideea

$"ies"[i][j]$ = cel mai mare câștig cu care Boris poate *pleca* din $(i, j)$ spre diagonala următoare, după ce bucata lui de pe diagonala $i + j$ s-a terminat chiar aici.

Pe diagonala $d$:

+ *intrarea*: în $(i, j)$ se intră din $(i - 1, j)$ (în jos) sau din $(i, j - 1)$ (la dreapta), deci $"intra"[i] = B_(i,j) + max("ies"[i - 1][j], "ies"[i][j - 1])$;
+ *bucata*: pentru fiecare birou de intrare $e$, mergem oblic în ambele sensuri și adunăm. Fiecare birou $k$ atins poate fi biroul de ieșire, cu câștigul $"intra"[e] + B$(birourile după $e$, până la $k$).

Răspunsul este $"ies"[N][N]$.

#cod(g, "s81")

#limita[
  O diagonală de lungime $L$ costă $O(L^2)$, deci totul e $O(N^3) = 10^9$ pentru $N = 1000$.
]

= Soluția de 100 de puncte: două parcurgeri pe diagonală

Cel mai bun câștig de ieșire din biroul $k$, dacă bucata *urcă* pe diagonală până la $k$, este
$ "sus"[k] = max("intra"[k], "sus"[k + 1] + B_k) $
Ori bucata a început chiar în $k$, ori a venit de dedesubt, din $k + 1$, și se adaugă $B_k$. Aceasta e o singură parcurgere a diagonalei. La fel, $"jos"[k]$ cu o parcurgere în sens invers. Apoi $"ies"[k] = max("sus"[k], "jos"[k])$.

Este aceeași idee ca la „subsecvența de sumă maximă” (Kadane): ori începi aici, ori continui ce era.

Am comparat soluția cu o căutare completă a tuturor traseelor pe 400 de matrice mici. A dat de fiecare dată același câștig.

#cod(g, "s100")

== Cât costă

$O(N^2)$ timp. Memoria e $O(N^2)$ pentru `B` și `ies`: $2 dot 10^6$ valori `long long`, adică 16 MB din 64.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s12")
#curat(g, "s39")
#curat(g, "s81")
#curat(g, "s100")
