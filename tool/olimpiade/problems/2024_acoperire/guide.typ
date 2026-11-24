#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

În aplicație un test e corect doar dacă *tot* răspunsul (lungimea și intervalele minime lexicografic) e corect. La OJI s-ar fi primit 75% și pentru lungimea corectă cu o soluție neminimă.

= Observația: mijloacele

Fie $[A, B]$ un interval inițial, cu lungimea $ell = B - A$ și mijlocul $m = (A + B) / 2$.

#obs(t: "Acoperire = conține mijlocul.")[
  Un interval de acoperire trebuie să aibă intersecția cu $[A, B]$ de lungime cel puțin $ell / 2$, deci are el însuși lungimea cel puțin $ell / 2$. Iar un interval de lungime cel puțin $ell / 2$ acoperă $[A, B]$ *exact când conține mijlocul* $m$:
  - cel mai din stânga interval minim care acoperă e $[A, m]$, iar cel mai din dreapta $[m, B]$. Singurul punct comun e $m$;
  - dacă un interval conține $m$ și are lungimea $>= ell / 2$, atunci, fie că începe înainte de $A$, fie după, intersecția are cel puțin $ell / 2$.
]

Deci problema devine: *avem punctele $m_1 <= m_2 <= dots <= m_N$ și trebuie să le acoperim cu cel mult $K$ intervale de lungime cel mult $L$*, cu $L >= L_0 = max(ell_i) / 2$. Vrem $L$ minim.

#idee(t: "Fără zecimale.")[
  Mijloacele pot fi „,5”. Dublăm toate coordonatele: lucrăm cu $A + B$ în loc de $m$ și cu $B - A$ în loc de $ell / 2$. Totul devine întreg, iar la afișare împărțim la 2.
]

= Soluția de 10 puncte: un interval

Pentru $N = 1$, intervalul $[A, m]$ are lungimea $ell / 2$, cea minimă posibilă. E și cel mai mic lexicografic (cel mai din stânga).

#cod(g, "s10")

= Soluția de 30 de puncte: $K = 1$

Un singur interval trebuie să conțină toate mijloacele: lungimea lui e cel puțin $m_N - m_1$ și cel puțin $L_0$. Cea mai mică poziție lexicografică e $[m_N - L, m_N]$: se termină în ultimul mijloc, deci începe cât mai la stânga.

Pe exemplu, pentru $K = 1$: mijloacele sunt $1, 1","5, 2","5, 4, 4","5$ și $L_0 = 3 / 2$, deci $L = 4","5 - 1 = 3","5$ și intervalul $[1, 4","5]$.

#cod(g, "s30")

= Soluția de 100 de puncte: căutare binară și greedy

== Lungimea

Pentru o lungime $L$ fixată, câte intervale trebuie? Greedy: primul interval începe în primul mijloc și acoperă tot ce e la distanță cel mult $L$. Următorul începe în primul mijloc rămas și așa mai departe. Cu $L$ mai mare nu trebuie mai multe intervale, deci căutăm binar cel mai mic $L >= L_0$ pentru care greedy-ul folosește cel mult $K$.

== Soluția minimă lexicografic

Întâi contează numărul de intervale, apoi capetele, în ordinea capătului stâng.

#dece(t: "Greedy de la dreapta.")[
  Punem intervalele de la dreapta spre stânga: ultimul se termină în ultimul mijloc, următorul în cel mai mare mijloc rămas neacoperit și așa mai departe, fiecare de lungime exact $L$. Și această variantă folosește numărul minim de intervale. Fiecare interval acoperă cât se poate de mult spre stânga, deci primul (cel din stânga) acoperă cât mai puține mijloace. Astfel capătul lui drept e cel mai mic posibil, iar capătul stâng, $"drept" - L$, e și el cel mai mic. Același argument se repetă pentru al doilea, al treilea și așa mai departe.
]

Pe exemplu, pentru $K = 2$: $L = 1","5$. De la dreapta: un interval se termină în 4,5 și acoperă $[3, 4","5]$ (mijloacele 4 și 4,5). Următorul se termină în 2,5: $[1, 2","5]$ acoperă 1, 1,5 și 2,5. Răspunsul este $[1, 2","5], [3, 4","5]$, cel din enunț.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N log N)$ pentru sortare, apoi $O(N log V)$ pe întrebare, unde $V = 2 dot 10^8$.

#sfat(t: "Subtaskurile 2 și 4.")[
  Descrierea oficială spune că subtaskul 4 (intervale disjuncte) e pentru cei care sortează după un capăt și încearcă un greedy. Asta merge doar când intervalele nu se suprapun. Ideea cu mijloacele rezolvă totul deodată, deci nu mai scriem surse separate.
]

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s10")
#curat(g, "s30")
#curat(g, "s100")
