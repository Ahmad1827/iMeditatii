#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Cerința 1 (60 de puncte, $N <= 1000$) se rezolvă cu forța brută. Restul de 40 de puncte cer două lucruri separate: grupurile calculate repede și numărul $v_i(k)$ calculat repede. Subtaskurile 2–7 dau, fiecare, câte o bucată din aceste două.

= Două probleme într-una

== Grupul unui elev

Grupul lui $i$ este cea mai lungă secvență care îl conține pe $i$ și în care toate valorile divid $A_i$. Se întinde la stânga cât timp vecinul divide $A_i$ și la fel la dreapta. Fie $L_i$ și $R_i$ capetele, iar $|G_i| = R_i - L_i + 1$.

Pe exemplul 2 ($1, 2, 2, 4, 4, 8, 8, 3, 1, 3$):

#tabel(
  columns: 11,
  [$i$], [1], [2], [3], [4], [5], [6], [7], [8], [9], [10],
  [$A_i$], [1], [2], [2], [4], [4], [8], [8], [3], [1], [3],
  [$L_i$], [1], [1], [1], [1], [1], [1], [1], [8], [9], [8],
  [$R_i$], [1], [3], [3], [5], [5], [7], [7], [10], [9], [10],
  [$|G_i|$], [1], [3], [3], [5], [5], [7], [7], [3], [1], [3],
)

De exemplu, pentru $i = 4$ ($A_4 = 4$): la stânga $2, 2, 1$ îl divid pe $4$; la dreapta $4$ îl divide, dar $8$ nu. Deci $G_4 = [1, 5]$.

== Câte moduri de a cumpăra: stele și bare

Avem $g$ înghețate și $k$ arome, fiecare aromă cel puțin o dată. Nu contează ordinea, ci doar câte înghețate are fiecare aromă: $x_1 + x_2 + dots + x_k = g$, cu toate $x_j >= 1$.

#idee(t: "Stele și bare.")[
  Așezăm cele $g$ înghețate în linie: $star star star star star$. Între ele sunt $g - 1$ spații. Alegem $k - 1$ dintre ele și punem câte o bară. Barele împart înghețatele în $k$ grupuri nevide, de la stânga la dreapta: primul grup are aroma 1, al doilea aroma 2 și așa mai departe. Fiecare alegere de bare dă o împărțire și invers. Deci
  $ v(k) = C_(g - 1)^(k - 1) $
]

Verificare pe exemplu: $g = 5$, $k = 3$ dă $C_4^2 = 6$, iar $g = 3$, $k = 1, 2$ dă $C_2^0 + C_2^1 = 1 + 2 = 3$.

Cazurile simple, folosite la subtaskurile 6 și 7:

#tabel(
  columns: 3,
  [*k*], [*$v(k)$*], [*de ce*],
  [1], [$1$], [toate de aceeași aromă],
  [2], [$g - 1$], [prima aromă primește $1, 2, dots$ sau $g - 1$ înghețate],
  [$g - 1$], [$g - 1$], [fiecare câte una, iar una dintre cele $g - 1$ arome mai primește una],
  [$g$], [$1$], [exact câte una din fiecare],
)

Toate răspunsurile se dau modulo $10^9 + 7$.

= Soluția de 60 de puncte: cerința 1, forța brută

== Ideea

Pentru fiecare $i$ întindem grupul la stânga și la dreapta, cum e descris mai sus, și reținem maximul. Folosim `>` strict, ca să păstrăm primul elev găsit. Enunțul garantează oricum că maximul e unic.

== Codul, linie cu linie

#cod(g, "s60")

== Cât costă

$O(N^2)$ în cel mai rău caz (toate valorile egale): $10^6$ pentru $N = 1000$.

= Soluția de 68 de puncte: triunghiul lui Pascal

== Ideea

