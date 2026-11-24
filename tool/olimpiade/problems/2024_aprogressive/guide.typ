#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Toate cele trei cerințe folosesc două unelte: sumele pe linii și testul „se poate rearanja în progresie aritmetică”. Subtaskurile 3 și 4 diferă doar prin mărime. Aceeași soluție, cu sume parțiale, le rezolvă pe amândouă, așa că nu are rost o sursă separată.

= Testul de progresie

#obs[
  Un șir se poate rearanja într-o progresie aritmetică $<=>$ sortat crescător, are toate diferențele dintre vecini egale. Rația este diferența dintre primele două valori sortate, iar aici trebuie să fie nenulă.
]

De exemplu, linia $3, 1, 4, 2$ sortată e $1, 2, 3, 4$: diferențe $1, 1, 1$, deci da, cu rația 1. Linia $6, 3, 7, 4$ sortată e $3, 4, 6, 7$: diferențe $1, 2, 1$, deci nu.

Costul este $O(k log k)$ pentru $k$ valori. Descrierea oficială dă și o variantă în $O(k)$: după ce scazi minimul și împarți la rație, valorile trebuie să fie exact $0, 1, dots, k - 1$, ceea ce se verifică cu un vector de apariții. Cu $k <= 1024$, sortarea e destul de rapidă.

= Soluția de 20 de puncte: cerința 1

Calculăm suma fiecărei linii (ca ultimă sumă parțială a liniei), aflăm maximul și afișăm, crescător, liniile care îl ating. Sumele ajung la $1024 dot 10^9$, deci `long long`.

#cod(g, "s20")

= Soluția de 45 de puncte: cerința 2

Pentru fiecare linie aplicăm testul de progresie. Dacă nicio linie nu merge, afișăm 0.

#cod(g, "s45")

= Soluția de 100 de puncte: compresia, recursiv

== Ideea

Definiția din enunț este deja un algoritm recursiv (*divide et impera*). Funcția `comprima(x1, y1, x2, y2)`:

+ dacă submatricea e o singură linie sau coloană, scrie $(x_1, y_1, x_2, y_2, 0)$;
+ altfel calculează sumele pe linii. Dacă sunt progresie de rație nenulă, scrie $(x_1, y_1, x_2, y_2, r)$;
+ altfel scrie `(`, se apelează pe A, B, C, D în această ordine, apoi scrie `)`.

Sumele pe linii vin din *sume parțiale pe fiecare linie*: suma liniei $i$ între coloanele $y_1$ și $y_2$ este $P_(i, y_2) - P_(i, y_1 - 1)$, în $O(1)$.

== Pe exemplul 3

Sumele pe linii ale întregii matrice sunt $9, 19, 14, 8, 10$, sortate $8, 9, 10, 14, 19$: nu e progresie, deci tăiem în patru. A $= (1","1)-(3","3)$ are sumele $4, 10, 7$, adică $4, 7, 10$ cu rația 3. C $= (4","1)-(5","3)$ are sumele $5, 5$, cu rația 0, deci se taie mai departe în patru bucăți, toate linii sau coloane.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

Pe fiecare nivel al recursivității, submatricele acoperă matricea o singură dată, iar fiecare linie a fiecărei submatrice costă $O(1)$ plus sortarea. Sunt $log_2 1024 = 10$ niveluri, deci $O(n log n dot log)$ pe nivel, foarte puțin. Cel mai mult contează scrierea răspunsului, care poate avea milioane de caractere dacă se ajunge până la celule izolate.

#capcana(t: "Capcană: ordinea și formatul.")[
  Ordinea este A, B, C, D (stânga-sus, dreapta-sus, stânga-jos, dreapta-jos), iar răspunsul nu are spații. O greșeală aici face greșite toate testele cerinței 3, chiar dacă recursivitatea e corectă.
]

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s20")
#curat(g, "s45")
#curat(g, "s100")
