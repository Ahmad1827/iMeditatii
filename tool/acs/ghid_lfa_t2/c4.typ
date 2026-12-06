#import "tpl.typ": *

= Forma normală Chomsky (FNC)

#defn(t: "FNC (seminarul 9)")[
  $G = (V, Sigma, R, S)$ e în *forma normală Chomsky* dacă *orice* regulă e de forma
  $ A -> a quad (a in Sigma) quad "sau" quad A -> B C quad (B, C in V without Sigma). $
  $B$ și $C$ pot fi egale între ele sau cu $A$ (de exemplu $A -> A A$ e permisă). Nu există reguli $A -> e$, deci $e in.not L(G)$.
]

#teorema(t: "Teoremă")[Pentru orice GIC $G$ există $G'$ în FNC cu $L(G') = L(G) without {e}$. (Dacă $e in.not L(G)$, chiar $L(G') = L(G)$.)]

#teorema(t: "Numărul de pași")[
  Dacă $G$ e în FNC și $w in L(G)$, $|w| = n >= 1$, atunci *orice* derivare a lui $w$ are exact $2 n - 1$ pași:
  - $n - 1$ pași cu reguli $A -> B C$: fiecare crește lungimea formei cu 1, de la $S$ (lungime 1) la $n$ neterminale;
  - $n$ pași cu reguli $A -> a$: fiecare transformă un neterminal în terminal.
  $ underbrace(S =>^* A_1 A_2 dots A_n, n - 1 "pași") underbrace(=>^* w, n "pași") $
  Consecință: în FNC nu există $A =>^+ A$ (o formă nu se poate „scurta”), deci un cuvânt are un număr *finit* de derivări. Asta face posibil algoritmul pentru $w in L(G)$ (cap. 9).
]

#problema[Exemplul din seminar][
  $G$: $S -> a | S S$. E în FNC? Ce limbaj generează? Scrieți o derivare dreaptă pentru $a a a$.
][
  Da ($S -> a$ și $S -> S S$ au formele permise). $L(G) = a^+ = a a^*$. Derivare dreaptă, $2 dot 3 - 1 = 5$ pași:
  $ S attach(=>, br: "dr") S S attach(=>, br: "dr") S S S attach(=>, br: "dr") S S a attach(=>, br: "dr") S a a attach(=>, br: "dr") a a a $
]

== Algoritmul de aducere în FNC

Patru pași, mereu în ordinea asta (Lewis & Papadimitriou, 3.6):

+ *Terminalele din reguli lungi.* În orice regulă cu partea dreaptă de lungime $>= 2$, înlocuiește fiecare terminal $a$ cu un neterminal nou $X_a$ și adaugă $X_a -> a$.
+ *Reguli lungi.* $A -> B_1 B_2 dots B_k$ cu $k >= 3$ devine $A -> B_1 A_1$, $A_1 -> B_2 A_2$, …, $A_(k - 2) -> B_(k - 1) B_k$ (neterminale noi).
+ *Reguli $e$.* Calculează $E = {A | A =>^* e}$ prin marcare: întâi $A$ cu $A -> e$, apoi orice $A$ cu o regulă $A -> x$ în care *toate* simbolurile lui $x$ sunt marcate. Apoi, pentru fiecare regulă $A -> B C$: dacă $B in E$ adaugi $A -> C$, dacă $C in E$ adaugi $A -> B$. Ștergi toate regulile $A -> e$.
+ *Reguli unitate* ($A -> B$). Pentru fiecare $A$ calculezi $D(A) = {B | A =>^* B}$ ($A in D(A)$; dacă $B in D(A)$ și $B -> C$, atunci $C in D(A)$). Ștergi toate regulile $A -> B$ și, pentru fiecare $B in D(A)$ și fiecare regulă *neunitate* $B -> x$, adaugi $A -> x$.

#capcana[La pasul 3, *nu* adaugi $A -> e$ când ambele $B$, $C$ sunt în $E$: $e$ se pierde (de aceea FNC generează $L(G) without {e}$). Și repetă marcarea până nu se mai schimbă nimic: un neterminal poate deveni anulabil abia după ce alții au fost marcați.]

