#import "tpl.typ": *

= Testul C

#block(width: 100%, inset: 10pt, stroke: 0.8pt + albastru, radius: 3pt)[
  #text(weight: "bold")[LFA · Testul 2 (LIC) · varianta C] #h(1fr) Timp: 50 de minute · total 12 puncte (din oficiu 0)

  #item(1, "3p", "gramatici")[
    Fie $G$: $S -> a B | b A$, $A -> a | a S | b A A$, $B -> b | b S | a B B$.
    + *(0,75p)* Scrieți o derivare stângă și o derivare dreaptă pentru $a a b b$.
    + *(0,75p)* Desenați arborele lui $a a b b$. Arătați că orice cuvânt generat de $G$ are la fel de multe $a$-uri ca $b$-uri.
    + *(0,75p)* Arătați că $G$ este ambiguă.
    + *(0,75p)* Fie $G_2$: $S -> a S | S b | e$. Este $G_2$ o gramatică regulată? Este $L(G_2)$ un limbaj regulat? Dați o gramatică regulată la dreapta și una la stânga pentru $L(G_2)$.
  ]
  #item(2, "3p", "automate pushdown")[
    Fie APD-ul $M$ de mai jos ($p$ inițială, $f$ finală).
    #apd(("p-p": ("a, e/X", "b, e/e"), "p-f": "c, e/e", "f-f": ("b, X/e", "a, e/e")), (p: (0, 0), f: (3.5, 0)), final: ("f",),
      st: ("p-p": (anchor: top), "f-f": (anchor: top)))
    + *(0,5p)* Scrieți $M$ ca tuplu. Este $M$ determinist?
    + *(1p)* Arătați calculul lui $M$ pe $a b c a b$ și pe $a a c b$. Care sunt acceptate?
    + *(1p)* Ce limbaj acceptă $M$? Justificați.
    + *(0,5p)* Modificați $M$ astfel încât să accepte ${w c v | w, v in {a, b}^*, |w|_a >= |v|_b}$.
  ]
  #item(3, "2p", "gramatică + GIC → APD")[
    Fie $L = {w in {a, b}^* | |w|_a = |w|_b + 1}$.
    + *(1p)* Scrieți o GIC pentru $L$ și justificați.
    + *(1p)* Construiți APD-ul obținut prin conversia GIC → APD și arătați calculul lui pe $b a a$.
  ]
  #item(4, "2p", "proprietăți algoritmice")[
    Fie $G, G_1, G_2$ GIC peste ${a, b}$ și $D$ un AFD. Se poate determina algoritmic dacă (justificați):
    #grid(columns: (1fr, 1fr), row-gutter: 5pt,
      [a) $e in L(G)$;], [b) $L(G_1) inter L(G_2) = emptyset$;],
      [c) $L(D) subset.eq L(G)$;], [d) $L(G)$ conține un cuvânt de lungime pară care începe cu $b$?])
  ]
  #item(5, "2p", "bonus 1, practic")[
    Fie $M_1$ APD-ul pentru ${a^n b^n}$: $p$ inițială, $q$ finală, cu $a, e \/ A$ pe $p$, $e, e \/ e$ de la $p$ la $q$ și $b, A \/ e$ pe $q$. Fie $D$ AFD-ul care acceptă cuvintele cu un număr par de $b$-uri.
    + *(1,5p)* Construiți APD-ul produs pentru $L(M_1) inter L(D)$ și desenați-l (doar stările accesibile).
    + *(0,5p)* Ce limbaj acceptă?
  ]
  #item(6, "2p", "bonus 2, teoretic")[
    Fie $L = {w in {a, b, c}^* | |w|_a = |w|_b = |w|_c}$.
    + *(1p)* Arătați că $L$ nu este LIC (puteți folosi faptul că ${a^n b^n c^n}$ nu e LIC).
    + *(1p)* Arătați că $overline(L)$ este LIC. Ce rezultă despre închiderea LIC la complement?
  ]
]

#pagebreak()
== Barem și rezolvări