Grupurile, cu forța brută. Pentru $v_i(k) = C_(|G_i| - 1)^(k - 1)$ avem nevoie de combinări cu $n$ până la $N - 1$. Pentru $N <= 2000$, le precalculăm pe toate cu triunghiul lui Pascal:
$ C_n^0 = 1, quad C_n^k = C_(n - 1)^(k - 1) + C_(n - 1)^k $
Fiecare valoare se calculează din două valori din rândul de deasupra, fără împărțiri, deci regula funcționează direct modulo $10^9 + 7$.

#obs(t: "De ce Pascal.")[
  Pentru a alege $k$ elemente din $n$, fie îl alegem pe ultimul (și mai alegem $k - 1$ din primele $n - 1$), fie nu-l alegem (și alegem $k$ din primele $n - 1$).
]

== Codul, linie cu linie

#cod(g, "s68")

== Cât costă

Grupurile $O(N^2)$, Pascal $O(N^2)$ (4 milioane de valori, 16 MB), întrebările $O(61 Q)$. Se iau subtaskurile 2 și 3.

#limita[
  Pentru $N = 200 thin 000$, triunghiul ar avea $2 dot 10^10$ valori, deci nu încape. Iar forța brută pentru grupuri devine $O(N^2)$ când grupurile sunt lungi.
]

= Soluția de 80 de puncte: factoriale și cazuri speciale

== Combinări cu factoriale, modulo un prim

$C_n^k = n! / (k! (n - k)!)$. Factorialele modulo $10^9 + 7$ se calculează ușor. Problema este împărțirea: nu putem împărți resturi. În schimb, înmulțim cu *inversul modular*.

#idee(t: "Mica teoremă a lui Fermat.")[
  Pentru $p$ prim și $a$ nedivizibil cu $p$: $a^(p - 1) equiv 1 space (mod p)$. Deci $a dot a^(p - 2) equiv 1$, adică $a^(-1) equiv a^(p - 2)$. Cu ridicarea la putere în timp logaritmic, asta înseamnă $approx 30$ de înmulțiri.
]

Nu calculăm câte o putere pentru fiecare factorial. Calculăm $(N!)^(-1)$ o singură dată, apoi coborâm: $(n - 1)!^(-1) = n!^(-1) dot n$, pentru că $(n - 1)! = n! / n$.

== Grupurile pentru subtaskurile 4 și 5

- *Toate valorile egale* (subtaskul 4): orice valoare o divide pe oricare alta, deci fiecare grup e toată clasa: $|G_i| = N$.
- *Puteri ale lui 2* (subtaskul 5): $2^a$ divide $2^b$ $<=>$ $a <= b$. Grupul lui $i$ se oprește la primul element cu exponent *strict mai mare*, la stânga și la dreapta. Pentru toți $i$ deodată, problema „cel mai apropiat element mai mare” se rezolvă cu o *stivă*, în $O(N)$.

#obs(t: "Stiva pentru „cel mai apropiat mai mare”.")[
  Mergem de la stânga la dreapta. Când ajungem la $i$, scoatem din stivă elementele cu exponent $<=$ exponentul lui $i$. Ele nu mai pot fi „primul mai mare” pentru nimeni de după $i$, pentru că $i$ e mai aproape și cel puțin la fel de mare. Ce rămâne în vârf este primul mai mare din stânga lui $i$. Apoi îl punem pe $i$ în stivă. Fiecare element intră și iese o singură dată, deci totul e $O(N)$.
]

== Codul, linie cu linie

#cod(g, "s80")

== Cât costă

$O(N)$ pentru grupuri (cazurile speciale), $O(N + log p)$ pentru factoriale, $O(61 Q)$ pentru întrebări.

#limita[
  Pentru valori oarecare (subtaskurile 6, 7, 8) cu $N$ mare, nu avem încă o metodă rapidă pentru grupuri.
]

= Soluția de 75 de puncte: grupuri rapide, combinări simple

