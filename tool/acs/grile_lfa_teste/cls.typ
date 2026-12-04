#import "tpl.typ": *

#g(1)[Pentru orice limbaj $L$ care este un subset al lui $0^*$, $L^*$ este:][#o4([un limbaj regulat], [un limbaj independent de context, dar nu regulat], [nu este limbaj independent de context și nici regulat], [nu se poate preciza])][a)][
  Rezultat clasic: peste un alfabet cu *o singură literă*, $L^*$ e mereu regulat, chiar dacă $L$ nu e (de exemplu $L = {0^p | p "prim"}$). Motivul: dacă $g$ = cmmdc al lungimilor din $L$, atunci $L^*$ conține, de la un prag încolo, toate lungimile multiple de $g$; e „finit + periodic”, deci regulat.
]
#g(3)[Fie $Sigma = {a, b}$ și $L = {w in Sigma^* | w "este palindrom"}$.][#o4([$L$ nu este independent de context], [$L$ este regulat, dar nu finit], [$L$ este independent de context, dar nu regulat], [$L$ este finit])][c)][
  Gramatica $S -> a S a | b S b | a | b | e$ arată că e LIC. Nu e regulat: $a^n b a^n in L$, dar pompând $a$-urile de la început (în primele $p$ litere) iese din $L$. Trebuie ținută minte o jumătate întreagă, iar stiva o poate face, automatul finit nu.
]
#g(5)[Fie $L_1 = {a^n b^n a^n | n >= 0}$ și $L_2 = {a^n | n >= 0}$. Care dintre variante este adevărată?][#o4([$L_1 in.not "LIC", L_2 in "LR", L_1 union L_2 in "LR"$], [$L_1 in "LIC", L_2 in "LR", L_1 without L_2 in "LR"$], [$L_1 in.not "LIC", L_2 in "LR", L_1 without L_2 in.not "LIC"$], [$L_1 in "LIC", L_2 in "LR", L_1 union L_2 in "LIC"$])][c)][
  $L_1$ e tipul $a^n b^n c^n$ (trei blocuri egale): nu e LIC. $L_2 = a^*$ e regulat. $L_1 without L_2$ scoate doar $e$ (singurul cuvânt din $L_1$ fără $b$): rămâne ${a^n b^n a^n | n >= 1}$, tot ne-LIC. a) fals: $L_1 union L_2$ = $a^*$ plus cuvintele cu $b$ din $L_1$, care nu e regulat (intersectat cu $a^+ b^+ a^+$ ar da ${a^n b^n a^n, n >= 1}$).
]
#g(7)[Fie $Sigma = {a}$, $L = {w w | w in Sigma^*}$. Cum este $L$?][#o4([$L$ este finit], [$L$ este regulat, dar nu finit], [$L$ nu este independent de context], [$L$ este independent de context, dar nu regulat])][b)][
  Peste *o singură literă*, $w w = a^(2k)$: $L = (a a)^*$, cuvintele de lungime pară, regulat și infinit. Compară cu nr. 17: același $w w$ peste ${a, b}$ nu mai e nici LIC. Alfabetul contează!
]
#g(12)[Fie $L = {a^p b^k a^p | p <= 100 < k}$. Cum este $L$?][#o4([finit], [nu este LIC și nici regulat], [limbaj independent de context, dar nu regulat], [limbaj regulat, dar nu finit])][d)][
  $p$ e *mărginit* ($p <= 100$), deci $L = union.big_(p = 0)^(100) a^p b^(101) b^* a^p$: reuniune finită de limbaje regulate. Doar $k$ e nemărginit, dar el nu e comparat cu nimic. Infinit, deci d). Regula: un exponent mărginit „nu numără”.
]
#g(15)[Fie $Sigma = {0, 1}$ și $L = {w in Sigma^* | forall u, v, x in Sigma^*, w = u v x, \#_0 (x) - \#_1 (x) <= 1}$. Alegeți varianta adevărată:][#o4([$L$ nu este independent de context], [$L$ este regulat, dar nu finit], [$L$ este finit], [$L$ este independent de context, dar nu regulat])][d)][
  $x$ parcurge toate *sufixele* lui $w$: în fiecare sufix, numărul de 0 depășește numărul de 1 cu cel mult 1. Diferența poate coborî oricât (multe 1-uri), deci trebuie numărată: un APD ține pe stivă diferența, citind cuvântul de la dreapta la stânga (LIC e închisă la oglindire). Nu e regulat: $0^i 1^n in L <=> i <= n + 1$, deci cuvintele $0^i$ sunt două câte două distinguibile (Myhill–Nerode), infinit de clase.
]
#g(17)[Fie $Sigma = {a, b}$, $L = {w w | w in Sigma^*}$. Cum este $L$?][#o4([$L$ nu este independent de context], [$L$ este independent de context, dar nu regulat], [$L$ este regulat, dar nu finit], [$L$ este finit])][a)][
  Limbajul „copiei” e exemplul clasic de ne-LIC: stiva inversează ordinea, deci poate verifica $w w^R$ (palindrom), dar nu $w w$. Lema de pompare LIC cu $a^n b^n a^n b^n$. (Complementul lui, în schimb, *este* LIC.)
]
#g(18)[Fie $Sigma = {0, 1}$ și $L = {w in Sigma^* | forall u, v, x in Sigma^*, w = u v x, |\#_0 (v) - \#_1 (v)| <= 1}$. Alegeți varianta adevărată:][#o4([$L$ nu este independent de context], [$L$ este independent de context, dar nu regulat], [$L$ este finit], [$L$ este regulat, dar nu finit])][d)][
  Acum $v$ e *orice factor*. Dacă $w$ conține $0 0$ sau $1 1$, factorul acela are diferența 2. Deci $L$ = cuvintele cu litere alternante: $(e union 1)(0 1)^*(e union 0)$, iar orice factor al lor are diferența 0 sau 1. Regulat și infinit. Compară cu nr. 15 (acolo doar sufixe, fără modul).
]
#g(19)[Fie $L_1 = {0^n 1^n 0^n | n >= 0}$ și $L_2 = {0^n | n >= 0}$. Care dintre variante este adevărată?][#o4([$L_1 in.not "LIC", L_2 in "LR", L_1 without L_2 in.not "LIC"$], [$L_1 in.not "LIC", L_2 in "LR", L_1 union L_2 in "LR"$], [$L_1 in "LIC", L_2 in "LR", L_1 without L_2 in "LR"$], [$L_1 in "LIC", L_2 in "LR", L_1 union L_2 in "LIC"$])][a)][
  Aceeași grilă ca nr. 5, cu 0/1 în loc de $a$/$b$: $L_1$ nu e LIC, $0^*$ e regulat, $L_1 without L_2 = {0^n 1^n 0^n | n >= 1}$ nu e LIC.
]
#g(22)[Fie $L = {0^n 1^n 0^m 1^m | m, n >= 0}$. $L$ este un:][#o4([limbaj independent de context], [limbaj regulat], [limbaj dependent de context], [nu se poate preciza])][a)][
  Concatenarea a două copii ale lui ${0^n 1^n}$, fiecare LIC: $S -> A A$, $A -> 0 A 1 | e$. Nu e regulat (prefixul $0^n 1^n$ trebuie numărat). Tehnic e și dependent de context (orice LIC e), dar grila cere clasa cea mai mică: LIC.
]
#g(25)[Fie $L = {0^n 1^m 0^n | n < 12 < m}$. Cum este $L$?][#o4([limbaj regulat, dar nu finit], [nu este LIC și nici regulat], [finit], [limbaj independent de context, dar nu regulat])][a)][
  $n <= 11$ e mărginit: $L = union.big_(n=0)^(11) 0^n 1^(13) 1^* 0^n$, reuniune finită de limbaje regulate, infinită prin $m$. Vezi nr. 12.
]
#g(28)[Fie $Sigma = {0, 1}$ și $L = {w in Sigma^* | forall u, v, x in Sigma^*, w = u v x, |\#_0 (u) - \#_1 (u)| < 1}$. Alegeți varianta adevărată:][#o4([$L$ nu este independent de context], [$L$ este regulat, dar nu finit], [$L$ este independent de context, dar nu regulat], [$L$ este finit])][d)][
  $u$ parcurge toate prefixele, iar $< 1$ înseamnă diferență *exact 0*. Prefixul de lungime 1 are diferența 1, deci orice cuvânt nevid pică: $L = {e}$, finit. Citește atent inegalitatea strictă!
]
#g(29)[Fie $L = {a^p b^k a^p | 25 < p <= k}$. Cum este $L$?][#o4([finit], [limbaj independent de context, dar nu regulat], [limbaj regulat, dar nu finit], [nu este LIC și nici regulat])][d)][
  Acum $p$ e nemărginit și apare în *două* comparații: $a$-urile de la început = cele de la sfârșit, *și* $p <= k$. Cu $w = a^n b^n a^n$ ($n > 25$ constanta lemei LIC): $v y$ stă în cel mult două blocuri vecine. Doar în $a$-urile din stânga sau doar în cele din dreapta: pompat, cele două blocuri de $a$ diferă. În $b$-uri (eventual cu un bloc de $a$ vecin): pompăm cu $i = 0$, $b$-urile scad sub numărul de $a$ dintr-un bloc neatins (sau blocurile de $a$ ajung inegale). Deci nu e LIC. Compară cu nr. 12, 34 (unde $p$ e mărginit).
]
#g(34)[Fie $L = {a^p b^k a^p | p <= k <= 25}$. Cum este $L$?][#o4([limbaj independent de context, dar nu regulat], [limbaj regulat, dar nu finit], [nu este LIC și nici regulat], [finit])][d)][
  Toți exponenții sunt mărginiți ($p <= k <= 25$): un număr finit de cuvinte.
]
#g(37)[Fie $Sigma = {a}$ și $L = {w in Sigma^* | w "este palindrom"}$.][#o4([$L$ este regulat, dar nu finit], [$L$ este independent de context, dar nu regulat], [$L$ este finit], [$L$ nu este independent de context])][a)][
  Peste o singură literă *orice* cuvânt e palindrom: $L = a^*$. Compară cu nr. 3 (peste ${a, b}$, LIC nu LR).
]
#g(39)[Fie $n >= 0$, $L_n = {a^j b^k | j < n, 0 < k < j}$, $L = union.big_(i=1)^infinity L_i$. Alegeți varianta corectă:][#o4([$L$ este finit pentru că $forall i >= 0$, $L_i$ este finit], [$L$ este regulat, dar nu finit], [$L$ nu este regulat], [nu se poate preciza])][c)][
  Fiecare $L_i$ e finit, dar reuniunea lor *infinită* scoate limita $j < n$: $L = {a^j b^k | 0 < k < j}$, care cere $k < j$, deci nu e regulat (e LIC). a) e capcana: LR (și finitudinea) se păstrează doar la reuniuni *finite*.
]
#g(46)[Fie $L_1 = {a^p b^k a^l | p >= k >= l >= 0}$ și $L_2 = {a^p | p >= 0}$. Care variantă este adevărată:][#o4([$L_1 in "LIC", L_2 in "LR", L_1 without L_2 in "LR"$], [$L_1 in "LIC", L_2 in "LR", L_1 union L_2 in.not "LIC"$], [$L_1 in.not "LIC", L_2 in "LR", L_2 without L_1 in "LR"$], [$L_1 in.not "LIC", L_2 in "LR", L_1 union L_2 in "LR"$])][c)][
  $p >= k >= l$ leagă trei exponenți (ca $a^n b^n c^n$): nu e LIC (pompare cu $a^n b^n a^n$). Orice $a^p$ e în $L_1$ (cu $k = l = 0$), deci $L_2 subset.eq L_1$ și $L_2 without L_1 = emptyset$, regulat. d) fals: $L_1 union L_2 = L_1$, nici măcar LIC.
]
#g(50)[Fie $Sigma = {0, 1}$ și $L = {w in Sigma^* | forall u, v, x in Sigma^*, w = u v x, |\#_0 (x) - \#_1 (x)| > 1}$. Alegeți varianta adevărată:][#o4([$L$ este finit], [$L$ este independent de context, dar nu regulat], [$L$ este regulat, dar nu finit], [$L$ nu este independent de context])][a)][
  Condiția trebuie să țină pentru *orice* sufix $x$, inclusiv $x = e$, unde diferența e $0$. Deci niciun cuvânt nu e în $L$: $L = emptyset$, finit. Trucul cu sufixul (sau prefixul) vid apare des.
]
#g(54)[Fie $L = {a^n b^m b^m a^n | m, n >= 0}$. $L$ este un:][#o4([nu se poate preciza], [limbaj regulat], [limbaj dependent de context], [limbaj independent de context])][d)][
  $L = {a^n b^(2m) a^n}$: perechi imbricate, $S -> a S a | B$, $B -> b b B | e$. Nu e regulat ($a^n$ … $a^n$).
]
#g(55)[Fie $L = {0^n 1^m 0^n | m < 12 < n}$. Cum este $L$?][#o4([nu este LIC și nici regulat], [finit], [limbaj regulat, dar nu finit], [limbaj independent de context, dar nu regulat])][d)][
  Acum $m$ e mărginit, dar $n$ e nemărginit și apare de două ori (cele două blocuri de 0 trebuie egale): e ca $0^n 1^m 0^n$ cu $m$ fix, LIC dar nu LR. Compară cu nr. 25 ($n < 12 < m$: regulat).
]
#g(80)[Fie $L_1 = {0^p 1^k 0^l | l >= k >= p >= 0}$ și $L_2 = {1^p | p >= 0}$. Care variantă este adevărată?][#o4([$L_1 in "LIC", L_2 in "LR", L_1 union L_2 in.not "LIC"$], [$L_1 in.not "LIC", L_2 in "LR", L_2 without L_1 in "LIC"$], [$L_1 in.not "LIC", L_2 in "LR", L_1 union L_2 in "LR"$], [$L_1 in "LIC", L_2 in "LR", L_1 without L_2 in "LR"$])][b)][
  $l >= k >= p$ leagă trei exponenți: $L_1$ nu e LIC (ca la nr. 46). Un cuvânt $1^k$ e în $L_1$ doar dacă $l = 0 >= k$, adică doar $e$. Deci $L_2 without L_1 = 1^+$: regulat, deci și LIC. c) fals: $(L_1 union L_2) inter 0 0^* 1^* 0^*$ = cuvintele din $L_1$ cu $p >= 1$, care nu formează nici măcar un LIC; dacă reuniunea ar fi regulată, și intersecția ar fi.
]
#g(143)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - $L = {0^n 1^m | n, m >= 0 and n != m}$. $L$ este un limbaj regulat.
  - $L = {0^n 0^m | n, m >= 0 and n != m}$. $L$ este un limbaj regulat.
][#o4([Fals, Adevărat], [Fals, Fals], [Adevărat, Adevărat], [Adevărat, Fals])][a)][
  *Prima falsă:* dacă ar fi regulat, complementul intersectat cu $0^* 1^*$ ar da ${0^n 1^n}$, regulat: absurd. *A doua adevărată:* $0^n 0^m = 0^(n+m)$, iar orice lungime $k >= 1$ se scrie $k = k + 0$ cu $k != 0$; lungimea 0 cere $n = m = 0$. Deci $L = 0^+ = 0 0^*$, regulat. Capcana: aceeași formă, dar peste *o singură literă* exponenții „se contopesc”.
]
#g(160)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - $E = a^* emptyset^* a a^* b$, $|cal(L)(E)| = 0$.
  - $L = {1^n 0^m | n, m >= 0 and n != m}$. $L$ este un limbaj regulat.
][#o4([Adevărat, Adevărat], [Fals, Fals], [Fals, Adevărat], [Adevărat, Fals])][b)][
  *Prima falsă:* $emptyset^* = {e}$, deci $E = a^* a a^* b = a^+ b$, nevid (ar fi vid doar cu $emptyset$ fără stea). *A doua falsă:* ca la nr. 143, $n != m$ pe două litere diferite nu e regulat.
]
#g(162)[Fie $L = {a^(n^3) | n in NN}$. Alegeți varianta corectă:][#o4([$L in "LR" and L^* in "LR"$], [$L in.not "LR" and L^* in.not "LR"$], [$L in "LR" and L^* in.not "LR"$], [$L in.not "LR" and L^* in "LR"$])][d)][
  Lungimile $0, 1, 8, 27, …$ au goluri tot mai mari: nu e regulat (nici LIC). Dar $1 in {n^3}$, deci $a in L$ și $L^* supset.eq a^*$, adică $L^* = a^*$, regulat. Regula de la nr. 1: peste o literă, $L^*$ e mereu regulat.
]
#g(181, cheie: [a)])[Fie $Sigma = {a, b}$, $L = {w in Sigma^* | \#_a (w) = \#_b (w) and \#_(a a a a)(w) = 0 and \#_(b b b b)(w) = 0}$. Alegeți afirmația corectă:][#o4([$L in.not "LR"$ și $L$ satisface lema de pompare], [$L in "LR"$ și $L$ satisface lema de pompare], [$L in "LR"$ și $L$ nu satisface lema de pompare], [$L in.not "LR"$ și $L$ nu satisface lema de pompare])][d)][
  *Nu e regulat:* $(a a a b)^n (b b b a)^n in L$, dar $(a a a b)^n (b b b a)^m in.not L$ pentru $m != n$ (numărul de $a$ diferă de cel de $b$), deci prefixele $(a a a b)^n$ sunt distinguibile două câte două. \
  *Nu satisface lema de pompare (pentru LR)*, deși cheia zice că da. Fie $p$ constanta și $w = (a a a b)^p a (b b b a)^p b in L$ (are $4p + 1$ de $a$ și de $b$, fără 4 litere egale la rând). Orice $y$ nevid din primele $p$ litere stă în $(a a a b)^p$: dacă $y$ are mai mulți $a$ decât $b$ (sau invers), $x y^2 z$ strică egalitatea; singurele $y$ echilibrate sunt de tipul $a b$ sau $b a$, iar pentru ele $x y^0 z$ lipește două blocuri $a a a$ și apare $a a a a$. Verificat prin program pentru toate $p <= 12$. \
  Lecția: un limbaj neregulat *poate* satisface lema (ea e doar o condiție necesară), dar aici nu e cazul. Cheia testului e greșită.
]
#g(189)[Fie $L = {a^p | p "este prim"}$. Alegeți varianta corectă: (variantele lipsesc din captură; erau ca la nr. 162)][#o4([$L in "LR" and L^* in "LR"$], [$L in.not "LR" and L^* in.not "LR"$], [$L in "LR" and L^* in.not "LR"$], [$L in.not "LR" and L^* in "LR"$])][d)][
  Numerele prime nu formează o progresie: $L$ nu e regulat (nici LIC). $L^*$ conține $a^2$ și $a^3$, deci orice $a^n$ cu $n >= 2$ (orice $n >= 2$ e sumă de 2 și 3), plus $e$: $L^* = {e} union a a a^*$, regulat.
]
#g(194)[Fie $Sigma = {a, b, c}$ și $L = {w in Sigma^* | w = x c y c z, x, y, z in {a, b}^*, z "palindrom", |z| >= 300}$. Cum este $L$ în cel mai strict sens?][#o4([LIC], [limbaj finit], [nu se poate spune], [LR])][a)][
  $x$ și $y$ sunt arbitrare, dar $z$ (tot ce e după al doilea $c$) trebuie să fie palindrom: $L = (a union b)^* c (a union b)^* c P$, unde $P$ = palindroamele de lungime $>= 300$. LIC: $S -> X c X c Z$, $Z$ generează palindroame (lungimea $>= 300$ se impune cu încă un neterminal). Nu e regulat: intersectat cu $c c a^* b a^*$ dă ${c c a^n b a^n | 2n + 1 >= 300}$. Limita $|z| >= 300$ e doar un prag, nu face limbajul finit.
]
#g(196)[Fie $L = {a^(2^n) | n >= 0}$. Cum este $L$ în cel mai strict sens?][#o4([limbaj finit], [limbaj regulat], [limbaj independent de context], [nicio variantă])][d)][
  Lungimile $1, 2, 4, 8, …$: golurile cresc nelimitat, deci nu e regulat; peste o singură literă LIC = LR, deci nici LIC. E decidabil (o MT îl recunoaște), dar „Turing decidabil” nu e printre variante, deci „nicio variantă”.
]
#g(200)[Din ce clasă de limbaje face parte (în sensul cel mai strict) $L = {w in {a}^* | w = u u^R; u in {a}^*}$?][#o4([limbaj finit], [LIC], [nu se poate specifica], [LR])][d)][
  Peste o singură literă $u^R = u$, deci $u u^R = a^(2k)$: $L = (a a)^*$, regulat. Vezi nr. 7, 37: alfabetul unar „strică” limbajele clasice.
]
#g(203)[Fie $L = {w in {0, 1}^* | "numărul de 1 din" w "este prim"}$. Cum este $L$ în cel mai strict sens?][#o4([limbaj independent de context], [limbaj finit], [limbaj regulat], [nicio variantă])][d)][
  $L inter 1^* = {1^p | p "prim"}$, care nu e LIC (peste o literă, LIC = LR, iar primele nu sunt periodice). Cum LIC e închisă la intersecția cu un regulat, $L$ nu e LIC. E decidabil, dar asta nu e printre variante.
]
#g(206)[Fie $Sigma = {a, b, c}$ și $L = {w in Sigma^* | w = x c y c z, x, y, z in {a, b}^*, x "palindrom", |y| >= 700}$. Cum este $L$ în cel mai strict sens?][#o4([nu se poate spune], [LR], [LIC], [limbaj finit])][c)][
  Ca la nr. 194, dar acum palindromul e $x$ (înainte de primul $c$). LIC: $S -> P c Y c Z$. Nu e regulat: $L inter a^* b a^* c a^(700) a^* c = {a^n b a^n c a^k c | k >= 700}$, unde cele două blocuri de $a$ din jurul lui $b$ trebuie să fie egale. Condiția $|y| >= 700$ e regulată și nu schimbă clasa.
]
#g(207)[Fie $L_1 = {a^n b^m | n = 2m; n, m > 0}$, $L_2 = {b^m c^k | k = 2m; m, k > 0}$. Cum este $L_3 = L_1 L_2$ în cel mai strict sens?][#o4([$L_3 = Sigma^*$], [LIC], [nu este LIC], [LR])][b)][
  $L_3 = {a^(2m) b^(m + m') c^(2m') | m, m' > 0}$. Concatenarea a două LIC e LIC ($S -> S_1 S_2$). Nu e regulat: $a$-urile trebuie numărate față de $b$-uri. Nu e nici de tipul $a^n b^n c^n$: perechile sunt *independente* ($m$ și $m'$), una lângă alta, deci stiva le verifică pe rând.
]
#g(216)[Fie $L = {a^(n^2) | n >= 0}$. Cum este $L$ în cel mai strict sens?][#o4([nicio variantă], [limbaj regulat], [limbaj finit], [limbaj independent de context])][a)][
  Pătratele perfecte au goluri crescătoare ($2n + 1$): nu e regulat, iar peste o literă nici LIC. Vezi nr. 196.
]
#g(225)[Fie $L_1 = {w in {0, 1}^* | \#_1 (w) = 2k_1, \#_0 (w) = 2k_2, k_1, k_2 >= 0}$, $L_2 = {0^n 1^n | n >= 0}$. Cum este $L_1 inter L_2$?][#o4([limbaj independent de context], [nicio variantă], [limbaj finit], [limbaj regulat])][a)][
  $L_1$ (număr par de 0 și de 1) e regulat. Intersecția: ${0^n 1^n | n "par"} = {0^(2k) 1^(2k)}$, LIC ($S -> 0 0 S 1 1 | e$), nu regulat. LIC $inter$ LR $in$ LIC, ca regulă.
]
#g(229)[Fie $Sigma = {a, b}$ și $L = {w in Sigma^* | w = x y z, x, y, z in Sigma^*, y "palindrom", |y| <= 400}$. Cum este $L$ în cel mai strict sens?][#o4([LIC], [nu se poate spune], [LR], [limbaj finit])][c)][
  Capcană: $y = e$ e palindrom (și $|e| <= 400$), deci orice $w = w dot e dot e$ e în $L$: $L = Sigma^*$, regulat. Chiar și fără asta, $|y| <= 400$ ar face palindroamele un set finit, deci $L = Sigma^* P Sigma^*$ tot regulat.
]
#g(233)[Fie $Sigma = {0, 1, 2}$ și $L = {w in Sigma^* | w = x 2 y 2 z, x, y, z in {0, 1}^*, y "palindrom", |z| <= 400}$. Cum este $L$ în cel mai strict sens?][#o4([LIC], [nu se poate spune], [limbaj finit], [LR])][a)][
  Acum palindromul $y$ e „prins” între doi de 2, deci nu mai poate fi ales vid ca la nr. 229: trebuie verificat întreg. $L inter 2 0^* 1 0^* 2 = {2 0^n 1 0^n 2}$, nu regulat. LIC: $S -> X 2 P 2 Z$ ($Z$ finit, $|z| <= 400$).
]
#g(237)[Din ce clasă de limbaje face parte (în sensul cel mai strict) $L = {w in {1}^* | w = x^n y^n z^n, x, y, z in {1}^*, n >= 0}$?][#o4([LR], [LIC], [limbaj finit], [nu se poate specifica])][a)][
  Peste o literă, cu $n = 1$: $w = x y z$ cu $x, y, z$ arbitrare, deci orice $1^k$. $L = 1^*$, regulat. Forma „$x^n y^n z^n$” e o capcană care seamănă cu $a^n b^n c^n$.
]
#g(239)[Fie $Sigma = {a, b}$ și $L = {w in Sigma^* | w = u a^p, u in Sigma^*, p "nr. prim", p <= 200}$. Cum este $L$ în cel mai strict sens?][#o4([LR], [nu se poate spune], [limbaj finit], [LIC])][a)][
  $p$ e mărginit ($p <= 200$): $L = union.big_(p "prim" <= 200) Sigma^* a^p$, reuniune finită de LR. De fapt, cum $u$ poate absorbi $a$-uri, $L = Sigma^* a a$ (orice cuvânt terminat în $a a$ se scrie $u a^2$). Regulat.
]
#g(244)[Fie $L = {w in {a, b}^* | w "începe și se termină cu" a "și este palindrom"}$. Cum este $L$ în cel mai strict sens?][#o4([Turing decidabil], [Turing acceptat], [independent de context], [nu este Turing acceptat])][c)][
  $S -> a P a | a$, unde $P$ generează palindroamele: LIC. Nu e regulat (conține $a b^n a b^n a$, adică trebuie numărat). Toate LIC sunt și decidabile, dar clasa cea mai strictă dintre variante e LIC.
]
#g(254, cheie: [a), d)])[Fie $L = {w in {a, b, c}^* | \#_a (w) = max(\#_b (w), \#_c (w))}$. Cum este $L$ în cel mai strict sens? (mai multe răspunsuri)][#o4([nu este independent de context], [nu se poate afirma nimic], [independent de context], [nu este definit corect])][a)][
  $L$ e bine definit ($max$ a două numere naturale). Intersectăm cu $a^* b^* c^*$: ${a^n b^i c^j | n = max(i, j)}$. Lema de pompare LIC cu $w = a^p b^p c^p$: dacă $v y$ atinge doar $b$-uri sau doar $c$-uri, sau $b$ și $c$, pompăm în sus și maximul depășește $a$-urile; dacă atinge doar $a$-uri, $a$-urile nu mai egalează maximul; dacă atinge $a$ și $b$, pompăm cu $i = 0$: $a$-urile scad, iar maximul rămâne $p$ (de la $c$-uri). Deci nu e LIC (răspunsul a). Cheia testului a marcat și d), „nu este definit corect”, ceea ce nu se justifică.
]
#g(270)[Fie $L = {a^n b^n c^n | n >= 0}$. Cum este $L$ în cel mai strict sens?][#o4([nu e Turing acceptat], [Turing acceptat], [independent de context], [Turing decidabil])][d)][
  Exemplul clasic de limbaj care *nu* e LIC (lema de pompare: $v y$ atinge cel mult două dintre cele trei blocuri). O MT îl decide ușor (șterge câte un $a$, $b$, $c$ pe rând), deci clasa cea mai strictă dintre variante e „Turing decidabil”. La parțial trebuie să știi că *nu e LIC*.
]
#g(278)[Fie $Sigma$ un alfabet și $L = {x w | x, w in Sigma^* and |x| = |w|}$. Cum este $L$ în cel mai strict sens?][#o4([independent de context], [Turing decidabil], [Turing acceptat], [regulat])][d)][
  $x$ și $w$ sunt *independente*, contează doar lungimile: $L$ = cuvintele de lungime pară, $((a union b)(a union b))^*$, regulat. Comparat cu ${w w}$ (nr. 17), aici a doua jumătate nu trebuie să copieze prima.
]
#g(294)[Fie $L = {w in {a, b}^* | w "se termină în" a "și începe cu" b}$. Cum este $L$ în cel mai strict sens?][#o4([nu este independent de context], [finit], [independent de context], [regulat])][d)][
  $b (a union b)^* a$: regulat, infinit.
]
#g(296)[Fie $L = {0^n 0^n 0^n | n >= 0}$. Cum este $L$ în cel mai strict sens?][#o4([nu este independent de context], [independent de context], [finit], [regulat])][d)][
  O singură literă: $0^(3n)$, adică $(0 0 0)^*$, regulat. Seamănă cu $a^n b^n c^n$, dar blocurile se contopesc (vezi nr. 143, 237).
]
#g(302)[Fie $L = {w in {a, b}^* | \#_a (w) mod 4 = 3}$. Cum este $L$ în cel mai strict sens?][#o4([regulat], [finit], [independent de context], [nu este independent de context])][a)][
  Un AFD cu 4 stări (restul împărțirii numărului de $a$ la 4), starea 3 finală, buclă pe $b$. „Modulo o constantă” = număr finit de stări = regulat.
]
#g(307)[Fie $L = {a^i b^j a^i b^j | i, j >= 0}$. $L$ este în cel mai strict sens:][#o4([independent de context], [regulat], [nu este independent de context], [nu se poate afirma nimic])][c)][
  Perechile se *încrucișează* ($a^i$ cu $a^i$, $b^j$ cu $b^j$, alternând), nu se imbrică: stiva nu le poate verifica pe amândouă. Pompare LIC cu $a^p b^p a^p b^p$: $v y$ stă în cel mai mult două blocuri vecine, deci strică egalitatea cu blocul pereche. Compară cu $a^n b^n a^m b^m$ (nr. 190, LIC): acolo perechile sunt vecine.
]
#g(310)[Fie $L = {u in {a, b, c}^* | u = w c w^R c w, w in {a, b}^*}$. Cum este $L$ în cel mai strict sens?][#o4([Turing decidabil], [independent de context], [regulat], [finit])][a)][
  Ca la nr. 191: al treilea $w$ trebuie comparat în aceeași ordine cu primul, ceea ce stiva nu poate. Nu e LIC; o MT îl decide, deci „Turing decidabil”.
]
#g(311)[Fie $L = {a^i b^j c^k d^m | i + j + k + m = 11; i, j, k, m >= 0}$. Cum este $L$ în cel mai strict sens?][#o4([Turing decidabil], [Turing acceptat], [regulat], [independent de context])][c)][
  Suma fixă (11) face limbajul *finit* (cel mult $binom(14, 3) = 364$ cuvinte). „Finit” nu e printre variante, iar cea mai strictă clasă oferită e „regulat”.
]
#g(322)[Fie $L = {0^n 1^n 1^n | n >= 0}$. Cum este $L$ în cel mai strict sens?][#o4([nu este independent de context], [regulat], [independent de context], [finit])][c)][
  $0^n 1^n 1^n = 0^n 1^(2n)$: două blocuri, $S -> 0 S 1 1 | e$. LIC, nu regulat. Trei exponenți egali, dar doar două blocuri distincte.
]
