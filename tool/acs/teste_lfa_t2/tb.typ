#import "tpl.typ": *

= Testul B

#block(width: 100%, inset: 10pt, stroke: 0.8pt + albastru, radius: 3pt)[
  #text(weight: "bold")[LFA · Testul 2 (LIC) · varianta B] #h(1fr) Timp: 50 de minute · total 12 puncte (din oficiu 0)

  #item(1, "3p", "gramatici")[
    Fie $G$ cu regulile $E -> E + E | E * E | a$ (terminalele sunt $a$, $+$, $*$).
    + *(0,75p)* Scrieți o derivare stângă și o derivare dreaptă pentru $a + a * a$ care corespund *aceluiași* arbore, cel în care $*$ se face înaintea lui $+$.
    + *(1p)* Arătați că $G$ este ambiguă. Ce înseamnă fiecare arbore pentru valoarea expresiei?
    + *(0,5p)* Dați o gramatică neambiguă echivalentă, în care $*$ are prioritate față de $+$, și arborele lui $a + a * a$ în ea.
    + *(0,75p)* Fie $G_2$: $S -> b S | a A$, $A -> a A | b B$, $B -> a A | b S | e$. Desenați automatul finit corespunzător, spuneți ce limbaj generează $G_2$ și dați o gramatică regulată *la stânga* pentru același limbaj.
  ]
  #item(2, "3p", "automate pushdown")[
    Fie $L = {w in {a, b}^* | w != w^R}$ (cuvintele care *nu* sunt palindroame).
    + *(1,5p)* Construiți un APD pentru $L$, desenați-l și explicați ideea.
    + *(0,5p)* Scrieți $Delta$ și explicați de ce APD-ul este nedeterminist.
    + *(1p)* Arătați un calcul de acceptare pentru $a a b$ și justificați că $a b b a$ nu este acceptat.
  ]
  #item(3, "2p", "gramatică + GIC → APD")[
    Fie $L = {a^n b^m | n, m >= 0, n != m}$.
    + *(1p)* Scrieți o GIC pentru $L$ și justificați pe scurt.
    + *(1p)* Construiți APD-ul obținut prin conversia GIC → APD și arătați calculul lui pe $a a b$.
  ]
  #item(4, "2p", "proprietăți algoritmice")[
    Fie $G, G_1, G_2$ GIC peste ${a, b}$ și $A$ un AFN. Se poate determina algoritmic dacă (justificați):
    #grid(columns: (1fr, 1fr), row-gutter: 5pt,
      [a) $a a b b in L(G)$;], [b) $L(G) subset.eq L(A)$;],
      [c) $L(G_1) = L(G_2)$;], [d) $L(G)$ are cel puțin 2026 de cuvinte?])
  ]
  #item(5, "2p", "bonus 1, practic")[
    Fie $G$: $S -> a S b | S S | a b$.
    + *(1p)* Aduceți $G$ în forma normală Chomsky, cu pașii algoritmului.
    + *(1p)* Folosind algoritmul CYK pe gramatica obținută, decideți dacă $a a b b in L(G)$ și dacă $a b b a in L(G)$.
  ]
  #item(6, "2p", "bonus 2, teoretic")[
    + *(1p)* Arătați că limbajele independente de context *nu* sunt închise la intersecție. (Puteți folosi faptul că ${a^n b^n c^n | n >= 0}$ nu e LIC.)
    + *(1p)* Deduceți că nu sunt închise nici la complement, nici la diferență. De ce *este* LIC $L inter R$, cu $R$ regulat?
  ]
]

#pagebreak()
== Barem și rezolvări