#rez(1, "3 puncte", "gramatici")[
  *a)* #pct[0,75p] Stânga: $S => a B => a a B B => a a b B => a a b b$ (în $a a B B$ se înlocuiește *primul* $B$).

  Dreapta: $S => a B => a a B B => a a B b => a a b b$ (în $a a B B$ se înlocuiește *ultimul* $B$).

  Regulile, în ordine: $S -> a B$, $B -> a B B$, $B -> b$, $B -> b$.

  *b)* #pct[0,25p arborele]
  #align(center, arbore(("S", "a", ("B", "a", ("B", "b"), ("B", "b")))))
  #pct[0,5p invariantul] Ideea gramaticii: $A$ generează cuvinte cu *un $a$ în plus*, $B$ cuvinte cu *un $b$ în plus*. Dăm fiecărui simbol o pondere: $a$ și $A$ valorează $+1$, $b$ și $B$ valorează $-1$, $S$ valorează $0$. Fiecare regulă păstrează ponderea:
  $ S -> a B: 0 = 1 - 1, quad A -> a | a S | b A A: 1 = 1 = 1 + 0 = -1 + 2, quad B -> b | b S | a B B: -1 = -1 = -1 + 0 = 1 - 2 $
  Deci orice formă derivată din $S$ are ponderea $0$, iar un cuvânt de terminale cu ponderea 0 are $|w|_a = |w|_b$. (De fapt, $L(G)$ = toate cuvintele *nevide* cu $|w|_a = |w|_b$; verificat până la lungimea 10.)

  *c)* #pct[0,75p] $a a b b a b$ are două derivări stângi:
  - $S => a B => a a B B => a a b B => a a b b S => a a b b a B => a a b b a b$
  - $S => a B => a a B B => a a b S B => a a b b A B => a a b b a B => a a b b a b$
  Diferă la al patrulea pas: primul $B$ din $a a B B$ devine $b$ în prima, $b S$ în a doua.
  #align(center, grid(columns: 2, column-gutter: 1.5cm,
    arbore(("S", "a", ("B", "a", ("B", "b"), ("B", "b", ("S", "a", ("B", "b")))))),
    arbore(("S", "a", ("B", "a", ("B", "b", ("S", "b", ("A", "a"))), ("B", "b")))),
  ))
  (E cel mai scurt exemplu: toate cuvintele de lungime cel mult 5 au un singur arbore.)

  *d)* #pct[0,75p] $G_2$ *nu* e regulată: $S -> a S$ e la dreapta, dar $S -> S b$ e la stânga, iar într-o gramatică regulată nu se amestecă cele două forme. Limbajul *este* regulat: $a$-urile se pun la stânga lui $S$, $b$-urile la dreapta, deci $L(G_2) = a^* b^*$. (Și $G_2$ e ambiguă: $a b$ are doi arbori, după ordinea în care se aplică $S -> a S$ și $S -> S b$.)
  $ "la dreapta:" S -> a S | B, thick B -> b B | e quad quad "la stânga:" S -> S b | A, thick A -> A a | e $
  ($S -> B$ e permisă: e de forma $A -> w B$ cu $w = e$.) Verificat până la lungimea 10.
]

#barem[P1: d) 0,25p „nu e regulată” cu motivul, 0,25p „$L$ e regulat, $a^* b^*$”, 0,25p cele două gramatici. Cine răspunde „gramatica nu e regulată, deci limbajul nu e regulat” pierde 0,25p: sunt două întrebări diferite.]

#rez(2, "3 puncte", "automate pushdown")[
  *a)* #pct[0,5p] $M = ({p, f}, {a, b, c}, {X}, Delta, p, {f})$, cu
  $ Delta = {((p, a, e), (p, X)), ((p, b, e), (p, e)), ((p, c, e), (f, e)), ((f, b, X), (f, e)), ((f, a, e), (f, e))} $
  Este *determinist*: din fiecare configurație se poate aplica cel mult o tranziție (în $p$, cele trei tranziții citesc litere diferite; în $f$, la fel; nu există tranziții $e$).

  *b)* #pct[0,5p] $(p, a b c a b, e) tack.r (p, b c a b, X) tack.r (p, c a b, X) tack.r (f, a b, X) tack.r (f, b, X) tack.r (f, e, e)$: acceptat.

  #pct[0,5p] $(p, a a c b, e) tack.r (p, a c b, X) tack.r (p, c b, X X) tack.r (f, b, X X) tack.r (f, e, X)$. S-a citit tot, dar stiva nu e goală. $M$ e determinist, deci acesta e *singurul* calcul: $a a c b$ nu e acceptat.

  *c)* #pct[1p] În $p$ se citește $w in {a, b}^*$ și se pune câte un $X$ pentru fiecare $a$ (deci $|w|_a$ simboluri). Un singur $c$ trece în $f$ (și nu se mai poate citi alt $c$). În $f$ se citește $v in {a, b}^*$: fiecare $b$ scoate un $X$ (și se blochează dacă nu mai e niciunul), $a$-urile sunt ignorate. Stiva e goală la final $<=>$ s-au scos exact $|w|_a$ simboluri:
  $ L(M) = {w c v | w, v in {a, b}^*, |w|_a = |v|_b} $
  Verificat până la lungimea 8.

  *d)* #pct[0,5p] Adăugăm pe $f$ tranziția $e, X \/ e$: $X$-urile rămase (când $|w|_a > |v|_b$) pot fi scoase fără să citim nimic.
  #apd(("p-p": ("a, e/X", "b, e/e"), "p-f": "c, e/e", "f-f": ("b, X/e", "a, e/e", "e, X/e")), (p: (0, 0), f: (3.5, 0)), final: ("f",),
    st: ("p-p": (anchor: top), "f-f": (anchor: top)))
  Acum $M$ nu mai e determinist ($b, X \/ e$ și $e, X \/ e$ se pot aplica amândouă), dar acceptă exact ${w c v | |w|_a >= |v|_b}$ (verificat).
]

