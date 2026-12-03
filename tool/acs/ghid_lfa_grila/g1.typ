#import "tpl.typ": *

= Grilele din cursul 12 (1–15)

Acoperă rezolvarea, alege, apoi citește explicația pentru *toate* variantele.

#grila(1)[
  Care sunt valorile de adevăr ale următoarelor propoziții:
  - $forall L in "LR"$, $L = L compose L$, deoarece clasa limbajelor regulate este închisă în raport cu operația de concatenare;
  - Un automat finit nedeterminist poate avea o infinitate de tranziții.
][
  #ops([adevărat, adevărat], [fals, adevărat], [fals, fals], [adevărat, fals])
][c][
  *Prima propoziție: falsă.* Un contraexemplu: $L = {a}$ e regulat, dar $L L = {a a} != L$. Închiderea la concatenare spune doar că $L L$ e *tot regulat*, nu că e *egal* cu $L$. Motivul („deoarece…”) e adevărat, dar nu demonstrează concluzia: e capcana tipică a propozițiilor cu „deoarece”.

  *A doua: falsă.* În definiția AFN, $Delta subset.eq K times Sigma^* times K$ e o relație *finită*. Chiar dacă $K times Sigma^* times K$ e infinită (fiindcă $Sigma^*$ e infinită), automatul alege doar un număr finit de tranziții. Un „automat” cu infinit de tranziții nu mai e automat finit.

  #variante(
    opt("a", false)[prima e falsă.],
    opt("b", false)[prima e falsă, iar a doua tot falsă.],
    opt("c", true)[ambele false.],
    opt("d", false)[prima nu e adevărată.],
  )
]

#grila(2)[
  Fie $Sigma = {a, b, c}$ și $L_(b a a b) = {L in 2^(Sigma^*) | b a a b in L}$. În raport cu care dintre următoarele operații este închisă mulțimea $L_(b a a b)$?
][
  #ops([diferență], [produs cartezian], [concatenare], [intersecție])
][d][
  $L_(b a a b)$ e o *familie* de limbaje: toate limbajele care conțin cuvântul $b a a b$. E închisă la o operație dacă, oricum ai lua limbaje din familie, rezultatul *conține și el* $b a a b$.

  #variante(
    opt("a", false)[$L without L = emptyset$ pentru orice $L$, iar $emptyset$ nu conține $b a a b$. Diferența *scoate* $b a a b$ ori de câte ori e în ambele.],
    opt("b", false)[$L_1 times L_2$ e o mulțime de *perechi* $(x, y)$, nu un limbaj peste $Sigma$, deci nu are cum să fie în $L_(b a a b) subset.eq 2^(Sigma^*)$.],
    opt("c", false)[${b a a b} dot {b a a b} = {b a a b b a a b}$, care nu conține $b a a b$. Concatenarea lipește cuvinte, deci poate „pierde” cuvântul.],
    opt("d", true)[dacă $b a a b in L_1$ și $b a a b in L_2$, atunci $b a a b in L_1 inter L_2$. Familia e închisă la intersecție (și la reuniune, deși reuniunea nu e printre variante).],
  )
]

#grila(3)[
  Fie $L = {a^i b^j c^k | 0 < i < j < k}$. Care dintre următoarele afirmații este adevărată?
][
  #ops([Nu se poate afirma nimic despre $L$], [$L$ este regulat], [$L$ nu este independent de context], [$L$ este independent de context, dar nu regulat])
][c][
  Trebuie comparate *trei* exponenți între ei ($i < j$ *și* $j < k$): e de familia lui $a^n b^n c^n$. O stivă poate verifica $i < j$, dar după ce a consumat contorul nu mai poate verifica și $j < k$.

  *Demonstrația cu lema de pompare pentru LIC.* Fie $n$ constanta lemei și $w = a^n b^(n+1) c^(n+2) in L$. Orice descompunere $w = u v x y z$ are $|v x y| <= n$, deci $v y$ atinge cel mult două blocuri vecine (blocul de $b$ are $n + 1 > n$ simboluri, deci nu poate atinge și $a$, și $c$).
  - Dacă $v y$ *nu are* $c$: pompăm cu $i = 2$. Dacă au crescut $b$-urile, numărul lor devine $>= n + 2$, deci $j >= k$. Dacă au crescut doar $a$-urile, numărul lor devine $>= n + 1 = j$. Contradicție.
  - Dacă $v y$ *are* $c$, atunci nu are $a$. Pompăm cu $i = 0$: $c$-urile scad la $<= n + 1$. Dacă $b$-urile au rămas $n + 1$, atunci $j >= k$; dacă au scăzut și ele, sunt $<= n = i$, deci $i >= j$. Contradicție.

  #variante(
    opt("a", false)[se poate afirma: tocmai am demonstrat că nu e LIC.],
    opt("b", false)[dacă nu e LIC, cu atât mai puțin e regulat.],
    opt("c", true)[demonstrat mai sus.],
    opt("d", false)[nu e LIC.],
  )
]