#rez(1, "3 puncte", "gramatici")[
  *a)* #pct[0,75p] Arborele cu $*$ făcut întâi are $+$ în rădăcină: $a + (a * a)$.

  Stânga: $E => E + E => a + E => a + E * E => a + a * E => a + a * a$

  Dreapta: $E => E + E => E + E * E => E + E * a => E + a * a => a + a * a$

  *b)* #pct[0,5p cei doi arbori] $a + a * a$ are o a doua derivare stângă, care începe cu $E -> E * E$:
  $E => E * E => E + E * E => a + E * E => a + a * E => a + a * a$.
  #align(center, grid(columns: 2, column-gutter: 2cm,
    arbore(("E", ("E", "a"), "+", ("E", ("E", "a"), "*", ("E", "a")))),
    arbore(("E", ("E", ("E", "a"), "+", ("E", "a")), "*", ("E", "a"))),
  ))
  Primele două derivări stângi diferă deja la primul pas ($E -> E + E$ vs. $E -> E * E$), deci arborii sunt diferiți: $G$ e ambiguă.
  #pct[0,5p semnificația] Un arbore se evaluează de jos în sus. Stânga: $a + (a * a)$, înmulțirea întâi (prioritatea obișnuită); cu $a = 2$, valoarea e $6$. Dreapta: $(a + a) * a$, valoarea $8$. Ambiguitatea schimbă *sensul* expresiei, de aceea compilatoarele folosesc gramatici neambigue.

  *c)* #pct[0,5p] Câte un neterminal pe nivel de prioritate: $E$ = sumă de termeni, $T$ = produs de factori, $F$ = un factor.
  $ E -> E + T | T, quad T -> T * F | F, quad F -> a $
  Un $+$ poate apărea doar la nivelul $E$, deci nu poate ajunge sub un $*$: arborele e forțat. (Verificat: același limbaj și câte un arbore pentru fiecare cuvânt, până la lungimea 9.)
  #align(center, arbore(("E", ("E", ("T", ("F", "a"))), "+", ("T", ("T", ("F", "a")), "*", ("F", "a")))))

  *d)* #pct[0,75p] Neterminalele devin stări, $S$ inițială; $B -> e$ face din $B$ o stare finală:
  #aut((S: (S: "b", A: "a"), A: (A: "a", B: "b"), B: (A: "a", S: "b")), (S: (0, 0), A: (3, 0), B: (6, 0)), final: ("B",),
    st: ("A-B": (curve: .5), "B-A": (curve: .5), "B-S": (curve: 1.1), "S-S": (anchor: top), "A-A": (anchor: top)))
  E chiar un AFD: $A$ = „ultima literă e $a$”, $B$ = „ultimele două sunt $a b$”, $S$ = altfel. $L(G_2) = {a, b}^* a b$ (cuvintele care se termină în $a b$).

  La stânga, neterminalul generează prefixul, iar sufixul $a b$ se pune la sfârșit:
  $ S -> A a b, quad A -> A a | A b | e $
  Verificat până la lungimea 10.
]

#barem[P1: la a), dacă derivările corespund arborelui cu $+$ întâi, se pierde 0,25p. La b), un singur arbore desenat de două ori, cu derivări diferite: 0p. La d), 0,25p automatul, 0,25p limbajul, 0,25p gramatica la stânga. $S -> A b$, $A -> A a | A b | a$ e greșită (generează „începe cu $a$, se termină cu $b$”).]