O altă combinație: metoda rapidă pentru grupuri (descrisă în secțiunea următoare), dar fără factoriale. Atunci, pentru $N$ mare, știm doar cazurile simple $k in {1, 2, g - 1, g}$. Asta ajunge la subtaskurile 6 și 7, care întreabă doar despre ele. Sursa arată că punctele vin pe bucăți: cine știe grupurile rapide dar nu și inversul modular ia 75 de puncte, iar cine știe inversul modular dar nu și grupurile rapide ia 80.

#cod(g, "s75")

= Soluția de 100 de puncte: stiva de lcm-uri

== Ideea

Toate elementele dintre $j$ și $i$ divid $A_i$ $<=>$ cel mai mic multiplu comun al lor divide $A_i$:
$ L_i = min{ j : "lcm"(A_j, A_(j+1), dots, A_i) "divide" A_i } $

Când $j$ merge de la $i$ spre stânga, $"lcm"(A_j, dots, A_i)$ nu scade. Mai mult, fiecare valoare nouă e un multiplu al celei vechi, deci cel puțin dublul ei. Până să treacă de $10^9$, lcm-ul își schimbă valoarea de cel mult 30 de ori. Cel mult 31 de valori distincte, pentru fiecare $i$.

#idee(t: "Stiva.")[
  Ținem, pentru $i$ curent, lista valorilor distincte ale lui $"lcm"(A_j, dots, A_i)$, fiecare cu *cea mai din stânga* poziție $j$ la care o ia. Trecerea la $i + 1$:
  + punem în vârf perechea $(A_(i+1), i + 1)$;
  + înlocuim fiecare valoare $v$ cu $"lcm"(v, A_(i+1))$, pentru că toate secvențele care se termină acum la $i + 1$ îl conțin și pe $A_(i+1)$;
  + dacă două valori vecine devin egale, păstrăm doar perechea cu poziția mai din stânga;
  + coborâm de la vârf cât timp valoarea divide $A_(i+1)$; ultima poziție găsită este $L_(i+1)$.
]

Valorile peste $10^9$ le plafonăm la $10^9 + 1$. Nu divid nimic, iar așa nu depășim `long long`.

== Pe exemplul 1

Șirul $1, 9, 3, 3, 1$. Stiva e scrisă de la bază la vârf, ca perechi (valoare, poziție):

#tabel(
  columns: 4,
  [*i*], [*$A_i$*], [*stiva după pașii 1–3*], [*$L_i$*],
  [1], [1], [(1, 1)], [1],
  [2], [9], [(9, 1)], [1, pentru că 9 divide 9],
  [3], [3], [(9, 1), (3, 3)], [3, pentru că 9 nu divide 3],
  [4], [3], [(9, 1), (3, 3)], [3, din perechea (3, 3)],
  [5], [1], [(9, 1), (3, 3), (1, 5)], [5, pentru că 3 nu divide 1],
)

La $i = 4$: după ce adăugăm $(3, 4)$ și facem lcm-urile, stiva este $(9, 1), (3, 3), (3, 4)$. Ultimele două au aceeași valoare, deci o păstrăm pe $(3, 3)$. Capetele din dreapta se calculează la fel, de la dreapta la stânga. Rezultă grupurile din enunț: $|G| = 1, 5, 3, 3, 1$.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N dot 31 dot log V)$ pentru grupuri (câte un cmmdc pentru fiecare element al stivei), plus $O(N + 61 Q)$ pentru combinări. În practică, câteva zecimi de secundă.

#capcana(t: "Capcană: lcm-ul.")[
  `a * b / cmmdc(a, b)` poate depăși `long long` ($10^9 dot 10^9 = 10^18$ încape la limită, dar o valoare deja mare înmulțită mai departe nu). Scrie `a / cmmdc(a, b) * b` și plafonează rezultatul.
]

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s60")
#curat(g, "s68")
#curat(g, "s75")
#curat(g, "s80")
#curat(g, "s100")
