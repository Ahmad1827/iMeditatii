#import "../../tpl.typ": *
#let g = json("gen.json")
#show: ghid.with(g)

// o matrice mică de 0 și 1, cu celulele de 1 colorate
#let grila(randuri, culori: (:)) = {
  let n = randuri.first().len()
  box(table(
    columns: n * (1.15em,),
    inset: 2.5pt,
    align: center,
    stroke: 0.4pt + gri.lighten(50%),
    ..randuri.enumerate().map(((i, r)) => r.clusters().enumerate().map(((j, ch)) => {
      let k = str(i) + "," + str(j)
      table.cell(fill: if ch == "#" { culori.at(k, default: albastru.lighten(55%)) } else { white })[#text(7.5pt)[#if ch == "#" [1] else [0]]]
    })).flatten(),
  ))
}

#outline(title: [Cuprins], depth: 2, indent: 1em)

= Enunțul

#enunt(g)

== Subtaskurile

#subtaskuri(g)

Primul subtask valorează 65 de puncte și se rezolvă cu un singur `if`. Celelalte cer, pe rând, numărarea secvențelor, umplerea (fill) unei matrice, fill fără matrice și, la sfârșit, lipirea copiilor.

= Din poziție în linie și coloană

Șirul e scris în matrice pe linii. Poziția $p$ (numerotată de la 1) e pe linia $l$ și coloana $c$:
$ l = (p - 1) / N + 1, quad c = (p - 1) mod N + 1 $
(împărțire întreagă). Invers, $p = (l - 1) dot N + c$. În exemplul 2 ($N = 4$), poziția 7 e pe linia $6 / 4 + 1 = 2$ și coloana $6 mod 4 + 1 = 3$.

Vecinii unei celule, scriși direct ca poziții:

#tabel(
  columns: 3,
  [*vecin*], [*poziția*], [*există dacă*],
  [stânga], [$p - 1$], [$c > 1$],
  [dreapta], [$p + 1$], [$c < N$],
  [sus], [$p - N$], [$l > 1$, adică $p > N$],
  [jos], [$p + N$], [$l < M$, adică $p + N <= M N$],
)

#capcana(t: "Capcană: capătul liniei.")[
  $p$ și $p + 1$ sunt consecutive în șir, dar dacă $p$ e la capătul unei linii ($c = N$), $p + 1$ e la începutul liniei următoare, deci *nu* sunt vecine în matrice. În exemplul 2, pozițiile 8 și 9 nu se ating.
]

= Soluția de 65 de puncte: doi de 1 pe o linie

Cu $M = 1$ și $Q = 2$, cei doi de 1 formează un grup dacă sunt alăturați, altfel două grupuri.

#cod(g, "s65")

= Soluția de 72 de puncte: o singură linie

== Ideea

Pe o singură linie, un grup este o secvență de poziții consecutive. Numărăm de câte ori o poziție *nu* continuă secvența precedentă:
$ "grupuri" = Q - \#{i : P_(i+1) = P_i + 1} $

Ce se întâmplă cu $K$ copii? Matricea are $K$ linii identice. Fiecare $1$ are sub el tot un $1$, deci fiecare secvență se lipește de copiile ei într-un dreptunghi și numărul de grupuri nu se schimbă. Așa se rezolvă subtaskurile 2, 3 și 5. La 5, $N$ poate fi $10^9$, dar noi lucrăm doar cu cele $Q$ poziții.

== Codul, linie cu linie

#cod(g, "s72")

= Soluția de 83 de puncte: construim matricea

== Ideea

Când matricea finală e mică ($M K <= 1000$, $N <= 1000$, deci cel mult $10^6$ celule), o construim efectiv. Pentru fiecare poziție $P_i$ și fiecare copie $j$, punem $1$ pe linia $l + j M$. Apoi aplicăm *algoritmul de umplere*: parcurgem matricea și, la fiecare $1$ nevizitat, numărăm un grup nou și vizităm cu o coadă tot ce se poate atinge din el.

#sfat(t: "Bordura.")[
  Matricea e declarată cu o linie și o coloană în plus de fiecare parte, iar acestea rămân $0$. Așa vecinul unei celule de pe margine există mereu în memorie, e $0$, iar codul nu mai verifică marginile.
]

== Codul, linie cu linie

#cod(g, "s83")

== Cât costă

$O(M K N)$, adică $10^6$ pentru subtaskurile 4 și 6.

#limita[
  La subtaskul 7, $M$ și $N$ pot fi $10^9$. Matricea ar avea $10^18$ celule, deci nu poate fi construită.
]

= Soluția de 88 de puncte: fill fără matrice

== Ideea

Umplerea nu are nevoie de matrice. Are nevoie doar să afle dacă o celulă vecină e $1$. Pozițiile de $1$ sunt date crescător, deci răspundem cu o *căutare binară* în $P$: $O(log Q)$ pe întrebare. Vecinii îi calculăm cu tabelul de mai sus. Vizitarea o ținem minte pe indici: `grup[i]` = numărul grupului lui $P_i$.

Pentru $K > 1$, dacă numărul total de $1$-uri $Q dot K$ e cel mult $10^6$, scriem pozițiile copiilor: copia $j$ are $1$-urile pe $P_i + j M N$. Apoi aplicăm același fill pe o matrice cu $M K$ linii. Așa trec și testele subtaskului 6 (unde $Q K <= M K N <= 10^6$).

== Codul, linie cu linie

#cod(g, "s88")

== Cât costă

$O(Q log Q)$ pentru $K = 1$: fiecare $1$ intră o dată în coadă și își caută 4 vecini.

#limita[
  La subtaskurile 8 și 9, $K$ ajunge la $10^9$. Nu putem scrie $10^9$ copii.
]

