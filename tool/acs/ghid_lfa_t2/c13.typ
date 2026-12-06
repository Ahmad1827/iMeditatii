#import "tpl.typ": *

= Test simulat (50 de minute, 12 puncte)

+ *(3p)* $G$: $S -> S S | a S b | e$. a) Derivare stângă și dreaptă pentru $a a b b a b$. b) Arborele. c) E ambiguă? d) Gramatică regulată pentru $L(G) inter (a b)^*$.
+ *(3p)* APD pentru ${w c v | w in {a, b}^*, v = overline(w)^R}$, unde $overline(w)$ schimbă $a <-> b$. Urmăriți calculul pe $a b c a b$.
+ *(2p)* Gramatică pentru ${a^i b^j c^(i + 2 j)}$ și APD-ul obținut prin conversie.
+ *(2p)* Decidabil? a) $L(G)$ conține un cuvânt cu $a b$ ca subcuvânt; b) $L(G_1) inter L(G_2) = emptyset$.
+ *(2p, bonus)* APD-ul cu o stare $s$ (inițială, finală): $a, e \/ A$; $b, A \/ e$; $b, e \/ B$; $a, B \/ e$. Ce acceptă?
+ *(2p, bonus)* Arătați că dacă $L$ e LIC, atunci $L inter {w | |w| "par"}$ e LIC.

== Barem și rezolvări

*1.* a) cap. 1 (0,75p). b) $S -> S S$, stânga $a S b$ cu $a S b -> a b$ în interior, dreapta $a b$ (0,5p). c) Da: $e$ are infinit de mulți arbori; sau $a b a b a b$ cu tăieturile $S S$ în două locuri (1p). d) $(a b)^* subset.eq L(G)$, deci $S -> a b S | e$ (0,75p).

*2.* Pune $w$ pe stivă, după $c$ scoate cu litere schimbate: $s$: $a, e \/ a$, $b, e \/ b$; $s -> f$: $c, e \/ e$; $f$: $a, b \/ e$, $b, a \/ e$. $(s, a b c a b, e) tack.r (s, b c a b, a) tack.r (s, c a b, b a) tack.r (f, a b, b a) tack.r (f, b, a) tack.r (f, e, e)$. (desen 1,5p, tuplu 0,5p, calcul 1p)

*3.* $S -> a S c | X$, $X -> b X c c | e$ (1p). Conversia: $q_0 ->^(e, e \/ S) q_1$; pe $q_1$: $e, S \/ a S c$; $e, S \/ X$; $e, X \/ b X c c$; $e, X \/ e$; $a, a \/ e$; $b, b \/ e$; $c, c \/ e$ (1p).

*4.* a) Da: $L(G) inter Sigma^* a b Sigma^* != emptyset$, produs cu AFD, testul de vid (1p). b) Nu: nedecidabilă; LIC nu sunt închise la intersecție (1p).

*5.* ${w | |w|_a = |w|_b}$: stiva ține surplusul (cap. 5) (2p).

*6.* Produs APD × AFD-ul cu 2 stări al parității; sau cap. 8 (2p).
