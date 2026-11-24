#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Soluția de 20 de puncte: patru note de $1 / 2$

Două note de $1 / 2$ fac un grup. Cu 4 note sunt doar trei moduri de a le împerechea: le încercăm pe toate.

#cod(g, "s20")

= Soluția de 42 de puncte: toate de $1 / 2$

#obs(t: "Cele mai mari împreună.")[
  Pentru $a >= b >= c >= d$:
  $ (a + b)^2 + (c + d)^2 - (a + c)^2 - (b + d)^2 = 2(b - c)(a - d) >= 0 $
  și la fel față de $(a + d)^2 + (b + c)^2$. Deci, din patru note, cel mai bine se împerechează cele două mai înalte și cele două mai joase. Dacă într-o împerechere ar exista două perechi „încrucișate”, le-am putea schimba și scorul n-ar scădea. Rezultă că perechile optime sunt consecutive în ordinea descrescătoare: $(a_1, a_2), (a_3, a_4), dots$
]

Sortăm descrescător și adunăm pătratele perechilor consecutive.

#cod(g, "s42")

= Soluția de 59 de puncte: aceeași durată $1 / 2^x$

Un grup are $2^x$ note. Aplicând observația de mai sus nivel cu nivel (perechile devin note de durată dublă), grupurile ajung să fie *blocuri consecutive* de $2^x$ note din șirul sortat descrescător.

#cod(g, "s59")

= Soluția de 100 de puncte: nivel cu nivel

== Ideea

Notele cele mai scurte, de $1 / 2^(x_max)$, trebuie împerecheate între ele: suma duratelor unui grup e 1, iar o notă de $1 / 2^(x_max)$ nu poate completa altfel o unitate. Două note de pe nivelul cel mai de jos formează împreună o notă de $1 / 2^(x_max - 1)$, cu înălțimea egală cu suma lor. Între ele se împerechează în ordine descrescătoare, după aceeași observație ca mai sus. Descrierea oficială arată că așa se obține optimul, prin schimburi: dacă o notă scurtă mai joasă stă într-un grup cu suma mai mare, schimbarea ei cu una mai înaltă nu scade scorul.

Repetăm: perechile se adaugă la notele de pe nivelul de deasupra, sortăm și împerechem din nou. La nivelul $1 / 2$, fiecare pereche e un grup final și adunăm pătratul înălțimii lui.

== Pe exemplul 2

Nivelul $1 / 4$: înălțimile $2, 2, 2, 2$, deci perechile $(2, 2), (2, 2)$ devin două note de $1 / 2$ cu înălțimea 4. Nivelul $1 / 2$ are acum $3, 4, 4, 4$. Sortat: $4, 4, 4, 3$, deci grupurile $(4, 4)$ și $(4, 3)$, cu scorul $64 + 49 = 113$.

== Codul, linie cu linie

#cod(g, "s100")

#capcana(t: "Capcană: mărimea scorului.")[
  Un grup poate conține toate cele $3 dot 10^5$ note, cu suma până la $3 dot 10^9$, iar pătratul ei e $9 dot 10^18$. Asta e chiar la limita lui `long long` ($approx 9","22 dot 10^18$). Scorul total nu trece de pătratul sumei tuturor înălțimilor, deci `unsigned long long` (până la $1","8 dot 10^19$) e sigur.
]

== Cât costă

$O(n log n)$: fiecare notă (inițială sau formată) e sortată o dată, iar în total sunt cel mult $2n$.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s20")
#curat(g, "s42")
#curat(g, "s59")
#curat(g, "s100")
