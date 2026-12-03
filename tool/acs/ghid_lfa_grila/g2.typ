#import "tpl.typ": *

= Grilele din cursul 12 (16–30)

#grila(16)[
  Care sunt valorile de adevăr ale următoarelor propoziții:
  - Pentru $forall L in "LR"$, există un $L'$ care nu este LIC astfel încât $L subset.eq L'$;
  - Pentru $forall L in "LIC"$, există un $L'$ care nu este LR astfel încât $L subset.eq L'$.
][
  #ops([adevărat, adevărat], [fals, adevărat], [fals, fals], [adevărat, fals])
][c][
  Ambele încep cu „pentru *orice* $L$”, deci ajunge *un* $L$ pentru care nu există $L'$. Luăm $L = Sigma^*$: e regulat, deci și LIC. Singurul limbaj peste $Sigma$ care îl conține e $L' = Sigma^*$ însuși, care e *și* regulat, *și* LIC.
  - Prima: pentru $L = Sigma^*$ nu există $L'$ ne-LIC cu $Sigma^* subset.eq L'$. *Falsă.*
  - A doua: pentru $L = Sigma^*$ nu există $L'$ neregulat cu $Sigma^* subset.eq L'$. *Falsă.*

  #variante(
    opt("a", false)[contraexemplul $Sigma^*$ le dărâmă pe amândouă.],
    opt("b", false)[a doua cade tot la $Sigma^*$.],
    opt("c", true)[fals, fals.],
    opt("d", false)[prima e falsă.],
  )

  #idee[Pentru *aproape* orice $L$ propozițiile ar fi adevărate (adaugi la $L$ un limbaj complicat, disjunct de el). Dar un $forall$ cade la un singur contraexemplu: caută cazurile extreme, $emptyset$ și $Sigma^*$.]
]

#grila(17)[
  Fie $L = {u v w v^R | u, v, w in {a, b}^*, |u| = |w| = 2}$. Cum este $L$ în cel mai strict sens?
][
  #ops([finit], [LIC], [nu este LIC], [LR])
][b][
  *E LIC:* $u$ și $w$ au lungime fixă, iar $v dots v^R$ e un tipar imbricat (ca la palindroame). Gramatica:
  $ S -> D T quad quad T -> a T a | b T b | D quad quad D -> a a | a b | b a | b b $
  $D$ generează cele două litere ale lui $u$ (respectiv $w$), iar $T$ pune $v$ în stânga și $v^R$ în dreapta, cu $w$ la mijloc.

  *Nu e regulat:* intersectăm cu limbajul regulat $a a dot a^* b a a b dot a^*$ (adică $u = a a$, apoi $a^m b a a b a^n$). Un astfel de cuvânt e în $L$ doar dacă $m = n$: după $u$, restul are forma $v w v^R$, deci citit de la cele două capete trebuie să fie „oglindit” până la cele 2 litere din mijloc; $a^m b dots$ și $dots b a^n$ se oglindesc doar pentru $m = n$. Rămâne ${a a a^n b a a b a^n}$, neregulat (pompare). (Verificat și prin forță brută pentru $m, n <= 3$.)

  *Nu e finit:* $v$ poate fi oricât de lung.

  #variante(
    opt("a", false)[infinit: $|v|$ nelimitat.],
    opt("b", true)[LIC, dar nu LR.],
    opt("c", false)[gramatica de mai sus îl generează.],
    opt("d", false)[$v$ și $v^R$ trebuie comparate pe o lungime nemărginită.],
  )

  #capcana[Compară cu grila 27: acolo $v$ apare de două ori *în aceeași ordine*, dar are lungime *fixă*, deci limbajul e regulat.]
]

#grila(18)[
  Ce tip de limbaj este $L = {a^n b^k c^(n + p) | n, k >= 0, p in [-n, infinity)}$?
][
  #ops([LIC], [finit], [nu este LIC], [LR])
][d][
  Notăm $m = n + p$. Cum $p >= -n$, avem $m >= 0$, și $m$ poate lua *orice* valoare $>= 0$ (alegi $p = m - n$). Deci exponentul lui $c$ nu mai depinde de $n$:
  $ L = {a^n b^k c^m | n, k, m >= 0} = cal(L)(a^* b^* c^*) $
  Regulat. Legătura dintre $a$ și $c$ e doar aparentă.

  #variante(
    opt("a", false)[e LIC, dar nu în cel mai strict sens: e regulat.],
    opt("b", false)[infinit.],
    opt("c", false)[e regulat.],
    opt("d", true)[$a^* b^* c^*$.],
  )
]

