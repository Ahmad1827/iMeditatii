#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Cerința 1 valorează 56 de puncte și cere doar numărarea fiilor. Cerințele 2 și 3 se bazează pe aceeași observație despre unde poate ajunge calul. O lămurim o dată, apoi o folosim peste tot.

= Unde ajunge calul după k mutări

Notăm cu $"anc"_j (a)$ strămoșul de rang $j$ al lui $a$: $"anc"_1 (a) = p_a$, $"anc"_2 (a) = p_(p_a)$ și așa mai departe. O mutare din $u$ urcă la bunicul lui $u$ și coboară într-un fiu al acestuia, altul decât părintele lui $u$.

#obs(t: "Mutare după mutare.")[
  - Mutarea 1, din $a$: urcăm la $"anc"_2(a)$, coborâm într-un fiu $v_1 != "anc"_1(a)$.
  - Mutarea 2, din $v_1$: părintele lui $v_1$ este $"anc"_2(a)$, iar bunicul este $"anc"_3(a)$. Coborâm într-un fiu $v_2 != "anc"_2(a)$.
  - În general, după $k$ mutări suntem într-un fiu al lui $"anc"_(k+1)(a)$, altul decât $"anc"_k(a)$.
]

Așadar fiecare mutare urcă exact un nivel, iar pozițiile posibile depind doar de lanțul strămoșilor lui $a$. Rezultă condițiile pentru ca din $a$ să se poată ajunge în $b$ (cu $k = "adânc"(a) - "adânc"(b)$ mutări):

+ $b$ nu e rădăcina (rădăcina nu e fiul nimănui);
+ $b$ e mai sus decât $a$: $k >= 1$;
+ părintele lui $b$ este strămoș al lui $a$: $p_b = "anc"_(k+1)(a)$;
+ $b$ nu este el însuși strămoș al lui $a$: $b != "anc"_k(a)$;
+ la fiecare mutare intermediară trebuie să existe *alt* fiu decât cel de pe lanț. Deci nodurile $"anc"_2(a), dots, "anc"_k(a)$ au cel puțin 2 fii.

Numărul de trasee: la mutarea $j$ (pentru $j = 1, dots, k - 1$) putem coborî în oricare din cei $"fii"("anc"_(j+1)(a)) - 1$ fii, iar ultima mutare e obligată să ajungă în $b$:
$ "trasee"(a, b) = product_(j = 2)^(k) ("fii"("anc"_j (a)) - 1) $

Pe exemplu ($p = 1, 1, 3, 3, 3, 4$): pentru $a = 7$, $b = 2$ avem $"adânc"(7) = 3$, $"adânc"(2) = 1$, deci $k = 2$. $p_2 = 1 = "anc"_3(7)$, iar $2 != "anc"_2(7) = 3$. Produsul are un singur factor: $"fii"(3) - 1 = 3 - 1 = 2$ trasee. Pentru $a = 7$, $b = 4$: $4 = p_7$ e strămoș al lui $7$, deci $0$.

= Soluția de 56 de puncte: cerința 1

Fiecare $p_i$ citit înseamnă un fiu în plus pentru $p_i$. Apoi numărăm nodurile cu exact un fiu.

#cod(g, "s56")

= Soluția de 76 de puncte: cerința 2 completă, cerința 3 pe lanț

== Testul „x e strămoș al lui y” în O(1)

Facem o parcurgere în adâncime (DFS) și notăm momentul în care intrăm în fiecare nod ($"tin"$) și momentul în care ieșim ($"tout"$). Toate nodurile din subarborele lui $x$ sunt vizitate între intrarea și ieșirea din $x$:
$ x "e strămoș al lui" y <=> "tin"[x] <= "tin"[y] " și " "tout"[y] <= "tout"[x] $

== Nodurile cu un singur fiu, numărate pe lanț

$"nr1"[x]$ = câte noduri cu un singur fiu sunt pe drumul de la $x$ la rădăcină. Pentru că $p_i < i$, îl calculăm în ordinea nodurilor: $"nr1"[i] = "nr1"[p_i] + [ "fii"(i) = 1 ]$. Nodurile $"anc"_2(a), dots, "anc"_k(a)$ sunt exact cele de pe drumul de la bunicul lui $a$ în sus, oprit *înainte* de $p_b$. Deci au toate cel puțin 2 fii $<=>$ $"nr1"["anc"_2(a)] - "nr1"[p_b] = 0$.

