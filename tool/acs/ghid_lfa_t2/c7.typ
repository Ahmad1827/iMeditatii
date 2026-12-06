#import "tpl.typ": *

= Conversia GIC → APD (P3, seminarul 9)

#defn(t: "Construcția (seminarul 9)")[
  Din $G = (V, Sigma, R, S)$ construim $M = (K, Sigma, Gamma, Delta, s, F)$ cu
  $ K = {q_0, q_1}, quad Gamma = V, quad s = q_0, quad F = {q_1} $
  și trei tipuri de tranziții:
  + $((q_0, e, e), (q_1, S))$: pune simbolul de start pe stivă;
  + pentru fiecare regulă $A -> x in R$: $((q_1, e, A), (q_1, x))$: *expandează*: scoate neterminalul din vârf și pune partea dreaptă a regulii (primul simbol al lui $x$ ajunge în vârf);
  + pentru fiecare $a in Sigma$: $((q_1, a, a), (q_1, e))$: *potrivește*: un terminal din vârf trebuie să fie egal cu litera citită.
  Numărul de tranziții: $1 + |R| + |Sigma|$.
]

#apd(("q0-q1": "e, e/S", "q1-q1": ("e, A/x " + "quad (A -> x in R)", "a, a/e " + "quad (a in Sigma)")),
  (q0: (0, 0), q1: (4, 0)), final: ("q1",), st: ("q1-q1": (anchor: top)))

#teorema(t: "De ce merge")[
  Stiva ține, la fiecare moment, *partea încă necitită a formei propoziționale* dintr-o derivare stângă. Precis: pentru $w in Sigma^*$ și $alpha in V^*$ care începe cu un neterminal (sau e vid),
  $ S attach(=>, br: "st", tr: *) w alpha quad <=> quad (q_1, w, S) tack.r_M^* (q_1, e, alpha). $
  Cu $alpha = e$: $w in L(G) <=> M$ acceptă $w$. Fiecare pas de *expandare* e un pas al derivării stângi; pașii de *potrivire* doar consumă terminalele din stânga formei.
]

#idee[APD-ul obținut e (aproape mereu) *nedeterminist*: când în vârf e $A$ și sunt mai multe reguli pentru $A$, automatul „ghicește” regula. Nu contează: acceptarea cere un singur drum bun. Și nu are nevoie de altă stare decât $q_1$: toată „memoria” e pe stivă.]

#capcana[Pe test: (1) $Gamma = V$ conține și terminalele, nu doar neterminalele; (2) se pune pe stivă *toată* partea dreaptă $x$ dintr-o dată, cu primul simbol în vârf ($e, S \/ a S b$ pune $a$ deasupra); (3) regula $A -> e$ devine $e, A \/ e$ (doar scoate $A$); (4) nu uita tranzițiile $a, a \/ e$ pentru *fiecare* terminal.]

#problema[Exemplul din seminar][
  Construiți APD-ul pentru $G$: $S -> a S a | b S b | a | b$ peste $Sigma = {a, b}$ și urmăriți calculul pe $a b b b a$.
][
  #apd(("q0-q1": "e, e/S", "q1-q1": ("e, S/a S a", "e, S/b S b", "e, S/a", "e, S/b", "a, a/e", "b, b/e")),
    (q0: (0, 0), q1: (4, 0)), final: ("q1",), st: ("q1-q1": (anchor: top)))
  $M = ({q_0, q_1}, {a, b}, {S, a, b}, Delta, q_0, {q_1})$. Calculul urmează derivarea stângă $S => a S a => a b S b a => a b b b a$:
  $ & (q_0, a b b b a, e) tack.r (q_1, a b b b a, S) tack.r (q_1, a b b b a, a S a) tack.r (q_1, b b b a, S a) \
    & tack.r (q_1, b b b a, b S b a) tack.r (q_1, b b a, S b a) tack.r (q_1, b b a, b b a) tack.r (q_1, b a, b a) tack.r (q_1, a, a) tack.r (q_1, e, e) $
  Pe stivă: $S$, apoi $a S a$ (după $e, S \/ a S a$), apoi $S a$ (după $a, a \/ e$), … exact desenul de pe tablă. Limbajul: palindroamele de lungime impară.
]