#grila(19)[
  Ce tip de limbaj este $L = {a^n b^(3k) c^k d^(2n + p) f^r g^(p + r) | n, k, p, r >= 0}$?
][
  #ops([LIC], [finit], [nu este LIC], [LR])
][a][
  Desfacem $d^(2n + p) = d^(2n) d^p$ și $g^(p + r) = g^r g^p$:
  $ a^n thin underbrace(b^(3k) c^k, "imbricat") thin d^(2n) quad d^p thin underbrace(f^r g^r, "imbricat") thin g^p $
  Sunt două bucăți lipite: $a^n (b^(3k) c^k) d^(2n)$ și $d^p (f^r g^r) g^p$. În fiecare, perechile se închid ca parantezele ($a$ cu $d$ înconjoară $b$ cu $c$; $d$ cu $g$ înconjoară $f$ cu $g$). Gramatica:
  $ S -> A B quad A -> a A d d | C quad C -> b b b C c | e quad B -> d B g | F quad F -> f F g | e $

  *Nu e regulat:* intersectăm cu limbajul regulat $a^* d^*$. Fără $b$, $c$, $f$, $g$ în cuvânt, trebuie $k = 0$, $r = 0$ și $p + r = 0$, deci $p = 0$. Rămâne $L inter a^* d^* = {a^n d^(2n) | n >= 0}$, neregulat (pompare pe $a$-uri).

  #variante(
    opt("a", true)[LIC, dar nu LR.],
    opt("b", false)[infinit.],
    opt("c", false)[gramatica de mai sus îl generează.],
    opt("d", false)[$a^n d^(2n)$ cere un contor.],
  )
]

#grila(20)[
  Ce limbaj generează gramatica $S -> a b | b a | S S | S | a | b | e$?
][
  #ops([$cal(L)(((a b union b a union a a union b b)(a union b union e))^*)$], [$cal(L)((a b a union b a b)^*)$], [$cal(L)((a b a union a a b union b a a union b a b)^*)$], [$cal(L)((a union b)^*)$])
][d][
  $S -> a | b$ dă cuvintele de lungime 1, $S -> S S$ le lipește, $S -> e$ dă vidul. Deci $S$ generează *orice* cuvânt peste ${a, b}$: $(a union b)^*$. ($S -> a b | b a$ și $S -> S$ nu adaugă nimic nou.)

  #variante(
    opt("a", false)[fiecare bucată are lungime 2 sau 3, deci nu poate da cuvântul $a$ (lungime 1), care e generat de $S -> a$.],
    opt("b", false)[lungimile sunt multipli de 3: lipsește $a$.],
    opt("c", false)[tot multipli de 3: lipsește $a$ (și $a a a$, $b b b$).],
    opt("d", true)[orice cuvânt.],
  )
]

#grila(21)[
  Dacă $R$ este un limbaj regulat și $L$ este un limbaj independent de context, cum este $L without R$?
][
  #ops([Nu este LIC], [LIC], [LR], [Nu se poate afirma nimic])
][b][
  $L without R = L inter overline(R)$. LR e închisă la complement, deci $overline(R)$ e regulat; LIC intersectat cu LR e LIC. Deci $L without R$ e *întotdeauna* LIC.

  #variante(
    opt("a", false)[e mereu LIC.],
    opt("b", true)[închiderea la intersecția cu un regulat.],
    opt("c", false)[nu întotdeauna: $L = {a^n b^n}$, $R = emptyset$ dă $L without R = L$, neregulat.],
    opt("d", false)[se poate afirma: e LIC.],
  )

  #capcana[*Invers*, $R without L = R inter overline(L)$ nu e neapărat LIC: $overline(L)$ poate să nu fie LIC.]
]

