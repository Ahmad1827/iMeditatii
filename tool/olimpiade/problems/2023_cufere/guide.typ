#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Problema e mai ales despre citirea atentă a enunțului și despre memorie: limita este de doar *2 MB*.

= Ce înseamnă o etichetă de compartiment

Eticheta $1994$ înseamnă 19 obiecte cu eticheta 94. Ultimele două cifre sunt eticheta obiectelor, iar restul e numărul lor:
$ "obiect" = x mod 100, quad "câte" = x / 100 $
Eticheta 0 înseamnă compartiment gol.

#capcana(t: "Capcană: memoria.")[
  $n$ poate fi 10 000, deci sunt 270 000 de compartimente. Ca `int`, asta înseamnă 1 MB, aproape toată memoria permisă, iar programul mai are nevoie și de alte lucruri. Nu e nevoie să ținem cuferele: contează doar câte obiecte are fiecare etichetă de la 10 la 99, adică un vector de 100 de numere.
]

= Soluția de 40 de puncte: cerința 1

Citim compartimentele unul câte unul și adunăm $x / 100$ la $"tot"[x mod 100]$. La sfârșit afișăm etichetele cu total nenul, în ordine.

Pe exemplu, compartimentul 1488 adaugă 14 obiecte la eticheta 88, iar 499 adaugă 4 obiecte la eticheta 99.

#cod(g, "s40")

= Soluția de 100 de puncte: rearanjarea

Pentru fiecare etichetă $e$, în ordine crescătoare, formăm grupuri: câte 16 dacă $e$ e prim (obiecte fragile), câte 64 altfel. Ultimul grup primește ce rămâne. Fiecare grup e un compartiment cu eticheta $"câte" dot 100 + e$. Compartimentele se umplu în ordine, deci le scriem direct, pe măsură ce le formăm, câte 9 pe rând. La sfârșit completăm cu 0 până la $27 n$ compartimente.

Pe exemplu: eticheta 21 (compusă) are 71 de obiecte, deci un grup de 64 (eticheta 6421) și unul de 7 (721), exact ca în enunț.

#obs(t: "Încap mereu.")[
  Obiectele au stat deja în cele $n$ cufere. Rearanjarea pune cât mai multe obiecte în fiecare compartiment, deci folosește cel mult atâtea compartimente câte erau ocupate.
]

#cod(g, "s100")

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s40")
#curat(g, "s100")