#grila(4)[
  Fie $M = (K, Sigma, delta, s, F)$ un AFD. Care este numărul de tranziții?
][
  #ops([$|K| dot |Sigma|$], [$|K|^(|Sigma|)$], [$|Sigma|^(|K|)$], [$2^(|K| + |Sigma|)$])
][a][
  $delta : K times Sigma -> K$ e o *funcție totală*: pentru *fiecare* pereche (stare, simbol) există *exact o* tranziție. Perechile sunt $|K times Sigma| = |K| dot |Sigma|$, deci și tranzițiile sunt atâtea.

  #variante(
    opt("a", true)[o tranziție pentru fiecare pereche.],
    opt("b", false)[$|K|^(|Sigma|)$ e numărul de moduri de a alege tranzițiile *dintr-o singură stare* (pentru fiecare simbol, o stare-destinație), nu numărul de tranziții.],
    opt("c", false)[$|Sigma|^(|K|)$ nu are o interpretare aici.],
    opt("d", false)[ar arăta ca numărul de submulțimi, care apare la determinizare ($2^(|K|)$ stări), nu la tranziții.],
  )

  #idee[Numărul de *AFD-uri diferite* (al funcțiilor $delta$) pe aceleași $K, Sigma$ este $|K|^(|K| dot |Sigma|)$. Nu le încurca.]
]

#grila(5)[
  Care dintre următoarele expresii regulate generează limbajul vid?
][
  #ops([$emptyset^*$], [$1^* emptyset$], [$1^*$], [$emptyset^*(emptyset union 0^*)$])
][b][
  Regula: $emptyset$ *concatenat* cu orice dă $emptyset$; $emptyset^*$ dă ${e}$.

  #variante(
    opt("a", false)[$emptyset^* = {e}$: steaua conține *întotdeauna* cuvântul vid. ${e}$ are un element, deci nu e vid.],
    opt("b", true)[$cal(L)(1^*) dot emptyset = {x y | x in 1^*, y in emptyset} = emptyset$: nu ai ce $y$ să alegi.],
    opt("c", false)[$1^* = {e, 1, 11, dots}$, infinit.],
    opt("d", false)[$emptyset^* = e$ și $emptyset union 0^* = 0^*$, deci totul e $e dot 0^* = 0^*$.],
  )
]

#grila(6)[
  Fie $M = (K, Sigma, delta, s, F) in "AFD"$ și $w in Sigma^*$. Se știe că $cal(L)(M) = {w}$ și $Y = {f in K | (s, w) scripts(tack.r)^* (f, e)}$. Care dintre următoarele afirmații este întotdeauna adevărată?
][
  #ops([$|w| > 0$], [$|F| = 1$], [$M$ are mai multe stări inițiale], [$|Y| = 1$])
][d][
  $Y$ = mulțimea stărilor în care se poate termina citirea lui $w$ pornind din $s$. Un AFD e *determinist*: pe un cuvânt dat există *un singur* calcul, deci se termină într-o *singură* stare. $|Y| = 1$ pentru orice $w$ și orice AFD; ipoteza $cal(L)(M) = {w}$ e doar ca să te încurce (ea spune în plus că acea stare e finală).

  #variante(
    opt("a", false)[$w = e$ e posibil: un AFD care acceptă doar ${e}$ are $s$ finală, iar orice simbol duce într-o stare capcană nefinală.],
    opt("b", false)[pot exista stări finale *inaccesibile* din $s$; ele nu schimbă limbajul. Deci $|F|$ poate fi oricât $>= 1$.],
    opt("c", false)[un AFD are, prin definiție, *o singură* stare inițială $s$.],
    opt("d", true)[determinism: exact o stare la finalul citirii.],
  )
]

