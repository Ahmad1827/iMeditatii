#import "tpl.typ": *

#g(4)[Care este ER pentru $cal(L)(a(a union b)^*) union cal(L)(b(a union b)^*)$?][#o4([$(a union b)(a union b)^*$], [$emptyset$], [$(a union b)^*$], [$(a union b)$])][a)][
  Cuvintele care încep cu $a$ plus cele care încep cu $b$ = toate cuvintele *nevide*: $(a union b)(a union b)^* = (a union b)^+$. c) conține și $e$, care nu începe cu nicio literă.
]
#g(6)[Fie $r = a(a b^* a union b^*)^*$. Alegeți varianta corectă:][#o4([$b$ este în orice șir generat de $r$], [$a a in cal(L)(r)$], [$a in cal(L)(r)$], [niciuna dintre variante])][c)][
  Luăm steaua de zero ori: $a in cal(L)(r)$. După primul $a$, fiecare bucată $a b^* a$ adaugă *doi* de $a$, iar $b^*$ niciunul, deci numărul de $a$ e mereu impar: $a a in.not cal(L)(r)$. a) e fals chiar prin cuvântul $a$.
]
#g(10)[Care este expresia regulată care generează $L = {w in {0, 1}^* | \#_(00)(w) <= 1}$?
  #pp($((e union 0)1 1^*)^*(e union 0 union 0 0)(1 1^*(e union 0))^*$, $(0 union e)(e union 1 union 1 0)^*(e union 0 0)(e union 1 union 1 0)^*$, $(e union 0)(e union 1 union 1 0)^*(e union 1 union 0 1)^*(e union 0)$)
][#o4([prima], [a doua], [prima și a treia], [a doua și a treia])][c)][
  $L$ = cuvintele în care $0 0$ apare cel mult o dată (deci fără $0 0 0$, care are două apariții suprapuse). \
  *1:* fiecare bloc $(e union 0)1 1^*$ are cel mult un 0 înainte de 1-uri, la mijloc stă singurul loc unde pot fi doi de 0, după el blocuri $1 1^*(e union 0)$: corect. \
  *3:* $(e union 1 union 1 0)^*$ nu are $0 0$ (orice 0 e precedat de 1); trecerea spre $(e union 1 union 0 1)^*$ poate lipi un $0$ de un $0$ o singură dată; la fel cu $(e union 0)$ de la capete; corect (verificat prin forță brută pe toate cuvintele până la lungimea 12). \
  *2:* e prea larg: $(0 union e)(1 0)(e union 0 0)$ dă $0 1 0 0 0$, cu $0 0 0$.
]
#g(14)[Fie expresia regulată $E = 0 e^* union 1 emptyset^*$:][#o4([$E = 0 union 1$], [$E = 0^*$], [$E = 0^* union 1$], [$E = 0$])][a)][
  $e^* = {e}$ și $emptyset^* = {e}$ (steaua conține mereu cuvântul vid, chiar și pentru $emptyset$). Deci $0 e^* = 0$ și $1 emptyset^* = 1$, $E = 0 union 1$. Capcana: $emptyset^*$ *nu* e $emptyset$, iar $1 emptyset$ (fără stea) ar fi $emptyset$.
]
#g(21)[Câte expresii echivalente cu $emptyset$ există?][#o4([nicio variantă], [niciuna], [una], [o infinitate])][d)][
  $emptyset$, $emptyset emptyset$, $emptyset union emptyset$, $a emptyset$, $emptyset b^*$, … toate descriu limbajul vid. Orice limbaj regulat are o infinitate de ER (poți adăuga oricând $union emptyset$).
]
#g(35)[Care este expresia regulată care generează $L = {w in {0, 1}^* | \#_(00)(w) <= 1}$?
  #pp($(0 union e)(e union 1 union 0 1)^*(e union 0 0)(e union 1 union 0 1)^*$, $(e union 0)(e union 1 union 1 0)^*(e union 1 union 0 1)^*(e union 0)$, $(e union 1 union 0 1)^*(e union 0 0)(e union 1 union 1 0)^*$)
][#o4([a doua], [prima și a treia], [prima și a doua], [prima])][a)][
  Varianta a doua e ER-ul 3 de la nr. 10: corectă. \
  *1 greșită:* $0 dot 0 1 dot 0 0 = 0 0 1 0 0$ are $0 0$ de două ori (primul 0 se lipește de $0 1$). \
  *3 greșită:* e prea îngustă: nu generează cuvântul $0$ ($(e union 1 union 0 1)^*$ se termină în 1, $(e union 1 union 1 0)^*$ începe cu 1). Verificat prin forță brută până la lungimea 12.
]
#g(41)[Care este expresia regulată care generează $L = {w in {0, 1}^* | \#_(00)(w) <= 1}$?
  #pp($(0 union e)(e union 1 union 1 0)^*(e union 0 0)(e union 1 union 1 0)^*$, $(e union 1 union 0 1)^*(e union 0 0)(e union 1 union 1 0)^*$, $((e union 0)1 1^*)^*(e union 0 0)(1 1^*(e union 0))^*$)
][#o4([prima], [a doua și a treia], [toate trei], [niciuna])][d)][
  *1:* $1 0 dot 0 0 = 1 0 0 0$ are $0 0 0$ (două apariții). *2:* nu generează $0$ (vezi nr. 35). *3:* tot nu generează $0$: mijlocul e doar $e$ sau $0 0$, iar blocurile laterale cer un $1$. Varianta bună de la nr. 10 avea mijlocul $(e union 0 union 0 0)$; aici lipsește $0$. Niciuna (forță brută până la lungimea 12).
]
#g(42)[Fie $Sigma = {a, b}$ și $L = {w in Sigma^* | w "este palindrom"}$. Expresia regulată care generează limbajul $L$ este:][#o4([$a^* b^* a^* union b^* a^* b^*$], [$(b a b union a b a)^* union a union b$], [nu există nicio expresie regulată care satisface cerința], [$((a^* b^*)^* a union (b^* a^*) b)^*$])][c)][
  Palindroamele peste ${a, b}$ nu sunt regulate (nr. 3), deci nu au ER. a) conține $a b b$, care nu e palindrom; b) conține $b a b a b a$; d) conține $a b$.
]
#g(47)[Care este ER pentru $cal(L)(0(0 union 1)^*) union cal(L)(1(1 union 0)^*)$?][#o4([$emptyset$], [$(0 union 1)(0 union 1)^*$], [$(0 union 1)^*$], [$(0 union 1)$])][b)][
  Ca la nr. 4: cuvintele care încep cu 0 sau cu 1 = toate cuvintele nevide. c) are în plus $e$.
]
#g(49)[Fie $r = a(a b^* a union b^*)^*$. Alegeți varianta corectă:][#o4([$a$ este în orice șir generat de $r$], [$e in cal(L)(r)$], [$b$ este în orice șir generat de $r$], [niciuna dintre variante])][a)][
  Orice cuvânt din $cal(L)(r)$ începe cu $a$. $e$ nu e generat (primul $a$ e obligatoriu), iar $a$ e generat fără niciun $b$. Vezi și nr. 6.
]
#g(52)[Care este expresia regulată care generează $L = {w in {0, 1}^* | \#_(00)(w) <= 1}$?
  #pp($((e union 0)1 1^*)^*(e union 0 union 0 0)(1 1^*(e union 0))^*$, $(e union 0)(e union 1 union 1 0)^*(e union 1 union 0 1)^*(e union 0)$, $((e union 0)1 1^*)^*(e union 0 0)(1 1^*(e union 0))^*$)
][#o4([prima și a treia], [a doua și a treia], [prima și a doua], [toate trei])][c)][
  1 și 2 sunt cele două ER corecte de la nr. 10. A treia diferă de prima doar prin mijloc: $(e union 0 0)$ în loc de $(e union 0 union 0 0)$, deci nu poate genera cuvântul $0$. Diferența de un singur simbol e toată grila: compară ER-urile caracter cu caracter.
]
#g(59)[Care este ER pentru $cal(L)(1(1 union 0)^*) inter cal(L)(0(1 union 0)^*)$?][#o4([$(0 union 1)$], [$(1 union 0)^*$], [$emptyset$], [$(0 union 1)(1 union 0)^*$])][c)][
  Un cuvânt nu poate începe și cu 1, și cu 0: intersecția e vidă. (La reuniune, nr. 47, ar fi fost d.)
]
#g(70)[Alegeți valoarea de adevăr a următoarelor afirmații:
  - Orice expresie regulată ce conține operația Kleene star generează un limbaj infinit.
  - Un AFD poate avea 0 stări finale.
][#o4([Adevărat, Fals], [Fals, Fals], [Adevărat, Adevărat], [Fals, Adevărat])][d)][
  *Prima falsă:* $emptyset^* = {e}$ și $e^* = {e}$ sunt finite, deci steaua nu garantează un limbaj infinit (doar steaua aplicată unui limbaj cu un cuvânt *nevid*). *A doua adevărată:* $F subset.eq K$ poate fi vidă; atunci AFD-ul acceptă $emptyset$.
]
#g(71)[Care este expresia regulată care generează $L = {w in {0, 1}^* | \#_(00)(w) <= 1}$?
  #pp($((e union 0)1 1^*)^*(e union 0 union 0 0)(1 1^*(e union 0))^*$, $(0 union e)(e union 1 union 1 0)^*(e union 0 0)(e union 1 union 1 0)^*$, $(e union 1 union 0 1)^*(e union 0 0)(e union 1 union 1 0)^*$)
][#o4([a doua], [prima], [prima și a treia], [a doua și a treia])][b)][
  Prima e ER-ul corect de la nr. 10. A doua: $1 0 dot 0 0 = 1 0 0 0$ (două apariții $0 0$). A treia nu generează $0$. Pentru grila asta merită să ții minte *contraexemplele scurte*: $0$ (lipsește?) și $1 0 0 0$ sau $0 0 1 0 0$ (în plus?).
]
#g(79)[Fie $r = 0(0^* 0 union 1^*)^*$. Alegeți varianta corectă:][#o4([niciuna dintre variante], [$1$ este în orice șir generat de $r$], [$0 0 in cal(L)(r)$], [$1 in cal(L)(r)$])][c)][
  $0 dot (0^* 0) = 0 0$ (luăm $0^* = e$). b) fals: $0 in cal(L)(r)$ nu are 1. d) fals: orice cuvânt începe cu $0$.
]
#g(83)[Care este expresia regulată care generează $L = {w in {0, 1}^* | \#_(00)(w) <= 1}$?
  #pp($(e union 1 union 0 1)^*(e union 0 0 union 0)(e union 1 union 1 0)^*$, $(e union 0)(e union 1 union 1 0)^*(e union 1 union 1 0)^*(e union 0)$, $((e union 0)1 1^*)^*(e union 0 union 0 0)(1 1^*(e union 0))^*$)
][#o4([prima și a doua], [prima și a treia], [prima], [a doua și a treia])][b)][
  *1:* față de nr. 35 (varianta 3) are acum și $0$ la mijloc: în stânga orice 0 e urmat de 1, în dreapta orice 0 e precedat de 1, deci singurul $0 0$ posibil e mijlocul. Corectă. *3:* ER-ul corect de la nr. 10. *2:* ambele stele sunt $(e union 1 union 1 0)^*$, unde orice 0 vine după un 1, deci nu se poate genera $0 0 1$ (ar trebui ca $0 0$ să apară la început). Verificat prin forță brută.
]
#g(84)[Fie expresia regulată $E = 0 e^* union 1^* emptyset$:][#o4([$E = 0 union 1$], [$E = 0$], [$E = 0^* union 1$], [$E = 0^*$])][b)][
  $0 e^* = 0$, dar $1^* emptyset = emptyset$: concatenarea cu $emptyset$ dă $emptyset$ (nu ai ce cuvânt să pui în a doua parte). Deci $E = 0 union emptyset = 0$. Compară cu nr. 14, unde era $1 emptyset^* = 1$.
]
#g(201)[Fie expresia regulată $E = emptyset^* a b^* b b^*$. Care dintre afirmații este adevărată?][#o4([orice $w$ din $cal(L)(E)$ se termină în număr impar de $b$], [$cal(L)(E) = cal(L)(a(b emptyset union b^*)b)$], [$cal(L)(E) = emptyset$], [$cal(L)(a b^*) subset cal(L)(E)$ și $cal(L)(E) subset overline(cal(L)(emptyset))$])][b)][
  $emptyset^* = e$, iar $b^* b b^* = b^+$, deci $cal(L)(E) = a b^+$. În b): $b emptyset = emptyset$, deci $(b emptyset union b^*) = b^*$ și $a b^* b = a b^+$. Egale. a) fals: $a b b$. c) fals. d) fals: $a in cal(L)(a b^*)$, dar $a in.not cal(L)(E)$.
]
#g(287)[Alegeți valoarea de adevăr a afirmațiilor:
  - Dacă $L subset.eq Sigma^*$ este un limbaj regulat, atunci $L' = {0^i | exists w in L, i = |w|}$ este regulat.
  - Limbajul $cal(L)(emptyset^* a^*)$ este vid.
][#o4([Fals, Adevărat], [Fals, Fals], [Adevărat, Fals], [Adevărat, Adevărat])][c)][
  *Prima adevărată:* în automatul lui $L$ înlocuiești fiecare literă de pe tranziții cu $0$ (un morfism); rezultatul e un AFN pentru $L'$. *A doua falsă:* $emptyset^* = {e}$, deci $cal(L) = a^*$.
]
#g(299)[Stabiliți valorile de adevăr ale următoarelor afirmații:
  - Orice expresie regulată este echivalentă cu o expresie regulată ce nu conține paranteze.
  - Orice limbaj regulat poate fi acceptat de un automat finit nedeterminist fără tranziții pe șirul vid.
][#o4([Adevărat, Fals], [Adevărat, Adevărat], [Fals, Adevărat], [Fals, Fals])][c)][
  *Prima falsă:* fără paranteze, steaua se aplică doar unui simbol, deci nu poți scrie $(a b)^*$ (limbaje ca cuvintele de forma $(a b)^n$ au nevoie de stea pe un cuvânt). *A doua adevărată:* AFD-ul e un AFN fără tranziții pe $e$ (sau elimini tranzițiile $e$ prin închideri).
]
