#import "tpl.typ": *

= „Nu generează exact $L$”: contraexemple și limbajul real

Tipul de problemă din fișă (problema 4): ți se dă o gramatică sau un APD „pentru $L$”, și trebuie să arăți că *nu* e corect, apoi să spui ce generează / acceptă de fapt.

== Metoda

+ *Contraexemplul.* Caută un cuvânt în una din diferențe:
  - în $L$, dar negenerat / neacceptat: verifică *cazurile limită*: $e$, o literă, lungime impară, un bloc vid ($n = 0$), ordinea „inversă” a literelor;
  - generat / acceptat, dar nu în $L$: urmărește ce permit buclele și tranzițiile $e$ înapoi; încearcă litere amestecate ($a b a b$, $b a$).
+ *Dovedește contraexemplul.* Pentru „nu e generat”: un invariant al formelor propoziționale (paritatea lungimii, $|x|_a - |x|_b$, ordinea literelor). Pentru „e acceptat”: scrie calculul complet, configurație cu configurație.
+ *Limbajul real*, ca mulțime: ${w in dots | dots}$. Justifică în două direcții (invariant pentru $subset.eq$, construcție pentru $supset.eq$).

#capcana[Un singur contraexemplu ajunge pentru „nu generează exact $L$”, dar trebuie *demonstrat* (derivare sau invariant), nu doar afirmat. Iar limbajul real trebuie descris complet, nu doar „$L$ fără cuvântul ăsta”.]

#problema[$S -> a S b | a b$ pentru ${a^n b^n | n >= 0}$][
  Arătați că nu e corect și dați limbajul generat.
][
  $e in L$, dar $e in.not L(G)$: fiecare regulă pune cel puțin două terminale, deci orice cuvânt generat are lungimea $>= 2$. $L(G) = {a^n b^n | n >= 1}$: prin inducție, formele sunt $a^k S b^k$ ($k >= 0$) sau $a^k b^k$ ($k >= 1$).
]

#problema[$S -> a S b S | e$ pentru ${w | |w|_a = |w|_b}$][
  Arătați că nu e corect și dați limbajul generat.
][
  $b a in L$, dar nu e generat: orice cuvânt nevid generat începe cu $a$ (singura regulă care pune terminale începe cu $a$). $L(G)$ = parantezele echilibrate: ${w | |w|_a = |w|_b "și orice prefix" u "are" |u|_a >= |u|_b}$. Fiecare $a$ e închis de un $b$ *după* el.
]

#problema[$S -> S S | a S b | e$ pentru ${a^n b^n}$][
  Arătați că nu e corect.
][
  $a b a b$ e generat ($S => S S => a S b S => a b S => a b a S b => a b a b$), dar nu e de forma $a^n b^n$. Limbajul generat: parantezele echilibrate (ca mai sus).
]

#problema[Un APD pentru $a^n b^n$ care acceptă prea mult][
  $M$: $s$ inițială, $f$ finală; $s$: $a, e \/ A$; $s -> f$: $b, A \/ e$; $f$: $b, A \/ e$ și $b, e \/ e$. Ce acceptă?
][
  #apd(("s-s": "a, e/A", "s-f": "b, A/e", "f-f": ("b, A/e", "b, e/e")), (s: (0, 0), f: (3.5, 0)), final: ("f",),
    st: ("s-s": (anchor: top), "f-f": (anchor: top)))
  $a b b$ e acceptat: $(s, a b b, e) tack.r (s, b b, A) tack.r (f, b, e) tack.r (f, e, e)$ (ultima tranziție: $b, e \/ e$). Dar $a b b in.not {a^n b^n}$. Și $e$ nu e acceptat ($s$ nu e finală). Limbajul real: ${a^n b^m | 1 <= n <= m}$: trebuie scoși toți cei $n$ de $A$ (deci $m >= n$), iar bucla $b, e \/ e$ permite $b$-uri în plus. Verificat.
]

#problema[Un $c$ pus pe buclă][
  APD „pentru ${w c w^R}$”: $s$: $a, e \/ a$, $b, e \/ b$, $c, e \/ e$; $s -> f$: $e, e \/ e$; $f$: $a, a \/ e$, $b, b \/ e$. Ce nu e în regulă?
][
  Bucla $c, e \/ e$ e pe $s$ (nu pe tranziția spre $f$), iar trecerea în $f$ e cu $e$. Deci $c$ poate apărea de oricâte ori în prima jumătate, iar mijlocul se ghicește oriunde: se acceptă ${u v | u in {a, b, c}^*, v = (u "fără" c"-uri")^R}$, de exemplu $a a$ (fără niciun $c$), $c c$, $a c c a$, $c a a$, care nu sunt de forma $w c w^R$. Corect: $c$ trebuie să fie *chiar* tranziția $s -> f$.
]

#problema[O gramatică pentru „$i = j$ sau $j = k$” făcută prea repede][
  $S -> a S b | S c | A$, $A -> b A c | e$ pentru ${a^i b^j c^k | i = j "sau" j = k}$.
][
  $S -> S c$ adaugă $c$-uri la dreapta *oricând*, inclusiv în interiorul perechilor $a dots b$: $S => a S b => a S c b => a A c b => a c b$, care nu e de forma $a^* b^* c^*$. Separarea în blocuri cere neterminale diferite pentru fiecare bloc (vezi fișa 3a, cap. 11).
]