#grila(22)[
  Ce limbaj generează următoarea gramatică?
  $ S -> S S | A | B quad quad B -> B B | B | b quad quad A -> a A a | a | C quad quad C -> a | e $
][
  #ops([$cal(L)(((a a)^*(a union e) union (b b)^*)^*)$], [$emptyset$], [$cal(L)(a^*(a union e) a^* b^* b^*)$], [$cal(L)((a^* union b b^*)^*)$])
][d][
  De jos în sus:
  - $C$ dă $a$ sau $e$.
  - $A -> a A a$ pune câte un $a$ de fiecare parte: $A scripts(=>)^* a^m A a^m$, apoi $A -> a$ sau $A -> C$. Rezultă $a^(2m + 1)$ sau $a^(2m)$: *orice* $a^k$, $k >= 0$. Deci $A$ dă $a^*$.
  - $B -> B B | b$ dă $b^+ = b b^*$.
  - $S -> S S | A | B$: orice lipire de bucăți $a^*$ și $b^+$, deci $(a^* union b b^*)^+$. Cum $A scripts(=>)^* e$, conține și $e$. Acesta e tot $(a union b)^*$.

  #variante(
    opt("a", false)[$(a a)^*(a union e) = a^*$, dar $(b b)^*$ dă doar blocuri cu *număr par* de $b$; lipite între ele (fără $a$ între), tot par. Cuvântul $b$ lipsește.],
    opt("b", false)[gramatica generează, de exemplu, $a$ și $b$.],
    opt("c", false)[$a^*(a union e) a^* b^* b^* = a^* b^*$: niciun $a$ după un $b$. Lipsește $b a$, generat prin $S => S S scripts(=>)^* b a$.],
    opt("d", true)[$(a^* union b b^*)^* = (a union b)^*$, exact ce generează gramatica.],
  )
]

#grila(23)[
  Fie $M_1 = {L | L in "LIC"}$, $M_2 = {L | L in "LR"}$ și $M_3 = {L_1 inter L_2 | L_1 in M_1 "și" L_2 in M_2}$. Alegeți afirmația adevărată:
][
  #ops([$M_3 = M_2$], [$M_3 = M_1$], [$M_3 = emptyset$], [$M_3 = M_1 without M_2$])
][b][
  Două incluziuni:
  - $M_3 subset.eq M_1$: intersecția unui LIC cu un LR e LIC.
  - $M_1 subset.eq M_3$: orice LIC $L$ se scrie $L = L inter Sigma^*$, iar $Sigma^*$ e regulat.

  Deci $M_3 = M_1$ (toate LIC).

  #variante(
    opt("a", false)[$M_3$ conține $a^n b^n = a^n b^n inter Sigma^*$, care nu e regulat.],
    opt("b", true)[cele două incluziuni.],
    opt("c", false)[$M_3$ conține de exemplu $emptyset$ și $Sigma^*$; o mulțime de limbaje care conține limbajul vid *nu* e mulțimea vidă.],
    opt("d", false)[$M_1 without M_2$ = LIC care nu sunt regulate; dar $M_3$ conține și limbajele regulate ($R = R inter Sigma^*$).],
  )
]

#grila(24)[
  Cum este mulțimea limbajelor independente de context?
][
  #ops([nu se poate specifica], [infinit numărabilă], [nenumărabilă], [finită])
][b][
  - *Cel mult numărabilă:* fiecare LIC are o GIC, iar o gramatică e un obiect finit, care se poate scrie ca un șir peste un alfabet finit. Șirurile sunt numărabile, deci și gramaticile, deci și limbajele generate.
  - *Infinită:* ${a^n}$ e LIC pentru fiecare $n$ (chiar finit), și sunt infinit de multe.

  #variante(
    opt("a", false)[se poate: argumentul de mai sus.],
    opt("b", true)[infinită și numărabilă.],
    opt("c", false)[nenumărabilă e mulțimea *tuturor* limbajelor, $2^(Sigma^*)$. LIC e doar o parte numărabilă din ea.],
    opt("d", false)[${a}, {a a}, {a a a}, dots$ sunt infinit de multe LIC.],
  )
]

