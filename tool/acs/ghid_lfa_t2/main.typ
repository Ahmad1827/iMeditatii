#import "tpl.typ": *
#show: ghid

// ------------------------------------------------------------------ copertă
#v(3cm)
#text(13pt, fill: gri)[Limbaje Formale și Automate · seminar]
#v(4pt)
#text(30pt, weight: "bold", fill: albastru)[Testul 2 · Limbaje independente de context]
#v(2pt)
#text(15pt)[Gramatici, arbori și ambiguitate, FNC, automate pushdown, conversia GIC → APD, închidere și algoritmi: teorie, metode, probleme rezolvate pas cu pas, fișa de recapitulare rezolvată și un test simulat cu barem]
#v(1cm)
#line(length: 100%, stroke: 1pt + albastru)
#v(4pt)
#grid(columns: (1fr, 1fr), gutter: 14pt,
  [
    *Ce găsești aici*
    - definițiile și teoremele, în notația cursului (Lewis & Papadimitriou);
    - câte o metodă pentru fiecare item al testului;
    - arborii de derivare și automatele desenate;
    - un catalog de gramatici și APD-uri pentru limbajele care apar mereu;
    - ce s-a făcut la recuperarea din seminarul 9 (FNC, algoritmi, GIC → APD, APD × AFD);
    - fișa „Recapitulare LFA: Test 2”, rezolvată integral;
    - un test simulat de 12 puncte, cu barem, și o foaie de memorat.
  ],
  [
    *Cum îl folosești*
    + Citește capitolul 0: ce se cere la fiecare item.
    + Pentru fiecare capitol: citește chenarele colorate, apoi *acoperă rezolvările* și încearcă singur.
    + Rezolvă fișa (cap. 11) și testul simulat (cap. 13) pe hârtie, cu ceasul pornit: 50 de minute.
    + În ultima seară: doar foaia de memorat (cap. 14).
  ],
)
#v(1fr)
#text(9pt, fill: gri)[Ghid scris pentru iMeditații · https://ahmad1827.github.io · structura testului după anunțul seminarului (P1 gramatici 3p, P2 automate pushdown 3p, P3 gramatică pentru un limbaj + GIC → APD 2p, P4 proprietăți algoritmice 2p, P5 bonus practic 2p, P6 bonus teoretic 2p). Toate gramaticile și automatele din ghid au fost verificate cu un program, prin forță brută, pe toate cuvintele scurte (până la lungimea 7–10). Notații: Lewis & Papadimitriou, _Elements of the Theory of Computation_, cap. 3.]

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
#include "c13.typ"
#include "c14.typ"
