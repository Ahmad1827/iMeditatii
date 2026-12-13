#import "tpl.typ": *

= Semaforul

== Definiția

Semaforul, `P`, `V` și mutex-ul sunt explicate în „Cele patru cuvinte”, la începutul ghidului. Aici sunt doar regulile care decurg din definiție și pe care le vei folosi mereu.

#regula(t: "Ce nu poți face cu un semafor.")[
- Nu poți citi valoarea: nu există `if (s == 0)` și nici „câte fire așteaptă”. Dacă ai nevoie de un număr, ține un *contor separat* (o variabilă `int`), protejat de un mutex.
- Nu poți alege *care* fir se trezește la `V`. Poate fi oricare dintre cele care dorm în `P`.
- Nu știi cine rulează primul după `V`: firul care a făcut `V` sau cel trezit. Firul care tocmai a făcut `V(s)` poate chiar să reușească imediat un nou `P(s)`, înaintea celor care așteptau.
]

== Ce înseamnă valoarea

#regula(t: "Regula numărătorii.")[În orice moment:
#align(center)[valoarea = valoarea inițială + câte `V` s-au făcut − câte `P` au trecut]
și valoarea nu scade niciodată sub 0. De aici: *valoarea inițială = câte `P` pot trece înainte de primul `V`*.]

#tabel(columns: (auto, 1fr, 1fr),
  [*Pornește cu*], [*Rol*], [*Exemplu*],
  [`1`], [*mutex*: un singur fir în secțiunea critică], [`sem mutex = 1;` în jurul lui `count++`],
  [`K`], [*multiplex*: cel mult K fire odată. Valoarea = câte locuri sunt libere.], [`sem locuri = 3;` (Exemplul 2, P1)],
  [`0`], [*semnalizare*: „aștept să se întâmple X”. Valoarea = câte evenimente s-au produs și n-au fost încă „consumate”.], [`sem gata = 0;`: firul care afișează face `P(gata)`],
  [`2`], [două evenimente „gratuite” de la început], [`creat[0] = 2` în Exemplul 1: rădăcina există deja și poate primi 2 fii],
)

== Semafor față de mutex

#tabel(columns: (auto, 1fr, 1fr),
  [], [*Mutex*], [*Semafor oarecare*],
  [Valori], [1 (liber) sau 0 (ocupat)], [orice întreg ≥ 0],
  [Cine face `V`], [de obicei firul care a făcut `P`], [*oricine*: un fir face `P`, altul face `V`],
  [La ce folosește], [un singur fir odată], [un singur fir, cel mult K, ordine („după ce”), numărare],
)

Faptul că `V` îl poate face *alt* fir e esențial. Toate tiparele de semnalizare se bazează pe asta. În H#sub[2]O (Exemplul 2), mutex-ul e luat de un atom și eliberat de oxigenul din aceeași moleculă. E legal, pentru că la curs mutex-ul e doar un semafor pornit de la 1.

== Cele trei moduri de a greși

#defn(t: "Condiție de cursă (race condition).")[Rezultatul depinde de ordinea în care rulează firele. Exemplul clasic: `count = count + 1` făcut de două fire. Amândouă citesc 5, amândouă scriu 6, deci o adunare s-a pierdut. Regula: *orice „citesc, modific, scriu” pe o variabilă partajată trebuie pus sub mutex.*]

#defn(t: "Blocaj (deadlock).")[Un grup de fire dorm, și fiecare așteaptă ceva ce doar alt fir din grup poate face. Nu se mai trezește nimeni, niciodată. Exemplu: firul A ține lacătul 1 și îl așteaptă pe 2, iar firul B ține lacătul 2 și îl așteaptă pe 1. Cel mai simplu mod de a-l evita: *iei lacătele mereu în aceeași ordine* (de exemplu după număr).]

#defn(t: "Înfometare (starvation).")[Un fir așteaptă la nesfârșit, deși celelalte merg. Exemplu: un scriitor care nu apucă să scrie niciodată, pentru că vin mereu cititori noi. Se rezolvă cu un *turnichet* (secțiunea 2.7): oprește noii veniți cât timp așteaptă cineva.]

== Busy-waiting: de ce e interzis

```c
while (gata == 0) { }       @@ GREȘIT. Firul verifică `gata` în buclă, de milioane de ori pe secundă. Nu doarme, ci ține procesorul ocupat degeaba. În plus, citește `gata` fără mutex.
while (count < N) { }       @@ GREȘIT, din același motiv. La test, fiecare astfel de buclă costă 25%.
```

Orice „așteaptă până când …” se scrie cu `P` pe un semafor. Cine face să se întâmple lucrul așteptat face `V` pe același semafor.

== Bariera

#defn(t: "Barieră.")[O *barieră* pentru N fire are o singură operație, `b.wait()`. Primul fir care o apelează doarme, și la fel următoarele, până când au apelat-o toate N. Atunci trec toate. Bariera de la curs se poate folosi din nou (de exemplu, într-o buclă).]

Bariera e permisă doar dacă scrie în enunț („se vor folosi bariere și/sau semafoare”, ca în Exemplul 2). Altfel o construiești din semafoare (secțiunile 2.5 și 2.6).

Chiar și când e permisă, *nu* o folosi ca să aștepți „să termine toate firele” dacă doar *unul* trebuie să aștepte. Pentru asta e tiparul „ultimul anunță” (2.10). Exemplul 1 depunctează explicit bariera.

== Ce garantează și ce nu un semafor

- `P` și `V` sunt *atomice*: două `V` simultane cresc valoarea cu 2.
- Un fir trezit *nu* rulează neapărat imediat. Poate trece ceva timp până continuă.
- Nu există „așteaptă până devine 0”. Dacă ai nevoie de asta, întoarce sensul: numără *locurile libere*, nu pe cele ocupate.
- Nu poți face `P` pe două semafoare deodată, atomic. Dacă îți trebuie două resurse, le iei una după alta, *mereu în aceeași ordine*.
