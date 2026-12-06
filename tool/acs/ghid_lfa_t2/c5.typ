#import "tpl.typ": *

= Automate pushdown (P2)

#defn(t: "Definiție (APD)")[
  $M = (K, Sigma, Gamma, Delta, s, F)$: $K$ stările (finită), $Sigma$ alfabetul de intrare, $Gamma$ alfabetul stivei, $s in K$ starea inițială, $F subset.eq K$ stările finale și
  $ Delta subset.eq (K times Sigma^* times Gamma^*) times (K times Gamma^*) quad "finită". $
  Tranziția $((p, u, beta), (q, gamma))$: din starea $p$, citește $u$ de la intrare, *scoate* $beta$ din vârful stivei, *pune* $gamma$ și trece în $q$. Desen: $p -> q$ cu eticheta $u, beta \/ gamma$.

  *Configurație*: $(q, w, alpha) in K times Sigma^* times Gamma^*$ = starea, ce a rămas de citit, conținutul stivei (vârful la stânga). Un pas: $(p, u x, beta alpha) tack.r_M (q, x, gamma alpha)$ dacă $((p, u, beta), (q, gamma)) in Delta$.

  $M$ *acceptă* $w$ dacă $(s, w, e) tack.r_M^* (f, e, e)$ cu $f in F$: *tot cuvântul citit, stare finală și stivă goală*. $L(M)$ = cuvintele acceptate.
]

#teorema[APD-urile acceptă exact limbajele independente de context: pentru orice GIC există un APD echivalent (cap. 7) și invers.]

#capcana[Trei lucruri pe care le uiți ușor:
- acceptarea cere *ambele*: stare finală *și* stivă goală (în cursul nostru). Un APD care ajunge în $f$ cu ceva pe stivă respinge pe acel drum;
- APD-ul e *nedeterminist*: acceptă dacă *există* un drum bun; drumurile proaste nu contează;
- $u$, $beta$, $gamma$ pot fi $e$: $e, e \/ e$ e o tranziție care nu citește, nu scoate, nu pune; $a, e \/ A$ pune fără să verifice vârful; $e, A \/ e$ scoate fără să citească.]

#capcana[APD-ul *nu poate testa* „stiva e goală”. Dacă ai nevoie (de exemplu între blocuri), pune la început un simbol de fund $Z$: $s -> q$ cu $e, e \/ Z$, iar la sfârșit îl scoți: $e, Z \/ e$ spre starea finală. O tranziție $c, Z \/ Z$ înseamnă „citesc $c$ doar dacă stiva e goală (deasupra lui $Z$)”.]

== Metode de construcție

#tabel(
  columns: (auto, 1fr),
  [*Tehnica*], [*Când și cum*],
  [Contor], [$a^n b^n$: pui un $A$ pentru fiecare $a$, scoți unul pentru fiecare $b$.],
  [Pui mai mulți], [$a^n b^(2 n)$: pui $A A$ pentru fiecare $a$ (o tranziție $a, e \/ A A$).],
  [Pui nedeterminist], [$n <= m <= 2 n$: pentru fiecare $a$ pui *fie* $A$, *fie* $A A$ (două tranziții).],
  [Ghicește mijlocul], [Palindroame, $w w^R$: pui literele, apoi „ghicești” mijlocul (tranziție $e$) și compari scoțând.],
  [Ghicește ramura], [Reuniune: o tranziție $e, e \/ e$ din $s$ spre fiecare ramură; fiecare ramură verifică o condiție.],
  [Surplus], [$|w|_a = |w|_b$: stiva ține surplusul (doar $A$-uri sau doar $B$-uri); un $a$ scoate un $B$ dacă există, altfel pune un $A$.],
  [Faze], [$a^i b^j c^k$: o stare pentru fiecare bloc, ca să nu se amestece ordinea literelor.],
  [Fund de stivă], [Când trebuie să știi că stiva e goală (cuvinte separate prin $c$, „exact la fel de multe”).],
)

== Metoda: urmărirea unui calcul

