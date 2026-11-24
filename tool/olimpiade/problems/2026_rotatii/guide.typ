#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Cerința 1 (56 de puncte) e o simulare. Cerințele 2 și 3 se bazează pe o singură observație despre distanța până la origine. La cerința 3 se acceptă orice șir de rotații corect: în aplicație, răspunsul tău e verificat refăcând drumul lui Gigel.

= Soluția de 29 de puncte: fără rotații

Cu toate rotațiile 0, Gigel doar merge: fiecare N, S, E, V mută punctul cu o unitate. Coordonatele finale sunt (numărul de E minus numărul de V, numărul de N minus numărul de S).

#cod(g, "s29")

#capcana(t: "Capcană: citirea translațiilor.")[
  Translațiile sunt scrise *lipite*: `NNSV`, nu `N N S V`. Le citim într-un `string`, cu un singur `>>`. Dacă le-am citi caracter cu caracter cu `char c; fin >> c;`, ar merge și așa (`>>` sare spațiile), dar ar fi mai lent pentru $10^5$ litere.
]

= Soluția de 56 de puncte: simularea completă

La fiecare pas aplicăm întâi translația, apoi rotația, cu formulele din tabel. Cu exemplul 1:

#tabel(
  columns: 4,
  [*pas*], [*translație*], [*rotație*], [*punct*],
  [1], [N: (0, 1)], [0: (0, 1)], [(0, 1)],
  [2], [N: (0, 2)], [270: $(x, y) -> (-y, x)$], [(−2, 0)],
  [3], [S: (−2, −1)], [90: $(x, y) -> (y, -x)$], [(−1, 2)],
  [4], [V: (−2, 2)], [90], [(2, 2)],
)

#cod(g, "s56")

#capcana(t: "Capcană: atribuirea simultană.")[
  Pentru rotația de $90°$ am vrea să scriem `x = y; y = -x;`. Dar după prima atribuire, $x$ s-a schimbat deja, iar $y$ ar primi $-y$ în loc de $-x$. De aceea calculăm noul punct în `nx`, `ny` și abia apoi îl copiem.
]

= Soluția de 65 de puncte: cerința 2

== Ideea

Notăm cu $d(x, y) = |x| + |y|$ distanța Manhattan până la origine.

#obs(t: "Rotațiile nu schimbă distanța.")[
  Fiecare rotație doar schimbă între ele coordonatele și semnele lor: din $(x, y)$ ajungem în $(y, -x)$, $(-x, -y)$ sau $(-y, x)$. Suma $|x| + |y|$ rămâne aceeași. O translație schimbă o coordonată cu exact 1, deci distanța cu exact $plus.minus 1$.
]

Prin urmare, după $N$ pași distanța este cel mult $N$ și are aceeași paritate cu $N$ (fiecare pas schimbă paritatea). Surprinzător, și invers este adevărat, *indiferent de translații*:

#dece(t: "Orice punct cu d ≤ N și aceeași paritate e accesibil.")[
  Întâi arătăm prin inducție că, în exact $N$ pași, se poate ajunge în orice punct cu $d = N$. Pentru $N = 0$ e evident. Fie $(a, b)$ cu $a, b >= 0$ și $a + b = N$ (celelalte cadrane sunt simetrice), iar $t r_N$ ultima translație:
  - N: venim din $(a, b - 1)$, cu translația N și rotația 0;
  - S: venim din $(-a, -b + 1)$, cu translația S și rotația 180: $(-a, -b) -> (a, b)$;
  - E: venim din $(a - 1, b)$, cu rotația 0;
  - V: venim din $(-a + 1, -b)$, cu translația V și rotația 180.
  Punctul de plecare are distanța $N - 1$, deci e accesibil în $N - 1$ pași, din ipoteza de inducție. Dacă $a = 0$ sau $b = 0$, formula unui caz poate da un punct prea depărtat. Atunci folosim o rotație de 90 sau 270. De exemplu, pentru $(a, 0)$ cu ultima translație N, venim din $(0, a - 1)$: N dă $(0, a)$, iar rotația 90 dă $(a, 0)$.

  Dacă avem pași în plus ($d < N$, aceeași paritate), folosim câte doi pași ca să ieșim din origine și să revenim: din $(0, 0)$, după o translație, ajungem la distanța 1, iar următoarea translație, cu o rotație potrivită, ne duce înapoi la 0.
]

Am verificat formula și prin forță brută: pentru toate șirurile de translații până la $N = 7$, mulțimea punctelor accesibile este exact cea dată de formulă.

Pe exemplul 2: $(100, 100)$ are $d = 200 > 5$, deci NU. $(-2, 1)$ are $d = 3$, iar $N = 4$ e par, deci NU.

#cod(g, "s65")

= Soluția de 77 de puncte: tabelul punctelor accesibile, $N <= 100$

== Ideea

Fără observația de mai sus, putem calcula direct mulțimea punctelor accesibile după fiecare pas: din fiecare punct accesibil după $k$ pași, aplicăm translația $k$ și cele 4 rotații. Coordonatele rămân între $-100$ și $100$, deci un tabel de $101 dot 201 dot 201 approx 4 dot 10^6$ valori.

Ca să găsim rotațiile, pornim de acasă și mergem *înapoi*: la pasul $i$ încercăm cele 4 rotații, desfacem pasul (rotația inversă, apoi translația inversă) și păstrăm o rotație care ne lasă într-un punct marcat în tabel după $i$ pași.

#cod(g, "s77")

#limita[
  Pentru $N = 1000$ tabelul ar avea $1000 dot 2001^2 approx 4 dot 10^9$ valori: prea mult și ca timp, și ca memorie.
]

= Soluția de 100 de puncte: mersul înapoi cu formula

== Ideea

În mersul înapoi, tabelul răspundea doar la întrebarea „e $P$ accesibil în $i$ pași?”. Răspunsul îl știm acum din formulă: $d(P) <= i$ și $d(P) equiv i space (mod 2)$. Rămâne același algoritm, fără tabel, în $O(N)$.

Mereu există o rotație bună. Din punctul curent, accesibil în $i + 1$ pași, demonstrația de mai sus construiește un punct accesibil în $i$ pași. Algoritmul încearcă toate cele 4 rotații, deci o găsește.

== Rotațiile inverse

#tabel(
  columns: 3,
  [*rotația*], [*înainte*], [*înapoi (inversa)*],
  [0], [$(x, y)$], [$(x, y)$],
  [90], [$(y, -x)$], [$(-y, x)$, adică rotația 270],
  [180], [$(-x, -y)$], [$(-x, -y)$],
  [270], [$(-y, x)$], [$(y, -x)$, adică rotația 90],
)

== Pe exemplul 3

Acasă e $(2, 2)$ după $N = 4$ pași. Pasul 4 (V): rotația 0 dă $P = (2, 2) + (1, 0) = (3, 2)$, cu $d = 5 > 3$, deci nu merge. Rotația 90: inversa dă $(-2, 2)$, apoi desfacem V: $(-1, 2)$, cu $d = 3 <= 3$ și aceeași paritate. Alegem 90. Continuăm din $(-1, 2)$ cu 3 pași rămași și tot așa. Rezultatul poate fi diferit de cel din enunț, dar e la fel de corect.

== Codul, linie cu linie

#cod(g, "s100")

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s29")
#curat(g, "s56")
#curat(g, "s65")
#curat(g, "s77")
#curat(g, "s100")