== Cerința 3, direct

Dacă $b$ e accesibil, mergem cu un pointer de la bunicul lui $a$ în sus până la $p_b$ și înmulțim valorile $"fii" - 1$. E corect, dar costă $k$ pași la fiecare întrebare: $O(N Q)$ în cel mai rău caz, adică un lanț lung și multe întrebări.

== Codul, linie cu linie

#cod(g, "s76")

#capcana(t: "Capcană: recursivitatea.")[
  Un DFS recursiv pe un arbore-lanț de $200 thin 000$ de noduri face $200 thin 000$ de apeluri unul în altul. Stiva programului poate să nu ajungă (în special pe Windows sau cu limite mici). Sursa folosește o stivă proprie, cu perechi (nod, câți fii am vizitat).
]

#limita[
  Testele de la subtaskurile 5–7 au lanțuri de zeci de mii de noduri și zeci de mii de întrebări care le parcurg aproape în întregime: miliarde de înmulțiri.
]

= Soluția de 82 de puncte: când $p_b = 1$

Dacă părintele lui $b$ este rădăcina, lanțul de înmulțit merge de la bunicul lui $a$ până la fiul rădăcinii, adică *până sus de tot, fără rădăcină*. Îl precalculăm pentru fiecare nod:
$ "sus"[x] = ("fii"(x) - 1) dot "sus"[p_x], quad "cu" "sus"["fiu al rădăcinii"] = "fii" - 1 $
Răspunsul este $"sus"["anc"_2(a)]$, fără nicio împărțire. Pe lanțurile pe care se poate ajunge nu există factori 0, iar celelalte au fost deja eliminate de testul de accesibilitate.

#cod(g, "s82")

= Soluția de 100 de puncte: produse spre rădăcină și inversul modular

== Ideea

Pentru $p_b$ oarecare, lanțul $"anc"_2(a) .. "anc"_k(a)$ este „drumul de la bunic la rădăcină” minus „drumul de la $p_b$ la rădăcină”. Cu produse prefix pe drumul spre rădăcină:
$ "trasee" = ("prod"["anc"_2(a)]) / ("prod"[p_b]) $
Împărțirea modulo $10^9 + 7$ (număr prim) se face înmulțind cu inversul: $x^(-1) = x^(10^9 + 5)$ (mica teoremă a lui Fermat).

#capcana(t: "Capcană: factorii 0.")[
  Un nod cu un singur fiu are factorul $1 - 1 = 0$. Dacă l-am pune în produs, toate produsele de sub el ar deveni 0, iar împărțirea $0 / 0$ nu are sens. Asta s-ar întâmpla *chiar și pentru perechi accesibile*, dacă nodul cu un fiu e deasupra lui $p_b$. Așa că în $"prod"$ sărim nodurile cu 0 sau 1 fii (factor 1). Ele contează doar prin $"nr1"$, care decide dacă răspunsul e 0.
]

Subtaskul 5 (toate răspunsurile nenule) răsplătește tocmai ideea cu inversul modular. Subtaskul 7 cere în plus tratarea corectă a factorilor 0.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(N)$ pentru precalculări, $O(log "MOD")$ pe întrebare (ridicarea la putere): $O(N + Q log "MOD")$.

#sfat(t: "Bonus.")[
  Descrierea oficială lasă ca exercițiu varianta liniară. Se pot calcula și inversele produselor pe drumul spre rădăcină, $"invprod"[x] = "invprod"[p_x] dot ("fii"(x) - 1)^(-1)$. Inversele numerelor $1..N$ se calculează toate în $O(N)$ cu formula $"inv"[i] = -(p / i) dot "inv"[p mod i]$.
]

= Ce ia fiecare sursă

#rezultate(g)

Sursele de 76, 82 și 100 de puncte au fost comparate și cu o numărare directă a traseelor, pe 1500 de arbori mici aleatori. Au dat aceleași răspunsuri.

= Sursele complete

#curat(g, "s56")
#curat(g, "s76")
#curat(g, "s82")
#curat(g, "s100")
