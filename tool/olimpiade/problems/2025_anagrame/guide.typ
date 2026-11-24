#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Ce e, de fapt, un șir suport

Șirul suport conține fiecare literă de $"range"(ell)$ ori și e minim lexicografic, deci literele stau *sortate*: toate `a`-urile, apoi toate `b`-urile și așa mai departe. Un șir suport e descris complet de 26 de numere: $r_a, r_b, dots, r_z$.

#obs(t: "Cum comparăm două șiruri suport.")[
  Fie $r$ și $s$ cele două liste de 26 de numere. Mergem literă cu literă până la prima literă $ell$ unde $r_ell != s_ell$; să zicem $r_ell > s_ell$. După $s_ell$ litere $ell$ comune:
  - dacă al doilea șir mai are litere după $ell$ (mai mari decât $ell$), primul are încă un $ell$ pe acea poziție, deci *primul* e mai mic;
  - dacă al doilea șir s-a terminat, el e prefix al primului, deci *al doilea* e mai mic.
]

De exemplu, `aaab` față de `aab`: diferă la `a` ($3 > 2$). Al doilea continuă cu `b`, deci `aaab` e mai mic (`aaa…` < `aab`). În schimb, `aaa` față de `aa`: al doilea nu mai continuă, deci `aa` e mai mic.

Pentru cerința 2, anagramele distincte ale unui șir cu $N_r$ litere, în care litera $ell$ apare de $n_ell$ ori, sunt *permutările cu repetiție*:
$ (N_r !) / (n_a ! dot n_b ! dot dots dot n_z !) $

Pe exemplu: `aaab` dă $4! / (3! dot 1!) = 4$.

= Soluția de 24 de puncte: direct

La fiecare generare parcurgem secvența $[x, y]$ și reținem prima și ultima apariție a fiecărei litere. Costul este $O(N)$ pe generare, deci $O(N M)$, adică $250 thin 000$ pentru subtaskul 2.

Subtaskul 1 are o singură literă pe toate pozițiile: prima apariție în $[x, y]$ e $x$, ultima e $y$, deci $"range" = y - x$, fără nicio parcurgere.

Liniile de operații încep fie cu o literă (actualizare), fie cu un număr (generare). Citim primul cuvânt ca `string` și ne uităm la primul lui caracter.

#cod(g, "s24")

= Soluția de 48 de puncte: cea mai apropiată apariție

Fără actualizări (subtaskul 3), precalculăm pentru fiecare poziție $p$ și literă $ell$:
- `st[p][l]` = cea mai apropiată poziție $>= p$ cu litera $ell$;
- `dr[p][l]` = cea mai apropiată poziție $<= p$ cu litera $ell$.

Atunci prima apariție a lui $ell$ în $[x, y]$ este `st[x][l]` (dacă e $<= y$), iar ultima este `dr[y][l]`. O generare costă 26 de pași. Tabelele au $26 N$ valori și se calculează în $O(26 N)$: `st[p]` e `st[p + 1]` cu litera $A_p$ pusă pe poziția $p$.

#cod(g, "s48")

#limita[
  O actualizare ar schimba `st` și `dr` pe o bucată mare din șir, pentru că o literă schimbată e „cea mai apropiată” pentru multe poziții.
]

= Soluția de 60 de puncte: mulțimi de poziții

Pentru fiecare literă ținem pozițiile ei într-un `set` (mulțime ordonată). O actualizare scoate poziția din mulțimea literei vechi și o pune în a celei noi: $O(log N)$. La o generare, prima apariție $>= x$ e `lower_bound(x)`, iar ultima $<= y$ e elementul dinaintea lui `upper_bound(y)`. Costul este $O(26 log N)$ pe generare.

#cod(g, "s60")

= Soluția de 80 de puncte: cerința 2 în cazurile mici

- *Subtaskul 5*: o singură literă, deci șirul suport e $ell ell dots ell$ și are o singură anagramă.
- *Subtaskul 6* ($y - x <= 5$): șirul suport are cel mult 9 litere. Pornim de la șirul sortat și numărăm permutările cu `next_permutation`, care trece prin anagramele *distincte*, în ordine lexicografică, până la ultima.

#cod(g, "s80")

= Soluția de 100 de puncte: formula, modulo un prim

Numărul de anagrame se calculează cu formula de mai sus. Factorialele le precalculăm până la $26 N$ (lungimea maximă a unui șir suport). Împărțirea modulo $1 thin 999 thin 999 thin 973$ (număr prim) se face înmulțind cu inversul numitorului $K$: $K^("MOD" - 2)$, după mica teoremă a lui Fermat.

Subtaskul 7 (doar `a` și `b`) e cazul $N_r ! / (n_a ! dot n_b !)$ al aceleiași formule.

#capcana(t: "Capcană: înmulțirea modulo 2·10⁹.")[
  Modulul e aproape $2 dot 10^9$, deci produsul a două resturi ajunge la $4 dot 10^18$. Încape în `long long` (maxim $approx 9","2 dot 10^18$), dar nu mai e loc pentru nimic în plus: înmulțim mereu doar două resturi și reducem imediat.
]

#cod(g, "s100")

== Cât costă

$O(26 N)$ pentru factoriale, $O(log N)$ pe actualizare, $O(26 log N + log "MOD")$ pe generare.

= Ce ia fiecare sursă

#rezultate(g)

Soluția completă a fost comparată și cu un program care construiește efectiv șirurile suport și numără anagramele, pe 1510 cazuri mici. A dat aceleași răspunsuri.

= Sursele complete

#curat(g, "s24")
#curat(g, "s48")
#curat(g, "s60")
#curat(g, "s80")
#curat(g, "s100")