#grila(25)[
  Fie $L = {w in {a, b}^* | |w| = 2k + 1, k >= 0, w "are același simbol la început, la mijloc și la final"}$. Cum este $L$ în cel mai strict sens?
][
  #ops([finit], [LR], [nu este LIC], [LIC])
][d][
  *E LIC.* Pentru „simbolul din mijloc este $x$” folosim $M_x -> a M_x a | a M_x b | b M_x a | b M_x b | x$: pune câte un simbol oarecare de fiecare parte, deci $x$ ajunge exact la mijloc. Apoi:
  $ S -> a | b | a thin M_a thin a | b thin M_b thin b $
  Cuvintele de lungime 1 ($a$, $b$) sunt și ele în $L$: început = mijloc = final. Pentru restul, $S$ pune primul și ultimul simbol, egale, iar mijlocul lui $w$ e mijlocul cuvântului generat de $M_x$, deci tot $x$.

  *Nu e regulat:* $L inter a b^* a b^* a = {a b^i a b^j a | i = j}$, pentru că mijlocul cuvântului $a b^i a b^j a$ (lungime $i + j + 3$, impară doar dacă $i + j$ e par) cade pe $a$-ul din mijloc exact când $i = j$. ${a b^n a b^n a}$ nu e regulat (pompare pe $b$-urile din stânga).

  #variante(
    opt("a", false)[infinit: $a b^n a b^n a$ pentru orice $n$.],
    opt("b", false)[trebuie găsit mijlocul, ceea ce cere un contor.],
    opt("c", false)[gramatica de mai sus.],
    opt("d", true)[LIC, dar nu LR.],
  )
]

#grila(26)[
  Fie expresia regulată $E = a^* b^*$. Care dintre următoarele expresii regulate este validă și echivalentă cu $E$?
][
  #ops([$(a union b)^* emptyset^* b^*$], [$(a union emptyset)^*(b emptyset^* union a emptyset)^*$], [$((a union b)^* emptyset) a^* b^* emptyset^*$], [$(a union b)^* inter a^* b^*$])
][b][
  Simplificăm cu $emptyset^* = e$, $alpha emptyset = emptyset$, $alpha union emptyset = alpha$:
  - b) $(a union emptyset)^* = a^*$; $b emptyset^* = b$; $a emptyset = emptyset$; deci $(b union emptyset)^* = b^*$. Total: $a^* b^*$. Validă și echivalentă.

  #variante(
    opt("a", false)[$= (a union b)^* b^* = (a union b)^*$, care conține $b a in.not cal(L)(E)$.],
    opt("b", true)[se reduce exact la $a^* b^*$.],
    opt("c", false)[conține $(a union b)^* emptyset = emptyset$, concatenat cu restul, deci totul e $emptyset$.],
    opt("d", false)[limbajul ar fi chiar $a^* b^*$, dar $inter$ *nu* e operație a expresiilor regulate, deci expresia nu e *validă*.],
  )
]

#grila(27)[
  Fie $L = {v w v | v, w in {a, b}^*, |v| = 2}$. Cum este $L$ în cel mai strict sens?
][
  #ops([finit], [LR], [nu este LIC], [LIC])
][b][
  $v$ are lungime *fixă* 2, deci doar 4 valori: $a a, a b, b a, b b$. Atunci
  $ L = a a (a union b)^* a a union a b (a union b)^* a b union b a (a union b)^* b a union b b (a union b)^* b b $
  o reuniune de 4 ER, deci regulat. Altfel spus: cuvintele de lungime $>= 4$ ale căror primele 2 litere coincid cu ultimele 2; un AFD ține minte primele 2 litere și ultimele 2 citite (informație mărginită). (Verificat prin forță brută pentru lungimi $<= 10$.)

  #variante(
    opt("a", false)[$w$ e oarecare, deci infinit.],
    opt("b", true)[ER-ul de mai sus.],
    opt("c", false)[e regulat, deci și LIC.],
    opt("d", false)[e LIC, dar *cel mai strict* e LR.],
  )

  #capcana[Arată ca $w w$ (care nu e LIC), dar partea repetată e *mărginită*. Limita $|v| = 2$ schimbă totul.]
]