#barem[P2: c) 0,5p limbajul, 0,5p justificarea. „$L(M) = {a^n c b^n}$” (adică ignori $a$-urile și $b$-urile care nu se potrivesc): 0,25p. d) a pune $e, X \/ e$ pe $p$ în loc de $f$ e greșit: ar scoate $X$-uri *înainte* de $c$.]

#rez(3, "2 puncte", "gramatică + GIC → APD")[
  *a)* #pct[1p] Fie $T$ gramatica pentru $|x|_a = |x|_b$ (de la seminar): $T -> a T b T | b T a T | e$. Atunci
  $ S -> T a T, quad T -> a T b T | b T a T | e $
  *Justificare.* $subset.eq$: $T a T$ are $|.|_a - |.|_b = 0 + 1 + 0 = 1$. $supset.eq$: fie $w$ cu $|w|_a - |w|_b = 1$. Diferența pe prefixe pornește de la 0 și se termină la 1, schimbându-se cu $plus.minus 1$ la fiecare literă. Luăm *primul* prefix unde ea devine 1: acel prefix se termină cu $a$, iar înaintea acestui $a$ diferența era 0. Deci $w = u a v$ cu $|u|_a = |u|_b$ și $|v|_a = |v|_b$, adică $u, v in L(T)$. Verificat până la lungimea 10.

  *b)* #pct[0,5p] $Gamma = {S, T, a, b}$, $1 + 4 + 2 = 7$ tranziții:
  #apd(("q0-q1": "e, e/S", "q1-q1": ("e, S/T a T", "e, T/a T b T", "e, T/b T a T", "e, T/e", "a, a/e", "b, b/e")),
    (q0: (0, 0), q1: (4, 0)), final: ("q1",), st: ("q1-q1": (anchor: top)))
  #pct[0,5p] Derivarea stângă $S => T a T => b T a T a T => b a T a T => b a a T => b a a$ (primul $T$ devine $b T a T$):
  $ & (q_0, b a a, e) tack.r (q_1, b a a, S) tack.r (q_1, b a a, T a T) tack.r (q_1, b a a, b T a T a T) tack.r (q_1, a a, T a T a T) \
    & tack.r (q_1, a a, a T a T) tack.r (q_1, a, T a T) tack.r (q_1, a, a T) tack.r (q_1, e, T) tack.r (q_1, e, e) $
]

#barem[P3: $S -> a S b S | b S a S | a$ pare naturală, dar e greșită: fiecare $S$ are un $a$ în plus, deci $a S b S$ are *două* în plus. Generează $b a a a$ (care nu e în $L$) și nu generează $a a b$ (după $a$, cel mai scurt cuvânt are lungimea 4). O gramatică fără justificare: 0,5p din 1p. La b): primul simbol al părții drepte ajunge în vârf: $e, S \/ T a T$ pune $T$ deasupra.]

#rez(4, "2 puncte", "proprietăți algoritmice")[
  *a)* #pct[0,5p] *Da.* $e in L(G) <=> S$ e *anulabil*. Marcăm neterminalele $A$ cu o regulă $A -> e$, apoi orice $A$ cu o regulă $A -> x$ în care toate simbolurile din $x$ sunt neterminale marcate; repetăm până nu se mai schimbă nimic. Răspunsul e „da” dacă $S$ e marcat.

  *b)* #pct[0,5p] *Nu*, nedecidabilă. Pentru un LIC și un LR merge produsul APD × AFD, dar pentru două LIC produsul ar avea două stive. Intersecția a două LIC nu e nici măcar mereu LIC.

  *c)* #pct[0,5p] *Nu*, nedecidabilă. Pentru $D$ care acceptă tot, întrebarea devine $L(G) = Sigma^*$, nedecidabilă. (Ar trebui să testăm $L(D) inter overline(L(G)) = emptyset$, dar complementul lui $L(G)$ nu e mereu LIC.)

  *d)* #pct[0,5p] *Da.* $R = {w | w "începe cu" b, |w| "par"}$ e regulat: $b (a | b) ((a | b)(a | b))^*$, cu un AFD cu 4 stări. Întrebarea e $L(G) inter R != emptyset$: produs APD × AFD, APD → GIC, testul de vid.
]

