#import "tpl.typ": *

#g(2)[Fie $M_1 = {L | L in "LR"}$ și $M_2 = {L | L in "LIC"}$. Cu cine este egal $M_1 without M_2$?][#o4([nicio variantă], [$M_2$], [$M_1$], [$emptyset$])][d)][
  Orice limbaj regulat e și independent de context ($"LR" subset "LIC"$), deci $M_1 subset.eq M_2$ și $M_1 without M_2 = emptyset$. Capcana e c): $M_1 without M_2$ ar fi $M_1$ doar dacă mulțimile ar fi disjuncte; ele sunt incluse una în alta.
]
#g(9)[Fie $L_1, L_2$ peste $Sigma = {a, b}$ a.î. $L_1 L_2 = L_2 L_1$. Două dintre limbajele care respectă această proprietate sunt:][#o4([$L_1 = cal(L)(a^* b^*)$, $L_2 = cal(L)(b^* a^*)$], [$L_1 = {w | |w| = 2k}$, $L_2 = {w | |w| = 2k + 1}$], [nu există două limbaje care să satisfacă proprietatea], [$L_1 = cal(L)(a^*)$, $L_2 = cal(L)(b^*)$])][b)][
  La b) contează doar lungimile: par + impar = impar, în orice ordine, deci $L_1 L_2 = L_2 L_1 =$ cuvintele de lungime impară. \
  a) $L_1 L_2 = a^* b^* a^*$ conține $a b a$, dar $L_2 L_1 = b^* a^* b^*$ nu. d) $a^* b^* != b^* a^*$ ($a b$ e doar în primul). c) e fals chiar și banal: $L_1 = L_2$ comută mereu.
]
#g(20)[Fie $Sigma = {a, b}$, $L_1 = cal(L)((a^* b^*)^*)$, $L_2 = cal(L)((a union b)^*)$ și $L_3 = Sigma^* without (L_1 inter (Sigma^* without L_2))$. Alegeți afirmația adevărată:][#o4([$L_3 != Sigma^*$], [$L_3 != emptyset$], [$L_3 != L_1$], [$L_3 != L_2$])][b)][
  $(a^* b^*)^* = Sigma^*$ (orice cuvânt e o succesiune de litere, fiecare e un $a^* b^*$), deci $L_1 = L_2 = Sigma^*$. Atunci $Sigma^* without L_2 = emptyset$, $L_1 inter emptyset = emptyset$ și $L_3 = Sigma^*$. Singura afirmație adevărată: $L_3 != emptyset$; celelalte spun că $L_3$ diferă de $Sigma^* = L_1 = L_2$.
]
#g(23)[Fie $M_1 = {L | L in "LR"}$ și $M_2 = {L | L in "LIC"}$. Cu cine este egal $M_2 without M_1$?][#o4([$M_2$], [$M_1$], [nicio variantă], [$emptyset$])][c)][
  $M_2 without M_1$ = limbajele independente de context care *nu* sunt regulate ($a^n b^n$, palindroamele…). Nu e vidă (există $a^n b^n$), nu e $M_2$ (am scos limbajele regulate), nu e $M_1$. Perechea grilei nr. 2, unde $M_1 without M_2 = emptyset$.
]
#g(30)[Fie $M_1 = {L | L in "LR" and 0 in L}$ și $M_2 = {L | L in "LR" and 1 in L}$. Cu cine este egal $M_3 = M_1 inter M_2$?][#o4([$M_3 = emptyset$], [$M_3 = {L | L in "LR" and 01 in L}$], [nicio variantă], [$M_3 = {L | L in "LR"}$])][c)][
  $M_3$ = limbajele regulate care conțin *și* cuvântul $0$, *și* cuvântul $1$. Nu e vidă (${0, 1}$ e în ea). b) e altceva: ${01}$ e în mulțimea din b), dar nu conține $0$. d) e prea mare ($emptyset in "LR"$, dar nu conține nimic). Atenție: $M_i$ sunt mulțimi *de limbaje*, iar $0 in L$ înseamnă cuvântul de lungime 1 „0”.
]
#g(36)[Fie $L_1 = cal(L)(1 0)$ și un limbaj $L_2$ astfel încât $L_2 subset.eq L_1$. Care afirmație este întotdeauna adevărată?][#o4([nu se poate spune nimic], [$L_2 = L_1$], [$L_2 in "LR"$], [$L_2 in "LIC"$])][c)][
  $L_1 = {1 0}$ are un singur cuvânt, deci $L_2 in {emptyset, {1 0}}$: în ambele cazuri finit, deci regulat. *Și d) e tot adevărată* (orice LR e LIC); grila vrea răspunsul cel mai strict, adică c). b) fals pentru $L_2 = emptyset$. \
  Regula: o submulțime a unui limbaj *finit* e finită; o submulțime a unui limbaj infinit poate fi orice (vezi nr. 40).
]
#g(40)[Fie $L_1 = cal(L)(1 0)$ și un limbaj $L_2$ astfel încât $L_1 subset.eq L_2$. Care afirmație este întotdeauna adevărată?][#o4([$L_2 in "LR"$], [$L_2 in "LIC"$], [$L_2 = L_1$], [nu se poate spune nimic])][d)][
  Acum $L_2$ e un *supra*-limbaj al lui ${1 0}$: poate fi ${1 0}$ (regulat), ${1 0} union {0^n 1^n}$ (LIC, nu LR), ${1 0} union {0^n 1^n 0^n}$ (nici LIC). Deci nu se poate spune nimic. Contrastează cu nr. 36.
]
#g(45)[Fie alfabetul $Sigma = {0..9, a..f}$. Este mulțimea limbajelor peste $Sigma$ numărabilă? Dar mulțimea limbajelor independente de context peste $Sigma$?][#o4([da, nu], [nu, da], [da, da], [nu, nu])][b)][
  $Sigma^*$ e numărabilă, iar limbajele sunt *submulțimi* ale ei: $2^(Sigma^*)$ are cardinalul continuului (argumentul diagonal), deci *nu* e numărabilă. Fiecare LIC are o gramatică, iar gramaticile sunt texte finite: există cel mult numărabil de multe, deci LIC (și LR) formează o mulțime numărabilă. Consecință: există limbaje care nu sunt LIC (chiar nici recunoscute de vreo MT).
]
#g(48)[Fie $M_1 = {L | L in "LR" and a in L}$ și $M_2 = {L | L in "LR" and b in L}$. Cu cine este egal $M_1 inter M_2$?][#o4([$M_3 = emptyset$], [$M_3 = {L | L in "LR"}$], [$M_3 = {L | L in "LR" and a b in L}$], [nicio variantă])][d)][
  Ca la nr. 30: $M_1 inter M_2$ = limbajele regulate care conțin și $a$, și $b$. Nu e niciuna dintre variante.
]
#g(51)[Fie alfabetul $Sigma = {0..9, a..f}$. Este mulțimea limbajelor peste $Sigma$ numărabilă? Dar mulțimea limbajelor regulate peste $Sigma$?][#o4([nu, da], [da, da], [da, nu], [nu, nu])][a)][
  Ca la nr. 45: toate limbajele, nenumărabil; LR, numărabil (fiecare are o ER, un șir finit de simboluri).
]
#g(53)[Mulțimea tuturor cuvintelor care se găsesc pe toate paginile din internet formează un:][#o4([nu este limbaj independent de context], [limbaj regulat], [nu se poate preciza], [limbaj independent de context])][b)][
  Internetul are un număr *finit* de pagini, deci de cuvinte: limbaj finit, deci regulat. Oricât de mare, finit înseamnă regulat. (d e tot adevărat, dar grila vrea clasa cea mai mică.)
]
#g(62)[Fie alfabetul $Sigma = {0..9, a..f}$. Este mulțimea limbajelor peste $Sigma$ numărabilă? Dar mulțimea reprezentărilor finite ale acestor limbaje?][#o4([nu, da], [da, da], [da, nu], [nu, nu])][a)][
  O reprezentare finită (ER, gramatică, automat) e un șir finit de simboluri dintr-un alfabet finit: sunt numărabil de multe. Limbajele sunt nenumărabil de multe ($2^(Sigma^*)$). Deci *majoritatea limbajelor nu au nicio reprezentare finită*. Vezi nr. 45, 51.
]
#g(72)[Fie $L_1, L_2$ două limbaje regulate. Ce se poate spune despre $L_3$, știind că $L_1 subset.eq L_3$ și $L_3 subset.eq L_2$?][#o4([nu există $L_3$ care să îndeplinească proprietățile date], [niciuna dintre celelalte variante], [$L_3 in "LR"$], [$L_1 = L_2 = L_3$])][b)][
  Un limbaj „prins” între două limbaje regulate poate fi oricum: $emptyset subset.eq {a^n b^n} subset.eq Sigma^*$, cu $emptyset$ și $Sigma^*$ regulate. Deci c) nu e obligatoriu, iar d) e fals în general. a) fals: $L_3 = L_1$ merge mereu (dacă $L_1 subset.eq L_2$). Regularitatea *nu* se moștenește prin incluziune.
]
#g(75)[Fie $L_1 = cal(L)(a^* b^*)$ și un limbaj $L_2$ astfel încât $L_2 subset.eq L_1$. Care afirmație este întotdeauna adevărată?][#o4([$L_2 = L_1$], [$L_2 in "LR"$], [nu se poate spune nimic], [$L_2 in "LIC"$])][c)][
  $L_1$ e *infinit*, deci submulțimile lui pot fi orice: ${a^n b^n} subset.eq a^* b^*$ (LIC, nu LR), ${a^n b^n | n "prim"}$ (nici LIC). Compară cu nr. 36, unde $L_1$ era finit.
]
#g(144)[Mulțimea limbajelor independente de context peste un alfabet $Sigma = {i}$ este:][#o4([nu se poate afirma nimic], [finită], [nenumărabilă], [infinit numărabilă])][d)][
  Infinită: ${i}, {i i}, {i i i}, …$ sunt toate LIC (finite). Numărabilă: fiecare LIC are o gramatică (text finit), deci sunt cel mult numărabil de multe. (Toate limbajele peste ${i}$ ar fi nenumărabile.)
]
#g(149)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Dacă $overline(L)$ este un limbaj infinit, atunci $L$ este finit.
  - Orice limbaj regulat infinit conține un limbaj regulat.
][#o4([Adevărat, Fals], [Fals, Adevărat], [Fals, Fals], [Adevărat, Adevărat])][b)][
  *Prima falsă:* cuvintele de lungime pară și complementul lor (lungime impară) sunt ambele infinite. *A doua adevărată* (banal): orice limbaj conține $emptyset$ și pe el însuși, ambele regulate aici.
]
#g(155)[Fie $Sigma = {a, b}$ și $K = {L subset.eq Sigma^* | a b b a in L}$. În raport cu care dintre operații $K$ *nu* este închisă?][#o4([reuniune], [Kleene star], [intersecție], [complementare])][d)][
  Dacă $a b b a in L_1, L_2$: e și în $L_1 union L_2$, $L_1 inter L_2$ și în $L_1^* supset.eq L_1$. Dar complementul lui $L$ *nu* conține $a b b a$, deci iese din $K$. (Compară cu grila 2 din cursul 12, unde întrebarea era la fel, cu $b a a b$.)
]
#g(161)[Mulțimea limbajelor care *nu* sunt regulate peste $Sigma = {a, b}$ este:][#o4([infinit numărabilă], [nenumărabilă], [finită], [nu se poate afirma nimic])][b)][
  Toate limbajele: nenumărabile. Cele regulate: numărabile. Dacă și cele neregulate ar fi numărabile, reuniunea (toate limbajele) ar fi numărabilă: contradicție. Deci aproape toate limbajele sunt neregulate. Aceeași idee peste ${a}$ (nr. 166): toate limbajele sunt nenumărabile.
]
#g(171)[Fie $Sigma = {0, 1}$ și $K = {L subset.eq Sigma^* | 0 0 1 in L}$. În raport cu care dintre operații $K$ *nu* este închisă?][#o4([concatenare], [Kleene star], [intersecție], [reuniune])][a)][
  ${0 0 1} dot {0 0 1} = {0 0 1 0 0 1}$, care nu conține cuvântul $0 0 1$ (îl conține ca *factor*, dar ca *element* nu). Steaua păstrează $L subset.eq L^*$, iar reuniunea și intersecția păstrează un element comun.
]
#g(179)[Fie $Sigma$ un alfabet oarecare, $Y = {L in 2^(Sigma^*) | forall w in L, exists M in "AFD", cal(L)(M) = {w}}$. Alegeți afirmația corectă:][#o4([$Y subset.eq "LR"$], [$"LR" subset.eq Y$], [$forall L in Y$, $L$ este Turing decidabil], [$Y subset.eq "LIC"$])][b)][
  Pentru *orice* cuvânt $w$, ${w}$ e finit, deci are AFD. Condiția e mereu adevărată, deci $Y = 2^(Sigma^*)$, toate limbajele. Atunci $"LR" subset.eq Y$ e adevărat, iar a), c), d) sunt false (în $Y$ sunt și limbaje ne-LIC, chiar nedecidabile). Capcana: „pentru fiecare cuvânt există un automat” nu înseamnă „există un automat pentru tot limbajul”.
]
#g(180)[Fie $Sigma = {0, 1}$ și $K = {L subset.eq Sigma^* | 1 0 1 in L}$. În raport cu care dintre operații $K$ este închisă?][#o4([diferență], [concatenare], [reuniune], [complement])][c)][
  Reuniunea păstrează $1 0 1$. Diferența $L without L = emptyset$ îl pierde; concatenarea ${1 0 1}{1 0 1} = {1 0 1 1 0 1}$ îl pierde; complementul îl pierde mereu. Vezi nr. 155, 171.
]
#g(204)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Mulțimea limbajelor generate de toate expresiile regulate este echivalentă cu mulțimea limbajelor regulate acceptate de toate automatele push-down.
  - $forall L in "LR"$ infinit, se poate scrie o expresie regulată pentru orice submulțime a lui $L$.
][#o4([Fals, Fals], [Adevărat, Fals], [Fals, Adevărat], [Adevărat, Adevărat])][b)][
  *Prima adevărată:* ER generează exact LR; APD-urile acceptă LIC, iar dintre acestea cele *regulate* sunt tot LR. (Atenție la cuvântul „regulate” din enunț.) *A doua falsă:* $a^n b^n subset.eq Sigma^*$ nu are ER.
]
#g(215)[Fie $Sigma$ un alfabet și $L$ un limbaj peste $Sigma$. Care este valoarea de adevăr a afirmației $L_1 = L union Sigma^* => L_1 in "LR"$?][#o4([adevărat doar dacă $L = emptyset$], [adevărat doar dacă $L$ este finit], [fals], [adevărat pentru orice $L$])][d)][
  $L subset.eq Sigma^*$, deci $L union Sigma^* = Sigma^*$, regulat, oricât de „urât” ar fi $L$. Reuniunea cu un regulat *poate* da regulat.
]
#g(218)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Mulțimea limbajelor regulate peste $Sigma = {a}$ este finită.
  - $emptyset^* = emptyset$.
][#o4([Adevărat, Fals], [Fals, Fals], [Adevărat, Adevărat], [Fals, Adevărat])][b)][
  *Prima falsă:* ${a}, {a a}, {a a a}, …$ sunt o infinitate de limbaje regulate (numărabilă). *A doua falsă:* $emptyset^* = {e}$.
]
#g(227)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Mulțimea limbajelor generate de toate expresiile regulate este echivalentă cu mulțimea limbajelor acceptate de toate automatele push-down.
  - $forall L in "LR"$, se poate scrie o expresie regulată pentru una dintre submulțimile lui $L$.
][#o4([Adevărat, Adevărat], [Adevărat, Fals], [Fals, Fals], [Fals, Adevărat])][d)][
  *Prima falsă:* ER $->$ LR, APD $->$ LIC, iar $"LR" != "LIC"$. (Compară cu nr. 204, unde era „limbaje *regulate* acceptate de APD”, și deci adevărată.) *A doua adevărată:* $emptyset$ sau $L$ însuși au ER. „Una dintre” $!=$ „orice”.
]
#g(235)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Se poate scrie o infinitate de expresii regulate pentru $L = {w in {0, 1}^* | w = w^R}$.
  - Se poate scrie o infinitate de gramatici independente de context pentru $L = {w in {0, 1}^* | w = w^R}$.
][#o4([Fals, Adevărat], [Fals, Fals], [Adevărat, Fals], [Adevărat, Adevărat])][a)][
  Palindroamele nu sunt regulate: *nicio* ER. Sunt LIC: o gramatică, deci o infinitate.
]
#g(285)[Fie $L$ reuniunea unui număr infinit numărabil de limbaje regulate. Alegeți varianta care este întotdeauna adevărată.][#o4([nu se poate afirma nimic], [$L$ este Turing decidabil], [$L$ poate să nu fie Turing acceptat], [$L$ este Turing acceptat])][c)][
  Orice limbaj $L = union.big_(w in L) {w}$ e o reuniune numărabilă de limbaje cu un cuvânt (regulate). Deci $L$ poate fi orice, inclusiv un limbaj care nu e Turing acceptat. LR (și LIC) sunt închise doar la reuniuni *finite* (vezi nr. 39).
]
#g(291)[Fie $J = {L subset.eq {a, b}^* | |L^*| < infinity}$. Valoarea $sum_(L in J) |L|$ este:][#o4([$infinity$], [0], [1], [2])][c)][
  $L^*$ e finit doar dacă $L$ nu are niciun cuvânt nevid (altfel $w, w w, w w w, …$ sunt infinit de multe). Deci $J = {emptyset, {e}}$, iar $|emptyset| + |{e}| = 0 + 1 = 1$.
]
#g(298)[Fie $J = {L subset.eq {a, b}^* | |L^*| < infinity}$. Valoarea $sum_(L in J) |L^*|$ este:][#o4([$infinity$], [2], [0], [1])][b)][
  Ca la nr. 291, $J = {emptyset, {e}}$, iar $emptyset^* = {e}^* = {e}$: $1 + 1 = 2$.
]
#g(321)[Fie $J = {L "limbaj peste" Sigma = {a, b, c} | L dot L^* = L^*}$. Care este cardinalul mulțimii $P = {w in {a, b, c}^* | forall L in J, w in L}$?][#o4([0], [2], [1], [3])][c)][
  $L L^* = L^+$, iar $L^+ = L^*$ exact când $e in L^+$, adică $e in L$. Deci $J$ = limbajele care conțin $e$. Cuvintele comune tuturor: doar $e$ (pentru orice $w != e$, ${e} in J$ nu îl conține). $|P| = 1$.
]
#g(324)[Fie $L_1$ și $L_2$ limbaje neregulate. Alegeți varianta care este întotdeauna adevărată.][#o4([există limbajele regulate $R_1$ și $R_2$ a.î. $R_1 subset.eq L_1 subset.eq R_2$], [$L_1 inter L_2$ nu este regulat], [$L_1 union L_2$ nu este regulat], [nicio variantă])][a)][
  Banal: $R_1 = emptyset$, $R_2 = Sigma^*$. b) fals: $L$ și $overline(L)$ dau intersecția $emptyset$; c) fals: reuniunea lor e $Sigma^*$.
]
#g(328)[Fie $L$ un limbaj și $L' = {w w | w in L}$. Alegeți varianta care este întotdeauna adevărată.][#o4([$L'$ nu este regulat], [$L' = L L$], [nicio variantă], [$L'$ este regulat])][c)][
  $L = {a}$ dă $L' = {a a}$, regulat; $L = {a, b}^*$ dă ${w w}$, nici LIC. Deci nici a), nici d) nu sunt sigure. b) fals în general (nr. 60).
]
