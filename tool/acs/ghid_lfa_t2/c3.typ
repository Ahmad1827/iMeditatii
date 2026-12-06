#import "tpl.typ": *

= Gramatici regulate (P1)

#defn(t: "Gramatică regulată")[
  $G$ e *regulată la dreapta* dacă orice regulă $A -> x$ are $x in Sigma^* union Sigma^* (V without Sigma)$: partea dreaptă conține *cel mult un neterminal*, și dacă îl conține, el e *la sfârșit* ($A -> w B$ sau $A -> w$, cu $w in Sigma^*$).

  *Regulată la stânga*: $x in Sigma^* union (V without Sigma) Sigma^*$, neterminalul (dacă există) e *la început* ($A -> B w$ sau $A -> w$).

  (În curs, „regulată” fără alt cuvânt = la dreapta.)
]

#teorema[Un limbaj e regulat $<=>$ e generat de o gramatică regulată la dreapta $<=>$ e generat de o gramatică regulată la stânga.]

#capcana[*Nu amesteca* cele două forme. $S -> a A$, $A -> S b | e$ are o regulă la dreapta și una la stânga, iar limbajul ei e ${a^n b^(n - 1) | n >= 1}$, care *nu* e regulat ($S => a A => a S b => a a A b => a a S b b => dots$).]

#capcana[„Gramatica e regulată” $!=$ „limbajul e regulat”. $S -> S S | a$ nu e regulată (doi neterminali în dreapta), dar $L = a^+$ e regulat. Pe test citește atent ce se întreabă: forma regulilor sau limbajul. Și $S -> S S | a S | b S$ (Test 2, 2023): gramatica nu e regulată, iar $L(G) = emptyset$ (nicio regulă nu scapă de $S$), care e regulat.]

== Automat → gramatică regulată

Din AFN-ul $M = (K, Sigma, Delta, s, F)$ construiești $G = (K union Sigma, Sigma, R, s)$: *stările devin neterminale*,
- pentru fiecare tranziție $(p, u, q) in Delta$: regula $p -> u q$;
- pentru fiecare stare finală $f in F$: regula $f -> e$.

O derivare $s => u_1 q_1 => u_1 u_2 q_2 => dots => w f => w$ urmărește exact un drum de calcul al automatului. Invers, din $A -> w B$ faci o tranziție $A -> B$ cu eticheta $w$, iar din $A -> w$ o tranziție spre o stare finală nouă.

Pentru o gramatică *la stânga*: răstoarnă fiecare regulă ($A -> B w$ devine $A -> w^R B$) și obții o gramatică la dreapta pentru $L^R$; apoi automatul lui $L^R$, inversat, dă $L$.

#problema[Număr par de $a$][
  Scrieți o gramatică regulată pentru ${w in {a, b}^* | |w|_a "par"}$.
][
  AFD-ul are două stări, $P$ (par, inițială și finală) și $I$. Gramatica, cu stările ca neterminale:
  $ P -> a I | b P | e, quad I -> a P | b I $
  De exemplu $P => a I => a b I => a b a P => a b a$.
]

#problema[Conține $a a$: la dreapta și la stânga][
  Gramatică regulată la dreapta și una la stânga pentru ${w in {a, b}^* | w "conține" a a}$.
][
  La dreapta (citim de la stânga, ghicim unde începe $a a$):
  $ S -> a S | b S | a A, quad A -> a B, quad B -> a B | b B | e $
  La stânga (construim cuvântul de la dreapta spre stânga):
  $ S -> S a | S b | A a, quad A -> B a, quad B -> B a | B b | e $
  $S$ adaugă litere la sfârșit până alege $a a$ ($S -> A a$, $A -> B a$), iar $B$ generează orice prefix.
]

#problema[Se termină în $a b$][
  Gramatică regulată la stânga pentru ${w in {a, b}^* | w "se termină în" a b}$.
][
  $S -> A a b$, $A -> A a | A b | e$: $A$ generează orice prefix, $S$ pune $a b$ la sfârșit. Atenție: $S -> A b$, $A -> A a | A b | a$ ar fi greșit (generează cuvintele care *încep* cu $a$ și se termină în $b$).
]

#problema[E regulată? Ce limbaj?][
  Pentru fiecare gramatică spuneți dacă e regulată și ce limbaj generează: (a) $S -> a b S | a$; (b) $S -> a S b | e$; (c) $S -> A b$, $A -> A a | e$; (d) $S -> a S | S b | e$.
][
  (a) Regulată la dreapta. $L = (a b)^* a$.

  (b) Nu e regulată ($S$ e la mijloc). $L = {a^n b^n}$, nu e regulat.

  (c) Regulată la stânga. $L = a^* b$.

  (d) Nu e regulată (amestecă $a S$ cu $S b$), dar $L = a^* b^*$ e regulat: $a$-urile se pun la stânga, $b$-urile la dreapta, independent.
]

#problema[Gramatica unui AFD][
  AFD-ul cu stările $q_0$ (inițială), $q_1$, $q_2$ (finală) și tranzițiile $q_0 ->^a q_1$, $q_1 ->^b q_1$, $q_1 ->^a q_2$ (restul spre o stare capcană). Scrieți gramatica regulată și limbajul.
][
  $Q_0 -> a Q_1$, $Q_1 -> b Q_1 | a Q_2$, $Q_2 -> e$. Starea capcană nu contribuie (din ea nu se termină nicio derivare), deci nu-i scriem regulile. $L = a b^* a$.
]
