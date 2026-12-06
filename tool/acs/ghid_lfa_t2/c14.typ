#import "tpl.typ": *

= Foaie de memorat

- *GIC*: $G = (V, Sigma, R, S)$, $R subset.eq (V without Sigma) times V^*$ finită. $=>$, $=>^*$ (0+ pași), $=>^+$ (1+), stânga / dreapta.
- *Ambiguă*: un cuvânt cu 2 arbori = 2 derivări *stângi*. Arbori $<->$ derivări stângi $<->$ derivări drepte.
- *Regulată*: $A -> w B | w$ (dreapta) sau $A -> B w | w$ (stânga); *nu le amesteca*.
- *FNC*: $A -> B C | a$; $e in.not L$; derivare = $2 |w| - 1$ pași. Ordinea: terminale, reguli lungi, $e$, unitate.
- *APD*: $Delta subset.eq (K times Sigma^* times Gamma^*) times (K times Gamma^*)$; $u, beta \/ gamma$; acceptă cu *stare finală și stivă goală*.
- *GIC → APD*: $q_0 ->^(e, e \/ S) q_1$; $e, A \/ x$ pentru $A -> x$; $a, a \/ e$ pentru $a in Sigma$; $F = {q_1}$, $Gamma = V$.
- *Închidere*: $union$, $dot$, $*$, $R$, $inter "LR"$, $without "LR"$ da; $inter$, complement, diferență nu; $"LR" without "LIC"$ nu neapărat.
- *Decidabile*: $w in L$, vid (marcare), finit, $L inter R = emptyset$, $L subset.eq R$. *Nedecidabile*: $= Sigma^*$, $=$, $inter = emptyset$ între LIC, $R subset.eq L$, ambiguitatea.
- *Nu sunt LIC*: $a^n b^n c^n$, $w w$, $a^n b^m c^n d^m$, $|w|_a = |w|_b = |w|_c$.