#grila(28)[
  Fie $L_1 = {0^i 1^j | i, j >= 0, i != j}$ și $L_2 = {0^i 1^j | i, j >= 0, i = j}$. Care dintre următoarele afirmații este corectă?
][
  #ops([$L_1, L_2$ sunt LIC, dar nu LR, și $L_1 union L_2$ este LR], [$L_1, L_2, L_1 union L_2$ sunt LIC, dar nu LR], [$L_1, L_2, L_1 union L_2$ sunt finite], [$L_1, L_2, L_1 union L_2$ sunt LR])
][a][
  - $L_2 = {0^n 1^n}$: LIC ($S -> 0 S 1 | e$), nu LR (exemplul clasic).
  - $L_1$: LIC, ca reuniune $0^+ {0^n 1^n} union {0^n 1^n} 1^+$ (mai mulți $0$ sau mai mulți $1$): $S -> A T | T B$, $T -> 0 T 1 | e$, $A -> 0 A | 0$, $B -> 1 B | 1$. *Nu* e LR: dacă ar fi, $0^* 1^* without L_1 = L_2$ ar fi regulat (diferență de regulate).
  - $L_1 union L_2 = {0^i 1^j | i, j >= 0} = 0^* 1^*$: regulat.

  #variante(
    opt("a", true)[exact ce am arătat.],
    opt("b", false)[reuniunea e regulată.],
    opt("c", false)[toate sunt infinite.],
    opt("d", false)[$L_1$ și $L_2$ nu sunt regulate.],
  )

  #idee[E exemplul clasic pentru „reuniunea e regulată, dar bucățile nu” (vezi și grila 14).]
]

#grila(29)[
  Fie $L$ un limbaj acceptat de un APD cu $|Gamma| = 1$. Atunci $L$ poate fi acceptat și de:
][
  #ops([APD fără cicluri], [AFN], [AFD], [APD])
][d][
  „Acceptat și de un APD” e adevărat prin ipoteză (orice APD cu $|Gamma| = 1$ e un APD). Întrebarea e de ce celelalte sunt false.

  Cu un singur simbol de stivă, stiva e un *contor*, iar un contor ajunge pentru limbaje *neregulate*. Exemplu: $L = {a^n b^n}$ cu $Gamma = {A}$: din $p$, la fiecare $a$ pui un $A$ ($((p, a, e), (p, A))$); treci în $q$ ($((p, e, e), (q, e))$); la fiecare $b$ scoți un $A$ ($((q, b, A), (q, e))$); $q$ finală. Acceptă cu stiva goală doar când numărul de $b$ e egal cu numărul de $a$.

  #variante(
    opt("a", false)[un APD al cărui graf de stări nu are cicluri face cel mult $|K| - 1$ tranziții, deci citește cuvinte de lungime mărginită și acceptă doar limbaje *finite*. Nu poate accepta $a^n b^n$.],
    opt("b", false)[AFN-urile acceptă doar LR, iar $a^n b^n$ nu e regulat.],
    opt("c", false)[la fel ca AFN.],
    opt("d", true)[singura variantă adevărată întotdeauna.],
  )
]

#grila(30)[
  Fie $L_1, L_2 in "LIC"$, $L_3, L_4 in "LR"$ și $L_5$ un limbaj cu $|L_5| < infinity$. Cum este $L$, unde
  $ L = (((L_1 without L_2) inter (Sigma^* without L_1)) Sigma^*)^* inter (((L_3 L_4) union L_2) without L_5)^* $
][
  #ops([finit], [nu se poate specifica], [LR], [LIC])
][a][
  *Nu analiza fiecare bucată: simplifică.*
  + $L_1 without L_2 subset.eq L_1$, iar $Sigma^* without L_1 = overline(L_1)$. Deci $(L_1 without L_2) inter overline(L_1) subset.eq L_1 inter overline(L_1) = emptyset$.
  + $emptyset dot Sigma^* = emptyset$.
  + $emptyset^* = {e}$.
  + $L = {e} inter X^*$, unde $X^*$ e partea din dreapta. Orice stea conține $e$, deci $L = {e}$.

  $L = {e}$ are un singur cuvânt: e *finit*.

  #variante(
    opt("a", true)[$L = {e}$.],
    opt("b", false)[se poate: $L = {e}$, oricare ar fi limbajele date.],
    opt("c", false)[e și regulat, dar cel mai strict e finit.],
    opt("d", false)[e și LIC, dar cel mai strict e finit. Capcana: „LIC” pare răspunsul pentru că apar $L_1, L_2$ LIC și operații la care LIC nu e închisă.],
  )
]
