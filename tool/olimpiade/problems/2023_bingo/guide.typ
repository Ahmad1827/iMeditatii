#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Costul unei alegeri

Subsecvența `bingo` se formează din câte o apariție a fiecărei litere. Fie pozițiile alese $p_0 < p_1 < dots < p_4$. Descrierea oficială arată că există mereu o soluție optimă în două etape:

+ *adunăm* cele cinci litere una lângă alta, fără să le schimbăm ordinea. Cea din mijloc ($p_2$) stă pe loc, iar celelalte vin pe $p_2 - 2, p_2 - 1, p_2 + 1, p_2 + 2$. Fiecare pas e o interschimbare cu un caracter străin, deci costul este $sum_k |p_k - (p_2 + k - 2)|$. Mijlocul e alegerea bună, pentru că mediana minimizează suma distanțelor;
+ *rearanjăm* cele cinci litere alăturate. Numărul minim de interschimbări vecine care sortează un șir este numărul lui de *inversiuni* (perechi în ordinea greșită față de „bingo”).

Pe exemplul `nbbigo` (poziții de la 0): alegem `n` (0), al doilea `b` (2), `i` (3), `g` (4), `o` (5). Mijlocul e `i`, iar țintele sunt $1, 2, 3, 4, 5$, deci adunarea costă 1 (`n` trece peste primul `b`). Ordinea `n b i g o` are două inversiuni: `n` stă înaintea lui `b` și a lui `i`. În total 3, ca în enunț.

Am verificat acest cost pe 300 de șiruri scurte, comparând cu numărul minim real de interschimbări, găsit printr-o căutare completă (BFS) peste toate șirurile obținute prin interschimbări.

= Soluția de 17 puncte: $|S| = 5$

Șirul e o anagramă a lui `bingo`, deja adunată: costul este numărul de inversiuni.

#cod(g, "s17")

= Soluția de 38 de puncte: fiecare literă o dată

Alegerea e unică, deci rămâne doar să calculăm costul ei.

#cod(g, "s38")

= Soluția de 49 de puncte: toate alegerile

Cu cel mult 10 apariții din fiecare literă, sunt cel mult $10^5$ alegeri. Le încercăm pe toate.

#cod(g, "s49")

= Soluția de 100 de puncte: 120 de ordini

== Ideea

Fixăm ordinea în care vor sta literele, de la stânga la dreapta (una din cele $5! = 120$ permutări ale lui „bingo”), și o apariție a literei din mijloc. Celelalte trebuie să fie cât mai aproape de ea, pentru că adunarea costă distanța, iar inversiunile depind doar de ordinea fixată. Deci:

- a doua literă: cea mai apropiată apariție la *stânga* literei din mijloc;
- prima literă: cea mai apropiată la stânga celei de-a doua;
- simetric spre dreapta, pentru a patra și a cincea.

Precalculăm, pentru fiecare poziție și fiecare literă, cea mai apropiată apariție la stânga și la dreapta. Fiecare încercare costă atunci $O(1)$.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(120 dot |S|)$ pe șir, adică $1","2 dot 10^7$ pentru toate șirurile.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s17")
#curat(g, "s38")
#curat(g, "s49")
#curat(g, "s100")
