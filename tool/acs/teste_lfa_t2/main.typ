#import "tpl.typ": *
#show: ghid

// ------------------------------------------------------------------ copertă
#v(3cm)
#text(13pt, fill: gri)[Limbaje Formale și Automate · seminar]
#v(4pt)
#text(30pt, weight: "bold", fill: albastru)[Testul 2 · trei teste rezolvate]
#v(2pt)
#text(15pt)[Testul de antrenament al asistentului (fișa „Recapitulare LFA: Test 2”), rezolvat, și două subiecte complete de 12 puncte pe structura anunțată, cu barem. Împreună acoperă toate tipurile de probleme care pot apărea la testul de LIC.]
#v(1cm)
#line(length: 100%, stroke: 1pt + albastru)
#v(4pt)
#grid(columns: (1fr, 1fr), gutter: 14pt,
  [
    *Ce găsești aici*
    - lista tuturor tipurilor de cerințe pentru fiecare item și testul în care apare fiecare;
    - testul A: fișa asistentului, cu enunțul exact și toate rezolvările (plus conversia GIC → APD, adăugată la recuperare);
    - testele B și C: subiectul pe o pagină, apoi baremul și rezolvările;
    - arborii de derivare și automatele desenate;
    - la B și C: ce puncte iei pe fiecare parte și ce greșeli costă puncte.
  ],
  [
    *Cum le folosești*
    + Tipărește (sau acoperă) pagina cu subiectul.
    + Pune ceasul pe *50 de minute* și lucrează pe hârtie, fără notițe.
    + Corectează-te cu baremul. Notează ce tip de cerință ți-a luat timp.
    + Înainte de testul următor, recitește capitolul din ghid pentru tipul respectiv.
  ],
)
#v(1fr)
#text(9pt, fill: gri)[Scris pentru iMeditații · https://ahmad1827.github.io · structura după anunțul seminarului: P1 gramatici (3p), P2 automate pushdown (3p), P3 gramatică pentru un limbaj + GIC → APD (2p), P4 proprietăți algoritmice (2p), P5 bonus practic (2p), P6 bonus teoretic (2p). Toate gramaticile, APD-urile, arborii și tabelele CYK au fost verificate cu un program, prin forță brută, pe toate cuvintele de lungime până la 7–12. Notații: Lewis & Papadimitriou; APD-ul acceptă cu *stare finală și stivă goală*. Teoria e în celălalt PDF, „Testul 2 · Limbaje independente de context”.]

#pagebreak()
#outline(title: [Cuprins], depth: 2, indent: 1.2em)

#include "t0.typ"
#include "ta.typ"
#include "tb.typ"
#include "tc.typ"