Scrie configurațiile pe rând, $(q, "ce a rămas", "stiva")$, și deasupra fiecărui $tack.r$ tranziția folosită. Pentru „acceptă $w$?” dă *un* drum care se termină în $(f, e, e)$. Pentru „nu acceptă” trebuie un argument pentru *toate* drumurile (de obicei un invariant: „pe stivă sunt mereu $|u|_a - |u|_b$ simboluri”).

#problema[$a^n b^n$][
  APD pentru ${a^n b^n | n >= 0}$; urmăriți calculul pe $a a b b$.
][
  #apd(("s-s": "a, e/A", "s-f": "e, e/e", "f-f": "b, A/e"), (s: (0, 0), f: (3.5, 0)), final: ("f",),
    st: ("s-s": (anchor: top), "f-f": (anchor: top)))
  $Delta = {((s, a, e), (s, A)), ((s, e, e), (f, e)), ((f, b, A), (f, e))}$, $F = {f}$.
  $ (s, a a b b, e) tack.r (s, a b b, A) tack.r (s, b b, A A) tack.r (f, b b, A A) tack.r (f, b, A) tack.r (f, e, e) $
  Acceptat. Pe $a a b$ orice drum se oprește cu un $A$ pe stivă: respins.
]

#problema[$|w|_a = |w|_b$, cu o singură stare][
  APD pentru ${w in {a, b}^* | |w|_a = |w|_b}$.
][
  O singură stare $q$, inițială și finală:
  #apd(("q-q": ("a, e/A", "a, B/e", "b, e/B", "b, A/e")), (q: (0, 0)), final: ("q",), st: ("q-q": (anchor: top)))
  Fiecare $a$ fie pune un $A$, fie scoate un $B$; fiecare $b$ invers. Invariant: (numărul de $A$) $-$ (numărul de $B$) de pe stivă $= |u|_a - |u|_b$ pentru prefixul citit $u$. Stiva goală la final $=>$ $|w|_a = |w|_b$. Invers, dacă $|w|_a = |w|_b$, drumul „scoate când poți” golește stiva. Exemplu: $(q, b a a b, e) tack.r (q, a a b, B) tack.r (q, a b, e) tack.r (q, b, A) tack.r (q, e, e)$.
]

#problema[$|w|_a = |w|_b$, cu fund de stivă][
  Același limbaj, dar cu un APD care pune pe stivă doar ce trebuie (fără alegeri la citire).
][
  #apd(("i-q": "e, e/Z", "q-q": ("a, Z/A Z", "a, A/A A", "a, B/e", "b, Z/B Z", "b, B/B B", "b, A/e"), "q-f": "e, Z/e"),
    (i: (0, 0), q: (3, 0), f: (6, 0)), final: ("f",), st: ("q-q": (anchor: top)))
  Vârful decide ce face fiecare literă: dacă e $B$, un $a$ îl scoate; dacă e $A$ sau $Z$, pune un $A$ (și invers pentru $b$). Singura alegere rămasă e momentul în care scoți $Z$ și treci în $f$; acolo stiva devine goală, deci are sens doar la sfârșitul cuvântului. Varianta cu o stare e mai scurtă; asta arată cum se folosește fundul de stivă.
]

#problema[$a^n b^m c^(n + m)$][
  APD pentru ${a^n b^m c^(n + m) | n, m >= 0}$.
][
  #apd(("s-s": "a, e/A", "s-q": "e, e/e", "q-q": "b, e/A", "q-r": "e, e/e", "r-r": "c, A/e"),
    (s: (0, 0), q: (3, 0), r: (6, 0)), final: ("r",), st: ("s-s": (anchor: top), "q-q": (anchor: top), "r-r": (anchor: top)))
  Și $a$-urile, și $b$-urile pun câte un $A$; fiecare $c$ scoate unul. Cele trei stări păstrează ordinea blocurilor.
]

