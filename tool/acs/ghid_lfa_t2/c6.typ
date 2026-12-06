#import "tpl.typ": *

= Scrierea gramaticilor (P3)

== Tehnicile

#tabel(
  columns: (auto, 1fr, auto),
  [*Tehnica*], [*Ideea*], [*Șablon*],
  [Imbricare], [Două blocuri legate: fiecare pas pune câte ceva la *ambele capete*.], [$S -> a S b | e$],
  [Proporție], [$a^n b^(k n)$: fiecare pas pune un $a$ și $k$ de $b$.], [$S -> a S b b | e$],
  [Interval], [$n <= m <= 2 n$: fiecare pas alege câți $b$ pune.], [$S -> a S b | a S b b | e$],
  [Inegalitate], [$m > n$: perechile, apoi un surplus nevid de $b$.], [$S -> a S b | B$, $B -> b B | b$],
  [Concatenare], [Blocuri *independente* unul de altul: câte un neterminal pentru fiecare.], [$S -> X Y$],
  [Reuniune], [„sau”: câte o ramură pentru fiecare condiție.], [$S -> S_1 | S_2$],
  [Stelare], [Un șir de bucăți de același fel, cu separator sau fără.], [$S -> X S | e$, $S -> P | P c S$],
  [Blocuri în blocuri], [$a^n b^m c^m d^n$: imbricarea exterioară, apoi cea interioară.], [$S -> a S d | X$, $X -> b X c | e$],
  [Fără ordine], [$|w|_a = |w|_b$: fiecare $a$ își are $b$-ul pereche, oriunde.], [$S -> a S b S | b S a S | e$],
  [Diferență], [$w != w^R$: aceeași margine o vreme, apoi *un* loc unde diferă, apoi orice.], [$S -> a S a | b S b | a U b | b U a$],
)

#idee[Când limbajul pare complicat, *descompune-l* cu operațiile față de care LIC sunt închise (reuniune, concatenare, stelare): scrie $L = L_1 union L_2$ sau $L = L_1 L_2$ sau $L = L_1^*$, cu $L_i$ din catalog, și combină gramaticile. Așa e gândită problema 3 din fișă.]

#capcana[Neterminalele diferitelor bucăți trebuie să fie *diferite*. Dacă refolosești $S$ în două bucăți (de exemplu $S -> S C$ în loc de $S -> X C$ cu $X -> a X b | e$), $S$ va genera tot limbajul în locul bucății și obții alt limbaj. Verifică mereu pe 2–3 cuvinte scurte, și pe $e$.]

== Catalog (toate verificate cu programul)

#tabel(
  columns: (1fr, 1.25fr),
  [*Limbajul*], [*Gramatica*],
  [${a^n b^n | n >= 0}$], [$S -> a S b | e$],
  [${a^n b^(2 n)}$], [$S -> a S b b | e$],
  [${a^n b^m | n <= m <= 2 n}$], [$S -> a S b | a S b b | e$ (ambiguă) sau $S -> a S b | T$, $T -> a T b b | e$],
  [${a^n b^m | 2 n <= m <= 3 n}$], [$S -> a S b b | a S b b b | e$],
  [${a^n b^m | m > n}$], [$S -> a S b | B$, $B -> b B | b$],
  [${a^n b^m | n >= m}$], [$S -> a S b | A$, $A -> a A | e$],
  [${a^n b^m | n != m}$], [$S -> a S b | A | B$, $A -> a A | a$, $B -> b B | b$],
  [${w c w^R | w in {a, b}^*}$], [$S -> a S a | b S b | c$],
  [${w | w = w^R}$ (palindroame)], [$S -> a S a | b S b | a | b | e$],
  [${w | w != w^R}$], [$S -> a S a | b S b | a U b | b U a$, $U -> a U | b U | e$],
  [paranteze echilibrate ($a$ = „(”)], [$S -> a S b S | e$ (neambiguă) sau $S -> S S | a S b | e$],
  [${w | |w|_a = |w|_b}$], [$S -> a S b S | b S a S | e$ sau $S -> S S | a S b | b S a | e$],
  [${w | |w|_a >= |w|_b}$], [$S -> a S | a S b S | b S a S | e$],
  [${w | |w|_a > |w|_b}$], [$S -> T a T$, $T -> a T | a T b T | b T a T | e$],
  [${w | |w|_a = 2 |w|_b}$], [$S -> S S | a S a S b | a S b S a | b S a S a | e$],
  [${a^i b^j c^k | j = i + k}$], [$S -> X Y$, $X -> a X b | e$, $Y -> b Y c | e$],
  [${a^i b^j c^k | k = i + j}$], [$S -> a S c | X$, $X -> b X c | e$],
  [${a^i b^j c^k | i = k}$], [$S -> a S c | B$, $B -> b B | e$],
  [${a^i b^j c^k | i != j}$], [$S -> D C$, $D -> a D b | A | B$, $A -> a A | a$, $B -> b B | b$, $C -> c C | e$],
  [${a^n b^n c^m d^m}$], [$S -> X Y$, $X -> a X b | e$, $Y -> c Y d | e$],
  [${a^n b^m c^m d^n}$], [$S -> a S d | X$, $X -> b X c | e$],
  [$\{a^n b^n | n >= 1\}^*$], [$S -> X S | e$, $X -> a X b | a b$],
  [${a, b}^* without {a^n b^n}$], [$S -> T | N$, $T -> U b a U$, $U -> a U | b U | e$, $N -> a N b | A | B$, $A -> a A | a$, $B -> b B | b$],
)

