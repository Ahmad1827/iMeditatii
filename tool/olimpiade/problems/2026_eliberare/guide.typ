#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Orice ordine corectă e acceptată. În aplicație, programul tău e verificat mașină cu mașină: fiecare mașină trebuie să aibă drum liber în momentul în care o scrii.

= Cine pe cine blochează

O mașină orientată spre est poate pleca doar după ce au plecat toate mașinile de pe linia ei, din dreapta ei. La fel pentru celelalte direcții. Dacă desenăm o săgeată de la fiecare mașină spre mașinile care o blochează, obținem un *graf orientat*. O ordine corectă de eliberare este o ordine în care fiecare mașină apare după toate cele spre care arată (o *sortare topologică*). Enunțul garantează că există soluție, deci graful nu are cicluri.

#obs(t: "O singură săgeată ajunge.")[
  Dintre mașinile care o blochează pe $x$, contează doar *prima* din fața ei. Ea, la rândul ei, nu poate pleca înaintea celor din fața ei (sunt în aceeași direcție, pe aceeași linie, deci și în fața ei). Așadar „$x$ e liberă” $<=>$ „prima mașină din fața lui $x$ a plecat”, iar prima mașină din față se schimbă pe măsură ce pleacă mașinile.
]

= Soluția de 40 de puncte: o singură direcție

Dacă toate mașinile merg spre nord, linia de sus nu are nimic în față. După ce pleacă ea, linia a doua devine liberă și tot așa. Pentru sud inversăm ordinea liniilor, pentru est mergem pe coloane de la dreapta, iar pentru vest pe coloane de la stânga.

#cod(g, "s40")

= Soluția de 70 de puncte: două direcții

== Direcții perpendiculare

Să zicem nord și est. Parcurgem liniile *de sus în jos*, iar pe fiecare linie coloanele *de la dreapta la stânga*:

- o mașină `^` are în față doar linii de deasupra, deja golite;
- o mașină `>` are în față doar mașini de pe aceeași linie, din dreapta, deja plecate.

Pentru sud inversăm ordinea liniilor, iar pentru vest ordinea coloanelor. Aceeași parcurgere merge și pentru o singură direcție.

== Direcții opuse

Să zicem nord și sud. Pe o coloană, o mașină `v` aflată deasupra unei `^` ar bloca-o și ar fi blocată de ea, deci nu s-ar putea elibera niciuna. Pentru că soluția există, fiecare coloană arată așa: sus, numai `^`, iar jos, numai `v`. Eliberăm mașinile `^` de sus în jos și mașinile `v` de jos în sus. Pentru est și vest facem același lucru pe linii.

#cod(g, "s70")

= Soluția de 82 de puncte: forța brută

Trecem prin toată parcarea și eliberăm *orice* mașină cu drum liber. Repetăm până se golește parcarea. Ne oprim sigur: graful nu are cicluri, deci mereu există cel puțin o mașină liberă și fiecare trecere eliberează cel puțin una.

#cod(g, "s82")

#limita[
  O trecere costă $O(N M dot max(N, M))$ (fiecare mașină își verifică drumul), iar numărul de treceri poate fi foarte mare. Dacă mașinile se eliberează în ordine inversă parcurgerii (de exemplu, multe mașini spre sud, pe care le întâlnim de sus în jos), o trecere eliberează puține mașini. Pentru $N, M <= 100$ se încadrează în timp, pentru $1000$ nu.
]

= Soluția de 100 de puncte: lanțul de blocaje, cu liste înlănțuite

== Ideea

Pornim de la o mașină $x$. Dacă e liberă, pleacă. Dacă nu, o punem pe o stivă și trecem la prima mașină din fața ei, $b$. Repetăm cu $b$, punând pe stivă, până dăm de o mașină liberă. Lanțul se termină sigur, pentru că graful nu are cicluri. Eliberăm mașina din vârf, o scoatem de pe stivă și ne uităm din nou la mașina de dedesubt. Poate acum e liberă, poate o blochează următoarea mașină din fața ei.

Fiecare mașină intră pe stivă o singură dată (după ce o eliberăm nu mai e nevoie de ea), iar fiecare pas fie pune o mașină pe stivă, fie eliberează una. Deci sunt cel mult $2 N M$ pași, *dacă* găsim prima mașină din față în $O(1)$.

#idee(t: "Liste dublu înlănțuite.")[
  Pe fiecare linie ținem mașinile rămase într-o listă dublu înlănțuită: fiecare mașină știe vecinul rămas din stânga și din dreapta. La fel pe fiecare coloană (sus, jos). Prima mașină din fața unei mașini `>` este chiar vecinul ei din dreapta. Când o mașină pleacă, îi legăm vecinii direct între ei: patru atribuiri.
]

== Pe exemplul 2

Parcarea `>^v` / `<^<`. Pornim de la $(1, 1)$, orientată `>`: o blochează $(1, 2)$. Punem $(1, 1)$ pe stivă și trecem la $(1, 2)$, orientată `^`, care e liberă, deci pleacă. Ne întoarcem la $(1, 1)$: vecinul din dreapta este acum $(1, 3)$, orientată `v`, pe care o blochează $(2, 3)$. Aceasta e orientată `<` și o blochează $(2, 2)$, orientată `^`. Deasupra ei, $(1, 2)$ a plecat, deci e liberă și pleacă. Urmează $(2, 3)$: vecinul din stânga este acum $(2, 1)$, orientată `<`. Punem $(2, 1)$ pe stivă: e liberă, pleacă. Apoi pleacă $(2, 3)$, $(1, 3)$ și $(1, 1)$.

Ordinea obținută este $(1, 2), (2, 2), (2, 1), (2, 3), (1, 3), (1, 1)$, chiar cea din enunț.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N M)$ timp și memorie: patru vectori de $N M$ întregi, adică $approx 20$ MB pentru $1100 times 1100$.

#sfat(t: "Soluțiile O(N³).")[
  Fără liste înlănțuite, prima mașină din față se poate căuta pas cu pas în direcția mașinii. Ideea cu stiva rămâne corectă, dar fiecare căutare costă $O(N)$, deci totul e $O(N^3)$. Descrierea oficială spune că testele cu $N, M$ între 1000 și 1100 sunt puse anume ca să separe asemenea soluții de cea în $O(N^2)$.
]

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s40")
#curat(g, "s70")
#curat(g, "s82")
#curat(g, "s100")
