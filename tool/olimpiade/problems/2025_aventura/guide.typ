#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Ce se poate completa

Desenăm un graf: o săgeată de la $x$ la $i$ dacă $x$ e în lista lui $i$ („$x$ trebuie înaintea lui $i$”). Un nivel se poate completa când toate săgețile care intră în el vin din niveluri completate.

#obs(t: "Ordinea nu contează.")[
  Completarea unui nivel nu blochează niciodată nimic, doar deblochează. Deci, dacă la un moment dat se pot completa mai multe niveluri, putem să le completăm pe toate, în orice ordine: nu pierdem nimic. Strategia „completează orice se poate, cât timp se poate” dă maximul.
]

Nivelurile care nu se pot completa niciodată sunt exact cele dintr-o dependență circulară sau care depind, direct sau indirect, de una. În primul scenariu din exemplu, 4 și 5 se așteaptă reciproc. Nimic din ciclul lor nu poate începe, deci se completează doar 1, 2 și 3.

= Soluția de 17 puncte: toate ordinile

Fără observația de mai sus, încercăm toate cele $N!$ ordini ale nivelurilor. În fiecare ordine, completăm un nivel dacă lista lui e deja completată, altfel îl sărim. Pentru $N <= 10$ sunt $3","6 dot 10^6$ ordini.

#cod(g, "s17")

= Soluția de 69 de puncte: completăm lacom

== Ideea

Ținem pentru fiecare nivel $"grad"[i]$ = câte niveluri din lista lui nu sunt încă completate. Un nivel se poate completa $<=>$ $"grad" = 0$. Repetăm: găsim un nivel necompletat cu gradul 0, îl completăm și scădem gradul tuturor nivelurilor care îl aveau în listă. Ne oprim când nu mai găsim niciunul.

Ca să scădem repede gradele, construim și listele inverse: `deblocheaza[x]` = nivelurile care îl au pe $x$ în listă.

#sfat(t: "Subtaskul 2.")[
  Când toate dependențele circulare au lungimea 2 (perechi $i, j$ care se așteaptă reciproc), descrierea oficială pornește o parcurgere din fiecare astfel de pereche și marchează tot ce depinde de ea. Tot restul se poate completa. Soluția lacomă de aici rezolvă oricum subtaskul 2, fără să țină cont de forma ciclurilor.
]

== Codul, linie cu linie

#cod(g, "s69")

== Cât costă

Fiecare pas caută în $O(N)$ un nivel cu gradul 0, iar pașii sunt cel mult $N$: $O(N^2 + sum k)$, adică $4 dot 10^6$ pentru $N = 2000$.

#limita[
  Pentru $N = 500 thin 000$, $N^2 = 2","5 dot 10^11$.
]

= Soluția de 100 de puncte: coada (algoritmul lui Kahn)

== Ideea

Nu mai căutăm nivelurile cu gradul 0, ci le ținem într-o *coadă*. La început punem în coadă toate nivelurile cu lista vidă. Scoatem câte unul, îl completăm și scădem gradele celor care îl așteaptă. Cele ajunse la 0 intră în coadă. Răspunsul este numărul de niveluri care au trecut prin coadă.

Pe al doilea scenariu din exemplu: la început, în coadă e doar 1. Completăm 1, iar 5 (lista: 1) ajunge la gradul 0. Completăm 5, iar 6 (lista: 5) ajunge la 0. Completăm 6. Nivelul 2 așteaptă 4 și 6: gradul lui scade la 1, dar 4 nu va fi completat niciodată (2, 3 și 4 formează un ciclu). Răspunsul este 3.

== Cât de mare e intrarea

Testele mari au până la 5 milioane de numere. Două lucruri țin programul în limita de timp:

- citirea cu `fread` într-un buffer mare și extragerea cifrelor de mână, în loc de `fin >>`;
- listele inverse puse toate într-un singur vector (`start` și `muchii`), în loc de câte un `vector` pentru fiecare nivel. Asta evită o jumătate de milion de alocări mici de memorie.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N + sum k)$: fiecare nivel intră o dată în coadă, iar fiecare element al unei liste e scăzut o dată.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s17")
#curat(g, "s69")
#curat(g, "s100")
