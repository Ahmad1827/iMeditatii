#import "tpl.typ": *

#g(33)[Fie gramatica $G$: $S -> a S b | S S | S_1 | S_2$, $S_1 -> a | b$, $S_2 -> e$. Care dintre următoarele limbaje sunt generate de $G$?][#o4([$L = cal(L)(a union b)$], [$L = {(a^(n_i) b^(n_i))^k | k >= 0, 1 <= i <= k}$], [$L = {a^n b^n | n >= 0}$], [$L = cal(L)((a union b)^*)$])][d)][
  Cu $S -> S S$ lipim oricâte bucăți, iar fiecare bucată poate fi $a$ sau $b$ (prin $S_1$): $S => S S S => a b a$, deci orice cuvânt se generează, iar $e$ prin $S_2$. $a S b$ nu mai adaugă nimic nou. Limbajul e $Sigma^*$, regulat, chiar dacă gramatica nu e regulată.
]
#g(63)[Fie gramatica $S -> S | 0 | 1$. Care este expresia regulată pentru limbajul generat de gramatică?][#o4([$E = 0 union (emptyset union e)1$], [$E = emptyset(0 union 1)^* union (emptyset^* 0)^* union (emptyset^* 1)^*$], [$E = emptyset$], [$E = (0 union 1)^*$])][a)][
  $S -> S$ nu produce nimic nou, deci $L(G) = {0, 1}$. a) $(emptyset union e) 1 = e 1 = 1$, deci $E = 0 union 1$. b) $emptyset(0 union 1)^* = emptyset$, dar $(emptyset^* 0)^* = 0^*$ și $1^*$: prea mare. d) prea mare.
]
#g(65)[Care este limbajul generat de gramatica $S -> 2 S 1 S 0 S | 2 S 1 S | 2 S | e$?][#o4([$L = {w in {0,1,2}^* | forall u, v, w = u v, \#_0 (u) <= \#_1 (u) <= \#_2 (u)}$], [$L = {w in {0,1,2}^* | \#_0 (w) <= \#_1 (w) <= \#_2 (w)}$], [$L = {w | forall u, v, w = u v, \#_0 (v) >= \#_1 (v) >= \#_2 (v)}$], [$L = {w in {0,1,2}^* | w "începe cu" 2}$])][a) (cea mai apropiată)][
  Fiecare regulă pune un $2$ *înaintea* lui $1$ și un $1$ înaintea lui $0$, deci în orice *prefix* sunt cel puțin atâția de 2 câți de 1 și cel puțin atâția de 1 câți de 0: $L(G)$ e *inclus* în mulțimea din a). \
  *Dar nu e egal cu ea*, deși cheia testului așa sugerează: $2 1 2 0 1$ respectă condiția din a) (prefixele au $(\#_0, \#_1, \#_2)$ = $(0,0,1), (0,1,1), (0,1,2), (1,1,2), (1,2,2)$), dar nu se poate genera. Primul $2$ deschide un bloc $2 S_1 1 S_2 0 S_3$ (sau $2 S_1 1 S_2$, $2 S_1$); $S_1$ începe cu $2$ sau e vid, deci $S_1 = e$, apoi vine $1$, iar restul $2 0 1$ trebuie împărțit: cu $S_2 = 2$ rămâne $S_3 = 1$, imposibil (orice $S$ nevid începe cu $2$); cu $S_2 = 2 0 1$, $S_2$ ar trebui să aibă un $1$ imediat după primul $2$. Ultimul $1$ nu are un bloc al lui. Programul confirmă: până la lungimea 9, $L(G) subset.neq$ a). \
  Celelalte sunt clar greșite: b) conține $0 1 2$ (negenerat), c) cere ca sufixul $2$ să aibă $\#_1 >= \#_2$ (fals pentru cuvântul generat $2$), d) nu conține $e$ (generat). La test alegi a), știind că e doar „cea mai bună” variantă.
]
#g(147)[Fie gramatica $G$: $S -> A X | Y C$, $A -> a A | e$, $B -> b B | e$, $C -> c C | e$, $X -> b X c | b B | c C$, $Y -> a Y b | a A | b B$. Care dintre următoarele secvențe de simboluri pot fi derivate din $S$ în 0 sau mai mulți pași? (mai multe răspunsuri)][#o4([$a a A b X c$], [$a a b b c c$], [$a a a c c c c$], [$a a b a$])][a), c)][
  $A => a^i$, $B => b^*$, $C => c^*$. $X => b^k (b b^* | c c^*) c^k$: între $b$-urile și $c$-urile pereche e un bloc *nevid* doar de $b$ sau doar de $c$. Analog $Y => a^k (a a^* | b b^*) b^k$. \
  a) $S => A X => a A X => a a A X => a a A b X c$: da (o formă intermediară, cu neterminale). \
  b) $a a b b c c$: cu $A X$, $X$ ar trebui să dea $b b c c$ sau $b c c$…, adică $b^k$ bloc $c^k$ cu blocul nevid; $b b c c = b (b c) c$ cere $X => b c$, imposibil (blocul e doar $b$-uri sau doar $c$-uri). Cu $Y C$: $Y => a a b b$ cere $Y => a b$, tot imposibil. Nu. \
  c) $A => a a a$, $X => c C => c c c c$: da. \
  d) $a a b a$: după $b$ nu mai poate veni $a$ (în $A X$ $a$-urile sunt la început, în $Y C$ după $b$ vin doar $b$ sau $c$). Nu.
]
#g(150)[Fie gramatica $G = (V, Sigma, R, S)$: $S -> A X | Y C$, $A -> a A | e$, $C -> c C | e$, $X -> b X c | e$, $Y -> a Y b | e$. Mulțimea șirurilor peste $Sigma$ derivabile din neterminalul $C$ este:][#o4([totalitatea șirurilor cu un număr par de apariții ale lui $c$], [$emptyset$ pentru că $C$ nu este simbol de start], [niciuna dintre celelalte variante], [$cal(L)(c^*)$])][d)][
  $C -> c C | e$ generează $c^n$, $n >= 0$. Faptul că $C$ nu e simbolul de start nu contează: întrebarea e ce se derivă *din* $C$. (Gramatica întreagă generează ${a^i b^j c^k | i = j or j = k}$, limbajul ambiguu clasic.)
]
#g(198)[Fie gramatica $G = (V, Sigma, R, S)$: $S -> S S | a A B | B B$, $A -> a | A | A A B | e$, $B -> b B | A S | S A A$. Ce limbaj generează $G$?][#o4([$cal(L)(G) = cal(L)((a union b)^*)$], [$cal(L)(G) = {e}$], [$cal(L)(G) = emptyset$], [$cal(L)(G) = {w in {a, b}^* | \#_a (w) > \#_b (w)}$])][c)][
  Căutăm neterminalele *productive* (care pot ajunge la un cuvânt terminal). $A$ e productiv ($A -> a$). $B$: toate regulile lui conțin $B$ sau $S$. $S$: toate regulile conțin $B$ (sau $S$). Deci nici $S$, nici $B$ nu pot termina niciodată: orice derivare din $S$ păstrează un $S$ sau un $B$. $cal(L)(G) = emptyset$. Algoritmul: marchezi productivi pornind de la reguli doar cu terminale, iterezi; $S$ nemarcat $=>$ limbaj vid.
]
#g(212)[Fie $Sigma = {a, b, c}$ și $G$: $S -> A X | Y C$, $A -> a A | e$, $C -> c C | e$, $X -> b X c | e$, $Y -> a Y b | e$. Mulțimea șirurilor derivabile din $X$, ${w in Sigma^* | X =>^* w}$, este:][#o4([$cal(L)(b^* c^*)$], [$emptyset$ pentru că $X$ nu este simbol de start], [nicio variantă], [șiruri cu număr impar de simboluri $b$])][c)][
  $X -> b X c | e$ dă ${b^n c^n | n >= 0}$. a) e prea mare ($b c c$). d) fals ($e$, $b b c c$). Răspunsul exact nu e printre variante.
]
#g(221)[Fie $Sigma = {a, b, c}$ și $G$: $S -> A X | Y C$, $A -> a A | e$, $C -> c C | e$, $X -> b X c | e$, $Y -> a Y b | e$. Care dintre următoarele șiruri pot fi derivate din $S$ în zero sau mai mulți pași?][#o4([$a b c a b c$], [$a a A b X c$], [$a a b a$], [$a a b b b c$])][b)][
  $S => A X => a A X => a a A X => a a A b X c$. Limbajul e $a^i b^n c^n union a^n b^n c^k$: literele vin în ordinea $a$, $b$, $c$, deci a) și c) nu. d) $a a b b b c$: în $A X$ ar trebui $b^3 c^1$ egale, în $Y C$ ar trebui $a^2 b^3$ egale: nu.
]
#g(228)[Fie $G_1 = (V_1, Sigma, R_1, S_1)$ și $G_2 = (V_2, Sigma, R_2, S_2)$ două GIC. Ce regulă putem adăuga astfel încât să obținem gramatica ce generează $cal(L)(G_1) inter cal(L)(G_2)$?][#o4([niciuna dintre variante], [$S -> S_1 S_2$], [$S -> S_1 | S_2 | S S$], [$S -> S_1 S_2 | S_2 S_1 | S S$])][a)][
  LIC *nu* e închisă la intersecție: ${a^n b^n c^k} inter {a^k b^n c^n} = {a^n b^n c^n}$. Deci nu există o asemenea construcție. b) dă concatenarea, $S -> S_1 | S_2$ ar da reuniunea, iar cu $S S$ se adaugă și steaua.
]
#g(232)[Fie $Sigma = {a, b, c}$ și $G$: $S -> A X | Y C$, $A -> a A | e$, $C -> c C | e$, $X -> b X c | e$, $Y -> a Y b | e$. Cum este $cal(L)(G)$ în cel mai strict sens?][#o4([limbaj finit], [limbaj cu un număr impar de elemente], [limbaj independent de context, dar nu regulat], [limbaj regulat])][c)][
  $cal(L)(G) = {a^i b^n c^n} union {a^n b^n c^k}$: LIC (avem gramatica). Nu e regulat: intersectat cu $b^* c^*$ dă ${b^n c^n}$. (Limbajul e și *inerent ambiguu*: cuvintele $a^n b^n c^n$ au două derivări.)
]
#g(257)[Fie $k > 0$; definim clasa gramaticilor $G_k$ ca fiind gramaticile ale căror reguli au forma $u -> v$, unde $u in (V - Sigma)^*$, $|u| <= k$, $v in V^*$. Ce clasă de limbaje corespunde gramaticilor descrise de $G_1$?][#o4([limbaje independente de context], [nu se poate afirma nimic], [limbaje Turing acceptate], [limbaje dependente de context])][a)][
  Pentru $k = 1$, în stânga e un singur neterminal (exact definiția GIC: $A -> v$, cu $v$ orice șir de terminale și neterminale). ($u = e$ în stânga nu adaugă nimic util.) Pentru $k >= 2$, în stânga pot sta mai multe neterminale și se ajunge la gramatici generale (Turing acceptate).
]
#g(286)[Fie $G$ cu simbolul de start $S$: $S -> S_1 S_2$, $S_1 -> a S_1 b | e$, $S_2 -> b S_2 a | e$. Alegeți afirmația care este întotdeauna adevărată.][#o4([cuvintele din $L(G)$ au lungime pară], [$L(G) = {a^n b^(2n) a^n | n >= 0}$], [cuvintele din $L(G)$ conțin mai multe $a$-uri decât $b$-uri], [cuvintele din $L(G)$ se termină în $a$])][a)][
  $L(G) = {a^n b^n b^m a^m | n, m >= 0}$: lungimea $2n + 2m$, pară. b) cere $n = m$, ceea ce gramatica nu impune. c) fals: numărul de $a$ e egal cu cel de $b$. d) fals: $a b$ sau $e$.
]
#g(290)[Fie $G$ o GIC cu regulile $S -> 1 B 1 | 0 B 0 | A S A$, $B -> A B A | \#$, $A -> 0 | 1$. Alegeți varianta corectă:][#o4([nicio variantă], [$cal(L)(G) = {w \# w^c | w in {0, 1}^*}$, unde $x^c$ este complementul șirului binar $x$], [$cal(L)(G) = {w \# w^R | w in {0, 1}^*}$], [$cal(L)(G) = {w \# x | w in {0, 1}^*, |w| = |x|, x != (w^R)^c}$])][d)][
  Citim gramatica din exterior spre interior: $A S A$ pune câte un simbol *oarecare* la ambele capete, apoi o dată (obligatoriu) $1 B 1$ sau $0 B 0$ pune *același* simbol în poziții simetrice, apoi $A B A$ simboluri oarecare, și $\#$ la mijloc. Deci $w \# x$ cu $|w| = |x|$ și cel puțin o pereche simetrică egală: $w_i = x_(|x| + 1 - i)$. „Nicio pereche egală” ar însemna exact $x = (w^R)^c$ (răsturnat și complementat). Așadar $L = {w \# x | |w| = |x|, x != (w^R)^c}$ (în enunțul testului formula e scrisă stângaci, „$x != w \# (w^R)^c$”). Observă că $w != e$ (altfel $x = e = (e^R)^c$). Verificat prin program până la lungimea 9.
]
#g(313)[Fie $G$ o GIC cu regulile $S -> \# | A S A$, $A -> 0 | 1$. Alegeți varianta corectă:][#o4([nicio variantă], [$cal(L)(G) = {w \# w^R | w in {0, 1}^*}$], [$cal(L)(G) = {w \# w^c | w in {0, 1}^*}$], [$cal(L)(G) = {w \# x | w in {0, 1}^*, |w| = |x|}$])][d)][
  $A S A$ pune câte un simbol *oarecare* de fiecare parte, independent: lungimile sunt egale, conținutul nu e legat. Pentru $w \# w^R$ ar fi fost nevoie de $S -> 0 S 0 | 1 S 1 | \#$. Vezi și nr. 290.
]
