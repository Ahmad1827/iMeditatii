#import "tpl.typ": *
#show: ghid

// ------------------------------------------------------------------ copertă
#v(3cm)
#text(13pt, fill: gri)[Algoritmi Paraleli și Distribuiți · seria CD · testul de curs]
#v(4pt)
#text(30pt, weight: "bold", fill: albastru)[Semafoare: tot ce intră la testul de curs]
#v(2pt)
#text(15pt)[Tiparele din _The Little Book of Semaphores_ (cap. 3), problemele din capitolele 4–7 rezolvate și explicate, cele două exemple de la curs pe larg, 17 probleme de antrenament în stilul testului și două teste simulate cu barem]
#v(1cm)
#line(length: 100%, stroke: 1pt + albastru)
#v(4pt)
#grid(columns: (1fr, 1fr), gutter: 14pt,
  [
    *Ce găsești aici*
    - formatul testului, regulile de punctaj și cum se scrie o rezolvare;
    - semaforul: definiția, invariantul, ce poate și ce nu poate face;
    - cele 13 tipare din care se construiesc toate soluțiile;
    - problemele clasice (cap. 4) și cele din capitolele 5–7, cu pseudocod comentat;
    - Exemplele 1 și 2 de la curs, cu variantele greșite și de ce pierd puncte;
    - 17 probleme de antrenament (simple și medii), două teste simulate cu barem;
    - greșelile care costă și o foaie de memorat.
  ],
  [
    *Cum îl folosești*
    + Citește capitolul 0: ce se cere și cum se punctează.
    + Învață capitolele 1–2 până scrii tiparele fără să te uiți.
    + Capitolele 3–5: citește enunțul, *acoperă soluția*, încearcă 5 minute, apoi compară.
    + Capitolele 6–9: rezolvă pe hârtie, cu ceasul pornit (20–25 de minute pe problemă).
    + Cu o zi înainte: testele simulate (cap. 10), apoi foaia de memorat (cap. 11).
  ],
)
#v(1fr)
#text(9pt, fill: gri)[Ghid scris pentru iMeditații · https://ahmad1827.github.io · după anunțul testului (14 decembrie, 16–18, 45–90 de minute, closed book), prezentarea „Despre testul de curs” și cele două exemple cu soluții de pe Moodle. Notația din curs: `sem s = 1;`, `P(s)` / `V(s)`, `process Nume[i = 1 to N] { … }`. Fiecare soluție din ghid (și fiecare variantă greșită) a fost rulată de un program care încearcă mii de întrețeseri aleatoare: soluțiile corecte nu se blochează și respectă cerința în toate; la variantele greșite, programul găsește blocajul sau rezultatul greșit. Problemele din capitolele 3–5 sunt din Allen B. Downey, _The Little Book of Semaphores_ (ediția 2.2.1), cu soluțiile rescrise în notația cursului.]

#pagebreak()
#outline(title: [Cuprins], depth: 2, indent: 1.2em)

#include "c0.typ"
#include "c1.typ"
#include "c2.typ"
#include "c3.typ"
#include "c4.typ"
#include "c5.typ"
#include "c6.typ"
#include "c7.typ"
#include "c8.typ"
#include "c9.typ"
#include "c10.typ"
#include "c11.typ"
#include "c12.typ"
