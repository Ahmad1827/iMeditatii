#import "tpl.typ": *
#show: ghid

// ------------------------------------------------------------------ copertă
#v(3cm)
#text(13pt, fill: gri)[Limbaje Formale și Automate · curs]
#v(4pt)
#text(30pt, weight: "bold", fill: albastru)[Parțialul grilă]
#v(2pt)
#text(15pt)[Tot ce trebuie să știi pentru grilă (limbaje regulate, independente de context, automate cu stivă) și cele 30 de grile din cursul 12, rezolvate una câte una]
#v(1cm)
#line(length: 100%, stroke: 1pt + albastru)
#v(4pt)
#grid(columns: (1fr, 1fr), gutter: 14pt,
  [
    *Ce găsești aici*
    - definițiile exact în forma în care le întreabă grila (notația cursului, Lewis & Papadimitriou);
    - tabelul de închidere pentru finite, LR și LIC, cu contraexemplele;
    - metoda pentru „cum este $L$ în cel mai strict sens?”, cu limbajele-șablon;
    - capcanele care apar mereu;
    - cele *30 de grile din cursul 12*: răspunsul și de ce e corect, plus de ce e greșită fiecare dintre celelalte variante;
    - o foaie de memorat.
  ],
  [
    *Cum îl folosești*
    + Citește capitolele 0–7 (teoria e scurtă, pe întrebările de grilă).
    + La capitolele 8–9: *acoperă rezolvarea*, alege o variantă, apoi verifică. Citește explicația pentru *toate* variantele, nu doar pentru cea corectă: la grilă, celelalte variante sunt capcanele tipice.
    + Grilele greșite: refă-le peste două zile.
    + Înainte de parțial: foaia de memorat (cap. 10).
  ],
)
#v(1fr)
#text(9pt, fill: gri)[Ghid scris pentru iMeditații · https://ahmad1827.github.io · grilele sunt cele din cursul 12 de LFA („Întrebări grilă”), cu răspunsurile marcate în curs. Toate răspunsurile au fost verificate și cu un program, prin forță brută, pe cuvinte scurte. Notații: $e$ = cuvântul vid, $|w|_a$ = numărul de $a$ din $w$, $overline(L) = Sigma^* without L$, LR = limbaje regulate, LIC = limbaje independente de context, APD = automat cu stivă (pushdown).]

#pagebreak()
#outline(title: [Cuprins], depth: 2, indent: 1.2em)

#include "t0.typ"
#include "t1.typ"
#include "t2.typ"
#include "t3.typ"
#include "g1.typ"
#include "g2.typ"
#include "m.typ"
