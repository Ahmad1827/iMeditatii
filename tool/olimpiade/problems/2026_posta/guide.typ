#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Punctajul se dă pe subtaskuri: primești punctele unui subtask doar dacă treci *toate* testele lui. O soluție care merge doar pentru numere mici ia deci exact $65$ de puncte, chiar dacă la testele mari ar mai nimeri câte unul.

= Ce cere, de fapt, problema

Algorel vizitează casele $1, 1 + x, 1 + 2x, 1 + 3x, dots$ Să traducem asta într-o condiție pe care o putem verifica pentru o singură casă.

#obs[
  Casa cu numărul $a$ e vizitată $<=>$ $a = 1 + j dot x$ pentru un $j >= 0$ $<=>$ $a - 1$ este un multiplu al lui $x$ $<=>$ $(a - 1) mod x = 0$.
]

Deci în loc de „casa e pe traseu” putem gândi „$x$ îl divide pe $a - 1$”. De exemplu, pentru $x = 4$, casa $29$ e vizitată pentru că $29 - 1 = 28 = 7 dot 4$, iar casa $30$ nu, pentru că $29 mod 4 = 1$.

Pentru primul exemplu, casele sunt $5, 9, 17, 29, 101$, iar diferențele lor față de casa $1$ sunt:

#tabel(
  columns: 6,
  [$a_i$], [5], [9], [17], [29], [101],
  [$a_i - 1$], [4], [8], [16], [28], [100],
)

Un $x$ bun trebuie să dividă *toate* aceste numere. Cel mai mare număr care le divide pe toate este $4$, care e chiar răspunsul. Avem deja ideea soluției complete. O luăm totuși pe rând, de la cea mai simplă soluție, cum ai face și în concurs.

#obs(t: "Cazul casei 1.")[
  Dacă $a_1 = 1$, diferența ei este $0$, iar $0$ este multiplu al oricărui număr. Casa $1$ e mereu vizitată (Algorel începe cu ea), deci nu impune nicio condiție. Exemplul 3 ($1, 5, 6$) are diferențele $0, 4, 5$, iar răspunsul este $1$, pentru că $4$ și $5$ nu au alt divizor comun.
]

= Soluția de 65 de puncte: încercăm toate valorile

== Ideea

Dacă nu vedem nimic special, încercăm fiecare $x$ posibil și îl verificăm cu observația de mai sus. Avem nevoie de două lucruri.

+ *O limită de sus pentru $x$.* Dacă $a > 1$ e vizitată, atunci $a - 1$ e un multiplu nenul al lui $x$, deci $a - 1 >= x$. Așadar $x <= a - 1$ pentru orice casă diferită de $1$. Cea mai strânsă limită o dă cea mai mică astfel de casă: $k = a_1 - 1$, sau $k = a_2 - 1$ dacă $a_1 = 1$.
+ *O ordine bună.* Vrem cel mai mare $x$, așa că încercăm $k, k - 1, k - 2, dots$ Primul care vizitează toate casele este răspunsul și ne putem opri. Ne oprim sigur, pentru că $x = 1$ vizitează orice casă.

== Codul, linie cu linie

#cod(g, "s65")

== Pe exemplul 1

$k = 5 - 1 = 4$. Încercăm întâi $x = 4$: $4 mod 4 = 0$, $8 mod 4 = 0$, $16 mod 4 = 0$, $28 mod 4 = 0$, $100 mod 4 = 0$. Toate casele sunt vizitate, deci afișăm $4$ și ne oprim.

Pe exemplul 2 ($7, 16$): $k = 6$. Pentru $x = 6$, casa $7$ e bună ($6 mod 6 = 0$), dar $15 mod 6 = 3$, deci $x = 6$ cade. $x = 5$ cade încă de la $6 mod 5 = 1$, iar $x = 4$ tot de la prima casă ($6 mod 4 = 2$). $x = 3$: $6 mod 3 = 0$ și $15 mod 3 = 0$, deci răspunsul este $3$.

== Cât costă

În cel mai rău caz încercăm toate valorile de la $k$ la $1$, adică $k$ valori, și fiecare verifică până la $n$ case: $O(n dot k)$ operații. La subtaskul 1, $k < 5000$ și $n <= 200$, deci cel mult $10^6$ operații, adică foarte puțin.

#limita[
  La subtaskul 2, $k$ poate fi aproape $10^9$, iar bucla exterioară face până la un miliard de pași. Chiar dacă de obicei verificarea se oprește la prima casă, un miliard de împărțiri durează câteva secunde, iar limita este de 0,1 secunde. De aceea soluția ia doar $65$ de puncte.
]

= Soluția de 75 de puncte: doar divizorii

== Ideea

În soluția de mai sus încercăm o mulțime de valori care n-au nicio șansă. Să zicem că $k = a_1 - 1$. Un $x$ bun trebuie să dividă $a_1 - 1 = k$, deci e un *divizor al lui $k$*. Dacă $a_1 = 1$, același lucru e valabil pentru $a_2 - 1 = k$. Așadar e destul să verificăm divizorii lui $k$.

Un număr are puțini divizori: orice număr până la $10^9$ are cel mult $1344$. Îi găsim pe toți în $O(sqrt(k))$ pași, cu observația clasică:

#obs(t: "Divizorii vin în perechi.")[
  Dacă $d dot e = k$, atunci unul din cei doi e cel mult $sqrt(k)$ (dacă amândoi ar fi mai mari, produsul ar trece de $k$). Așa că parcurgem doar $d = 1, 2, dots$ cât timp $d^2 <= k$, iar pentru fiecare $d$ care divide pe $k$ luăm și perechea $e = k / d$.
]

