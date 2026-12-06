#import "tpl.typ": *

= Fișa „Recapitulare LFA: Test 2”, rezolvată

#problema[1. $S -> a S b S | b S a S | e$][
  a) $S =>^* a S b b S a$. b) Două șiruri de cel puțin 3 caractere: derivare stângă și arbore. c) E ambiguă?
][
  *a)* $S => a S b S$ ($S -> a S b S$) $=> a S b b S a S$ ($S -> b S a S$ pe al doilea $S$) $=> a S b b S a$ ($S -> e$ pe ultimul $S$).

  *b)* $a a b b$: $S => a S b S => a a S b S b S => a a b S b S => a a b b S => a a b b$.
  #align(center, arbore(("S", "a", ("S", "a", ("S", "e"), "b", ("S", "e")), "b", ("S", "e"))))
  $b a a b$: $S => b S a S => b a S => b a a S b S => b a a b S => b a a b$.
  #align(center, arbore(("S", "b", ("S", "e"), "a", ("S", "a", ("S", "e"), "b", ("S", "e")))))

  *c)* Da. $a b a b$ are doi arbori (două derivări stângi care diferă la al doilea pas):
  $S => a S b S => a b S => a b a S b S => a b a b S => a b a b$ și
  $S => a S b S => a b S a S b S => a b a S b S => a b a b S => a b a b$.
  #align(center, grid(columns: 2, column-gutter: 1.2cm,
    arbore(("S", "a", ("S", "e"), "b", ("S", "a", ("S", "e"), "b", ("S", "e"))), spread: .8),
    arbore(("S", "a", ("S", "b", ("S", "e"), "a", ("S", "e")), "b", ("S", "e")), spread: .8),
  ))
  ($L(G) = {w | |w|_a = |w|_b}$: invariantul din cap. 1 dă $subset.eq$; pentru $supset.eq$, un cuvânt nevid care începe cu $a$ se scrie $a u b v$, cu $b$ primul loc unde surplusul revine la 0, iar $u$, $v$ au tot $|.|_a = |.|_b$.)
]

#problema[2. GIC și APD][
  a) $a^n b^(2 n)$; b) palindroamele; c) $a^n b^m$, $n <= m <= 2 n$.
][
  *a)* $S -> a S b b | e$.
  #apd(("s-s": "a, e/A A", "s-f": "e, e/e", "f-f": "b, A/e"), (s: (0, 0), f: (3.5, 0)), final: ("f",), st: ("s-s": (anchor: top), "f-f": (anchor: top)))
  *b)* $S -> a S a | b S b | a | b | e$. Ghicim mijlocul: fără literă de mijloc ($e, e \/ e$) sau cu una ($a, e \/ e$, $b, e \/ e$).
  #apd(("s-s": ("a, e/a", "b, e/b"), "s-f": ("e, e/e", "a, e/e", "b, e/e"), "f-f": ("a, a/e", "b, b/e")), (s: (0, 0), f: (3.5, 0)), final: ("f",), st: ("s-s": (anchor: top), "f-f": (anchor: top)))
  *c)* $S -> a S b | a S b b | e$ (ambiguă; neambiguă: $S -> a S b | T$, $T -> a T b b | e$). APD: fiecare $a$ pune $A$ *sau* $A A$.
  #apd(("s-s": ("a, e/A", "a, e/A A"), "s-f": "e, e/e", "f-f": "b, A/e"), (s: (0, 0), f: (3.5, 0)), final: ("f",), st: ("s-s": (anchor: top), "f-f": (anchor: top)))
]