#capcana[Limbaje care *nu* sunt LIC (nu le căuta gramatică): ${a^n b^n c^n}$, ${w w | w in {a, b}^*}$, ${a^n b^m c^n d^m}$, ${a^(n^2)}$, ${a^p | p "prim"}$, ${w | |w|_a = |w|_b = |w|_c}$. Două legături „încrucișate” sau trei blocuri egale depășesc o stivă.]

== Cum argumentezi că gramatica e corectă

Pe test e suficient un argument scurt, în două direcții:
- $L(G) subset.eq L$: un *invariant* al formelor propoziționale, prin inducție pe numărul de pași (ex.: „fiecare regulă pune un $a$ la stânga și doi $b$ la dreapta lui $S$, deci orice formă e $a^k S b^(2 k)$ sau $a^k b^(2 k)$”).
- $L subset.eq L(G)$: pentru un cuvânt oarecare din $L$, *construiești* derivarea (ex.: „pentru $a^n b^(2 n)$ aplici de $n$ ori $S -> a S b b$, apoi $S -> e$”), sau inducție pe lungime: descompui cuvântul după prima literă și perechea ei.

#problema[$\{w | |w|_a > |w|_b\}$][
  Scrieți o gramatică și justificați-o.
][
  Fie $d(u) = |u|_a - |u|_b$. Pentru $w$ cu $d(w) >= 1$, fie $x$ *cel mai lung prefix* cu $d(x) = 0$. După $x$, $d$ nu mai revine la 0, deci următoarea literă e un $a$ (altfel $d$ ar coborî la $-1$ și ar trebui să treacă iar prin 0 ca să ajungă la $d(w) >= 1$). Așadar $w = x a y$ cu $d(x) = 0$ și $d(y) = d(w) - 1 >= 0$. Cu $T$ pentru „$|u|_a >= |u|_b$” (din catalog):
  $ S -> T a T, quad T -> a T | a T b T | b T a T | e $
  $L(G) subset.eq L$: fiecare $T$ dă $d >= 0$, iar $a$-ul din mijloc +1. $L subset.eq L(G)$: descompunerea de mai sus. Verificat până la lungimea 9.
]

#problema[Nepalindroamele][
  Gramatică pentru ${w in {a, b}^* | w != w^R}$.
][
  Un nepalindrom are, la un moment dat, o pereche de poziții simetrice cu litere diferite; până acolo marginile sunt egale, iar între ele orice:
  $ S -> a S a | b S b | a U b | b U a, quad U -> a U | b U | e $
  Fără $S -> e$, $a$, $b$: un palindrom nu are niciun loc de diferență. ($S -> a S a | b S b$ fără regulile cu $U$ n-ar termina niciodată.)
]

#problema[Complementul lui $a^n b^n$][
  Gramatică pentru ${a, b}^* without {a^n b^n | n >= 0}$.
][
  Un cuvânt nu e de forma $a^n b^n$ dacă (1) nu e de forma $a^* b^*$, adică conține $b a$; sau (2) e $a^n b^m$ cu $n != m$. Reuniune de două LIC:
  $ S -> T | N, quad T -> U b a U, quad U -> a U | b U | e, quad N -> a N b | A | B, quad A -> a A | a, quad B -> b B | b $
  Observă: complementul unui LIC *nu* e mereu LIC, dar aici este.
]

#problema[$a^i b^j c^k$ cu $i != j$][
  Gramatică pentru ${a^i b^j c^k | i != j}$.
][
  Concatenare: ${a^i b^j | i != j}$ (din catalog) urmat de $c^*$:
  $ S -> D C, quad D -> a D b | A | B, quad A -> a A | a, quad B -> b B | b, quad C -> c C | e $
]

#problema[Bucăți de $a^n b^n$][
  Gramatică pentru $\{a^n b^n | n >= 1\}^*$ și APD pentru același limbaj.
][
  Stelare: $S -> X S | e$, $X -> a X b | a b$. APD: ca la $a^n b^n$, dar după ce stiva s-a golit poți începe alt bloc. Ai nevoie de fund de stivă ca să știi când s-a golit: $i ->^(e, e \/ Z) p$, $p$: $a, e \/ A$; $p -> q$: $b, A \/ e$; $q$: $b, A \/ e$; $q -> p$: $a, Z \/ A Z$ (bloc nou doar cu stiva goală); $q -> f$: $e, Z \/ e$; $i$ e și ea legată de $f$ prin $e, e \/ e$ pentru cuvântul vid. Mai simplu: aplici conversia GIC → APD (cap. 7).
]
