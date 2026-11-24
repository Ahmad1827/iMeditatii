#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Când se aliniază două segmente deodată

O rotație cu unghiul $alpha$ aliniază un segment dacă direcția lui devine orizontală sau verticală. Pentru o direcție dată, unghiurile bune sunt $alpha_0, alpha_0 + 90°, alpha_0 + 180°, dots$ Două segmente sunt aliniate de aceeași rotație $<=>$ unghiurile lor diferă printr-un multiplu de $90°$ $<=>$ sunt *paralele sau perpendiculare*.

Răspunsul e cea mai mare grupă de segmente cu direcții paralele sau perpendiculare între ele.

= Soluția de 40 de puncte: axe și bisectoare

Cu doar patru direcții posibile (orizontal, vertical, cele două bisectoare), există două grupe: axele (aliniate de rotația 0) și bisectoarele (aliniate de rotația de $45°$). Numărăm și luăm maximul.

#cod(g, "s40")

= Soluția de 100 de puncte: o formă standard

== Ideea

Fiecărei direcții $(d x, d y)$ îi asociem o *formă standard*, aceeași pentru toate direcțiile paralele sau perpendiculare cu ea:

+ rotația cu $90°$ duce $(d x, d y)$ în $(-d y, d x)$. Rotim până ajungem în $d x > 0, d y >= 0$. Dintre cele patru rotiri, exact una ajunge acolo, iar asta acoperă și sensul invers, $(-d x, -d y)$, care e o rotire cu $180°$;
+ împărțim la $"cmmdc"(d x, d y)$, ca direcțiile paralele de lungimi diferite să dea aceeași pereche.

Apoi sortăm perechile și numărăm cea mai lungă serie de perechi egale.

== Pe exemplul 1

$(0, 2)$ (vertical) devine $(2, 0)$, adică $(1, 0)$. $(-3, 3)$ devine, după rotiri, $(3, 3)$, adică $(1, 1)$. $(2, 2)$ devine $(1, 1)$. Grupa $(1, 1)$ are 2 segmente, deci răspunsul este 2.

== Codul, linie cu linie

#cod(g, "s100")

#capcana(t: "Capcană: fără unghiuri.")[
  Cu `atan2` și numere reale, două direcții care ar trebui să coincidă pot ieși cu unghiuri foarte puțin diferite, din cauza rotunjirilor. Cu coordonate până la $10^9$, asta chiar se întâmplă. Forma cu numere întregi și cmmdc e exactă.
]

== Cât costă

$O(N log N)$ pentru sortare.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s40")
#curat(g, "s100")
