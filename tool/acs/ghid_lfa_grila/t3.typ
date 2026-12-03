#import "tpl.typ": *

= Cât de complicat e un limbaj? („în cel mai strict sens”)

$ "finit" subset.neq "LR" subset.neq "LIC" subset.neq "nu e LIC (dar poate fi decidabil)" $

Răspunsul la „cum este $L$ în cel mai strict sens” e *prima* clasă din lanț care îl conține.

== Metoda în 5 pași

+ *Simplifică definiția.* Parametri care se „anulează” (ex. $c^(n + p)$ cu $p in [-n, infinity)$: $n + p$ ia *orice* valoare $>= 0$, deci $c^(n+p)$ e doar $c^*$). Bucăți de lungime fixă ($|u| = 2$) înseamnă un număr *finit* de variante.
+ *E finit?* Doar dacă lungimea cuvintelor e mărginită. Un exponent liber ($n >= 0$) $=>$ infinit.
+ *Ce trebuie să ții minte citind de la stânga la dreapta?* Dacă e o informație *mărginită* (o paritate, un rest modulo $k$, ultimele 2 litere, primele 2 litere), $L$ e *regulat*.
+ *Altfel, o singură comparație nemărginită „imbricată”* (un contor, sau perechi care se închid în ordine inversă, ca parantezele): $L$ e *LIC*, dar nu regulat. Exemple: $a^n b^n$, $w w^R$, „simbolul din mijloc”, $|w|_b = |w|_c$.
+ *Două comparații care se „încrucișează”* sau o egalitate între *trei* blocuri: *nu e LIC*. Exemple: $a^n b^n c^n$, $w w$, $a^i b^j c^i d^j$, $a^i b^j c^k$ cu $i < j < k$.

#petest[Exponenții pe blocuri consecutive se cuplează *imbricat* (ca parantezele) $=>$ LIC. De exemplu, $a^n b^(3k) c^k d^(2n)$: perechea $(a, d)$ înconjoară perechea $(b, c)$, deci o stivă le verifică pe amândouă. Dacă perechile se încrucișează ($a^i b^j c^i d^j$), stiva nu mai ajunge.]

== Limbajele-șablon

#tabel(columns: (1.4fr, auto, 1.5fr),
  [*Limbajul*], [*Clasa*], [*De ce*],
  [${a^n b^m | n, m >= 0} = a^* b^*$], [LR], [exponenți independenți],
  [$|w|_a$ par, $|w|_d equiv 1 space (mod 3)$], [LR], [un rest modulo $k$ = $k$ stări],
  [${x | |x| >= 4, "primele 2 = ultimele 2"}$], [LR], [ții minte primele 2 litere și ultimele 2],
  [$a^n b^n$], [LIC], [un contor],
  [${w | |w|_b = |w|_c}$], [LIC], [un contor: $+1$ la $b$, $-1$ la $c$],
  [$w w^R$, palindroame], [LIC], [stiva întoarce ordinea],
  [${w | |w| "impar, simbolul din mijloc" = a}$], [LIC], [$M -> x M y | a$],
  [${0^i 1^j | i != j}$], [LIC], [$0^(>j) 1^j union 0^i 1^(>i)$],
  [$a^n b^n c^n$], [nu LIC], [trei blocuri egale],
  [$w w$], [nu LIC], [perechi încrucișate],
  [$a^i b^j c^k$, $i < j < k$], [nu LIC], [ca $a^n b^n c^n$ (vezi grila 3)],
  [$a^(n^2)$, $a^p$ cu $p$ prim], [nu LIC], [pompare: exponenții nu cresc liniar],
)

== Cum demonstrezi (dacă ai timp sau vrei să fii sigur)

#teorema(t: "Lema de pompare pentru LR")[
  $L$ regulat $=> exists n >= 1$ astfel încât $forall w in L$ cu $|w| >= n$, $exists w = x y z$ cu $y != e$, $|x y| <= n$ și $x y^i z in L$, $forall i >= 0$.
]

#teorema(t: "Lema de pompare pentru LIC")[
  $L$ LIC $=> exists n$ astfel încât $forall w in L$ cu $|w| >= n$, $exists w = u v x y z$ cu $|v y| >= 1$, $|v x y| <= n$ și $u v^i x y^i z in L$, $forall i >= 0$.

  Fereastra $v x y$ are cel mult $n$ simboluri, deci *nu poate atinge trei blocuri* de lungime $n$; de aici vin contradicțiile pentru $a^n b^n c^n$.
]

#idee[
  *Truc rapid: intersecția cu un limbaj regulat.* Dacă $L inter R$ (cu $R$ regulat) *nu* e regulat, nici $L$ nu e regulat (altfel intersecția ar fi). La fel pentru LIC. Exemple:
  - $|w|_b = |w|_c$ intersectat cu $b^* c^*$ dă $b^n c^n$ $=>$ neregulat;
  - „același simbol la început, la mijloc și la final” intersectat cu $a b^* a b^* a$ dă $a b^n a b^n a$ $=>$ neregulat.
]

#capcana[
  - Un limbaj *regulat* e și LIC. Dacă îți iese „regulat”, *nu* alege „LIC”.
  - $v w v$ cu $|v| = 2$ arată ca $w w$, dar $v$ are lungime fixă: doar 4 valori posibile, deci limbajul e *regulat* (grila 27). Fără limită pe $|v|$ și cu $v^R$, devine LIC (grila 17).
  - O expresie cu multe operații pe limbaje (grila 30) se simplifică *înainte* de orice: caută $A inter overline(A)$, $emptyset dot X$, $emptyset^*$.
]
