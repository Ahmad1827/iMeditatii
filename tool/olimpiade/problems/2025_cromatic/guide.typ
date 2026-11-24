#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Toate cele trei cerințe se sprijină pe o singură descriere a șirurilor cromatice. După ce o avem, cerința 1 e o formulă, iar cerințele 2 și 3 sunt numărări cu combinări.

= Cum arată un șir cromatic

Intervalul $[min_k, max_k]$ se schimbă la pasul $k$ doar dacă $a_k$ iese din el: e mai mic decât toate valorile de dinainte sau mai mare decât toate. Dacă $a_k$ cade înăuntru (sau e egal cu un capăt), intervalul se repetă.

#obs(t: "Descrierea.")[
  Un șir e cromatic $<=>$ fiecare element, de la al doilea încolo, e un *nou minim* sau un *nou maxim*. Fie $s_1 < s_2 < dots < s_n$ valorile sortate și $s_k$ primul element. Noile minime sunt, în ordine, $s_(k-1), s_(k-2), dots, s_1$, iar noile maxime $s_(k+1), dots, s_n$. Un șir cromatic e deci determinat de:
  - primul element $s_k$;
  - un cuvânt de $n - 1$ litere M (minim) și S (maxim), cu exact $k - 1$ litere M.
]

Dacă două valori sunt egale, a doua dintre ele nu poate fi nici minim nou, nici maxim nou: nu există niciun șir cromatic. Altfel, numărul de cuvinte M/S de lungime $n - 1$ este
$ "NSC" = sum_(k=1)^(n) C_(n-1)^(k-1) = 2^(n - 1) $

Exemplul 1: $n = 4$, deci $2^3 = 8$.

== Ordinea lexicografică

Două șiruri cu primul element diferit se compară după el: întâi toate șirurile care încep cu $s_1$ (sunt $C_(n-1)^0 = 1$), apoi cele cu $s_2$ ($C_(n-1)^1$) și așa mai departe. Cu același prim element, la prima poziție unde diferă, unul pune un minim nou (mai mic decât tot) și celălalt un maxim nou. Deci *M vine înaintea lui S*.

= Soluția de 16 puncte: cerința 1

Sortăm, verificăm dacă există valori egale vecine, apoi calculăm $2^(n-1) mod (10^9 + 7)$.

#cod(g, "s16")

= Soluția de 36 de puncte: generăm toate șirurile ($n <= 20$)

Pentru $n <= 20$ sunt cel mult $2^19 approx 5 dot 10^5$ șiruri cromatice. Le generăm *în ordine lexicografică*: primul element crescător, apoi la fiecare pas întâi M, apoi S. Numărăm pe rând până la șirul dat (cerința 2) sau până la al $q$-lea (cerința 3).

#cod(g, "s36")

#sfat(t: "Subtaskurile 3, 4, 7, 8.")[
  Când poziția e printre primele $n$ (sau ultimele $n$), șirurile au o formă simplă. Primele $n$ încep cu $s_1, s_2$ (doar $C_(n-1)^0 = 1$ șir începe cu $s_1$, apoi grupa lui $s_2$), iar ultimele încep cu $s_n$ sau $s_(n-1)$. Descrierea oficială le rezolvă cu câte un ciclu. Soluția completă de mai jos le acoperă oricum.
]

= Soluția de 100 de puncte: numărare cu combinări

== Cerința 2: poziția unui șir

Câte șiruri sunt *înaintea* șirului dat?

+ toate grupele cu primul element mai mic: $sum_(j < k) C_(n-1)^(j-1)$;
+ în grupa lui, la fiecare poziție $i$ unde șirul nostru are S, toate șirurile cu același început și M pe poziția $i$. Ele sunt înainte, iar după poziția $i$ au $"ramase"$ poziții libere, în care mai trebuie puse $"mici" - 1$ litere M: $C_("ramase")^("mici" - 1)$.

Poziția este suma, plus 1.

Exemplul 2: $(5, 3, 1, 8)$, sortat $1, 3, 5, 8$. Primul element e $s_3 = 5$, deci înainte sunt grupele lui 1 și 3: $C_3^0 + C_3^1 = 1 + 3 = 4$. Cuvântul este 3 (M), 1 (M), 8 (S). La S-ul de pe ultima poziție nu mai trebuie niciun M, deci nu sare nimic. Poziția este $4 + 0 + 1 = 5$.

== Cerința 3: al $q$-lea șir

Exact invers. Sărim grupe întregi cât timp $q$ e mai mare decât mărimea grupei. Apoi, poziție cu poziție, calculăm câte șiruri continuă cu M. Dacă $q$ încape în ele, punem M; altfel punem S și scădem câte am sărit.

#capcana(t: "Capcană: combinări uriașe.")[
  $C_(299999)^(150000)$ are zeci de mii de cifre. Dar $p, q <= 10^9$, deci orice combinare mai mare decât $q$ ne spune doar „e destul”. Funcția `comb` se oprește la $4 dot 10^9$. Pentru că valorile intermediare cresc, se oprește după puțini pași. Așa nu avem nici depășiri, nici calcule lungi.
]

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(n log n)$ pentru sortare. Fiecare combinare se oprește după cel mult $approx 35$ de pași (pentru $m$ mare, $C_m^r$ trece repede de $4 dot 10^9$): $O(35 n)$.

= Ce ia fiecare sursă

#rezultate(g)

Testele pentru cerințele 2 și 3 au fost construite de un program separat (în Python, cu numere mari exacte), iar soluția completă dă exact pozițiile și șirurile din care au fost construite. Și generarea completă din sursa de 36 de puncte dă aceleași răspunsuri pe testele mici.

= Sursele complete

#curat(g, "s16")
#curat(g, "s36")
#curat(g, "s100")
