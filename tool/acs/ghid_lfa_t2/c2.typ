#import "tpl.typ": *

= Arbori de derivare și ambiguitate (P1)

#defn(t: "Arbore de derivare")[
  Un arbore cu rădăcina $S$, în care:
  - nodurile interioare sunt neterminale; dacă un nod $A$ are copiii $X_1, dots, X_k$ (de la stânga la dreapta), atunci $A -> X_1 dots X_k in R$;
  - pentru o regulă $A -> e$, nodul $A$ are un singur copil, frunza $e$;
  - frunzele, citite de la stânga la dreapta, formează *frontiera* (rezultatul) arborelui: cuvântul generat.
]

#teorema(t: "Arbori și derivări")[
  Pentru orice cuvânt $w$, există o *bijecție* între arborii de derivare ai lui $w$, derivările stângi ale lui $w$ și derivările drepte ale lui $w$. Un arbore are însă, în general, *multe* derivări (oarecare): ele diferă doar prin ordinea în care se rescriu neterminalele.
]

#defn(t: "Ambiguitate")[
  $G$ e *ambiguă* dacă există $w in L(G)$ cu *doi arbori de derivare diferiți* (echivalent: două derivări stângi diferite, sau două derivări drepte diferite). Un limbaj e *inerent ambiguu* dacă *orice* gramatică pentru el e ambiguă; exemplu: ${a^i b^j c^k | i = j "sau" j = k}$ (cuvintele $a^n b^n c^n$ au mereu doi arbori).
]

== Metoda: a arăta că o gramatică e ambiguă

+ Caută o sursă de ambiguitate: $S -> S S$ (asociativitate), $E -> E + E | E * E$ (precedență), $S -> a S | S a$ (din ce parte vine litera), o reuniune în care ambele ramuri generează același cuvânt, $S -> e$ combinat cu $S -> S S$.
+ Alege cel mai scurt cuvânt care are două „despicări”.
+ Desenează *ambii* arbori (sau scrie două derivări *stângi*) și arată unde diferă: de obicei regula aplicată la un anumit pas.

#capcana[O derivare stângă și una dreaptă diferite *nu* dovedesc nimic: pot fi ale aceluiași arbore. Compară *două derivări stângi* (sau doi arbori). La fel, două derivări „oarecare” diferite nu înseamnă ambiguitate.]

#capcana[„Gramatica e ambiguă” și „limbajul e inerent ambiguu” sunt lucruri diferite. ${w | |w|_a = |w|_b}$ are și o gramatică ambiguă ($S -> a S b S | b S a S | e$, fișa) și una neambiguă; limbajul nu e inerent ambiguu.]

== Metoda: a arăta că o gramatică *nu* e ambiguă

Arăți că, pentru fiecare cuvânt, *alegerea regulii e forțată la fiecare pas*. De exemplu în $S -> a S b S | e$ (parantezele echilibrate, $a$ = „(”, $b$ = „)”): un cuvânt nevid începe cu $a$, iar $b$-ul pereche al acestui $a$ e *unic* (primul loc unde numărul de $a$ egalează numărul de $b$). Deci $w = a u b v$ se despică într-un singur fel, $u$ și $v$ sunt mai scurte, și prin inducție au câte un singur arbore.

#problema[Doi arbori pentru $a + a * a$][
  Arătați că $E -> E + E | E * E | a$ e ambiguă, apoi scrieți o gramatică neambiguă pentru același limbaj.
][
  Cuvântul $a + a * a$ are doi arbori: în primul înmulțirea se face „înăuntru” (precedența obișnuită), în al doilea adunarea.
  #align(center, grid(columns: 2, column-gutter: 1.5cm,
    arbore(("E", ("E", "a"), "+", ("E", ("E", "a"), "*", ("E", "a")))),
    arbore(("E", ("E", ("E", "a"), "+", ("E", "a")), "*", ("E", "a"))),
  ))
  Derivări stângi: $E => E + E => a + E => a + E * E => a + a * E => a + a * a$ și $E => E * E => E + E * E => a + E * E => a + a * E => a + a * a$. Diferă la primul pas.

  Neambiguă (un nivel pentru fiecare precedență):
  $ E -> E + T | T, quad T -> T * F | F, quad F -> a | ( E ) $
  $E$ e o sumă de termeni, $T$ un produs de factori. Acum $a + a * a$ are un singur arbore: $E -> E + T$, cu $T -> T * F$.
]

