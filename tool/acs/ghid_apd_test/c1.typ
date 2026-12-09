#import "tpl.typ": *

= Semaforul

== Definiția

#defn[Un *semafor* este o variabilă partajată cu o valoare întreagă, la care ai acces *doar* prin două operații atomice (Dijkstra, 1965):
- `P(s)` (_proberen_, „încearcă”): dacă `s > 0`, scade `s` cu 1 și continuă; altfel firul *se blochează* până când `s > 0`, apoi scade și continuă;
- `V(s)` (_verhogen_, „crește”): crește `s` cu 1; dacă erau fire blocate în `P(s)`, unul dintre ele se trezește.]

Valoarea inițială se alege la declarare și *nu se mai poate citi niciodată*. Nu există `if (s == 0)`, nu există „câte fire așteaptă”. Dacă ai nevoie de un număr, ții un contor separat, protejat de un mutex.

#capcana[Nu știi *care* fir se trezește la `V` și nici dacă firul care a făcut `V` continuă înaintea celui trezit. Nu te baza pe ordinea FIFO. Nici pe faptul că un fir care tocmai a făcut `V(s)` nu va reuși imediat un `P(s)` înaintea celor care așteptau.]

== Ce înseamnă valoarea

O regulă care te ajută să alegi valoarea inițială:

#regula(t: "Invariantul semaforului.")[În orice moment: `valoare = valoare inițială + (nr. de V-uri terminate) − (nr. de P-uri terminate) ≥ 0`.

Deci *valoarea inițială = câte `P`-uri pot trece înainte de primul `V`*.]

#tabel(columns: (auto, 1fr, 1fr),
  [*Inițial*], [*Rol*], [*Exemplu*],
  [`1`], [*mutex*: un singur fir în secțiunea critică], [`sem mutex = 1;` în jurul lui `count++`],
  [`K`], [*multiplex*: cel mult K fire simultan; numără resursele libere], [`sem locuri = 3;` (Exemplul 2, P1)],
  [`0`], [*semnalizare*: „așteaptă până se întâmplă X”; numără evenimentele produse], [`sem gata = 0;` firul de afișare face `P(gata)`],
  [`2`], [două evenimente „gratuite” la început], [`creat[0] = 2` în Exemplul 1: rădăcina există deja și poate primi 2 fii],
)

== Semafor față de mutex

#tabel(columns: (auto, 1fr, 1fr),
  [], [*Mutex (lock)*], [*Semafor*],
  [Valori], [liber / ocupat], [orice întreg ≥ 0],
  [Cine eliberează], [doar firul care l-a luat], [*oricine*: un fir face `P`, altul face `V`],
  [Folosit pentru], [excludere mutuală], [excludere mutuală, limite, ordine, numărare],
)

Faptul că `V` poate fi făcut de *alt* fir decât cel care a făcut `P` e esențial. Toate tiparele de semnalizare se bazează pe asta, iar în H#sub[2]O (Exemplul 2) mutex-ul e luat de un hidrogen și eliberat de oxigenul din aceeași moleculă. În pseudocod, „mutex” înseamnă de obicei *un semafor inițializat cu 1*, deci are voie să fie eliberat de alt fir.

== Cele trei moduri de a greși

#defn(t: "Condiție de cursă (race condition).")[Rezultatul depinde de ordinea în care rulează firele. Clasic: `count = count + 1` executat de două fire. Ambele citesc 5, ambele scriu 6, iar o incrementare se pierde. *Orice citire-modificare-scriere pe o variabilă partajată e o secțiune critică.*]

#defn(t: "Blocaj (deadlock).")[Un grup de fire așteaptă fiecare un eveniment pe care doar alt fir din grup îl poate produce. Condițiile Coffman: excludere mutuală, _hold and wait_ (ții o resursă și aștepți alta), fără preempțiune, așteptare circulară. Ca să eviți blocajul, rupi una dintre ele, de obicei așteptarea circulară: *iei resursele mereu în aceeași ordine*.]

#defn(t: "Înfometare (starvation).")[Un fir poate aștepta la nesfârșit, deși sistemul merge: de exemplu un scriitor, cât timp vin mereu cititori noi. Se rezolvă cu un *turnichet* (secțiunea 2.7), care oprește noii veniți cât timp așteaptă cineva.]

== Busy-waiting: de ce e interzis

```c
while (gata == 0) { }       // GREȘIT: firul arde procesorul verificând în buclă
while (count < N) { }       // GREȘIT: la fel, și citește count fără mutex
```

Firul nu se blochează, ci consumă procesorul de pomană. În plus, citește o variabilă partajată fără sincronizare. La test fiecare astfel de buclă costă 25%. *Orice „așteaptă până când” se scrie cu `P` pe un semafor pe care altcineva îl va incrementa cu `V`.*

== Bariera

#defn[O *barieră* pentru N fire: `b.wait()` blochează firul până când toate cele N fire au apelat `b.wait()`. Apoi trec toate. Bariera din curs e reutilizabilă (se poate folosi în buclă).]

Bariera e permisă doar când cerința o spune („se vor folosi bariere și/sau semafoare”, Exemplul 2). Altfel o construiești din semafoare (secțiunile 2.5–2.6). Și atunci când e permisă, *nu* o folosi ca să aștepți „să termine toți” dacă doar unul trebuie să aștepte. Pentru asta e tiparul „ultimul anunță” (2.10). Exemplul 1 depunctează explicit bariera.

== Ce garantează și ce nu un semafor

- `P` și `V` sunt *atomice*: două `V`-uri simultane cresc valoarea cu 2, nu cu 1.
- Un fir trezit *nu* rulează imediat; poate să treacă timp până continuă.
- Nu există „așteaptă până devine 0”. Dacă ai nevoie de asta, inversează sensul semaforului (numără „locurile libere” în loc de „cele ocupate”).
- Nu poți face `P` pe două semafoare atomic. Dacă iei două resurse, le iei una câte una, *în ordine fixă*.
