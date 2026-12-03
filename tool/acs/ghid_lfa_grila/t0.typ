#import "tpl.typ": *

= Cum arată grila

Fiecare întrebare are patru variante și un singur răspuns corect. Întrebările din cursul 12 sunt de cinci feluri, iar fiecare are o metodă proprie:

#tabel(columns: (auto, 1fr, auto),
  [*Tipul*], [*Cum o rezolvi*], [*Grile din curs*],
  [„Cum este $L$ în cel mai strict sens?”], [Simplifici definiția, apoi o compari cu limbajele-șablon (cap. 7). Răspunsul e clasa *cea mai mică* în care intră $L$: finit $subset$ LR $subset$ LIC $subset$ „nu e LIC”.], [3, 7, 17, 18, 19, 25, 27, 28, 30],
  [Valori de adevăr (două propoziții)], [Fiecare propoziție, separat. O propoziție cu $forall$ cade la *un singur* contraexemplu. Una cu „deoarece” e falsă dacă motivul nu demonstrează concluzia.], [1, 11, 15, 16],
  [Închidere], [Tabelul din cap. 6 + contraexemplele lui.], [2, 12, 14, 21, 23],
  [Definiții (AFD, AFN, ER, gramatici, APD)], [Cuvânt cu cuvânt definiția din curs: $delta$ *totală*, $Delta$ *finită*, *o* stare inițială, ce operații are o ER, ce formă are o regulă regulată.], [4, 5, 6, 8, 9, 13, 24, 26, 29],
  [„Ce limbaj generează gramatica / ER-ul?”], [Generezi cuvintele scurte; cauți un cuvânt scurt pe care o variantă îl ratează sau îl are în plus.], [10, 20, 22],
)

#petest[
  - *Cel mai strict sens* = cea mai mică clasă. Un limbaj regulat e și LIC, dar dacă $L$ e regulat, răspunsul „LIC” e greșit.
  - Variantele de tipul „niciuna”, „nu se poate afirma nimic” sunt corecte doar când chiar nu se poate spune nimic; de obicei sunt capcane.
  - Pentru „întotdeauna adevărat”, găsește un contraexemplu la variantele greșite; pentru „poate să nu fie”, ajunge un exemplu.
  - Cuvintele scurte decid aproape tot: $e$, $a$, $b$, $a b$, $b a$. Încearcă-le înainte de orice raționament lung.
]

= Limbaje, operații, cardinalități

#defn[
  Un *alfabet* $Sigma$ e o mulțime *finită* și nevidă de simboluri. Un *cuvânt* (șir) e o secvență *finită* de simboluri; $e$ e cuvântul vid, $|e| = 0$. $Sigma^*$ = toate cuvintele peste $Sigma$. Un *limbaj* e o submulțime $L subset.eq Sigma^*$. Mulțimea tuturor limbajelor peste $Sigma$ este $2^(Sigma^*)$.
]

*Operații pe limbaje.* Reuniune, intersecție, diferență, complement $overline(L) = Sigma^* without L$, concatenare $L_1 L_2 = {x y | x in L_1, y in L_2}$, stea $L^* = {e} union L union L L union dots$, reversul $L^R = {w^R | w in L}$.

#capcana[
  - $L L != L$ în general: ${a}{a} = {a a}$. Egalitatea $L = L L$ e adevărată doar pentru limbaje speciale ($emptyset$, ${e}$, $Sigma^*$, $a^*$, …).
  - $emptyset != {e}$: $emptyset$ nu are niciun cuvânt, ${e}$ are unul (vidul). $L emptyset = emptyset$, dar $L {e} = L$. $emptyset^* = {e}$.
  - Produsul cartezian $L_1 times L_2$ e o mulțime de *perechi*, nu un limbaj peste $Sigma$.
  - Un cuvânt are *întotdeauna* lungime finită. Un limbaj poate fi infinit, cuvintele lui nu.
]

== Cât de multe sunt?

#teorema(t: "Cardinalități")[
  - $Sigma^*$ e *infinită numărabilă* (cuvintele se pot lista în ordinea lungimii, apoi alfabetic).
  - $2^(Sigma^*)$ (toate limbajele) e *nenumărabilă* (Cantor).
  - Orice clasă de limbaje descrise de obiecte *finite* (ER, AFD, gramatici, APD, mașini Turing) e *cel mult numărabilă*: fiecare obiect se scrie ca un șir finit, iar șirurile sunt numărabile. Cum există infinit de multe limbaje regulate (${a^n}$ pentru fiecare $n$), LR și LIC sunt *infinite numărabile*.
  - Consecință: *aproape toate* limbajele nu sunt nici LIC, nici măcar acceptate de o mașină Turing.
]

#idee[O mulțime de *expresii regulate* (sau de gramatici, sau de automate scrise ca text) e ea însăși un limbaj: șiruri peste un alfabet care conține și simbolurile $($, $)$, $union$, $*$, $emptyset$. Grila 8 întreabă exact ce fel de limbaj e.]
