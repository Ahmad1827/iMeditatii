#import "tpl.typ": *
#import "gen.typ": *
#show: ghid

// ------------------------------------------------------------------ copertă
#v(3cm)
#text(13pt, fill: gri)[Limbaje Formale și Automate · parțialul grilă]
#v(4pt)
#text(30pt, weight: "bold", fill: albastru)[Grilele din testele vechi, explicate]
#v(2pt)
#text(15pt)[Toate grilele de limbaje regulate, independente de context și automate cu stivă din testele 2020–2022, grupate pe teme, cu răspunsul și de ce]
#v(1cm)
#line(length: 100%, stroke: 1pt + albastru)
#v(4pt)
#grid(columns: (1fr, 1fr), gutter: 14pt,
  [
    *Ce găsești aici*
    - *#nr-grile de grile* care pot pica la parțial (LR, LIC, APD), din PDF-ul „LFA grile distincte cu răspunsuri” (328 de grile: Test grilă 1 și 2 din 2020–2021, Grila 1 și 2 din 2021–2022, examenul din feb. 2022);
    - la fiecare: enunțul, variantele, răspunsul și explicația, de obicei și de ce sunt greșite celelalte;
    - *#nr-dup de grile repetate* (aceeași idee, alte litere sau altă ordine a variantelor), adunate într-un tabel la final;
    - o foaie cu capcanele care revin mereu.
  ],
  [
    *Cum îl folosești*
    + Ia un capitol, acoperă răspunsul, alege, apoi citește explicația.
    + Atenție la *cheile greșite*: unde cheia testului e greșită, grila are o etichetă roșie (nr. 181, 254) sau o notă (nr. 65, 208). Răspunsurile au fost verificate; ce se putea verifica mecanic (ER, gramatici, lema de pompare) a fost verificat cu un program, prin forță brută.
    + Numărul din colțul fiecărei grile e cel din PDF-ul colegului, ca să le poți găsi acolo.
    + Înainte de parțial: capitolul „Capcanele care revin”.
  ],
)
#v(1fr)
#text(9pt, fill: gri)[Ghid scris pentru iMeditații · https://ahmad1827.github.io · Grilele sărite (#nr-sarite) sunt despre mașini Turing, decidabilitate și complexitate, care nu intră la parțialul grilă; lista lor e la final. Notații: $e$ = cuvântul vid, $\#_a (w)$ = numărul de $a$ din $w$, $overline(L) = Sigma^* without L$, LR = limbaje regulate, LIC = limbaje independente de context, APD = automat cu stivă (push-down), „în cel mai strict sens” = cea mai mică clasă dintre variante care îl conține.]

#pagebreak()
#outline(title: [Cuprins], depth: 1, indent: 1.2em)

= Limbaje, mulțimi de limbaje, numărabilitate
Grile „de definiții”: ce e o mulțime de limbaje, ce înseamnă închis la o operație, ce e numărabil. Capcana constantă: $emptyset$, ${e}$ și „există / oricare”.
#include "lim.typ"

= Expresii regulate
$emptyset^* = {e}$, $alpha emptyset = emptyset$, iar la grilele cu „care ER generează…” caută *contraexemple scurte* (cuvântul $0$, cuvântul cu $0 0 0$).
#include "er.typ"

= Automate finite (AFD, AFN)
Câte automate, câte stări, câte tranziții. AFD = $delta$ *totală* (cu stare moartă); AFN = relație finită, se poate bloca.
#include "af.typ"

= Cum este $L$? (finit, LR, LIC, nici LIC)
Metoda: (1) exponenții mărginiți nu numără; (2) peste *o singură literă* blocurile se contopesc și LIC = LR; (3) două blocuri legate (imbricate) $->$ LIC; trei blocuri legate sau perechi încrucișate $->$ nu e LIC; (4) atenție la cuvântul vid și la prefixul/sufixul vid.
#include "cls.typ"

= Proprietăți de închidere
LR: închise la tot (reuniune, intersecție, complement, concatenare, stea, oglindire). LIC: reuniune, concatenare, stea, oglindire, intersecție *cu un regulat*; *nu* la intersecție și complement. Nimic nu se păstrează la reuniuni *infinite*.
#include "inch.typ"

