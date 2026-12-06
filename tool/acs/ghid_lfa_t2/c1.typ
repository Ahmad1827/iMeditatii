#import "tpl.typ": *

= Gramatici și derivări (P1)

#defn(t: "Definiție (GIC)")[
  O *gramatică independentă de context* este $G = (V, Sigma, R, S)$:
  - $V$ un alfabet (toate simbolurile), $Sigma subset.eq V$ terminalele, $V without Sigma$ neterminalele;
  - $S in V without Sigma$ simbolul de start;
  - $R subset.eq (V without Sigma) times V^*$ o mulțime *finită* de reguli. Regula $(A, x)$ se scrie $A -> x$.

  „Independentă de context”: în stânga fiecărei reguli e *un singur neterminal*, care se poate rescrie oriunde ar apărea, indiferent de ce e lângă el.
]

#defn(t: "Derivări")[
  Pentru $u, v in V^*$ și o regulă $A -> x$: $u A v => u x v$ (*un pas*: un singur neterminal e înlocuit cu partea dreaptă a unei reguli).
  - $=>^*$: zero sau mai mulți pași (închiderea reflexivă și tranzitivă). $x =>^* x$ mereu.
  - $=>^+$: *cel puțin un* pas.
  - *Derivare stângă* ($attach(=>, br: "st")$): la fiecare pas se rescrie neterminalul *cel mai din stânga*. *Derivare dreaptă* ($attach(=>, br: "dr")$): cel mai din dreapta.

  $L(G) = {w in Sigma^* | S =>^* w}$. Un $x in V^*$ cu $S =>^* x$ se numește *formă propozițională*. Un limbaj e *independent de context* (LIC) dacă e generat de o GIC.
]

#idee[O gramatică se „citește” neterminal cu neterminal: întreabă-te *ce cuvinte generează fiecare neterminal*. De exemplu în $S -> a S c | B$, $B -> b B c | e$: $B$ generează $b^j c^j$, iar $S$ pune $a$-uri în stânga și tot atâtea $c$-uri în dreapta unui cuvânt al lui $B$. Deci $L(G) = {a^i b^j c^(i + j) | i, j >= 0}$.]

== Metoda: „arătați că $S =>^* x$”

+ Scrie lanțul de forme propoziționale, *câte o regulă pe pas*. Subliniază (sau scrie deasupra săgeții) regula folosită.
+ Lucrează *înapoi* de la $x$ când nu vezi drumul: ce regulă a produs ultima bucată din $x$?
+ Nu sări pași: $S => a S b S => a S b b S a S$ înseamnă *un* pas ($S -> b S a S$ aplicat celui de-al doilea $S$). Două neterminale rescrise deodată = greșit.

#capcana[$=>^*$ nu cere derivare stângă: poți rescrie neterminalele în ce ordine vrei. Dar când enunțul spune „derivare stângă”, la *fiecare* pas rescrii neterminalul cel mai din stânga, chiar dacă îl duci în $e$. Dacă sari peste el (rescrii unul mai din dreapta), derivarea nu mai e stângă.]

#problema[Forme propoziționale][
  $G$: $S -> S S | a S b | e$. Arătați că (a) $S =>^* a a S b b S$; (b) $S =>^+ S$; (c) scrieți o derivare stângă și una dreaptă pentru $a a b b a b$.
][
  (a) $S => S S => a S b S => a a S b b S$ (regulile: $S -> S S$; $S -> a S b$ pe primul $S$; $S -> a S b$ pe $S$-ul din interior).

  (b) $S => S S => S$ (al doilea pas: $S -> e$ pe unul dintre ele). Două pași, deci $=>^+$. Așa ceva nu se poate în FNC (cap. 4).

  (c) Stânga (rescriem mereu primul neterminal):
  $ S => S S => a S b S => a a S b b S => a a b b S => a a b b a S b => a a b b a b $
  Dreapta (rescriem mereu ultimul neterminal):
  $ S => S S => S a S b => S a b => a S b a b => a a S b b a b => a a b b a b $
  Ambele au 6 pași: o derivare stângă și una dreaptă a aceluiași arbore folosesc *aceleași reguli*, doar în altă ordine.
]

#problema[Un invariant: ce *nu* se poate deriva][
  $G$: $S -> a S b S | b S a S | e$. Se poate $S =>^* a S a$?
][
  Nu. Fiecare regulă pune în forma propozițională *un* $a$ și *un* $b$ (sau niciunul, $S -> e$). Prin inducție pe numărul de pași, orice formă propozițională are $|x|_a = |x|_b$. $a S a$ are două $a$-uri și niciun $b$, deci nu e formă propozițională.

  Același argument dă $L(G) subset.eq {w | |w|_a = |w|_b}$. (Incluziunea inversă e și ea adevărată, cap. 11.)
]

#problema[Limbajul unei gramatici][
  Ce limbaje generează: (a) $S -> a S b b | e$; (b) $S -> a S c | B$, $B -> b B c | e$; (c) $S -> A A S | e$, $A -> a | b$; (d) $S -> S S | a$?
][
  (a) Fiecare aplicare a lui $S -> a S b b$ pune un $a$ la stânga și doi $b$ la dreapta: $S =>^n a^n S b^(2 n) => a^n b^(2 n)$. $L = {a^n b^(2 n) | n >= 0}$.

  (b) ${a^i b^j c^(i + j) | i, j >= 0}$ (vezi „Idee” de mai sus).

  (c) $A A$ = două litere oarecare; $S$ = un șir de perechi. $L = {w in {a, b}^* | |w| "par"}$, un limbaj regulat.

  (d) $S$ se înmulțește și fiecare devine $a$: $L = a^+ = {a^n | n >= 1}$. Gramatica nu e regulată (cap. 3), dar limbajul e.
]

#problema[Câți pași are o derivare][
  În $S -> a S b | e$, câți pași are derivarea lui $a^n b^n$? Dar în $S -> S S | a$, a lui $a^n$?
][
  (a) $n$ aplicări ale lui $S -> a S b$ și una a lui $S -> e$: $n + 1$ pași, și derivarea e unică.

  (b) Gramatica e în FNC: orice derivare a unui cuvânt de lungime $n$ are exact $2 n - 1$ pași: $n - 1$ aplicări ale lui $S -> S S$ (de la 1 la $n$ simboluri) și $n$ aplicări ale lui $S -> a$. De exemplu $a a a$: $S => S S => S S S => S S a => S a a => a a a$, 5 pași (derivarea dreaptă din seminarul 9).
]

#problema[O derivare cerută, cu reguli multe][
  $G$: $S -> X C | A Y$, $X -> a X b | e$, $C -> c C | e$, $A -> a A | e$, $Y -> b Y c | e$. Scrieți o derivare stângă pentru $a b c c$.
][
  $a b c c = (a b)(c c)$ vine din ramura $S -> X C$ ($X$ dă $a^i b^i$, $C$ dă $c^k$):
  $ S => X C => a X b C => a b C => a b c C => a b c c C => a b c c $
  Cuvântul $a b c$ se poate obține pe *ambele* ramuri ($X C$ cu $i = 1, k = 1$ și $A Y$ cu $a$ și $b c$): gramatica e ambiguă (cap. 2).
]