#rez(2, "3 puncte", "automate pushdown")[
  *a)* #pct[1,5p] $w != w^R$ $<=>$ există o poziție $i$ cu $w_i != w_(n + 1 - i)$: o literă diferă de „oglinda” ei. APD-ul:
  + în $s$ pune pe stivă prima jumătate, literă cu literă;
  + *ghicește mijlocul* și trece în $m$: cu $e$ (lungime pară) sau citind litera din mijloc fără s-o pună ($a, e \/ e$, $b, e \/ e$, lungime impară);
  + în $m$ compară fiecare literă cu vârful stivei, cât timp sunt egale;
  + la *prima pereche diferită* trece în $d$; în $d$ scoate câte un simbol la fiecare literă, oricare ar fi.
  #apd(("s-s": ("a, e/a", "b, e/b"), "s-m": ("e, e/e", "a, e/e", "b, e/e"), "m-m": ("a, a/e", "b, b/e"), "m-d": ("a, b/e", "b, a/e"), "d-d": ("a, a/e", "a, b/e", "b, a/e", "b, b/e")),
    (s: (0, 0), m: (4, 0), d: (8, 0)), final: ("d",), st: ("s-s": (anchor: top), "m-m": (anchor: top), "d-d": (anchor: top)))
  Singura stare finală e $d$: se acceptă doar dacă s-a găsit o pereche diferită. Stiva goală la final înseamnă că s-au scos exact câte litere s-au pus, deci mijlocul a fost ghicit corect și s-au comparat chiar perechile în oglindă. Verificat pe toate cuvintele până la lungimea 9.

  *b)* #pct[0,5p] $M = ({s, m, d}, {a, b}, {a, b}, Delta, s, {d})$, cu 13 tranziții:
  $ Delta = { & ((s, a, e), (s, a)), ((s, b, e), (s, b)), ((s, e, e), (m, e)), ((s, a, e), (m, e)), ((s, b, e), (m, e)), \
    & ((m, a, a), (m, e)), ((m, b, b), (m, e)), ((m, a, b), (d, e)), ((m, b, a), (d, e)), \
    & ((d, a, a), (d, e)), ((d, a, b), (d, e)), ((d, b, a), (d, e)), ((d, b, b), (d, e)) } $
  Nedeterminist: în $s$, cu $a$ de citit, se pot aplica trei tranziții ($a, e \/ a$, $a, e \/ e$, $e, e \/ e$); automatul „nu știe” unde e mijlocul. (Se poate arăta că *niciun* APD determinist nu acceptă $L$, dar nu se cere.)

  *c)* #pct[0,5p] $a a b$: mijlocul e al doilea $a$.
  $ (s, a a b, e) tack.r (s, a b, a) tack.r (m, b, a) tack.r (d, e, e) $
  (pasul 2: $a, e \/ e$ citește mijlocul; pasul 3: $b, a \/ e$, perechea $(a, b)$ diferă). Stare finală, stivă goală: acceptat.

  #pct[0,5p] $a b b a$: un calcul de acceptare se termină în $d$ cu stiva goală. Ca stiva să fie goală, numărul de litere puse ($k$) e egal cu numărul celor citite în $m$ și $d$, deci $4 = 2 k$ (fără mijloc) sau $4 = 2 k + 1$ (imposibil): $k = 2$. Stiva după $s$: $b a$ ($b$ în vârf). În $m$ se citește $b$ cu $b$ în vârf, apoi $a$ cu $a$: tranzițiile spre $d$ cer litere *diferite*, deci nu se ajunge niciodată în $d$. Orice alt $k$ lasă stiva negoală sau se blochează. Nu e acceptat.
]

#barem[P2: a) 1p un APD corect, 0,25p desenul, 0,25p ideea. Un APD care acceptă din $m$ (fără starea $d$) acceptă palindroamele, nu complementul: 0,25p. b) 0,25p $Delta$, 0,25p motivul nedeterminismului. c) la $a b b a$ trebuie argumentat pentru *toate* calculele.]

