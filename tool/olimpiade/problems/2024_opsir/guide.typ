#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

= Soluția de 20 de puncte: cerința 1

Doi vectori de frecvență, `fs` și `ft`. O literă apare în răspuns dacă apare în cel puțin un șir. Afișăm S dacă apare de mai multe ori în $S$, altfel T (la egalitate, T).

#cod(g, "s20")

= Soluția de 35 de puncte: $S$ sortat

Dacă $S$ e sortat, sortăm tot $T$ dintr-o dată și ștergem literele în plus. Asta merge $<=>$ $T$ are din fiecare literă cel puțin cât $S$.

#cod(g, "s35")

= Soluția de 60 de puncte: doar ștergeri

Doar cu ștergeri, $S$ trebuie să fie un *subșir* al lui $T$ (literele lui în aceeași ordine, nu neapărat alăturate). Se verifică lacom: parcurgem $T$ și potrivim fiecare literă a lui $S$ cu prima apariție potrivită.

#cod(g, "s60")

= Soluția de 100 de puncte: secvențe crescătoare maximale

== Două observații

#obs(t: "1. Ordinea operațiilor nu contează.")[
  Două ștergeri se pot face în orice ordine. Două sortări sunt pe bucăți disjuncte (din cauza colorării), deci la fel. O ștergere și o sortare se pot inversa (cu pozițiile recalculate). Așa că putem face *întâi toate ștergerile*, apoi sortările, pe bucăți disjuncte ale șirului rămas.
]

#obs(t: "2. Bucățile sortate urmează secvențele crescătoare ale lui S.")[
  Împărțim $S$ în secvențe crescătoare *maximale* (o secvență se termină unde litera următoare e mai mică). O bucată sortată e crescătoare, deci nu poate trece peste o „coborâre” a lui $S$: stă în interiorul unei secvențe. Putem considera direct că fiecare secvență a lui $S$ e o bucată sortată (sortarea unei bucăți deja crescătoare nu strică nimic).
]

Problema devine: putem tăia $T$ în bucăți consecutive, câte una pentru fiecare secvență a lui $S$, în ordine, astfel încât fiecare bucată să conțină cel puțin literele secvenței ei? (Restul literelor se șterg, iar ce rămâne se sortează.)

#idee(t: "Greedy.")[
  Pentru prima secvență a lui $S$ luăm *cel mai scurt* prefix al lui $T$ care are destule litere de fiecare fel. Un prefix mai lung nu ajută: ar lăsa mai puțin pentru următoarele. Apoi continuăm din locul unde ne-am oprit. Dacă $T$ se termină înainte, răspunsul e NU.
]

Pe exemplul 3, al doilea test: $S = "bacc"$ are secvențele `b`, `acc`. Pentru `b`, prefixul cel mai scurt al lui $T = "cbac"$ cu un `b` e `cb`. Rămâne `ac`, care n-are două `c` pentru `acc`, deci NU.

Am verificat această soluție comparând-o cu o căutare completă (toate ștergerile posibile, apoi toate împărțirile în bucăți sortate) pe 400 de perechi mici. A dat aceleași răspunsuri.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

$O(n + m)$ pe test: fiecare literă a lui $T$ e citită o singură dată, iar fiecare literă a lui $S$ o singură dată.

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s20")
#curat(g, "s35")
#curat(g, "s60")
#curat(g, "s100")
