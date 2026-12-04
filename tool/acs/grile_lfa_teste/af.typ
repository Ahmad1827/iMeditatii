#import "tpl.typ": *

#g(8)[Câte AFD pentru $L = emptyset$, $|Sigma| = 4$ se pot construi?][#o4([niciunul], [unul], [o infinitate], [nicio variantă])][c)][
  Orice automat fără stări finale acceptă $emptyset$, oricâte stări ar avea; putem adăuga oricâte stări (inaccesibile sau nu). Pentru *orice* limbaj regulat există o infinitate de AFD; unic este doar AFD-ul *minimal* (până la redenumirea stărilor).
]
#g(11)[Fie $L_1$ cu AFN-ul $M_1 = (K_1, Sigma_1, Delta_1, s_1, F_1)$ și $L_2$ cu AFN-ul $M_2 = (K_2, Sigma_2, Delta_2, s_2, F_2)$. Știind că $L_1 subset.eq L_2$, $K_1 = K_2$, $Sigma_1 = Sigma_2$ și $|Sigma_1| > 1$, care dintre următoarele variante este adevărată?][#o4([nu există o relație între $Delta_1$ și $Delta_2$], [nu există $L_1, L_2$ care să satisfacă cerințele], [$Delta_1 subset.eq Delta_2$], [$F_1 = F_2$])][a)][
  Incluziunea limbajelor nu spune nimic despre cum sunt construite automatele: același limbaj are multe automate diferite. De exemplu $L_1 = emptyset$ cu $F_1 = emptyset$ și orice $Delta_1$, iar $M_2$ cu alte tranziții. Deci nici c), nici d) nu sunt obligatorii, iar b) e fals (exemplul de mai sus).
]
#g(13)[Fie $L$ un limbaj independent de context finit. Selectați varianta adevărată.][#o4([există cel mult o gramatică care generează acest limbaj], [nu se poate construi niciun automat pentru acest limbaj], [nu se poate scrie o expresie regulată pentru acest limbaj], [există cel puțin un AFD ce acceptă acest limbaj])][d)][
  Orice limbaj *finit* e regulat (reuniune finită de cuvinte), deci are AFD și ER. a) fals: un limbaj are o infinitate de gramatici (adaugi neterminale inutile).
]
#g(16)[Câte AFD pentru $L = cal(L)(0^*)$, $Sigma = {0, 1}$ se pot construi?][#o4([nicio variantă], [o infinitate], [unul], [niciunul])][b)][
  Ca la orice limbaj regulat: un AFD minimal (2 stări: una finală cu bucla pe 0, una „moartă”), dar oricâte AFD echivalente cu stări în plus.
]
#g(24)[Câte stări are AFD-ul minim pentru $L = {a}$, $Sigma = {a, b}$?][#o4([una], [două], [trei], [patru])][c)][
  Starea inițială $q_0$ (am citit $e$), $q_1$ finală (am citit exact $a$) și o stare „moartă” $q_m$ (orice altceva: $b$, $a a$, …). AFD-ul trebuie să fie *complet* ($delta$ funcție totală), deci starea moartă se numără. Cele trei sunt distinguibile: $e$ separă $q_1$ de celelalte, $a$ separă $q_0$ de $q_m$.
]
#g(26)[Fie $T = {L | L in "LR"}$ și $L in T$, $M_1 = (K_1, Sigma_1, delta_1, s_1, F_1)$ un AFD pentru $L$ și $M_2 = (K_2, Sigma_2, Delta_2, s_2, F_2)$ un AFN pentru $L$. Care afirmație este adevărată?][#o4([$|Delta_2| = |Sigma_2| dot |K_2|$], [$|K_2| <= |K_1|$ dacă $L$ este infinit], [$0 < |Delta_2| < infinity$], [numărul de tranziții din $M_1 >= |K_1|$])][d)][
  În AFD, $delta : K times Sigma -> K$ e funcție *totală*: exact $|K_1| dot |Sigma_1| >= |K_1|$ tranziții (alfabetul are măcar o literă). \
  a) un AFN are oricâte tranziții (și pe $e$ sau pe cuvinte). b) un AFN poate avea mai multe stări decât un AFD pentru același limbaj (stări inutile). c) $|Delta_2| = 0$ e posibil: AFN-ul cu o stare și fără tranziții acceptă $emptyset$ sau ${e}$.
]
#g(31)[Pentru orice AFN cu $n$ stări și tranziții pe șiruri de lungime maxim 1, există un AFD în formă minimă care acceptă același limbaj cu:][#o4([cel mult $2^n$ stări], [cel puțin $log_2(n)$ stări], [cel mult $log_2(n)$ stări], [cel puțin $2^n$ stări])][a)][
  Construcția submulțimilor dă un AFD cu stări din $2^K$, deci cel mult $2^n$; minimizarea doar le reduce. b) fals: AFN cu $n$ stări pentru $emptyset$ are AFD minim cu 1 stare. d) fals din același motiv ($2^n$ e o limită superioară, atinsă doar în cazuri speciale).
]
#g(32)[Câte AFD pentru $L = cal(L)(a^*)$, $Sigma = {a}$ se pot construi?][#o4([niciunul], [nicio variantă], [o infinitate], [unul])][c)][
  Minimul are o stare (finală, cu bucla pe $a$), dar oricâte copii echivalente se pot adăuga. Vezi și nr. 8, 16.
]
#g(43)[Câte AFD pentru $L = emptyset$, $|Sigma| = 4$ se pot construi?][#o4([unul], [nicio variantă], [două], [niciunul])][b)][
  Răspunsul adevărat e „o infinitate” (nr. 8), dar nu e printre variante, deci „nicio variantă”. Citește mereu toate variantele: aceeași întrebare apare cu variante diferite.
]
#g(44)[Câte AFD pentru $L = {a}$, $|Sigma| = 3$ se pot construi?][#o4([niciunul], [nicio variantă], [o infinitate], [unul])][c)][
  Orice limbaj regulat are o infinitate de AFD; doar AFD-ul minim e unic.
]
#g(56)[Configurația unui AFD conține:][#o4([starea următoare și întregul șir de intrare], [starea curentă și șirul de intrare care a mai rămas de parcurs], [starea curentă și întregul șir de intrare], [starea curentă și șirul de intrare care a fost parcurs])][b)][
  Configurația e o pereche $(q, w) in K times Sigma^*$: starea curentă și *ce a mai rămas* de citit. Ce s-a citit deja nu mai contează (automatul nu are memorie în afară de stare). La APD se adaugă conținutul stivei: $(q, w, alpha)$.
]
#g(58)[Câte AFD pentru $L = cal(L)(0^*)$, $Sigma = {0, 1}$ se pot construi?][#o4([unul], [niciunul], [două], [nicio variantă])][d)][
  O infinitate (nr. 16), dar nu e printre variante.
]
#g(141)[Fie $M_1, M_2 in "AFD"$. Alegeți valorile de adevăr ale afirmațiilor:
  - Există un algoritm pentru a putea decide dacă $cal(L)(M_1) subset cal(L)(M_2)$.
  - Nu există un algoritm pentru a putea decide dacă $cal(L)(M_2) = (cal(L)(M_1) cal(L)(M_2))^*$.
][#o4([Adevărat, Fals], [Fals, Fals], [Fals, Adevărat], [Adevărat, Adevărat])][a)][
  Pentru limbaje regulate *aproape orice* întrebare e decidabilă: construiești automatul pentru $cal(L)(M_1) without cal(L)(M_2)$ (produs + complement) și verifici dacă e vid (accesibilitate în graf); egalitatea = două incluziuni. $(cal(L)(M_1) cal(L)(M_2))^*$ e tot regulat (închidere la concatenare și stea), deci egalitatea cu $cal(L)(M_2)$ se decide la fel. Prima adevărată, a doua falsă. (La LIC, egalitatea și incluziunea *nu* sunt decidabile.)
]
#g(142)[Care este numărul minim de stări finale ale unui AFN?][#o4([0], [o infinitate], [$|Sigma|$], [1])][a)][
  $F subset.eq K$ poate fi vidă (automatul acceptă $emptyset$). La fel la AFD (nr. 154) și nr. 70.
]
#g(148)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Un AFN care acceptă șirul vid trebuie să aibă starea inițială finală.
  - Dacă $L$ este un limbaj regulat, atunci orice limbaj inclus în $L$ este regulat.
][#o4([Adevărat, Adevărat], [Fals, Fals], [Fals, Adevărat], [Adevărat, Fals])][b)][
  *Prima falsă:* un AFN poate ajunge într-o stare finală pe tranziții cu $e$ (sau în modelul cursului, $(s, e, f) in Delta$), fără ca $s$ să fie finală. (La AFD ar fi adevărat.) *A doua falsă:* ${a^n b^n} subset.eq Sigma^*$ (vezi nr. 72, 75).
]
#g(192)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Este posibil ca un automat finit nedeterminist cu 2 stări să accepte limbajul $L = {e}$?
  - Este posibil ca un automat finit nedeterminist cu 3 stări să accepte limbajul $L = emptyset$?
][#o4([Adevărat, Adevărat], [Fals, Adevărat], [Adevărat, Fals], [Fals, Fals])][a)][
  *Prima:* $s$ finală, plus o a doua stare inaccesibilă (sau o stare „moartă” fără tranziții de întoarcere): acceptă doar $e$. *A doua:* 3 stări, $F = emptyset$. Numărul de stări al unui AFN nu e fixat de limbaj, doar *minimul* e.
]
#g(197)[Fie un automat $M = (K, Sigma, delta, s, F)$ cu $|delta|$ = numărul de tranziții. Care dintre afirmații este mereu adevărată? (mai multe răspunsuri)][#o4([$|K| dot |Sigma| = |delta|$], [$F subset K$], [$|F| = 0 => |delta| = 0$], [$|F| != 0$])][a), b)][
  Notația cu $delta$ (funcție) înseamnă AFD: $delta : K times Sigma -> K$ e definită pe *fiecare* pereche, deci $|delta| = |K| dot |Sigma|$. $F subset K$ (în notația cursului $subset$ înseamnă incluziune, posibil egală). c) fals: un AFD fără stări finale are tot $|K| dot |Sigma|$ tranziții. d) fals: $F$ poate fi vidă.
]
#g(205)[Care este numărul minim de tranziții ale automatului finit determinist pentru $L = {w in {a, b}^* | w "începe cu" a}$?][#o4([4], [2], [6], [3])][c)][
  AFD-ul minim are 3 stări: inițială, „am început cu $a$” (finală, bucle pe $a$, $b$) și „am început cu $b$” (moartă, bucle pe $a$, $b$). AFD complet: $3 dot 2 = 6$ tranziții. La AFN (nr. 213) starea moartă dispare.
]
#g(211)[Fie un automat $M = (K, Sigma, Delta, s, F)$. Care dintre afirmații este mereu adevărată? (mai multe răspunsuri)][#o4([$|F| >= |K| => s in F$], [$F subset K$], [$|F| != 0 => |Delta| > 0$], [$|K| dot |Sigma| = |Delta|$])][a), b)][
  a) $F subset.eq K$ și $|F| >= |K|$ înseamnă $F = K$, deci și $s in F$. b) prin definiție. c) fals: o singură stare, finală, fără tranziții (acceptă ${e}$). d) fals: $Delta$ (relație) are oricâte tranziții; doar la AFD ($delta$) e $|K| dot |Sigma|$.
]
#g(213)[Care este numărul minim de tranziții ale automatului finit nedeterminist pentru $L = {w in {0, 1}^* | w "începe cu" 0}$?][#o4([4], [3], [1], [2])][b)][
  $s attach(->, t: 0) f$, iar în $f$ (finală) buclele $f attach(->, t: 0) f$, $f attach(->, t: 1) f$: 3 tranziții. Fără starea moartă, pentru că AFN-ul poate „bloca”. Compară cu nr. 205 (AFD: 6).
]
#g(214)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Orice limbaj regulat finit este și independent de context.
  - Există limbaje regulate care sunt acceptate de automate finite nedeterministe, dar nu sunt acceptate de automate finite deterministe.
][#o4([Adevărat, Adevărat], [Fals, Fals], [Fals, Adevărat], [Adevărat, Fals])][d)][
  *Prima adevărată:* $"LR" subset "LIC"$. *A doua falsă:* AFN $equiv$ AFD (construcția submulțimilor). Diferența apare doar la automatele cu stivă (nr. 102).
]
#g(222)[Fie $M = ({s}, Sigma, delta, s, {s})$ un AFD. Fie $M' = (K', Sigma, delta', s', F')$ un AFD cu proprietatea că $forall w in Sigma^*$, $(s, w) tack.r^*_M (s, e) => exists f' in F'$, $(s', w) tack.r^*_(M') (f', w)$. Câte automate $M'$ pot exista?][#o4([$|Sigma| dot 2^(|K|) + 1$], [niciunul], [$|Sigma|^(|K|^2 + 1)$], [o infinitate])][d)][
  $M$ are o singură stare, inițială și finală, deci acceptă $Sigma^*$ și premisa e adevărată pentru orice $w$. Concluzia, scrisă literal, cere $(s', w) tack.r^* (f', w)$: din $s'$ să ajungi într-o stare finală *fără să consumi nimic*, adică $s' in F'$. Oricum ai citi-o (și varianta „intenționată”, $M'$ acceptă tot $Sigma^*$), există o infinitate de AFD-uri $M'$ (adaugi stări). 
]
#g(223)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Pentru orice limbaj regulat se poate scrie o infinitate de automate finite deterministe.
  - Pentru orice automat finit nedeterminist există o infinitate de expresii regulate echivalente.
][#o4([Adevărat, Adevărat], [Fals, Adevărat], [Fals, Fals], [Adevărat, Fals])][a)][
  Ambele: o reprezentare se poate oricând „umfla” (stări inutile; $union emptyset$ în ER).
]
#g(234)[Care este numărul minim de stări ale automatului finit nedeterminist pentru $L = {w in {0, 1}^* | w "începe cu" 1}$?][#o4([3], [1], [2], [4])][c)][
  $s attach(->, t: 1) f$, $f$ finală cu bucle pe 0 și 1. Cu o singură stare n-ar merge: ea ar trebui să fie finală (pentru $1 in L$) și inițială, deci ar accepta $e$. AFD-ul ar avea 3 (cu starea moartă).
]
#g(295)[Fie $L = emptyset$ și un AFN $D$ ce acceptă $L$. Alegeți varianta care este întotdeauna adevărată.][#o4([$D$ poate avea doar o stare], [$D$ nu poate avea nicio stare finală], [$D$ poate avea toate stările finale], [$D$ are cel puțin o stare finală])][a)][
  O stare nefinală e suficientă. b) fals: o stare finală inaccesibilă nu strică nimic. c) fals: starea inițială finală acceptă $e$. d) fals: $F = emptyset$ e posibil.
]
#g(308)[Fie $M = (K, {0, 1}, Delta, s_0, F)$ un AFN a.î. $cal(L)(M) = {0, 1}^*$. Alegeți varianta care este întotdeauna adevărată.][#o4([$F = emptyset$], [$|Delta| = 2$], [nicio variantă], [$F = K$])][c)][
  $F = emptyset$ ar da $emptyset$. $|Delta| = 2$ e doar cazul minim (o stare finală cu două bucle); pot fi oricâte tranziții. $F = K$ nu e obligatoriu: poți avea o stare nefinală în plus (inaccesibilă sau din care nu se blochează nimic). La fel la AFD (nr. 326).
]
#g(317)[Fie $m, n in NN^*$ și $M = (K, Sigma, delta, s, F)$ un AFD cu $K = {q_(i j) | i = overline(0\, m - 1), j = overline(0\, n - 1)}$, $Sigma = {a, b}$, $delta(q_(i j), a) = q_(((i+1) mod m) j)$, $delta(q_(i j), b) = q_(i ((j+1) mod n))$, $s = q_(00)$, $F = {q_(00)}$. Limbajul acceptat de $M$ este:][#o4([${w | \#_a (w) mod m != 0 and \#_b (w) mod n = 0}$], [${w | \#_a (w) mod m = 0 and \#_b (w) mod n = 0}$], [${w | \#_a (w) mod m != 0 and \#_b (w) mod n != 0}$], [${w | \#_a (w) mod m = 0 and \#_b (w) mod n != 0}$])][b)][
  Indicele $i$ numără $a$-urile modulo $m$, iar $j$ numără $b$-urile modulo $n$ (e automatul produs a două contoare). După $w$ ajungem în $q_(\#_a (w) mod m, \#_b (w) mod n)$, iar singura stare finală e $q_(00)$.
]
#g(325)[Care este numărul minim de stări al unui AFN pentru $L = {e}$?][#o4([3], [2], [0], [1])][d)][
  O stare, inițială și finală, fără tranziții. (Un AFD ar avea nevoie de 2, din cauza stării moarte.)
]
#g(326)[Fie $M = (K, {0, 1}, delta, s_0, F)$ un AFD a.î. $cal(L)(M) = {0, 1}^*$. Alegeți varianta care este întotdeauna adevărată.][#o4([nicio variantă], [$|delta| = 2$], [$F = emptyset$], [$F = K$])][a)][
  $|delta| = 2 |K|$, care e 2 doar dacă $|K| = 1$. $F = K$ nu e obligatoriu: o stare *inaccesibilă* poate fi nefinală. Toate stările *accesibile* trebuie însă să fie finale.
]
#g(327)[Fie $L in "LR"$ și $|L| > 0$. Care este numărul minim de tranziții al unui AFD care acceptă $L$?][#o4([1], [0], [3], [2])][a)][
  Un AFD are $|K| dot |Sigma| >= 1$ tranziții (alfabetul e nevid). Minimul 1 se atinge pentru $Sigma = {a}$, $L = a^*$: o stare finală cu o buclă. 0 e imposibil: $delta$ e totală.
]
