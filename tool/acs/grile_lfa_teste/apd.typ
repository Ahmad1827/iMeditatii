#import "tpl.typ": *

#g(38)[Fie (APD-ul) $M = (K, Sigma, Gamma, Delta, s, F)$. Alegeți varianta corectă:][#o4([$|Sigma| = |Gamma|$], [niciuna dintre celelalte variante], [$Sigma = Gamma$], [$|Sigma| >= |Gamma|$])][b)][
  Alfabetul de intrare $Sigma$ și alfabetul stivei $Gamma$ sunt *independente*: de exemplu pentru $a^n b^n$, $Sigma = {a, b}$ și $Gamma = {A}$ (sau $Gamma = {A, B, Z}$). Nicio relație între ele nu e obligatorie.
]
#g(91)[Fie $L = {w in {0, 1}^* | w "de forma" u u}$. Alegeți varianta corectă:][#o4([nu se poate construi un APD pentru $L$], [$L$ este finit], [se poate construi un APD determinist pentru $L$], [nicio variantă])][a)][
  $L$ e limbajul copiei (nr. 17), care nu e LIC; APD-urile acceptă exact LIC, deci nu există APD (nici determinist, nici nedeterminist).
]
#g(97)[Fie $M$ un APD care, indiferent de lungimea șirului de intrare, nu poate avea mai mult de 176 de simboluri pe stivă la un moment dat. Alegeți varianta corectă:][#o4([$L(M)$ este independent de context, dar nu regulat], [$L(M)$ nu este independent de context], [niciuna dintre celelalte variante], [$L(M)$ este regulat])][d)][
  O stivă mărginită are un număr *finit* de conținuturi posibile ($sum_(i <= 176) |Gamma|^i$). Putem pune conținutul stivei în stare: perechile (stare, stivă) sunt finit multe, deci avem un automat finit. Stiva ajută doar dacă poate crește nelimitat.
]
#g(102)[Fie un APD nedeterminist cu $n$ stări. Alegeți varianta corectă:][#o4([există un APD determinist cu $2^n$ stări care acceptă același limbaj], [există limbaje independente de context care nu sunt acceptate de APD deterministe], [există un APD determinist cu cel puțin $2^n$ stări care acceptă același limbaj], [există un APD determinist cu cel mult $2^n$ stări care acceptă același limbaj])][b)][
  La automatele finite, AFN $equiv$ AFD (construcția submulțimilor). La automatele cu stivă *nu*: APD-urile deterministe acceptă o clasă strict mai mică decât LIC. Exemplu: palindroamele pare ${w w^R}$ sunt LIC, dar niciun APD determinist nu „știe” unde e mijlocul. Construcția submulțimilor nu merge, pentru că ramurile nedeterministe au *stive diferite*. Variantele a), c), d) copiază greșit rezultatul de la AFN.
]
#g(114)[Fie $L = {w in {a, b, c}^* | \#_a (w) = \#_b (w) = \#_c (w)}$. Alegeți varianta corectă:][#o4([nu se poate construi un APD determinist pentru $L$], [$L$ este finit], [nicio variantă], [se poate construi un APD determinist pentru $L$])][a)][
  $L inter a^* b^* c^* = {a^n b^n c^n}$, care nu e LIC; LIC e închisă la intersecția cu un regulat, deci $L$ nu e LIC și nu are niciun APD (nici nedeterminist, cu atât mai puțin determinist). Varianta a) e adevărată (chiar mai mult decât spune).
]
#g(133)[Fie $L = {w in {a, b}^* | w = w^R and \#_a (w) = \#_b (w)}$, limbajul palindroamelor peste ${a, b}$ care conțin un număr egal de $a$-uri și $b$-uri. Alegeți varianta corectă:][#o4([$L$ poate fi generat de o GIC, dar nu există niciun APD care să-l accepte], [$L$ nu poate fi generat de o GIC și nu poate fi acceptat de un APD], [$L$ poate fi acceptat de un APD, dar nu poate fi generat de o GIC], [$L$ poate fi generat de o GIC și acceptat de un APD])][b)][
  Palindroamele sunt LIC, cuvintele cu $\#_a = \#_b$ sunt LIC, dar *intersecția* a două LIC nu e neapărat LIC. Aici: $L inter a^* b^* a^* = {a^n b^(2n) a^n}$, care nu e LIC (trei blocuri legate); cum LIC e închisă la intersecția cu un limbaj regulat, nici $L$ nu e LIC. \
  a) și c) sunt imposibile prin definiție: GIC și APD descriu *exact aceeași* clasă (LIC), deci un limbaj are ori ambele, ori niciuna.
]
#g(152)[Fie $Y = {cal(L)(M) | M = (K, Sigma, Gamma, Delta, s, F) in "APD", |Gamma| = 1}$. Alegeți afirmația corectă:][#o4([$exists L in "LIC", L in.not Y$], [$forall L in Y, L in "LR"$], [mulțimea $Y$ e finită], [$exists L in "LR", L in.not Y$])][a)][
  Cu un singur simbol de stivă, stiva e doar un *contor* (contează doar înălțimea). Poate recunoaște $a^n b^n$ (deci b) e fals), orice limbaj regulat (ignoră stiva, deci d) e fals), și o infinitate de limbaje (c fals). Dar nu poate recunoaște ${w c w^R | w in {a, b}^*}$: trebuie memorată *ordinea* literelor, nu doar numărul lor. Deci există LIC care nu sunt în $Y$.
]
#g(191)[Fie $L = {w in {0, 1}^* | w "de forma" u u^R u}$. Alegeți varianta corectă:][#o4([nicio variantă], [$L$ este finit], [nu se poate construi un APD pentru $L$], [se poate construi un APD determinist pentru $L$])][c)][
  Primul $u$ trebuie comparat și cu $u^R$ (ordinea inversă, ce poate stiva), și cu ultimul $u$ (aceeași ordine, ce *nu* poate stiva, după ce a consumat-o). Ca ${w w}$, nu e LIC: lema de pompare LIC cu $u = 0^n 1^n$, $w = 0^n 1^n 1^n 0^n 0^n 1^n$. Deci niciun APD.
]
#g(195)[Câte automate push-down se pot scrie pentru $L = {a}$?][#o4([4], [niciunul], [1], [o infinitate])][d)][
  Ca la automatele finite: odată ce există unul, poți adăuga stări sau simboluri de stivă inutile. Orice LIC are o infinitate de APD-uri.
]
#g(208)[Fie un automat $M = (K, Sigma, Gamma, Delta, s, F)$ și $cal(L)(M) in.not "LR"$. Care dintre afirmații este mereu adevărată?][#o4([$|Sigma| = |Gamma|$], [$|Gamma| > 0$], [$F subset K$], [$|K| dot |Sigma| = |Delta|$])][b)][
  Dacă $Gamma = emptyset$, APD-ul nu poate pune nimic pe stivă, deci e un automat finit și limbajul ar fi regulat. Cum $cal(L)(M)$ nu e regulat, stiva e folosită: $|Gamma| > 0$. \
  c) e adevărat pentru *orice* APD (dacă $subset$ înseamnă $subset.eq$), dar nu are legătură cu ipoteza; cheia testului (o singură variantă) a ales b). a) și d) false.
]
#g(219)[Fie un automat $M = (K, Sigma, Gamma, Delta, s, F)$. Care dintre afirmații este mereu adevărată? (mai multe răspunsuri)][#o4([$|Gamma| > 0$], [$|F| >= |K| => s in F$], [$|F| != 0 => |Delta| > 0$], [$F subset K$])][b), d)][
  b) $F = K$, deci $s in F$. d) prin definiție. a) fals în general: un APD poate avea $Gamma = emptyset$ (acceptă atunci un limbaj regulat; vezi nr. 208, unde ipoteza „nu e regulat” o face adevărată). c) fals: o stare finală fără tranziții.
]
#g(249)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Orice LIC poate fi acceptat de un APD cu o singură stare finală care acceptă cu stiva vidă.
  - Intersecția a două limbaje independente de context nu este niciodată un limbaj independent de context.
][#o4([Fals, Fals], [Fals, Adevărat], [Adevărat, Fals], [Adevărat, Adevărat])][c)][
  *Prima adevărată:* construcția din curs (gramatică $->$ APD) dă un APD cu două stări, $p$ inițială și $q$ singura finală, care acceptă cu stiva vidă: pune $S$, apoi expandează neterminale și potrivește terminale. *A doua falsă:* LIC nu e *închisă* la intersecție, dar intersecția *poate* fi LIC ($L inter L = L$, sau $L inter Sigma^*$).
]
#g(271)[Fie $L$ un limbaj acceptat de un automat cu un număr finit de stări și un contor care poate fi incrementat, decrementat și testat la 0. Cum este $L$ în cel mai strict sens?][#o4([independent de context], [nu se poate afirma nimic], [nu este independent de context], [Turing decidabil])][a)][
  Un contor e o stivă cu un singur simbol (plus un marcaj de fund pentru testul la 0): automatul e un APD, deci $L$ e LIC (vezi nr. 152). Cu *două* contoare s-ar ajunge la puterea unei MT.
]
#g(279)[Fie $L = {a^n b^n a^m b^m | n = m}$. Alegeți afirmația care este întotdeauna adevărată.][#o4([orice APD care acceptă $L$ are minim 4 stări], [nicio afirmație nu este adevărată], [se poate construi un APD cu 2 stări care acceptă $L$], [nu se poate construi niciun APD care acceptă $L$])][d)][
  Cu $n = m$: $L = {a^n b^n a^n b^n}$, patru blocuri egale, nu e LIC (pompare: $v y$ atinge cel mult două blocuri vecine). Deci niciun APD. Fără condiția $n = m$ (nr. 190) ar fi LIC.
]
#g(293)[Fie $L = emptyset$ și un APD $D$ ce acceptă $L$. Alegeți varianta care este întotdeauna adevărată.][#o4([$D$ are cel puțin o stare finală], [$D$ poate avea toate stările finale], [$D$ nu poate avea nicio stare finală], [$D$ poate avea doar o stare])][d)][
  O singură stare, nefinală, fără tranziții: acceptă $emptyset$. a) și c) false: poate avea sau nu stări finale (de exemplu o stare finală inaccesibilă). b) fals: dacă și starea inițială e finală, $(s, e, e)$ e o configurație de acceptare (stivă vidă, stare finală), deci $e in L$. Același raționament la AFN (nr. 295).
]
#g(314)[Fie $L in "LIC"$ și $|L| > 0$. Care este numărul minim de tranziții al unui APD care acceptă $L$?][#o4([1], [0], [3], [2])][b)][
  Pentru $L = {e}$: o stare, inițială și finală, fără tranziții; acceptă $e$ cu stiva vidă. Deci minimul (peste toate LIC nevide) e 0. Spre deosebire de AFD (nr. 327), APD-ul are relație de tranziție, nu funcție totală.
]
#g(319)[Care este numărul minim de stări al unui APD pentru $L = {a}$?][#o4([0], [2], [1], [3])][b)][
  Cu o singură stare $s$: ea trebuie să fie finală (ca să accepte $a$) și e inițială, deci configurația inițială $(s, e, e)$ ar accepta și $e$. Deci trebuie două stări: $s$ nefinală, $f$ finală, $(s, a, e) -> (f, e)$.
]
#g(320)[Fie $L = {a^n b^n a^m b^m | n, m >= 0}$. Alegeți afirmația care este întotdeauna adevărată.][#o4([se poate construi un APD cu 2 stări care acceptă $L$], [orice APD care acceptă $L$ are minim 4 stări], [nicio afirmație nu este adevărată], [nu se poate construi niciun APD care acceptă $L$])][a)][
  $L$ e LIC ($S -> A A$, $A -> a A b | e$), iar construcția din curs GIC $->$ APD dă mereu un APD cu *2 stări* ($p$ pune $S$ pe stivă și trece în $q$; în $q$ se expandează neterminalele și se potrivesc terminalele). Compară cu nr. 279 ($n = m$, nu e LIC).
]