== Codul, linie cu linie

#cod(g, "s75")

== Pe exemplul 1

$k = 4$. Bucla merge cu $d = 1$ ($1 dot 1 <= 4$) și $d = 2$ ($4 <= 4$). Pentru $d = 1$: divizorii $1$ și $4$. $1$ nu îmbunătățește răspunsul (`best` = 1). $4$ e verificat și e bun, deci `best` = 4. Pentru $d = 2$: perechea e $2$ și $2$, dar niciunul nu e mai mare decât $4$, deci nu-i mai verificăm. Răspunsul este $4$.

#capcana(t: "Capcană: d * d.")[
  Condiția `d * d <= k` e mai sigură decât `d <= sqrt(k)`. Funcția `sqrt` lucrează cu numere reale (`double`), iar pentru numere mari poate întoarce o valoare puțin sub rezultatul exact, de exemplu 999999999,99999 în loc de $10^9$. Atunci bucla s-ar opri cu un pas prea devreme și ar pierde un divizor.
]

== Cât costă

Bucla după $d$ face $sqrt(k)$ pași, adică cel mult $approx 31 thin 623$ pentru $k <= 10^9$. Pentru fiecare divizor verificăm cel mult $n$ case: $O(sqrt(k) + n dot "div"(k))$, unde $"div"(k) <= 1344$. Rezultă cel mult aproximativ $1","4 dot 10^7$ operații la subtaskul 2.

#limita[
  La subtaskul 3, $k$ ajunge la $10^18$, iar $sqrt(k)$ la $10^9$. Doar parcurgerea candidaților $d$ costă un miliard de împărțiri, deci timpul e depășit.
]

= Soluția de 100 de puncte: cel mai mare divizor comun

== Ideea

Ne întoarcem la observația de la început: un $x$ bun divide *toate* numerele $a_1 - 1, a_2 - 1, dots, a_n - 1$. Invers, dacă $x$ le divide pe toate, fiecare casă e vizitată. Condiția este deci necesară și suficientă:

#dece[
  $x$ vizitează toate casele $<=>$ $x$ este divizor comun al numerelor $a_1 - 1, dots, a_n - 1$.

  Prin urmare, cel mai mare $x$ este *cel mai mare divizor comun* al lor. Nu poate fi $0$, pentru că cel mult unul dintre numere e $0$ (casele sunt distincte, iar $n >= 2$).
]

cmmdc-ul mai multor numere se calculează câte unul pe rând:
$ "cmmdc"(v_1, v_2, v_3, dots) = "cmmdc"("cmmdc"("cmmdc"(v_1, v_2), v_3), dots) $
Ținem un rezultat parțial $g$ și, la fiecare casă citită, facem $g <- "cmmdc"(g, a - 1)$. Pornim cu $g = 0$, care se comportă ca un „element neutru”: $"cmmdc"(0, v) = v$. Tot de aceea casa $a = 1$ (diferența $0$) nu schimbă nimic.

Pentru două numere folosim algoritmul lui Euclid. El se bazează pe $"cmmdc"(a, b) = "cmmdc"(b, a mod b)$: orice divizor comun al lui $a$ și $b$ îl divide și pe $a - q dot b = a mod b$, și invers. Numerele scad foarte repede (al doilea se înjumătățește cel puțin la fiecare doi pași), deci sunt cel mult $approx 2 log_2(10^18) approx 120$ de pași.

== Codul, linie cu linie

#cod(g, "s100")

== Pe exemplul 1

#tabel(
  columns: 4,
  [*casa*], [*$a - 1$*], [*calcul*], [*$g$*],
  [—], [—], [început], [0],
  [5], [4], [$"cmmdc"(0, 4)$], [4],
  [9], [8], [$"cmmdc"(4, 8)$], [4],
  [17], [16], [$"cmmdc"(4, 16)$], [4],
  [29], [28], [$"cmmdc"(4, 28)$], [4],
  [101], [100], [$"cmmdc"(4, 100)$], [4],
)

Pe exemplul 3: $g = "cmmdc"(0, 0) = 0$, apoi $"cmmdc"(0, 4) = 4$, apoi $"cmmdc"(4, 5)$. Euclid: $(4, 5) -> (5, 4) -> (4, 1) -> (1, 0)$, deci $g = 1$.

== Cât costă

$n$ apeluri de cmmdc, fiecare de cel mult $approx 120$ de pași: $O(n log a_n)$. Pentru $n = 10^5$ asta înseamnă câteva milioane de operații, mult sub limită. Memoria e $O(1)$, pentru că nu păstrăm casele.

#capcana(t: "Capcană: tipul.")[
  Numerele ajung la $10^18$. Cu `int` (maxim $2 thin 147 thin 483 thin 647$) citirea strică valorile și răspunsul iese greșit chiar și la soluția corectă ca idee. `long long` merge până la $approx 9","2 dot 10^18$, deci încape.
]

= Ce ia fiecare sursă

Testele sunt împărțite pe subtaskuri aproximativ după puncte: #g.per_subtask.at("1") pentru subtaskul 1, #g.per_subtask.at("2") pentru subtaskul 2 și #g.per_subtask.at("3") pentru subtaskul 3.

#rezultate(g)

#sfat[
  În concurs, scrie întâi soluția de $65$ de puncte. Durează cinci minute și îți asigură majoritatea punctajului. Apoi caută o observație care elimină candidații inutili (aici, divizorii). De multe ori, dacă mergi un pas mai departe pe aceeași idee, ajungi la soluția completă (aici, cmmdc-ul).
]

= Sursele complete

#curat(g, "s65")
#curat(g, "s75")
#curat(g, "s100")
