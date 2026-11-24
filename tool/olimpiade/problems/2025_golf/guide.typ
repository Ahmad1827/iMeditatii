#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Primele 34 de puncte se iau fără să afli măcar ce e o insulă. Restul cer un fill, apoi o idee de sume parțiale.

= Soluția de 27 de puncte: numărăm pământul

Fiecare linie a matricei e scrisă fără spații, deci o citim ca un `string`. Numărăm caracterele `1`.

#cod(g, "s27")

= Soluția de 34 de puncte: o singură insulă

Dacă există o singură insulă, ea e și cea mai mare, iar răspunsul este 1. Nu e un truc nepermis: tabelul de punctaj garantează asta pentru subtaskul 2.

#cod(g, "s34")

= Soluția de 49 de puncte: fill

== Ideea

Parcurgem matricea. La fiecare `1` nevizitat începe o insulă nouă, pe care o descoperim cu o coadă (algoritmul lui Lee / fill). Punem celula în coadă și o marcăm. Cât timp coada nu e goală, scoatem o celulă și adăugăm vecinii ei de pământ nemarcați. Numărăm celulele insulei și, din mers, ținem minte linia și coloana minimă și maximă (le vom folosi la cerința 3).

#capcana(t: "Capcană: fill recursiv.")[
  O insulă poate avea un milion de celule, de exemplu un șarpe care trece prin toată matricea. Un fill recursiv ar face un milion de apeluri unul într-altul și ar umple stiva. Coada nu are această problemă.
]

Pentru cerința 2 ținem cea mai mare mărime și de câte ori apare.

== Codul, linie cu linie

#cod(g, "s49")

= Soluția de 63 de puncte: fiecare întrebare, toate insulele

O insulă e la stânga coloanei $p$ $<=>$ *coloana ei maximă* e $< p$. E la dreapta $<=>$ *coloana ei minimă* e $> p$. Pentru fiecare întrebare trecem prin toate insulele și adunăm mărimile.

Pe exemplul 3, întrebarea `C 7`: insula A are coloanele 1–4, B are 5–6, C are 1–3, deci toate trei au coloana maximă $< 7$ și dau $a = 6 + 2 + 5 = 13$. E are coloanele 10–11, deci $b = 3$. D (coloanele 6–8) nu e nici la stânga, nici la dreapta. Răspunsul este $13 dot 3 = 39$.

#cod(g, "s63")

#limita[
  Pot fi până la $5 dot 10^5$ insule (de exemplu o tablă de șah de 1 și 0). Cu $2000$ de întrebări, asta înseamnă $10^9$ verificări.
]

= Soluția de 72 de puncte: insulele grupate după margine

Nu ne interesează insulele una câte una, ci doar *suma* mărimilor celor care se termină înainte de $p$. Le grupăm: `st[c]` = suma mărimilor insulelor cu coloana maximă $c$, iar `dr[c]` = suma mărimilor celor cu coloana minimă $c$. Atunci
$ a = sum_(c = 1)^(p - 1) "st"[c], quad b = sum_(c = p + 1)^(m) "dr"[c] $
O întrebare costă acum $O(m)$ (sau $O(n)$), indiferent câte insule sunt.

#cod(g, "s72")

#limita[
  $600 thin 000$ de întrebări de câte 1000 de pași fac $6 dot 10^8$ adunări.
]

= Soluția de 100 de puncte: sume parțiale

Sumele de mai sus sunt sume pe un prefix și pe un sufix. Le precalculăm: `st[c]` devine suma pe $1..c$, iar `dr[c]` suma pe $c..m$. O întrebare devine două citiri și o înmulțire:
$ a = "st"[p - 1], quad b = "dr"[p + 1] $
Pentru linii facem exact la fel, cu linia minimă și maximă a fiecărei insule.

#cod(g, "s100")

== Cât costă

$O(n m)$ pentru fill și $O(n + m + Q)$ pentru restul.

#capcana(t: "Capcană: produsul.")[
  $a$ și $b$ pot fi fiecare în jur de $5 dot 10^5$, deci produsul ajunge la $2","5 dot 10^11$. Trebuie `long long`.
]

= Ce ia fiecare sursă

#rezultate(g)

= Sursele complete

#curat(g, "s27")
#curat(g, "s34")
#curat(g, "s49")
#curat(g, "s63")
#curat(g, "s72")
#curat(g, "s100")