#problema[Paranteze: o gramatică ambiguă și una neambiguă][
  $G_1$: $S -> S S | a S b | e$ și $G_2$: $S -> a S b S | e$ generează ambele parantezele echilibrate ($a$ = „(”, $b$ = „)”). Care e ambiguă?
][
  $G_1$ e ambiguă: $e$ însuși are infinit de mulți arbori ($S => e$, $S => S S => S => e$, …), iar $a b a b a b$ are doi arbori chiar fără reguli $e$ inutile: $(a b a b)(a b)$ și $(a b)(a b a b)$, adică $S -> S S$ cu tăietura în două locuri.
  #align(center, grid(columns: 2, column-gutter: 1.2cm,
    arbore(("S", ("S", ("S", "a", ("S", "e"), "b"), ("S", "a", ("S", "e"), "b")), ("S", "a", ("S", "e"), "b")), spread: .8),
    arbore(("S", ("S", "a", ("S", "e"), "b"), ("S", ("S", "a", ("S", "e"), "b"), ("S", "a", ("S", "e"), "b"))), spread: .8),
  ))
  $G_2$ e neambiguă (metoda de mai sus): primul $a$ și perechea lui se găsesc într-un singur fel.
]

#problema[$S -> a S | S a | a$][
  Arătați că gramatica e ambiguă și dați una neambiguă pentru același limbaj.
][
  $L = a^+$. Cuvântul $a a$ are doi arbori: $S => a S => a a$ (litera din stânga vine din $a S$) și $S => S a => a a$ (din $S a$). $a a a$ are deja 4 arbori. Neambiguă: $S -> a S | a$ (literele se adaugă doar la stânga).
]

#problema[Fișa, 2c: $S -> a S b | a S b b | e$][
  Gramatica pentru ${a^n b^m | n <= m <= 2 n}$ e ambiguă? Dacă da, dați una neambiguă.
][
  Da: $a a b b b$ are doi arbori. $S => a S b => a a S b b b => a a b b b$ (întâi „un $b$”, apoi „doi $b$”) și $S => a S b b => a a S b b b => a a b b b$ (invers). Ordinea în care alegi perechile $a b$ și $a b b$ nu contează pentru cuvânt, dar dă arbori diferiți.

  Neambiguă: *întâi* toate perechile $a b$, *apoi* toate perechile $a b b$:
  $ S -> a S b | T, quad T -> a T b b | e $
  Un cuvânt $a^n b^m$ are acum un singur arbore: $m - n$ perechi $a b b$ (în interior) și $2 n - m$ perechi $a b$ (în exterior). Verificat cu programul până la lungimea 10.
]

#problema[`if` / `else` („dangling else”)][
  $S -> i S | i S o S | x$ ($i$ = `if (c)`, $o$ = `else`, $x$ = o instrucțiune). Arătați că e ambiguă.
][
  $i i x o x$: `else`-ul poate aparține primului `if` ($S => i S o S => i i S o S => i i x o S => i i x o x$) sau celui de-al doilea ($S => i S => i i S o S => i i x o S => i i x o x$). Două derivări stângi diferite (diferă la primul pas).

  Neambiguă: între un `if` și `else`-ul lui pui doar instrucțiuni „închise” (cu toate `else`-urile): $S -> i S | i M o S | x$, $M -> i M o M | x$. (`else`-ul se leagă de cel mai apropiat `if`, ca în C.)
]

#problema[Câți arbori?][
  În $S -> a S b S | b S a S | e$ (fișa), câți arbori au $a b$, $a a b b$, $a b a b$, $a b a b a b$?
][
  $a b$: 1. $a a b b$: 1 (primul $a$ trebuie să se închidă cu ultimul $b$). $a b a b$: 2 (cap. 11, P1c). $a b a b a b$: 5 (după cum se grupează: fiecare $a$ își poate alege perechea în mai multe feluri). Numărate cu programul.
]