#problema[$a^n b^m$ cu $n != m$][
  APD pentru ${a^n b^m | n != m}$.
][
  Două cazuri: $n > m$ (rămân $A$-uri) sau $n < m$ (vin $b$-uri când stiva e goală). Ghicim cazul spre final:
  #apd(("s-s": "a, e/A", "s-q": "e, e/e", "q-q": "b, A/e", "q-f": "e, A/e", "f-f": "e, A/e", "q-g": "b, e/e", "g-g": "b, e/e"),
    (s: (0, 0), q: (3, 0), f: (6, .9), g: (6, -.9)), final: ("f", "g"),
    st: ("s-s": (anchor: top), "q-q": (anchor: top), "f-f": (anchor: right), "g-g": (anchor: right)))
  $f$: scoate surplusul de $A$-uri (cel puțin unul). $g$: citește $b$-uri în plus (cel puțin unul); acceptă doar dacă stiva e goală, adică $b$-urile au scos toți $A$-ii înainte. Un $b$ citit în $g$ cu $A$-uri sub el lasă stiva nevidă: drum respins.

  *Greșeala tipică:* o buclă $a, e \/ e$ pe $q$ „pentru $a$-uri în plus” face automatul să accepte $a b a b$ (verificat): $a$-urile apar după $b$-uri. Ordinea blocurilor se păstrează *doar* cu stări diferite.
]

#problema[$w c w^R$][
  APD pentru ${w c w^R | w in {a, b}^*}$.
][
  #apd(("s-s": ("a, e/a", "b, e/b"), "s-f": "c, e/e", "f-f": ("a, a/e", "b, b/e")),
    (s: (0, 0), f: (3.5, 0)), final: ("f",), st: ("s-s": (anchor: top), "f-f": (anchor: top)))
  Stiva ține $w$ invers (vârful = ultima literă). $c$ marchează mijlocul, deci automatul e chiar determinist. Fără $c$ (palindroamele, fișa 2b) mijlocul trebuie *ghicit* cu o tranziție $e$.
]

#problema[$a^n b^(2 n)$ în alt fel][
  Același limbaj ca în fișa 2a, dar punând un singur $A$ pentru fiecare $a$.
][
  Fiecare $A$ trebuie scos de *doi* $b$: unul îl scoate, al doilea doar e citit, într-o stare intermediară $h$.
  #apd(("s-s": "a, e/A", "s-f": "e, e/e", "f-h": "b, A/e", "h-f": "b, e/e"),
    (s: (0, 0), f: (3.5, 0), h: (7, 0)), final: ("f",),
    st: ("s-s": (anchor: top), "f-h": (curve: .5), "h-f": (curve: .5)))
  Ce reprezintă stările: $f$ = am citit un număr par de $b$; $h$ = impar. Se acceptă doar în $f$.
]

#problema[Ce acceptă acest APD? (Test 2, 2023)][
  $M = ({s, p}, {a, b}, {a, b}, Delta, s, {s})$ cu $Delta = {((s, a, e), (s, a)), ((s, b, e), (p, b)), ((p, a, a), (p, e)), ((p, b, b), (s, e))}$.
][
  Un $a$ citit în $s$ rămâne pe stivă pentru totdeauna: în $p$ se scoate $a$ doar dacă e în vârf, dar acolo e $b$-ul abia pus, iar din $p$ se pleacă doar scoțând acel $b$. Deci drumurile de acceptare citesc doar $b$-uri, câte două: $(s, b b, e) tack.r (p, b, b) tack.r (s, e, e)$. $L(M) = (b b)^*$, *regulat*. Lecție: un APD nu acceptă neapărat un limbaj neregulat.
]

#problema[Reprezentare ca tuplu][
  Scrieți complet tuplul pentru APD-ul $a^n b^m c^(n + m)$ de mai sus.
][
  $M = ({s, q, r}, {a, b, c}, {A}, Delta, s, {r})$,
  $Delta = {((s, a, e), (s, A)), ((s, e, e), (q, e)), ((q, b, e), (q, A)), ((q, e, e), (r, e)), ((r, c, A), (r, e))}$.
  Verifică: fiecare element din $Delta$ e o pereche „(stare, ce citesc, ce scot) → (stare nouă, ce pun)”.
]