#grila(7)[
  Fie $Sigma = {a, b, c, d}$ și $L = {w in Sigma^* | |w|_a mod 2 = 0, |w|_d mod 3 = 1, |w|_b = |w|_c}$. Cum este $L$ în cel mai strict sens?
][
  #ops([niciuna din variante], [LR], [LIC], [finit])
][c][
  Despărțim condițiile:
  - $|w|_a$ par și $|w|_d equiv 1 space (mod 3)$: informație mărginită (2 $dot$ 3 = 6 stări), deci un limbaj *regulat* $R$.
  - $|w|_b = |w|_c$: un *contor* (crește la $b$, scade la $c$; stiva cu un simbol, pe care îl pui sau îl scoți în funcție de semn). Limbajul $C$ e LIC.

  $L = C inter R$, iar LIC $inter$ LR e LIC. Deci $L$ e LIC.

  *Nu e regulat:* $L inter d b^* c^* = {d b^n c^n | n >= 0}$ (un $d$, zero $a$-uri, deci primele două condiții sunt îndeplinite). Dacă $L$ ar fi regulat, intersecția cu limbajul regulat $d b^* c^*$ ar fi regulată, dar $d b^n c^n$ nu e (pompare ca la $a^n b^n$).

  #variante(
    opt("a", false)[varianta c e corectă.],
    opt("b", false)[contorul pentru $|w|_b = |w|_c$ e nemărginit.],
    opt("c", true)[LIC, dar nu LR.],
    opt("d", false)[$d$, $d b c$, $d b b c c$, … sunt infinit de multe cuvinte în $L$.],
  )
]

#grila(8)[
  Fie $X$ mulțimea expresiilor regulate peste un alfabet nevid. Care dintre următoarele afirmații este adevărată?
][
  #ops([$X$ este închisă în raport cu operația de reverse], [$X in "LIC"$], [$|X| != |bb(N)|$], [Niciuna dintre variante])
][b][
  O ER e un *șir* de simboluri peste $Sigma union {(, ), union, *, emptyset}$. Deci $X$ e un limbaj, iar întrebarea e ce fel de limbaj.

  *$X$ e LIC:* e generat de gramatica $E -> emptyset | a | (E union E) | (E E) | E^*$ (câte o regulă $E -> a$ pentru fiecare $a in Sigma$).

  *$X$ nu e regulat:* parantezele trebuie să fie echilibrate. Cu regula $(E E)$ se construiesc $(a a)$, $((a a) a)$, $(((a a) a) a)$, …: $n$ paranteze deschise, apoi $a a)$, apoi de $n - 1$ ori $a)$. Intersectând $X$ cu limbajul regulat al șirurilor de forma „paranteze deschise, apoi $a a)$, apoi blocuri $a)$” rămâne exact această familie, în care numărul de paranteze deschise trebuie să fie egal cu cel de închise, ca la $a^n b^n$. Deci nu e regulat.

  #variante(
    opt("a", false)[inversul lui $(a union b)$, ca șir, este $) b union a ($, care nu e o ER corectă (începe cu o paranteză închisă).],
    opt("b", true)[gramatica de mai sus.],
    opt("c", false)[$X$ e o mulțime de șiruri finite peste un alfabet finit, deci numărabilă; și e infinită ($a, a^*, a^(**), dots$). Așa că $|X| = |bb(N)|$.],
    opt("d", false)[b e adevărată.],
  )
]

#grila(9)[
  Fie $G$ o gramatică independentă de context cu regulile:
  $ U -> X U X | S quad quad T -> X T X | X | e quad quad S -> a T b | b T S quad quad X -> a | b $
  Care dintre următoarele afirmații este adevărată?
][
  #ops([$T scripts(=>)^* X X$], [$T => a b a$], [$S scripts(=>)^* e$], [$X scripts(=>)^* a b a$])
][a][
  Diferența dintre $=>$ (*un* pas) și $scripts(=>)^*$ (*zero sau mai mulți* pași) decide grila.

  #variante(
    opt("a", true)[$T => X T X => X X$ (a doua oară $T -> e$). Doi pași, deci $T scripts(=>)^* X X$.],
    opt("b", false)[într-un *singur* pas, $T$ devine $X T X$, $X$ sau $e$; niciuna nu e $a b a$. Cu mai mulți pași ar merge ($T => X T X => X X X scripts(=>)^* a b a$), dar atunci se scrie $scripts(=>)^*$.],
    opt("c", false)[ambele reguli ale lui $S$ pun terminali ($a dots b$ sau $b dots$), deci orice cuvânt derivat din $S$ are lungime $>= 2$.],
    opt("d", false)[$X$ generează doar $a$ sau $b$, un simbol.],
  )
]

