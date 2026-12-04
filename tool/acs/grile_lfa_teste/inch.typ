#import "tpl.typ": *

#g(27)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - $exists L_1 in "LR", L_2 in "LIC"$ a.î. $L_1 inter L_2 in "LIC" without "LR"$
  - $exists L_1 in "LR", L_2 in "LIC"$ a.î. $L_1 inter L_2 in.not "LIC"$
][#o4([Fals, Fals], [Adevărat, Fals], [Adevărat, Adevărat], [Fals, Adevărat])][b)][
  *Prima adevărată:* $L_1 = Sigma^*$, $L_2 = {a^n b^n}$ dă intersecția ${a^n b^n}$, LIC dar nu LR. *A doua falsă:* LIC $inter$ LR e *mereu* LIC (produsul dintre APD și AFD: starea ține perechea, stiva rămâne a APD-ului). E singura intersecție la care LIC e închisă.
]
#g(57)[Fie $L_1 in "LIC"$, $L_2 in "LR"$, $L_3$ un limbaj finit. Cum este $L_4 = ((L_1 inter L_3) without L_2) inter L_1$?][#o4([$L_4 in "LIC" without "LR"$], [$L_4 in "LR"$], [nu se poate preciza cu exactitate tipul lui $L_4$], [$L_4 in.not "LIC"$])][b)][
  $L_4 subset.eq L_1 inter L_3 subset.eq L_3$, iar o submulțime a unui limbaj *finit* e finită, deci regulată. Nu trebuie să știi nimic despre $L_1$, $L_2$: intersecția cu un finit „taie” totul.
]
#g(60)[Fie $L' = {w w | w in L}$ unde $L$ este un limbaj regulat. Atunci:][#o4([limbajele regulate sunt închise în raport cu concatenarea], [$L'$ este regulat], [limbajele regulate sunt închise în raport cu produsul cartezian], [$L' = L L$])][a)][
  a) e o afirmație *adevărată în general* (chiar dacă nu spune nimic despre $L'$). b) fals: pentru $L = (a union b)^*$, $L' = {w w}$ nu e nici LIC (nr. 17). c) produsul cartezian dă perechi, nu un limbaj. d) fals: $L L$ lipește două cuvinte *oarecare* din $L$, $L'$ lipește același cuvânt de două ori ($a b in L L$ pentru $L = {a, b}$, dar nu e în $L'$).
]
#g(76)[Fie $L = L_1 union L_2$ și $L_1 inter L_2 = emptyset$. Dacă $L_1$ este regulat și $L_2$ nu este regulat, atunci $L$:][#o4([poate fi un limbaj regulat], [nu se poate preciza], [este un limbaj regulat], [nu este un limbaj regulat])][d)][
  Fiind disjuncte, $L_2 = L without L_1 = L inter overline(L_1)$. Dacă $L$ ar fi regulat, $L_2$ ar fi regulat (LR închise la complement și intersecție): contradicție. *Fără* condiția $L_1 inter L_2 = emptyset$ ar putea fi regulat: $Sigma^* union {a^n b^n} = Sigma^*$.
]
#g(151)[Fie $L_1, L_2$ două limbaje finite și $L_3 = L_1 union L_2 L_1$. Ce se poate afirma întotdeauna despre $L_3$?][#o4([$L_3$ nu este finit], [$L_3$ nu este regulat], [$L_3$ este regulat], [nu se poate afirma nimic])][c)][
  Reuniunea și concatenarea de limbaje finite dau limbaje finite (fără stea!), iar finit $=>$ regulat.
]
#g(156)[Alegeți valorile de adevăr ale afirmațiilor:
  - Dacă $L in "LIC"$ și $R in "LR"$, atunci $overline(L union R) in.not "LIC"$.
  - Dacă $L in "LIC"$ și $R in "LR"$, atunci $R without L in "LIC"$.
][#o4([Adevărat, Fals], [Fals, Adevărat], [Fals, Fals], [Adevărat, Adevărat])][c)][
  *Prima falsă:* pentru $L$ regulat, $overline(L union R)$ e regulat, deci LIC. *A doua falsă:* $R = Sigma^*$ dă $R without L = overline(L)$, iar LIC nu e închisă la complement (de ex. complementul lui ${w w}$ e LIC, dar complementul lui *acela*, ${w w}$, nu e). Ce *e* adevărat: $L without R = L inter overline(R) in "LIC"$.
]
#g(165)[Alegeți valorile de adevăr ale afirmațiilor:
  - Dacă $L subset.eq cal(L)(0^*)$, atunci $L in "LIC"$.
  - Dacă $L in "LIC"$ și $R in "LR"$, atunci $L union R in "LIC"$.
][#o4([Fals, Adevărat], [Adevărat, Adevărat], [Fals, Fals], [Adevărat, Fals])][a)][
  *Prima falsă:* ${0^(n^2)}$ sau ${0^p | p "prim"}$ sunt submulțimi ale lui $0^*$, dar nu sunt LIC (peste o literă, LIC = LR). *A doua adevărată:* orice LR e LIC, iar LIC e închisă la reuniune ($S -> S_1 | S_2$).
]
#g(169)[Fie $L_1, L_2$ două limbaje a.î. $L_1 L_2 in "LR"$. Dacă $L_1 in "LR"$, ce se poate afirma întotdeauna despre $L_2$?][#o4([$L_2$ este finit], [$L_2$ nu este regulat], [nu se poate afirma nimic], [$L_2$ este regulat])][c)][
  Concatenarea „acoperă” structura lui $L_2$: $L_1 = Sigma^*$ și $L_2 = {e} union {a^n b^n}$ dau $L_1 L_2 = Sigma^*$, regulat, deși $L_2$ nu e. Cu $L_2 = {e}$ totul e regulat. Deci nimic sigur. Închiderea merge doar „în sus” (LR $dot$ LR $in$ LR), nu și invers.
]
#g(193)[Fie $L in "LIC"$. Cum este $L^R$?][#o4([$forall L in "LIC" => L^R in "LR"$], [$L^R$ este întotdeauna finit], [$exists L in "LIC" => L^R in.not "LIC"$], [$forall L in "LIC" => L^R in "LIC"$])][d)][
  LIC e închisă la oglindire: inversezi partea dreaptă a fiecărei reguli ($S -> a S b$ devine $S -> b S a$). a) fals: ${a^n b^n}^R = {b^n a^n}$ nu e regulat.
]
#g(210)[Fie $L in "LR"$. Cum este $L^R$?][#o4([$exists L in "LR" => L^R in.not "LR"$], [$forall L in "LR" => L^R in "LIC" and L^R in.not "LR"$], [$forall L in "LR" => L^R in "LR"$], [$L^R$ este întotdeauna finit])][c)][
  Inversezi săgețile automatului (și faci starea inițială finală, cu o nouă stare inițială legată cu $e$ de vechile finale): LR e închisă la oglindire.
]
#g(217)[Fie $L_1$ și $L_2$ limbaje peste $Sigma$. Definim $L_3 = {x y | x in L_1, y in L_2, |x| = |y|}$. Știind că $L_1$ și $L_2$ sunt regulate, $L_3$ este:][#o4([nu se poate afirma nimic], [nu este LIC], [LIC], [LR])][c)][
  Un APD simulează AFD-ul lui $L_1$ pe $x$ și pune câte un simbol pe stivă pentru fiecare literă; ghicește unde se termină $x$, apoi simulează AFD-ul lui $L_2$ și scoate câte un simbol; acceptă dacă stiva s-a golit într-o stare finală. Deci LIC. Nu neapărat regulat: $L_1 = a^*$, $L_2 = b^*$ dau ${a^n b^n}$. (Pentru $L_1 = L_2 = Sigma^*$ iese regulat, dar „în general” clasa garantată e LIC.)
]
#g(224)[Fie $L_1 in "LR"$, $L_2 in "LIC"$, $L_3 in.not "LIC"$. Dacă $L_4 = L_1 inter {a^n b^n | n = 2k, k >= 0}$, atunci $L_5 = (L_1 inter L_2) union (L_3 inter emptyset) union (L_4 inter Sigma^*)$. Cum este $L_5$ în cel mai strict sens?][#o4([LR], [LIC], [$L_5 = emptyset$], [nu e LIC])][b)][
  $L_3 inter emptyset = emptyset$ (dispare limbajul ne-LIC). $L_1 inter L_2$: LIC $inter$ LR = LIC. $L_4$ = LR $inter$ LIC = LIC, iar $L_4 inter Sigma^* = L_4$. Reuniune de LIC: LIC. Nu se poate garanta regulat (pentru $L_1 = Sigma^*$ apare ${a^(2k) b^(2k)}$).
]
#g(226)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Dacă $L$ este un limbaj astfel încât pentru fiecare șir din $L$ există un AFD care-l acceptă, atunci $L$ este regulat.
  - Dacă $L_1$ este un limbaj regulat și $L_2$ este un limbaj neregulat astfel încât $L_1 inter L_2 = emptyset$, atunci $L_1 union L_2$ nu este regulat.
][#o4([Fals, Fals], [Fals, Adevărat], [Adevărat, Adevărat], [Adevărat, Fals])][b)][
  *Prima falsă:* orice cuvânt are AFD (nr. 179), dar nu orice limbaj e regulat. *A doua adevărată:* nr. 76.
]
#g(238)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - $overline(L^*) = (overline(L))^*$
  - $(L^*)^* = L^*$
][#o4([Adevărat, Fals], [Fals, Adevărat], [Adevărat, Adevărat], [Fals, Fals])][b)][
  *Prima falsă:* $e in L^*$, deci $e in.not overline(L^*)$, dar $e in (overline(L))^*$ (orice stea conține $e$). *A doua adevărată:* steaua e idempotentă.
]
#g(267)[Fie $x$ și $y$ șiruri; definim $"mix"(x, y) = {z | |z| = |x| + |y|$, unde $x$ și $y$ sunt subsecvențe disjuncte ale lui $z}$. De exemplu, pentru $x = a_1 a_2$ și $y = b_1 b_2$, $"mix"(x, y) = {a_1 a_2 b_1 b_2, a_1 b_1 a_2 b_2, a_1 b_1 b_2 a_2, b_1 b_2 a_1 a_2, b_1 a_1 b_2 a_2, b_1 a_1 a_2 b_2}$. Definim $"mix"(L_1, L_2) = {z | exists x in L_1, exists y in L_2, z in "mix"(x, y)}$. Știind că $L_1$ este regulat și $L_2$ este independent de context, cum este $"mix"(L_1, L_2)$ în cel mai strict sens?][#o4([nu se poate afirma nimic], [independent de context], [nu este independent de context], [nu este definit corect])][b)][
  Operația e *amestecul* (shuffle). Un APD pentru $L_2$ rulat în paralel cu AFD-ul lui $L_1$: la fiecare literă citită, ghicește nedeterminist dacă ea aparține lui $x$ (avansează AFD-ul, stiva neatinsă) sau lui $y$ (pas al APD-ului). Starea finită ține și starea AFD-ului, deci e tot un APD: LIC. (Amestecul a două LIC, în schimb, poate ieși din LIC.)
]
#g(277)[Fie $L_1 inter L_2 in "LIC"$ și $L_1 union L_2 in "LIC"$. Alegeți varianta care este întotdeauna adevărată.][#o4([nicio variantă], [$L_1, L_2 in "LIC"$], [$L_1 in "LIC" or L_2 in "LIC"$], [cel puțin un limbaj este finit])][a)][
  $L_1 = {a^n b^n c^n}$ și $L_2 = overline(L_1)$: intersecția e $emptyset$, reuniunea e $Sigma^*$, ambele LIC (chiar regulate), dar $L_1$ nu e LIC. Deci b), c) cad; d) cade, pentru că ambele sunt infinite.
]
#g(282)[Fie $L_1, L_2 in "LR"$ și $L_3$ oarecare. Alegeți valoarea de adevăr a afirmațiilor:
  - $L_1 L_3 = L_2 => L_3 in "LR"$
  - $L_1 L_2 = L_3 => L_3 in "LR"$
][#o4([Fals, Adevărat], [Fals, Fals], [Adevărat, Adevărat], [Adevărat, Fals])][a)][
  *Prima falsă:* $L_1 = Sigma^*$, $L_3 = {e} union {a^n b^n}$ dă $L_1 L_3 = Sigma^* = L_2$ (vezi nr. 169). *A doua adevărată:* LR e închisă la concatenare.
]
#g(283)[Fie $L_1$ și $L_2$ două LIC. Cum este $(overline(overline(L_1) union overline(L_2)) without (L_1 inter L_2))^*$ în cel mai strict sens?][#o4([limbaj finit], [limbaj independent de context], [nicio variantă], [limbaj regulat])][a)][
  De Morgan: $overline(overline(L_1) union overline(L_2)) = L_1 inter L_2$. Deci în paranteză e $(L_1 inter L_2) without (L_1 inter L_2) = emptyset$, iar $emptyset^* = {e}$: un singur cuvânt, finit. Nu contează că LIC nu e închisă la complement; expresia se simplifică pe mulțimi.
]
#g(289)[Fie $L$ un limbaj regulat. Definim $"PREFIX"(L)$ mulțimea prefixelor cuvintelor din $L$ și $"SUFIX"(L)$ mulțimea sufixelor cuvintelor din $L$. Alegeți afirmația *FALSĂ*.][#o4([$"PREFIX"(L)$ este regulat], [$L inter "PREFIX"(L)$ este regulat], [$"SUFIX"(L)$ este regulat], [$L = "PREFIX"(L) dot "SUFIX"(L)$])][d)][
  Prefixele: faci finale toate stările din care se poate ajunge într-o stare finală (regulat). Sufixele: oglindire + prefixe + oglindire (regulat). b): intersecție de regulate. d) e falsă: pentru $L = {a b}$, $"PREFIX" = {e, a, a b}$, $"SUFIX" = {e, b, a b}$, iar produsul conține $e$, $a$, $a b a b$…, nu doar $a b$. (Avem doar $L subset.eq "PREFIX"(L) dot "SUFIX"(L)$.)
]
#g(323)[Fie $L_1 in "LIC"$ și $L_2 in "LR"$. Alegeți afirmația care este întotdeauna adevărată.][#o4([$L_1 without L_2 in "LR"$], [$L_1 without L_2 in.not "LR"$], [$L_1 without L_2 in "LIC"$], [$L_1 without L_2 in.not "LIC"$])][c)][
  $L_1 without L_2 = L_1 inter overline(L_2)$, iar $overline(L_2)$ e regulat: LIC $inter$ LR $in$ LIC (produsul APD $times$ AFD). Invers, $L_2 without L_1$ *nu* e garantat LIC (nr. 156).
]