#problema[FNC pentru gramatica din fișă][
  Aduceți în FNC: $S -> a S b S | b S a S | e$.
][
  *1. Terminale.* $S -> X_a S X_b S | X_b S X_a S | e$, $X_a -> a$, $X_b -> b$.

  *2. Reguli lungi.* $S -> X_a A_1$, $A_1 -> S A_2$, $A_2 -> X_b S$; $S -> X_b B_1$, $B_1 -> S B_2$, $B_2 -> X_a S$; plus $S -> e$.

  *3. Reguli $e$.* $E = {S}$ ($A_1 -> S A_2$ nu e anulabil, pentru că $A_2$ nu e). Adăugăm: din $A_1 -> S A_2$: $A_1 -> A_2$; din $A_2 -> X_b S$: $A_2 -> X_b$; din $B_1 -> S B_2$: $B_1 -> B_2$; din $B_2 -> X_a S$: $B_2 -> X_a$. Ștergem $S -> e$.

  *4. Reguli unitate.* $D(A_1) = {A_1, A_2, X_b}$, $D(A_2) = {A_2, X_b}$, $D(B_1) = {B_1, B_2, X_a}$, $D(B_2) = {B_2, X_a}$. Rezultatul:
  $ S &-> X_a A_1 | X_b B_1 \
    A_1 &-> S A_2 | X_b S | b, quad A_2 -> X_b S | b \
    B_1 &-> S B_2 | X_a S | a, quad B_2 -> X_a S | a \
    X_a &-> a, quad X_b -> b $
  Generează ${w | |w|_a = |w|_b} without {e}$ (verificat până la lungimea 10). De exemplu $a b$: $S => X_a A_1 => a A_1 => a b$, $3 = 2 dot 2 - 1$ pași.
]

#problema[FNC cu reguli unitate și $e$][
  Aduceți în FNC: $S -> A S A | a B$, $A -> B | S$, $B -> b | e$.
][
  *1–2.* $a B$ are un terminal: îl lăsăm pentru final (sau introducem $X_a$ acum, e totuna). $S -> A S A$ devine $S -> A A_1$, $A_1 -> S A$. Avem: $S -> A A_1 | a B$, $A_1 -> S A$, $A -> B | S$, $B -> b | e$.

  *3.* $E$: $B$ ($B -> e$), apoi $A$ ($A -> B$). $S$ și $A_1$ nu: $S -> A A_1$ cere $A_1 in E$, iar $A_1 -> S A$ cere $S in E$; $S -> a B$ conține un terminal. $E = {A, B}$. Adăugăm $S -> A_1$ (din $S -> A A_1$), $A_1 -> S$ (din $A_1 -> S A$), $S -> a$ (din $S -> a B$). Ștergem $B -> e$:
  $ S -> A A_1 | A_1 | a B | a, quad A_1 -> S A | S, quad A -> B | S, quad B -> b $

  *4.* $D(S) = {S, A_1}$, $D(A_1) = {A_1, S}$, $D(A) = {A, B, S, A_1}$, $D(B) = {B}$. Copiem regulile neunitate:
  $ S &-> A A_1 | S A | X_a B | a \
    A_1 &-> S A | A A_1 | X_a B | a \
    A &-> b | A A_1 | S A | X_a B | a \
    B &-> b, quad X_a -> a $
  ($X_a$ a înlocuit $a$-ul din $a B$.) Verificat: generează exact $L(G) without {e}$.
]

#problema[FNC pentru $a^n b^n$][
  Scrieți o gramatică în FNC pentru ${a^n b^n | n >= 1}$.
][
  Pornim de la $S -> a S b | a b$. Terminale: $S -> X_a S U | X_a U$, $X_a -> a$, $U -> b$. Regula lungă: $S -> X_a B$, $B -> S U$. Rezultat:
  $ S -> X_a B | X_a U, quad B -> S U, quad X_a -> a, quad U -> b $
]

== Algoritmul CYK (opțional, dar rapid)

Pentru $G$ în FNC și $w = w_1 dots w_n$, completezi un tabel triunghiular: $X_(i, j)$ = neterminalele care generează $w_i dots w_j$. Rândul de jos: ${A | A -> w_i}$. Mai sus: $A in X_(i, j)$ dacă există o tăietură $i <= k < j$ și o regulă $A -> B C$ cu $B in X_(i, k)$, $C in X_(k + 1, j)$. $w in L(G) <=> S in X_(1, n)$. Timp $O(n^3 |R|)$.

#problema[CYK pe gramatica din fișă (în FNC)][
  Cu gramatica în FNC de mai sus (pentru $|w|_a = |w|_b$), aplicați CYK pe $w = a b b a$.
][
  #tabel(
    columns: 5,
    [lungime], [poz. 1], [poz. 2], [poz. 3], [poz. 4],
    [4], [$S$], [], [], [],
    [3], [$A_1$], [$A_1, A_2$], [], [],
    [2], [$S$], [$emptyset$], [$S$], [],
    [1 ($a, b, b, a$)], [$X_a, B_1, B_2$], [$X_b, A_1, A_2$], [$X_b, A_1, A_2$], [$X_a, B_1, B_2$],
  )
  De exemplu $X_(1, 2)$ ($a b$): $S -> X_a A_1$ cu $X_a in X_(1, 1)$, $A_1 in X_(2, 2)$. $X_(2, 4)$ ($b b a$): $A_1 -> X_b S$ cu $X_b in X_(2, 2)$, $S in X_(3, 4)$; și $A_2 -> X_b S$. $X_(1, 4)$: $S -> X_a A_1$ cu tăietura după primul simbol. $S in X_(1, 4)$, deci $a b b a in L(G)$.
]