#rez(3, "2 puncte", "gramatică + GIC → APD")[
  *a)* #pct[1p] $n != m$ înseamnă $n > m$ sau $n < m$: cuvântul e $a^k b^k$ cu un surplus *nevid* de $a$-uri la stânga sau de $b$-uri la dreapta.
  $ S -> a S b | A | B, quad A -> a A | a, quad B -> b B | b $
  $S$ pune perechi $a dots b$, apoi termină cu $A$ ($a^p$, $p >= 1$, deci $n > m$) sau cu $B$ ($b^p$, $p >= 1$, deci $m > n$). Invers, $a^n b^m$ cu $n > m$ se obține din $m$ pași $S -> a S b$, apoi $A$ pentru restul de $n - m$. Verificat până la lungimea 10.

  *b)* #pct[0,5p] $Gamma = {S, A, B, a, b}$, $1 + 7 + 2 = 10$ tranziții:
  #apd(("q0-q1": "e, e/S", "q1-q1": ("e, S/a S b", "e, S/A", "e, S/B", "e, A/a A", "e, A/a", "e, B/b B", "e, B/b", "a, a/e", "b, b/e")),
    (q0: (0, 0), q1: (4, 0)), final: ("q1",), st: ("q1-q1": (anchor: top)))
  #pct[0,5p] Derivarea stângă $S => a S b => a A b => a a b$:
  $ (q_0, a a b, e) tack.r (q_1, a a b, S) tack.r (q_1, a a b, a S b) tack.r (q_1, a b, S b) tack.r (q_1, a b, A b) tack.r (q_1, a b, a b) tack.r (q_1, b, b) tack.r (q_1, e, e) $
]

#barem[P3: $S -> a S b | A | B$ cu $A -> a A | e$ (deci și $A$ vid) generează și $a^n b^n$: 0,5p din 1p. La b): fiecare din cele trei tipuri de tranziții, 0,15p; calculul, 0,5p.]

#rez(4, "2 puncte", "proprietăți algoritmice")[
  *a)* #pct[0,5p] *Da* (apartenența). Aducem $G$ în FNC, $G'$; $a a b b != e$, deci $a a b b in L(G) <=> a a b b in L(G')$. În FNC, orice derivare a unui cuvânt de lungime $n$ are exact $2 n - 1$ pași (aici 7): $n$ reguli $A -> a$ și $n - 1$ reguli $A -> B C$. Derivările de 7 pași sunt finit multe; le încercăm pe toate. (Sau CYK, ca la P5.)

  *b)* #pct[0,5p] *Da.* $L(G) subset.eq L(A) <=> L(G) inter overline(L(A)) = emptyset$. Pași: AFN → AFD (construcția submulțimilor), complementul (stările finale devin nefinale și invers, pe un AFD complet), APD pentru $G$, produsul APD × AFD (LIC), APD → GIC, testul de vid prin marcare.

  *c)* #pct[0,5p] *Nu*, nedecidabilă. Dacă ar fi decidabilă, alegând $G_2$ cu $L(G_2) = {a, b}^*$ ($S -> a S | b S | e$) am decide $L(G_1) = Sigma^*$, care e nedecidabilă.

  *d)* #pct[0,5p] *Da.* Testăm întâi dacă $L(G)$ e infinit (FNC, eliminăm neterminalele inutile, căutăm un ciclu în graful neterminalelor). Dacă e infinit, răspunsul e da. Dacă e finit, în FNC fără cicluri orice cuvânt are lungimea mai mică decât $2^(|V without Sigma|)$: enumerăm toate cuvintele până la lungimea aceasta, facem testul de apartenență pentru fiecare și le numărăm.
]

#capcana[b) e decidabilă pentru că complementul e luat pe partea *automatului finit*. Întrebarea inversă, $L(A) subset.eq L(G)$, ar cere $overline(L(G))$ și e *nedecidabilă* (cu $A$ care acceptă tot, e $L(G) = Sigma^*$).]