= Gramatici independente de context
Ce generează o gramatică: citește-o din exterior spre interior, caută neterminale neproductive, încearcă cuvinte mici.
#include "gram.typ"

= Automate cu stivă (APD)
APD (în convenția cursului: acceptare cu stare finală *și* stivă vidă) $equiv$ GIC. Determinist $subset.neq$ nedeterminist. Stivă mărginită $=>$ regulat.
#include "apd.typ"

= Capcanele care revin
#set text(size: 9.8pt)
#grid(columns: (1fr, 1fr), gutter: 14pt,
[
  #text(weight: "bold", fill: albastru)[Cuvântul vid și mulțimea vidă]
  - $emptyset^* = e^* = {e}$; $alpha emptyset = emptyset$; $1 emptyset^* = 1$, dar $1^* emptyset = emptyset$ (nr. 14, 84).
  - O stea *nu* garantează un limbaj infinit (nr. 70).
  - „Pentru orice prefix/sufix $u$” include $u = e$ (nr. 28, 50); „$y$ palindrom” include $y = e$ (nr. 229).
  - $F = emptyset$ e permis; starea inițială finală $=>$ $e$ acceptat (nr. 293, 295).

  #text(weight: "bold", fill: albastru)[O singură literă]
  - $w w$, $w w^R$, palindroame, $0^n 0^n 0^n$, $x^n y^n z^n$: toate regulate (nr. 7, 37, 200, 237, 296).
  - $L^*$ e mereu regulat (nr. 1, 162, 189); LIC = LR (nr. 165, 196).

  #text(weight: "bold", fill: albastru)[Exponenți]
  - Mărginit ($p <= 100$) $=>$ nu numără (nr. 12, 25, 239).
  - Două blocuri imbricate ($a^n b^n$, $0^n 1^m 0^n$) $->$ LIC; trei legate ($a^n b^n c^n$, $p >= k >= l$) sau încrucișate ($a^i b^j a^i b^j$) $->$ nu LIC (nr. 29, 46, 307).
  - $n != m$ pe litere diferite: nu e LR (nr. 143).
],
[
  #text(weight: "bold", fill: albastru)[Incluziune și operații]
  - Sub- sau supra-limbajul unui regulat poate fi orice (nr. 40, 72, 75); doar submulțimea unui *finit* e finită (nr. 36, 57).
  - $L_1 L_2 in "LR"$ cu $L_1 in "LR"$ nu spune nimic despre $L_2$ (nr. 169, 282).
  - Regulat $union$ neregulat, *disjuncte* $=>$ neregulat (nr. 76, 226).
  - Reuniune infinită de finite/regulate: orice (nr. 39, 285).
  - LIC $inter$ LIC poate fi LIC, dar nu e garantat (nr. 228, 249).

  #text(weight: "bold", fill: albastru)[Numărare]
  - Limbaje: nenumărabile; LR, LIC, reprezentări finite: numărabile (nr. 45, 62, 161).
  - Orice limbaj regulat are o infinitate de AFD, AFN, ER, APD; doar AFD-ul minim e unic (nr. 8, 21, 195).
  - AFD complet: $|K| dot |Sigma|$ tranziții, stare moartă inclusă (nr. 24, 205).

  #text(weight: "bold", fill: albastru)[Citește variantele]
  - Aceeași întrebare apare cu „o infinitate” lipsă, deci răspunsul devine „nicio variantă” (nr. 43, 58).
  - „Cel mai strict sens” = cea mai mică clasă *dintre variante* (nr. 36, 53, 311).
],
)

= Anexă: grilele repetate și cele sărite
#set text(size: 9.5pt)
== Grilele care se repetă
Aceeași grilă (sau aceeași idee cu alte litere / alte variante); explicația e la grila indicată.
#set par(justify: false)
#tabel-dup

== Grilele sărite (Turing, decidabilitate, complexitate)
Numerele din PDF-ul colegului: #lista-sarite.

Nr. 78 (Test grilă 1 · dec. 2020) nu are enunț în captură, doar variantele (răspuns: „limbaj regulat, dar nu finit”), așa că nu poate fi explicată.
