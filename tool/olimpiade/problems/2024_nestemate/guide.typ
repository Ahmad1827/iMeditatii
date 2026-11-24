#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Un graf

Fiecare nestemată e un nod. Două noduri sunt legate dacă nestematele au o valoare comună (oricare din cele trei cu oricare din cele trei): atunci se poate trece dintr-una în cealaltă, în ambele sensuri. Numărul minim de transformări este *distanța* de la $A$ la $B$ în acest graf, adică numărul minim de muchii. Dacă $B$ nu se poate atinge, răspunsul este $-1$.

Pe primul test din exemplu: $(2, 1, 1)$ și $(5, 3, 6)$ nu au nimic comun, dar ambele au ceva comun cu $(3, 2, 7)$. Distanța e 2.

= Soluția de 11 puncte: o singură transformare

Subtaskul 1 garantează că, dacă se poate, se poate dintr-un pas. Răspunsul e 1 dacă $A$ și $B$ au o valoare comună, altfel $-1$.

#cod(g, "s11")

= Soluția de 40 de puncte: cel mult trei transformări

Pentru $N <= 10$ încercăm toate drumurile scurte: direct, prin o nestemată, prin două. Cel mai scurt găsit e răspunsul (subtaskurile 2 și 3 garantează că nu trebuie mai mult).

#cod(g, "s40")

= Soluția de 60 de puncte: parcurgere în lățime

Distanța minimă într-un graf fără costuri se află cu *parcurgerea în lățime* (BFS): o coadă care pornește din $A$. Nodurile ies din coadă în ordinea distanței, iar fiecare vecin nevizitat primește distanța nodului curent plus 1. Vecinii îi găsim verificând toate nestematele: $O(N^2)$, adică $10^6$ pentru $N = 1000$.

#cod(g, "s60")

#limita[
  Pentru $N = 10^5$, $N^2 = 10^10$ verificări.
]

= Soluția de 73 de puncte: muchiile din valori

Ținem pentru fiecare valoare lista nestematelor care o conțin. Două nestemate sunt vecine $<=>$ apar în aceeași listă, așa că muchiile se construiesc din liste: toate perechile din fiecare listă. Când o valoare apare la cel mult 3 nestemate (subtaskul 6), sunt cel mult 3 perechi pe valoare, deci puține muchii.

#cod(g, "s73")

#limita[
  O valoare comună pentru $10^5$ nestemate ar da $5 dot 10^9$ perechi: graful nu mai încape în memorie.
]

= Soluția de 100 de puncte: BFS prin valori

== Ideea

Când BFS-ul ajunge prima dată la o nestemată care conține valoarea $v$, *toate* nestematele cu $v$ devin vecine ei. Le dăm distanța și le punem în coadă dintr-o dată. Orice altă nestemată cu $v$, scoasă mai târziu din coadă, ar găsi aceeași listă deja vizitată în întregime. Deci lista fiecărei valori se parcurge *o singură dată*, iar valoarea se marchează ca folosită.

#dece[
  BFS-ul pe graful complet ar da exact aceleași distanțe. Nodurile dintr-o listă primesc toate distanța primului nod din care s-a ajuns la listă, plus 1. Acela e scos primul din coadă dintre cele care conțin $v$, deci are distanța cea mai mică.
]

Fiecare nestemată intră o dată în coadă, iar fiecare listă e parcursă o dată, deci costul e $O(N + V)$, unde $V$ e cea mai mare valoare.

#capcana(t: "Capcană: mai multe teste.")[
  Listele și marcajele sunt globale (500 000 de valori). Între teste trebuie golite, dar doar valorile folosite de testul curent. Dacă le-am goli pe toate cele 500 000, ar fi tot în regulă (sunt doar 5 teste), dar ar fi o pierdere inutilă.
]

== Codul, linie cu linie

#cod(g, "s100")

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s11")
#curat(g, "s40")
#curat(g, "s60")
#curat(g, "s73")
#curat(g, "s100")
