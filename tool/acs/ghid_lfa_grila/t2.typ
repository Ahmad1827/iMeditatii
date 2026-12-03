#import "tpl.typ": *

= Gramatici

#defn(t: "Gramatică independentă de context (GIC)")[
  $G = (V, Sigma, R, S)$: $V$ alfabetul total, $Sigma subset V$ terminalii, $V without Sigma$ *neterminalii*, $S in V without Sigma$ simbolul de start, $R subset.eq (V without Sigma) times V^*$ *finită*. O regulă se scrie $A -> u$.
  - $u => v$ (*un singur pas*): înlocuiești *un* neterminal după *o* regulă.
  - $u scripts(=>)^* v$: zero sau mai mulți pași.
  - $cal(L)(G) = {w in Sigma^* | S scripts(=>)^* w}$. Limbajele generate de GIC sunt LIC.
]

#capcana[
  - $T => a b a$ (fără stea) cere *un singur* pas. Dacă ai nevoie de mai mulți, e $T scripts(=>)^* a b a$. Grila 9 te prinde exact aici.
  - $X scripts(=>)^* a b a$ e fals dacă $X -> a | b$: din $X$ iese un singur simbol.
  - $S scripts(=>)^* e$ cere o derivare care șterge *tot*. Dacă *fiecare* regulă a lui $S$ pune terminali (ex. $S -> a T b | b T S$), orice cuvânt din $S$ are lungime $>= 2$ și $S$ nu produce $e$.
  - Numără neterminalii atent: $S, S_1, S_2$ sunt *trei*.
]

#defn(t: "Gramatică regulată (Lewis & Papadimitriou)")[
  O GIC în care *orice* regulă are forma $A -> w B$ sau $A -> w$, cu $w in Sigma^*$ și $B$ neterminal. Adică: în dreapta, *cel mult un* neterminal, și doar *la final* (liniară la dreapta). Gramaticile regulate generează exact LR.
]

#capcana[O regulă ca $S_1 -> S_1 1$ (neterminal la început) face gramatica *neregulată*, chiar dacă *limbajul* ei e regulat. „Gramatica e regulată” și „limbajul e regulat” sunt afirmații diferite (grila 13).]

== Cum citești limbajul unei gramatici

+ Pentru fiecare neterminal, scrie ce generează, *de jos în sus* (întâi cei care au doar terminali în reguli).
+ Recunoaște tiparele: $A -> a A | e$ dă $a^*$; $A -> a A b | e$ dă $a^n b^n$; $A -> A A | dots$ dă o stea; $A -> a A a | b A b | dots$ dă palindroame.
+ Regulile ca $S -> S$ nu schimbă nimic.
+ Verifică pe cuvintele scurte ce variantă pierde sau adaugă cuvinte.

Exemplu (grila 22): $C -> a | e$ dă ${a, e}$; $A -> a A a | a | C$ dă $a^m (a union e) a^m$, adică *orice* $a^k$; $B -> B B | b$ dă $b^+$; $S -> S S | A | B$ dă orice amestec, adică $(a union b)^*$.

= Automate cu stivă (APD)

#defn(t: "APD")[
  $M = (K, Sigma, Gamma, Delta, s, F)$, cu $Gamma$ alfabetul stivei și $Delta subset.eq (K times Sigma^* times Gamma^*) times (K times Gamma^*)$ *finită*. Tranziția $((p, u, beta), (q, gamma))$: din starea $p$, citește $u$, scoate $beta$ din vârful stivei, trece în $q$, pune $gamma$.

  $M$ acceptă $w$ dacă $(s, w, e) scripts(tack.r)^* (f, e, e)$ cu $f in F$: *cuvântul citit tot, stare finală ȘI stiva goală*.
]

#teorema[APD-urile acceptă exact LIC. Orice AF e un APD care nu folosește stiva (tranziții $((p, u, e), (q, e))$), deci *orice limbaj regulat are un APD* (grila 11).]

#idee[
  Cu $|Gamma| = 1$ stiva e doar un *contor* (numărul de simboluri din ea). Un contor ajunge pentru $a^n b^n$: pui un $A$ la fiecare $a$, scoți unul la fiecare $b$. Deci un APD cu un singur simbol de stivă poate accepta limbaje *neregulate*, iar un AFN / AFD nu-l poate înlocui (grila 29).
]

= Închidere

#tabel(columns: (1fr, auto, auto, auto, 1.6fr),
  [*Operația*], [*Finite*], [*LR*], [*LIC*], [*Contraexemplu când nu*],
  [$L_1 union L_2$], [da], [da], [da], [],
  [$L_1 L_2$ (concatenare)], [da], [da], [da], [],
  [$L^*$], [nu], [da], [da], [${a}^* = a^*$ e infinit],
  [$L^R$, morfism, morfism invers], [da], [da], [da], [],
  [$L_1 inter L_2$], [da], [da], [*nu*], [$a^n b^n c^m inter a^m b^n c^n = a^n b^n c^n$],
  [$L inter R$, cu $R$ regulat], [da], [da], [*da*], [],
  [$overline(L)$ (complement)], [nu], [da], [*nu*], [$overline(L)$ al unui finit e infinit; pentru LIC: dacă ar fi închise la complement, ar fi și la $inter$ (De Morgan)],
  [$L_1 without L_2$], [da], [da], [*nu*], [$Sigma^* without L$ = complementul],
  [$L without R$, cu $R$ regulat], [da], [da], [*da*], [$L without R = L inter overline(R)$, iar $overline(R)$ e regulat],
)

#teorema(t: "Ce se deduce din tabel")[
  - *LR* e închisă la complement, deci $L$ regulat $<=> overline(L)$ regulat. Dacă $overline(L)$ *nu* e regulat, atunci $L$ *nu* e regulat niciodată (grila 12).
  - $L_"LIC" inter R_"LR"$ e LIC, iar orice LIC $L = L inter Sigma^*$. Deci ${L_1 inter L_2 | L_1 in "LIC", L_2 in "LR"}$ = LIC (grila 23).
  - $L_"LIC" without R_"LR"$ e LIC (grila 21), dar nu neapărat regulat.
]

#cutie(none, rosu)[
  #text(weight: "bold", fill: rosu.darken(15%))[Capcana. Închiderea merge într-un singur sens.] Dacă $L_1$ și $L_2$ sunt regulate, atunci $L_1 union L_2$ e regulat. *Invers nu*: din $L_1 union L_2$ regulat nu afli nimic despre $L_1$, $L_2$.
  - $L_1 = Sigma^*$ și $L_2$ orice: $L_1 union L_2 = Sigma^*$ e regulat, $L_2$ poate fi neregulat (grila 14).
  - ${0^i 1^j | i != j} union {0^n 1^n} = 0^* 1^*$: doi LIC neregulați cu reuniunea regulată (grila 28).
  - Același lucru pentru concatenare și stea: $L L$ sau $L^*$ regulat nu spune nimic despre $L$.
  - „Clasa e închisă la concatenare” spune că $L L$ e *în clasă*, nu că $L L = L$ (grila 1).
]

#idee[
  *Închiderea unei familii de limbaje* (grila 2): $cal(F) = {L | b a a b in L}$ e închisă la o operație dacă rezultatul *conține tot* $b a a b$ pentru *orice* alegere din $cal(F)$.
  - $inter$: $b a a b$ e în ambele, deci și în intersecție. Da. (Și $union$: da.)
  - $without$: $L without L = emptyset$, care nu-l conține. Nu.
  - concatenare: ${b a a b}{b a a b} = {b a a b b a a b}$. Nu.
]
