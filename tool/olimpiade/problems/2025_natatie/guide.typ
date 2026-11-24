#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Răspunsul e un număr real, acceptat cu o eroare de cel mult $10^(-3)$. În aplicație, ieșirea ta e comparată numeric, nu ca text: `2.8`, `2.800` și `2.8004` sunt toate corecte pentru 2,8.

= Ce trebuie ales

Alegem $M$ rațe și le punem pe culoare astfel încât rezistențele să crească (nu strict) de la culoarul 1 la $M$. Rața de pe culoarul $j$, cu viteza $v$, termină în $2 d_j / v$ (dus și întors). Timpul cursei e maximul acestor valori și vrem să fie cât mai mic.

#obs(t: "Așezarea, când știm rațele.")[
  Dacă știm care $M$ rațe participă, ordinea e aproape impusă: crescător după rezistență. Rațele cu aceeași rezistență pot fi în orice ordine între ele, iar cel mai bine e crescător după viteză: rațele rapide pe culoarele lungi. (Dacă o rață lentă ar fi pe un culoar mai lung decât una rapidă, schimbându-le între ele niciuna nu ar termina mai târziu decât termina rața lentă.)
]

= Soluția de 17 puncte: viteze egale

Cu viteze egale, rața de pe culoarul $M$ (cel mai lung) termină ultima, oricum am alege. Răspunsul este $2 d_M / v$. Alegem orice $M$ rațe, așezate după rezistență.

#cod(g, "s17")

= Soluția de 33 de puncte: rezistențe egale

Cu rezistențe egale, regula de așezare nu mai impune nimic. Luăm cele mai rapide $M$ rațe și, după observația de mai sus, le punem crescător după viteză pe culoarele $1..M$.

#cod(g, "s33")

= Soluția de 48 de puncte: $N - M = 1$

O singură rață stă pe margine. Încercăm fiecare din cele $N$ variante. Pentru fiecare, rațele rămase se așază ca în observație: sortăm o dată toate rațele după (rezistență, viteză), iar ordinea rămâne bună și după ce scoatem una. Costul este $O(N M)$, adică $9 dot 10^6$.

#cod(g, "s48")

= Soluția de 66 de puncte: timpii candidați

== Ideea

Răspunsul este timpul unei anumite rațe pe un anumit culoar, deci una din valorile $2 d_j / v_i$. Pentru $N <= 100$ sunt cel mult $10^4$ candidați. Pentru fiecare verificăm: *se poate termina cursa în cel mult $T$?*

#idee(t: "Verificarea lacomă (greedy) pentru un T fixat.")[
  Luăm rațele în ordinea (rezistență, viteză) și le punem pe rând pe *primul culoar liber*, dacă rața se întoarce de acolo în cel mult $T$. Dacă nu se întoarce la timp, o sărim. Se poate $<=>$ am umplut toate cele $M$ culoare.
]

#dece[
  Culoarele se umplu în ordine: culoarul $j$ are nevoie de o rață cu rezistența cel puțin cât cea de pe culoarul $j - 1$. Dacă rața curentă (cea mai puțin rezistentă dintre cele rămase) poate lua primul culoar liber, n-avem de ce s-o păstrăm: orice rață de după ea e cel puțin la fel de rezistentă, deci rămâne folosibilă pentru culoarele următoare. Dacă nu se întoarce la timp de pe primul culoar liber, nu se întoarce nici de pe culoarele de după (care sunt mai lungi), deci nu o vom folosi niciodată.
]

Am verificat această regulă comparând-o cu încercarea tuturor alegerilor și așezărilor posibile, pe 1500 de cazuri mici. A dat de fiecare dată același răspuns.

== Codul, linie cu linie

#cod(g, "s66")

== Cât costă

$O(N M dot N)$: $10^4$ candidați, fiecare verificat în $O(N)$.

= Soluția de 90 de puncte: căutare binară pe numere întregi

Dacă se poate termina în $T$, se poate și în orice timp mai mare (aceeași alegere de rațe). Deci timpii buni formează un interval $[T^*, infinity)$, iar $T^*$ se găsește prin *căutare binară*. Când răspunsul e garantat natural (subtaskurile 5 și 6), căutăm pe numere întregi, între 1 și $2 dot 10^9$: $approx 31$ de verificări, fiecare $O(N)$.

#cod(g, "s90")

#limita[
  Fără garanția că răspunsul e natural, căutarea pe întregi găsește doar $ceil(T^*)$. De exemplu, la exemplul 1 ar afișa 3 în loc de 2,8.
]

= Soluția de 100 de puncte: căutare binară pe numere reale

== Ideea

Aceeași căutare, dar pe numere reale. Ținem un capăt `st` unde nu se poate și unul `dr` unde se poate, iar la fiecare pas înjumătățim intervalul. După 100 de pași, intervalul are lungimea $2 dot 10^9 / 2^100$, adică practic 0. Afișăm `dr` cu 6 zecimale.

#capcana(t: "Capcană: împărțirea.")[
  În verificare, condiția $2 d / v <= T$ e scrisă ca $2 d <= T dot v$. Așa evităm o împărțire la fiecare pas și scăpăm de o sursă de erori de rotunjire.
]

== Pe exemplul 1

Rațele, sortate după (rezistență, viteză): rața 3 $(v = 3, r = 2)$, rața 2 $(5, 2)$, rața 1 $(4, 5)$. Culoarele au $d = 3, 7$. Verificăm $T = 2","8$:

- rața 3 pe culoarul 1: $2 dot 3 = 6 <= 2","8 dot 3 = 8","4$, merge;
- rața 2 pe culoarul 2: $14 <= 2","8 dot 5 = 14$, merge.

Toate culoarele sunt pline, deci se poate. Pentru $T = 2","79$, rața 2 nu mai ajunge la timp ($14 > 13","95$), iar rața 1 nici atât ($14 > 11","16$). Răspunsul este 2,8.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N log N)$ pentru sortare și $O(100 dot N)$ pentru căutare.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s17")
#curat(g, "s33")
#curat(g, "s48")
#curat(g, "s66")
#curat(g, "s90")
#curat(g, "s100")