#problema[Fișa, 2a: $S -> a S b b | e$][
  Construiți APD-ul prin conversie; arătați calculul pe $a b b$.
][
  $Delta$: $((q_0, e, e), (q_1, S))$, $((q_1, e, S), (q_1, a S b b))$, $((q_1, e, S), (q_1, e))$, $((q_1, a, a), (q_1, e))$, $((q_1, b, b), (q_1, e))$.
  $ (q_0, a b b, e) tack.r (q_1, a b b, S) tack.r (q_1, a b b, a S b b) tack.r (q_1, b b, S b b) tack.r (q_1, b b, b b) tack.r (q_1, b, b) tack.r (q_1, e, e) $
]

#problema[Fișa, 1: $S -> a S b S | b S a S | e$][
  Construiți APD-ul și dați *două* calcule de acceptare diferite pentru $a b a b$. Ce legătură are cu ambiguitatea?
][
  Tranzițiile: $q_0 ->^(e, e \/ S) q_1$, iar pe $q_1$: $e, S \/ a S b S$; $e, S \/ b S a S$; $e, S \/ e$; $a, a \/ e$; $b, b \/ e$.

  Calculul 1 (derivarea stângă $S => a S b S => a b S => a b a S b S => a b a b S => a b a b$):
  $ & (q_1, a b a b, S) tack.r (q_1, a b a b, a S b S) tack.r (q_1, b a b, S b S) tack.r (q_1, b a b, b S) tack.r (q_1, a b, S) \
    & tack.r (q_1, a b, a S b S) tack.r (q_1, b, S b S) tack.r (q_1, b, b S) tack.r (q_1, e, S) tack.r (q_1, e, e) $
  Calculul 2 (derivarea stângă $S => a S b S => a b S a S b S => dots$): după primul $a$, $S$ din vârf se expandează cu $b S a S$ în loc de $e$:
  $ (q_1, b a b, S b S) tack.r (q_1, b a b, b S a S b S) tack.r (q_1, a b, S a S b S) tack.r (q_1, a b, a S b S) tack.r dots tack.r (q_1, e, e) $
  Fiecare derivare stângă dă un calcul de acceptare diferit: gramatica ambiguă dă un APD cu mai multe drumuri de acceptare pentru același cuvânt.
]

#problema[Fișa, 3b: cuvinte separate prin $c$][
  Convertiți $S -> P | P c S$, $P -> a P a | b P b | a | b | e$ în APD.
][
  $Gamma = {S, P, a, b, c}$. Tranzițiile pe $q_1$: $e, S \/ P$; $e, S \/ P c S$; $e, P \/ a P a$; $e, P \/ b P b$; $e, P \/ a$; $e, P \/ b$; $e, P \/ e$; $a, a \/ e$; $b, b \/ e$; $c, c \/ e$; plus $q_0 ->^(e, e \/ S) q_1$. În total $1 + 7 + 3 = 11$ tranziții. Comparat cu APD-ul „de mână” din cap. 11 (cu fund de stivă), acesta nu are nevoie de niciun truc: $c$-ul de pe stivă face separarea.
]

== Observația din seminar: 2 stări, stivă binară

#teorema(t: "Observație")[Orice APD poate fi redus la un APD cu *2 stări* și *alfabet de stivă binar*.]

De ce: (1) *2 stări*: APD $->$ GIC $->$ APD; conversia de mai sus dă mereu $K = {q_0, q_1}$. (2) *Stivă binară*: fiecare simbol din $Gamma = V$ primește un cod de aceeași lungime $k = ⌈log_2 |V|⌉$ peste ${0, 1}$. Cum tranzițiile pot scoate și pune *șiruri*, $e, A \/ x$ devine $e, "cod"(A) \/ "cod"(x)$ (codurile concatenate), iar $a, a \/ e$ devine $a, "cod"(a) \/ e$. Codurile au aceeași lungime, deci vârful stivei se citește fără ambiguitate.

#capcana[Asta merge pentru că în cursul nostru $Delta subset.eq (K times Sigma^* times Gamma^*) times (K times Gamma^*)$: se scoate un *șir*. În cărțile în care APD-ul scoate un singur simbol, rezultatul cu stiva binară cere stări în plus.]

== Conversia inversă (APD → GIC), pe scurt

Există și ea (Lewis & Papadimitriou, 3.4): APD-ul se aduce întâi la o formă „simplă” (fiecare tranziție scoate exact un simbol, cu un fund de stivă), apoi neterminalele sunt triplete $chevron.l p, A, q chevron.r$ = „din starea $p$, cu $A$ în vârf, ajung în $q$ după ce am scos $A$”. Pentru test e suficient să știi că există: *GIC și APD descriu aceeași clasă*, deci orice întrebare despre un APD se poate pune despre o gramatică, și invers.