#grila(10)[
  Fie $R = (a b a^* union b^*)^*$. Care dintre următoarele afirmații este adevărată?
][
  #ops([$a in cal(L)(R)$], [$a a in cal(L)(R)$], [Există cel puțin un $b$ în fiecare șir din $cal(L)(R)$], [Niciuna dintre celelalte variante])
][d][
  Un cuvânt din $cal(L)(R)$ e o lipire de bucăți de forma $a b a^k$ sau $b^m$. Observă: *fiecare* $a$ apare fie ca primul simbol al unei bucăți $a b a^k$ (și atunci e *urmat imediat de* $b$), fie după un $a b$ (deci *precedat* de un $b$ undeva mai înainte în aceeași bucată).

  #variante(
    opt("a", false)[singurul $a$ ar trebui să fie începutul unei bucăți $a b a^k$, care are și un $b$. Imposibil.],
    opt("b", false)[primul $a$ ar începe o bucată $a b dots$, deci al doilea simbol ar fi $b$. Imposibil.],
    opt("c", false)[steaua conține $e$, care nu are niciun $b$. (Și fără $e$: $b^*$ dă tot $e$ ca bucată, deci $e in cal(L)(R)$.)],
    opt("d", true)[a, b, c sunt false.],
  )
]

#grila(11)[
  Care sunt valorile de adevăr ale următoarelor propoziții:
  - Se poate scrie cel puțin un automat cu stivă pentru orice limbaj regulat;
  - Nu se poate scrie o altă expresie regulată echivalentă cu $a(a union b)^* b$.
][
  #ops([adevărat, adevărat], [fals, adevărat], [fals, fals], [adevărat, fals])
][d][
  *Prima: adevărată.* Orice limbaj regulat are un AFD; un AFD e un APD care nu atinge stiva: fiecare tranziție $delta(p, a) = q$ devine $((p, a, e), (q, e))$. Stiva rămâne goală tot timpul, deci condiția „stivă goală la final” e mereu îndeplinită. (Și mai simplu: LR $subset$ LIC, iar LIC = limbajele acceptate de APD.)

  *A doua: falsă.* Orice ER are infinit de multe ER echivalente: $a(a union b)^* b union emptyset$, $a(a^* b^*)^* b$, $a (a union b)^* emptyset^* b$, …

  #variante(
    opt("a", false)[a doua e falsă.],
    opt("b", false)[prima e adevărată.],
    opt("c", false)[prima e adevărată.],
    opt("d", true)[adevărat, fals.],
  )
]

#grila(12)[
  Fie $Sigma$ un alfabet și $L subset.eq Sigma^*$, astfel încât $Sigma^* without L$ nu este regulat. Ce se poate spune despre $L$?
][
  #ops([Poate fi regulat, dar nu este întotdeauna], [Este întotdeauna regulat], [Nu este niciodată regulat], [Conține șiruri de lungime infinită])
][c][
  LR e închisă la complement. Dacă $L$ ar fi regulat, atunci și $overline(L) = Sigma^* without L$ ar fi regulat, contradicție. Deci $L$ *nu e niciodată* regulat.

  #variante(
    opt("a", false)[nu poate fi regulat (demonstrația de mai sus).],
    opt("b", false)[din contră.],
    opt("c", true)[contrapozitiva închiderii la complement.],
    opt("d", false)[orice cuvânt are lungime finită, prin definiție.],
  )

  #capcana[Pentru LIC raționamentul *nu* merge: LIC nu e închisă la complement. Dacă $overline(L)$ nu e LIC, $L$ poate fi totuși LIC (ex. $L = overline({w w})$ e LIC, $w w$ nu e).]
]