#rez(5, "2 puncte (bonus)", "practic")[
  *a)* #pct[1p] Pașii algoritmului de aducere în FNC:
  + *Terminalele* din regulile lungi: $A -> a$, $B -> b$; regulile devin $S -> A S B | S S | A B$.
  + *Regulile lungi* (mai mult de 2 simboluri): $S -> A S B$ devine $S -> A X$, $X -> S B$.
  + *Regulile $e$*: nu există ($e in.not L(G)$).
  + *Regulile unitate* ($S -> T$): nu există.
  $ S -> A X | S S | A B, quad X -> S B, quad A -> a, quad B -> b $
  Verificat: același limbaj (parantezele echilibrate nevide, cu $a$ = „(”, $b$ = „)”), până la lungimea 10.

  *b)* #pct[1p] CYK: în celula pentru subcuvântul $w_i dots w_j$ trecem neterminalele care îl generează. Pentru lungime 1 ne uităm la regulile $A -> a$; pentru lungime mai mare, încercăm toate tăieturile $w_i dots w_k | w_(k+1) dots w_j$ și regulile $C -> D E$ cu $D$ în prima celulă și $E$ în a doua.

  #grid(columns: (1fr, 1fr), column-gutter: 14pt,
    [
      $w = a a b b$:
      #tabel(columns: 5,
        [lung.], [$a$], [$a$], [$b$], [$b$],
        [1], [$A$], [$A$], [$B$], [$B$],
        [2], [$emptyset$], [$S$], [$emptyset$], [],
        [3], [$emptyset$], [$X$], [], [],
        [4], [$bold(S)$], [], [], [],
      )
    ],
    [
      $w = a b b a$:
      #tabel(columns: 5,
        [lung.], [$a$], [$b$], [$b$], [$a$],
        [1], [$A$], [$B$], [$B$], [$A$],
        [2], [$S$], [$emptyset$], [$emptyset$], [],
        [3], [$X$], [$emptyset$], [], [],
        [4], [$emptyset$], [], [], [],
      )
    ],
  )
  Rândul $ell$, coloana $i$ = subcuvântul de lungime $ell$ care începe la poziția $i$. Pentru $a a b b$: $a b$ (poz. 2) dă $S$ ($S -> A B$); $a b b$ (poz. 2) dă $X$ ($a b | b$: $S$, $B$, iar $X -> S B$); tot cuvântul: $a | a b b$ dă $A$, $X$, iar $S -> A X$. $S$ e în celula de sus: *$a a b b in L(G)$*.

  Pentru $a b b a$: celula de sus încearcă $a | b b a$ ($A$, $emptyset$), $a b | b a$ ($S$, $emptyset$), $a b b | a$ ($X$, $A$, dar nu există regula $? -> X A$). Rămâne goală: *$a b b a in.not L(G)$*.
]

#rez(6, "2 puncte (bonus)", "teoretic")[
  *a)* #pct[1p] Fie
  $ L_1 = {a^n b^n c^m | n, m >= 0}, quad L_2 = {a^m b^n c^n | n, m >= 0} $
  Amândouă sunt LIC: $L_1$: $S -> X C$, $X -> a X b | e$, $C -> c C | e$; $L_2$: $S -> A Y$, $A -> a A | e$, $Y -> b Y c | e$. Dar
  $ L_1 inter L_2 = {a^n b^n c^n | n >= 0} $
  ($L_1$ cere $\#a = \#b$, $L_2$ cere $\#b = \#c$), care nu e LIC. Deci intersecția a două LIC nu e mereu LIC.

  *b)* #pct[0,5p complement] Presupunem că LIC ar fi închise la complement. Sunt închise la reuniune, deci
  $ L_1 inter L_2 = overline(overline(L_1) union overline(L_2)) $
  ar fi LIC pentru orice $L_1, L_2$ LIC, în contradicție cu a). *Diferența*: $overline(L) = Sigma^* without L$, iar $Sigma^*$ e LIC; dacă diferența ar păstra LIC, ar păstra și complementul.

  #pct[0,5p de ce merge cu LR] Pentru $L inter R$ construim produsul APD × AFD: stările sunt perechi, stiva e doar a APD-ului, iar AFD-ul avansează cu ce citește APD-ul. Avem nevoie de *o singură* stivă. La două LIC am avea nevoie de două stive, iar asta nu mai e un APD (cu două stive se poate simula o mașină Turing).
]

#barem[P6: a) 0,5p limbajele și gramaticile, 0,5p intersecția calculată corect. „Intersecția a două LIC nu e niciodată LIC” e fals ($L inter L = L$): 0,25p în minus.]