#problema[3. Cu descompunere][
  a) $a^i b^j c^k$, $i = j$ sau $j = k$; b) $w_1 c w_2 c dots c w_k$, $k >= 1$, fiecare $w_i$ palindrom peste ${a, b}$.
][
  *a)* $L = {a^i b^i} c^* union a^* {b^j c^j}$: $S -> X C | A Y$, $X -> a X b | e$, $C -> c C | e$, $A -> a A | e$, $Y -> b Y c | e$. (Inerent ambiguu: $a b c$ are doi arbori.) APD: ghicim ramura.
  #apd(("s-q1": "e, e/e", "q1-q1": "a, e/A", "q1-q2": "e, e/e", "q2-q2": "b, A/e", "q2-q3": "c, e/e", "q3-q3": "c, e/e",
        "s-r0": "e, e/e", "r0-r0": "a, e/e", "r0-r1": "e, e/e", "r1-r1": "b, e/B", "r1-r2": "e, e/e", "r2-r2": "c, B/e"),
    (s: (0, 0), q1: (2.5, 1.3), q2: (5, 1.3), q3: (7.5, 1.3), r0: (2.5, -1.3), r1: (5, -1.3), r2: (7.5, -1.3)),
    final: ("q2", "q3", "r2"), st: ("q1-q1": (anchor: top), "q2-q2": (anchor: top), "q3-q3": (anchor: top), "r0-r0": (anchor: bottom), "r1-r1": (anchor: bottom), "r2-r2": (anchor: bottom)))
  *b)* $L = P (c P)^*$: $S -> P | P c S$, $P -> a P a | b P b | a | b | e$. APD cu fund de stivă $Z$: $c$ se citește doar cu stiva goală ($c, Z \/ Z$).
  #apd(("i-p": "e, e/Z", "p-p": ("a, e/a", "b, e/b"), "p-m": ("e, e/e", "a, e/e", "b, e/e"), "m-m": ("a, a/e", "b, b/e"), "m-p": "c, Z/Z", "m-t": "e, Z/e"),
    (i: (0, 0), p: (2.5, 0), m: (5.5, 0), t: (8, 0)), final: ("t",), st: ("p-p": (anchor: top), "m-m": (anchor: top), "p-m": (curve: .5), "m-p": (curve: .5)))
]

#problema[4. Nu generează / acceptă exact $L$][
  a) $S -> a S a | b S b | e$ pentru palindroame; b) APD-ul din fișă pentru $a^n b^n$ ($s$: $a, e \/ A$; $s -> f$: $e, e \/ e$; $f$: $b, A \/ e$; $f -> s$: $e, e \/ e$).
][
  *a)* Fiecare regulă pune 0 sau 2 terminale: toate cuvintele generate au lungime pară, deci $a in L$ nu e generat. $L(G) = {w w^R | w in {a, b}^*} = {w | w = w^R, |w| "par"}$.

  *b)* Tranziția $f -> s$ permite reluarea: $a b a b$ e acceptat: $(s, a b a b, e) tack.r (s, b a b, A) tack.r (f, b a b, A) tack.r (f, a b, e) tack.r (s, a b, e) tack.r (s, b, A) tack.r (f, b, A) tack.r (f, e, e)$. $L(M) = {w | |w|_a = |w|_b "și orice prefix are" |u|_a >= |u|_b}$ (parantezele echilibrate): stiva numără $|u|_a - |u|_b >= 0$ și trebuie golită la final.
]

#problema[5. Decidabil?][
  a) $L(G) subset.eq L(M)$, $M$ AFD; b) $L(G)$ conține un șir de lungime impară; c) $w = x y$, $x in L(G_1)$, $y in L(G_2)$.
][
  *a)* Da: $L(G) inter overline(L(M)) = emptyset$? Complementul AFD-ului, produs APD × AFD, APD → GIC, marcare (cap. 9).
  *b)* Da: $L(G) inter {w | |w| "impar"} != emptyset$? (AFD cu 2 stări), aceeași construcție, apoi testul de vid.
  *c)* Da: $|w| + 1$ tăieturi, pentru fiecare două teste de apartenență (FNC, derivări de $2 n - 1$ pași, sau CYK; pentru $x = e$ testăm dacă $S_1$ e anulabil).
]