= Formula din descrierea oficială și de ce nu e mereu corectă

Descrierea oficială propune: fie $A$ numărul de grupuri dintr-o copie și $B$ numărul de grupuri din două copii lipite. La lipire, unele grupuri ale copiei de sus se unesc cu grupuri ale copiei de jos, deci se „pierd” $2A - B$ grupuri. Formula presupune că la fiecare din cele $K - 1$ lipituri se pierde la fel de mult:
$ "răspuns" = A dot K - (2A - B)(K - 1) $

#cod(g, "sform")

Pe exemplul 3, $A = 3$ și $B = 5$ (coloana 4 leagă copiile), deci formula dă $3 dot 3 - 1 dot 2 = 7$, răspunsul corect. Există însă matrice pe care formula greșește. Iată una cu $M = 3$, $N = 6$:

#align(center, grila(("##.###", "###..#", "#.##.#"), culori: ("0,3": portocaliu.lighten(45%), "0,4": portocaliu.lighten(45%), "0,5": portocaliu.lighten(45%), "1,5": portocaliu.lighten(45%), "2,5": portocaliu.lighten(45%))))

Într-o copie sunt $A = 2$ grupuri: albastru (stânga) și portocaliu (dreapta). La lipirea a două copii:

- coloana 1: albastrul de pe ultima linie atinge albastrul de pe prima linie a copiei de dedesubt;
- coloana 4: albastrul de jos atinge portocaliul de sus;
- coloana 6: portocaliul de jos atinge portocaliul de sus;
- coloana 3: albastru jos, dar $0$ sus, deci nicio legătură.

Cu două copii, toate cele 4 grupuri devin unul singur: $B = 1$, deci formula spune că la fiecare lipitură se pierd $2 dot 2 - 1 = 3$ grupuri. Pentru $K = 3$: $2 dot 3 - 3 dot 2 = 0$ grupuri. E imposibil, pentru că matricea are $1$-uri. Răspunsul corect e $1$.

#obs(t: "Ce a mers prost.")[
  La prima lipitură, cele două grupuri ale copiei de sus erau *separate*. Muchiile dintre copii au unit atunci 4 grupuri în 1: s-au pierdut 3. La a doua lipitură, grupurile copiei din mijloc erau *deja* unite prin copia de deasupra. Aceleași muchii mai pot pierde atunci doar 2 grupuri (cele 2 ale copiei noi intră în grupul existent). Câte grupuri se pierd la o lipitură depinde de cum sunt deja legate grupurile din ultima copie, iar asta se poate schimba de la o copie la alta.
]

Pe testele de verificare, această sursă pierde exact cele două teste construite pe matricea de mai sus. Pe teste aleatoare, formula greșește foarte rar: pe 3000 de matrice mici, o singură dată.

= Soluția de 100 de puncte: copiile una câte una, până se repetă

== Ideea

Corectăm formula de mai sus. Pentru copia nouă nu contează toate celulele de deasupra, ci doar:

+ *muchiile lipiturii*: perechile (grupul unui $1$ de pe ultima linie, grupul $1$-ului din aceeași coloană de pe prima linie). Sunt aceleași la fiecare lipitură;
+ *clasele ultimei copii*: care grupuri ale ultimei copii sunt deja unite prin copiile de deasupra.

Când adăugăm o copie, avem $A$ grupuri noi. Unim, cu *union-find*, clasa grupului de jos cu grupul nou de sus, pentru fiecare muchie. Fiecare unire reușită scade cu 1 numărul total de grupuri. Apoi aflăm clasele copiei noi: două grupuri noi sunt în aceeași clasă dacă union-find le-a pus împreună.

#dece(t: "De ce ne putem opri devreme.")[
  Clasele copiei noi depind doar de clasele copiei de deasupra (și de muchii, care nu se schimbă). Deci, dacă după o copie clasele ies la fel ca înainte, ele vor rămâne așa pentru totdeauna, iar fiecare copie următoare va pierde la fel de multe grupuri. Atunci înmulțim, în loc să mai simulăm.

  Clasele nu pot decât să se unească de la o copie la alta: ultimele $k$ copii dintr-un teanc de $k + 1$ arată exact ca un teanc de $k$ copii, deci legăturile vechi rămân. De fiecare dată când clasele se schimbă, numărul lor scade. Simularea se oprește deci după cel mult $A$ copii. În practică se oprește după două sau trei.
]

Formula oficială corespunde cazului în care ne-am opri mereu după prima lipitură. Pe matricea de mai sus, clasele copiei a doua sunt diferite de ale primei (grupurile s-au unit), așa că simularea mai face un pas. La a doua lipitură, copia nouă aduce 2 grupuri și se fac 2 uniri reușite, deci $"total"(3) = 1 + 2 - 2 = 1$. Clasele copiei a treia sunt la fel ca ale celei de-a doua, iar de aici încolo fiecare copie aduce 2 grupuri și pierde 2. Răspunsul este 1 pentru orice $K >= 2$.

== Codul, linie cu linie

#cod(g, "s100")

== Cât costă

Fill-ul: $O(Q log Q)$. Fiecare copie simulată: $O(A + "muchii")$, iar copiile simulate sunt puține. În total, mult sub limită.

= Ce ia fiecare sursă

#rezultate(g)

#sfat[
  Când găsești o formulă „din două cazuri” ($K = 1$ și $K = 2$) și o extinzi la orice $K$, verific-o cu o simulare directă pe $K = 3, 4, 5$, pe multe matrice mici generate aleator. Așa am găsit și matricea de mai sus.
]

= Sursele complete

#curat(g, "s65")
#curat(g, "s72")
#curat(g, "s83")
#curat(g, "s88")
#curat(g, "sform")
#curat(g, "s100")
