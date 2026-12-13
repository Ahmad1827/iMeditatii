#import "tpl.typ": *
#show: ghid

// ------------------------------------------------------------------ copertă
#v(3cm)
#text(13pt, fill: gri)[Algoritmi Paraleli și Distribuiți · seria CD · testul de curs]
#v(4pt)
#text(30pt, weight: "bold", fill: albastru)[Semafoare de la zero]
#v(2pt)
#text(15pt)[Același ghid ca „Semafoare: tot ce intră la testul de curs”, rescris pentru cine învață materia acum: fiecare problemă cu enunțul pe scurt, codul complet, fiecare rând explicat, capcanele și ce se punctează]
#v(1cm)
#line(length: 100%, stroke: 1pt + albastru)
#v(4pt)
#grid(columns: (1fr, 1fr), gutter: 14pt,
  [
    *Cum e construită fiecare problemă*
    + *Problema*, în 2–3 propoziții simple.
    + *Codul complet*. Fără prescurtări: nici `lock`/`unlock`, nici „…”, nici „celălalt e simetric”. Rândurile sunt numerotate.
    + *Explicația, rând cu rând*: un tabel care spune, pentru fiecare rând, ce face și de ce e acolo.
    + *Capcane și ce se punctează*: greșelile tipice și ce caută corectorul.
  ],
  [
    *Cum îl folosești*
    + Citește „Cele patru cuvinte” (imediat după cuprins): semafor, `P`, `V`, mutex. Sunt explicate o singură dată, acolo.
    + Capitolele 0–2: regulile testului și tiparele. Învață tiparele până le scrii fără să te uiți.
    + Capitolele 3–9: acoperă codul, încearcă singur, apoi citește tabelul.
    + Capitolul 10: testele simulate, cu ceasul pornit.
    + La final: fițuica de o pagină.
  ],
)
#v(1fr)
#cutie("Ce e marcat cu mov.", magenta)[Unde ghidul vechi avea o greșeală, o informație ambiguă sau doar o descriere în cuvinte, am corectat, am precizat sau am adăugat codul. Fiecare loc are o cutie mov (CORECTAT, PRECIZAT sau ADĂUGAT). Lista completă e pe pagina următoare.]
#v(6pt)
#text(9pt, fill: gri)[Ghid scris pentru iMeditații · https://ahmad1827.github.io · după anunțul testului (14 decembrie, 16–18, 45–90 de minute, closed book), prezentarea „Despre testul de curs” și cele două exemple cu soluții de pe Moodle. Notația e cea din curs: `sem s = 1;`, `P(s)` / `V(s)`, `process Nume[i = 1 to N] { … }`. Fiecare soluție (și fiecare variantă greșită) a fost rulată de un program care încearcă mii de ordini aleatoare ale firelor. Problemele din capitolele 3–5 și 12 sunt din Allen B. Downey, _The Little Book of Semaphores_ (ediția 2.2.1), rescrise în notația cursului.]

#pagebreak()
#include "schimbari.typ"

#pagebreak()
#outline(title: [Cuprins], depth: 2, indent: 1.2em)

#include "intro.typ"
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
#include "fituica.typ"