#capcana[Comparați c) cu P4 b) din testul B: $L(G) subset.eq L(A)$ e decidabilă, $L(D) subset.eq L(G)$ nu. Uită-te de partea cui ar trebui luat complementul: al automatului finit se poate, al gramaticii nu.]

#rez(5, "2 puncte (bonus)", "practic")[
  *a)* #pct[1,5p] $D$ are stările $r_0$ (număr par de $b$-uri; inițială, finală) și $r_1$; $b$ schimbă starea, $a$ o lasă pe loc. Produsul are stările $(x, r)$, cu $x in {p, q}$, $r in {r_0, r_1}$; inițială $(p, r_0)$, finală $(q, r_0)$. Fiecare tranziție a lui $M_1$ se combină cu fiecare stare a lui $D$, iar $D$ avansează cu litera citită (la $e$ stă pe loc):
  - $a, e \/ A$: $(p, r_0) -> (p, r_0)$ și $(p, r_1) -> (p, r_1)$ ($a$ nu schimbă paritatea);
  - $e, e \/ e$: $(p, r_0) -> (q, r_0)$ și $(p, r_1) -> (q, r_1)$;
  - $b, A \/ e$: $(q, r_0) -> (q, r_1)$ și $(q, r_1) -> (q, r_0)$.
  $(p, r_1)$ nu e accesibilă: din $p$ nu se citește niciun $b$. Rămân trei stări, $P_0 = (p, r_0)$, $Q_0 = (q, r_0)$, $Q_1 = (q, r_1)$:
  #apd(("P0-P0": "a, e/A", "P0-Q0": "e, e/e", "Q0-Q1": "b, A/e", "Q1-Q0": "b, A/e"), (P0: (0, 0), Q0: (3.5, 0), Q1: (7, 0)), final: ("Q0",),
    st: ("P0-P0": (anchor: top), "Q0-Q1": (curve: .5), "Q1-Q0": (curve: .5)))
  *b)* #pct[0,5p] ${a^n b^n | n "par"} = {a^(2 k) b^(2 k) | k >= 0}$. Verificat până la lungimea 12.
]

#rez(6, "2 puncte (bonus)", "teoretic")[
  *a)* #pct[1p] $a^* b^* c^*$ e regulat și
  $ L inter a^* b^* c^* = {a^n b^n c^n | n >= 0} $
  Dacă $L$ ar fi LIC, intersecția cu un limbaj regulat ar fi LIC (produs APD × AFD). Contradicție, deci $L$ nu e LIC.

  *b)* #pct[0,75p gramatica] $w in overline(L)$ $<=>$ $|w|_a != |w|_b$ sau $|w|_b != |w|_c$, adică
  $ overline(L) = {|w|_a > |w|_b} union {|w|_b > |w|_a} union {|w|_b > |w|_c} union {|w|_c > |w|_b} $
  Fiecare bucată e LIC. Pentru $|w|_a > |w|_b$ (cu $c$-uri oriunde):
  $ P_1 -> T_1 a Q_1, quad Q_1 -> P_1 | T_1, quad T_1 -> a T_1 b T_1 | b T_1 a T_1 | c T_1 | e $
  $T_1$ generează $|x|_a = |x|_b$ (cu $c$-uri oriunde), $Q_1$ generează $|x|_a >= |x|_b$. Ca la P3: primul prefix unde $|.|_a - |.|_b$ devine 1 se termină cu $a$, deci $w = u a v$ cu $u in L(T_1)$ și $|v|_a >= |v|_b$. La fel $P_2 -> T_1 b Q_2$, $Q_2 -> P_2 | T_1$ pentru $|w|_b > |w|_a$, iar $P_3$, $P_4$ cu $T_3 -> b T_3 c T_3 | c T_3 b T_3 | a T_3 | e$. În final $S -> P_1 | P_2 | P_3 | P_4$ (reuniunea). Verificat până la lungimea 7.

  #pct[0,25p concluzia] $overline(L)$ e LIC, dar complementul lui, $L$, nu e. Deci *LIC nu sunt închise la complement*, cu un exemplu concret.
]

#barem[P6: a) cine „demonstrează” că $L$ nu e LIC spunând „trebuie numărate trei litere, iar stiva numără doar două” primește 0,25p: e intuiția, nu o demonstrație. b) Se acceptă și un APD nedeterminist care ghicește care din cele patru inegalități are loc (0,75p), cu stiva ca un contor cu semn ($A$-uri pentru surplus pozitiv, $B$-uri pentru negativ).]