#grila(13)[
  Fie $G$ o gramatică cu regulile:
  $ S -> 0 S | S_1 quad quad S_1 -> S_1 1 | S_2 quad quad S_2 -> e | 1 $
  Care dintre următoarele afirmații este adevărată?
][
  #ops([Limbajul generat de gramatică nu este regulat], [Gramatica nu este regulată, dar generează un limbaj regulat], [Gramatica este regulată și generează un limbaj regulat], [Gramatica are 2 neterminali])
][b][
  *Limbajul.* $S_2$ dă $e$ sau $1$. $S_1 -> S_1 1$ adaugă $1$-uri la dreapta, deci $S_1 scripts(=>)^* S_2 1^m$, adică $S_1$ dă $1^*$. $S -> 0 S$ pune $0$-uri la stânga: $cal(L)(G) = 0^* 1^*$, *regulat*.

  *Gramatica.* O gramatică regulată are reguli $A -> w B$ sau $A -> w$ ($w in Sigma^*$): neterminalul, dacă există, e *la dreapta*. $S_1 -> S_1 1$ are neterminalul *la stânga*, deci gramatica *nu e regulată* (amestecă liniar-dreapta $S -> 0 S$ cu liniar-stânga $S_1 -> S_1 1$).

  #variante(
    opt("a", false)[$0^* 1^*$ e regulat.],
    opt("b", true)[regula $S_1 -> S_1 1$ strică forma, limbajul rămâne regulat.],
    opt("c", false)[gramatica nu e regulată.],
    opt("d", false)[$S$, $S_1$, $S_2$: trei neterminali.],
  )
]

#grila(14)[
  Fie $Sigma$ un alfabet și $L_1, L_2 subset.eq Sigma^*$, astfel încât $L_1, L_1 union L_2 in "LR"$. Atunci:
][
  #ops([$L_2$ este întotdeauna regulat], [$L_2$ poate să nu fie regulat], [$L_2 = (L_1 union L_2) without L_1$], [Niciuna dintre celelalte variante])
][b][
  Ia $L_1 = Sigma^*$. Atunci $L_1 union L_2 = Sigma^*$ e regulat *oricare* ar fi $L_2$, de exemplu $L_2 = {a^n b^n}$, care nu e regulat. Din reuniune nu poți „scoate” bucățile.

  #variante(
    opt("a", false)[contraexemplul de mai sus.],
    opt("b", true)[exemplul de mai sus.],
    opt("c", false)[$(L_1 union L_2) without L_1 = L_2 without L_1$, care e diferit de $L_2$ când $L_1 inter L_2 != emptyset$. Cu $L_1 = Sigma^*$ iese $emptyset$. (Observă că $L_2 without L_1$ chiar e regulat, ca diferență de regulate, dar asta nu spune nimic despre $L_2$.)],
    opt("d", false)[b e adevărată.],
  )
]

#grila(15)[
  Care sunt valorile de adevăr ale următoarelor propoziții:
  - $forall M_1, M_2 in "AFD"$, $M_i = (K_i, Sigma, delta_i, s_i, F_i)$, dacă $F_1 = K_1$ și $F_2 = K_2$ $==> cal(L)(M_1) = cal(L)(M_2)$;
  - $forall M_1, M_2 in "AFN"$, $M_i = (K_i, Sigma, Delta_i, s_i, F_i)$, dacă $F_1 = K_1$ și $F_2 = K_2$ $==> cal(L)(M_1) = cal(L)(M_2)$.
][
  #ops([adevărat, adevărat], [fals, adevărat], [fals, fals], [adevărat, fals])
][d][
  *AFD: adevărat.* $delta$ e totală, deci *orice* cuvânt $w in Sigma^*$ e citit până la capăt și se termină într-o stare. Toate stările sunt finale, deci orice $w$ e acceptat: $cal(L)(M_1) = cal(L)(M_2) = Sigma^*$ (același $Sigma$ pentru amândouă).

  *AFN: fals.* Un AFN se poate *bloca*. Contraexemplu peste $Sigma = {a}$: $M_1$ cu o stare $s$, finală, și tranziția $(s, a, s)$ acceptă $a^*$; $M_2$ cu o stare $s$, finală, și *fără tranziții* acceptă doar ${e}$. Ambele au $F = K$, limbajele diferă.

  #variante(
    opt("a", false)[a doua e falsă.],
    opt("b", false)[prima e adevărată.],
    opt("c", false)[prima e adevărată.],
    opt("d", true)[adevărat, fals.],
  )
]
