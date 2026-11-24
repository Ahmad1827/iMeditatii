#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Opt subtaskuri, fiecare cu o idee mică. Toate se leagă de o singură observație: operațiile pe biți lucrează pe fiecare bit separat.

= Ce înseamnă condițiile, bit cu bit

Fie $b$ un bit (de la 0 la 29). Notăm cu $a_i$ bitul $b$ al lui $A_i$, cu $m_i$ bitul $b$ al lui $M_i$, iar cu $x$ și $y$ biții $b$ ai lui $X$ și $Y$.

- OR $= X$: $a_1 "OR" dots "OR" a_N = x$. Dacă $x = 0$, toți $a_i$ sunt 0; dacă $x = 1$, măcar unul e 1.
- XOR $= Y$: numărul de $a_i$ egali cu 1 are paritatea lui $y$.
- $A_i "AND" M_i = M_i$: dacă $m_i = 1$, atunci $a_i = 1$ (bitul e obligatoriu).

Condițiile pentru bitul $b$ nu au nicio legătură cu ceilalți biți. Un șir bun înseamnă o alegere bună *pentru fiecare bit*, deci:
$ "răspuns" = product_(b = 0)^(29) "c"_b $
unde $"c"_b$ este numărul de alegeri bune pentru bitul $b$. Rămâne să rezolvăm problema cu numere de 0 și 1 (subtaskul 7).

= Soluția de 18 puncte: cazurile cu totul 0

- *Subtaskul 1* ($X = 0$, $Y = 0$): toate $A_i = 0$, iar XOR-ul e 0. Un singur șir bun.
- *Subtaskul 2* ($X = 1$, $Y = 0$, $M = 0$): $A_i in {0, 1}$, cel puțin un 1 și un număr par de 1. Submulțimile de mărime pară ale unei mulțimi cu $N$ elemente sunt exact jumătate din toate, adică $2^(N-1)$. Scădem mulțimea vidă: $2^(N-1) - 1$.

#obs(t: "De ce jumătate.")[
  Pentru $N >= 1$, punem submulțimile în perechi: $S$ și $S$ cu primul element adăugat sau scos. Într-o pereche, o submulțime are mărime pară și cealaltă impară. Deci sunt $2^N / 2 = 2^(N - 1)$ de fiecare fel.
]

#cod(g, "s18")

= Soluția de 45 de puncte: forța brută și $X = 0$

$A_i$ nu poate avea biți pe care $X$ nu-i are (OR-ul i-ar avea), deci $0 <= A_i <= X$. Pentru $N dot X <= 20$ sunt puține șiruri și le încercăm pe toate, recursiv, ținând OR-ul și XOR-ul celor alese.

Pentru $X = 0$ (subtaskul 4), toate $A_i = 0$, deci un șir bun dacă $Y = 0$, altfel niciunul.

#cod(g, "s45")

= Soluția de 57 de puncte: forța brută, pentru $N <= 4$

Aceeași căutare, permisă cât timp $(X + 1)^N$ e mic: pentru $N <= 4$ și $X <= 63$, $64^4 approx 1","7 dot 10^7$. Diferența față de sursa precedentă e doar limita.

#cod(g, "s57")

= Soluția de 72 de puncte: $N = 2$

#obs(t: "XOR se „desface”.")[
  $a "XOR" b = c => b = a "XOR" c$, pentru că $a "XOR" a = 0$.
]

Pentru $N = 2$, alegem $A_1$ (cele $X + 1$ variante), iar $A_2 = Y "XOR" A_1$ e unic. Verificăm OR-ul și măștile. Costul este $O(X) = 8 dot 10^6$.

#cod(g, "s72")

= Soluția de 84 de puncte: numere de 0 și 1

Fie $F$ numărul de poziții cu $m_i = 1$ (obligate să fie 1) și $f = N - F$ pozițiile libere.

- $x = 0$: toți trebuie să fie 0, deci posibil doar dacă $F = 0$ și $y = 0$: o alegere.
- $x = 1$, $f = 0$: totul e fixat, deci o alegere dacă $F$ are paritatea lui $y$, altfel niciuna.
- $x = 1$, $f >= 1$: dintre cei liberi alegem o submulțime de paritate fixată (ca suma cu $F$ să aibă paritatea lui $y$): $2^(f - 1)$ alegeri. Dacă $F = 0$ și $y = 0$, submulțimea vidă ar lăsa toți biții 0, ceea ce OR-ul interzice, deci scădem 1.

#cod(g, "s84")

= Soluția de 100 de puncte: 30 de probleme de 0 și 1

Aplicăm formula de mai sus pentru fiecare bit și înmulțim. Pe exemplul 1 ($N = 3$, $X = 1011_2$, $Y = 1010_2$, $M = 8, 2, 0$):

#tabel(
  columns: 6,
  [*bit*], [*x*], [*y*], [*F*], [*f*], [*alegeri*],
  [0], [1], [0], [0], [3], [$2^2 - 1 = 3$],
  [1], [1], [1], [1 ($M_2$)], [2], [$2^1 = 2$],
  [2], [0], [0], [0], [3], [1],
  [3], [1], [1], [1 ($M_1$)], [2], [$2^1 = 2$],
)

Produsul este $3 dot 2 dot 1 dot 2 = 12$, ca în enunț.

#capcana(t: "Capcană: DA sau NU.")[
  Prima linie trebuie să spună dacă *există* șiruri bune. Nu o deduce din restul modulo $10^9 + 7$: un produs mare poate da rest 0 fără să fie 0. Ține separat un `bool` care devine fals când un factor e 0.
]

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(30 N)$: pentru fiecare bit, o trecere prin $M$.

= Ce ia fiecare sursă

#rezultate(g)

Sursele lente (forța brută, $N = 2$, formula pentru 0 și 1) dau aceleași răspunsuri ca soluția completă pe toate testele lor, deci se verifică una pe alta.

= Sursele complete

#curat(g, "s18")
#curat(g, "s45")
#curat(g, "s57")
#curat(g, "s72")
#curat(g, "s84")
#curat(g, "s100")
