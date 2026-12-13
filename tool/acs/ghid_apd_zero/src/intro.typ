#import "tpl.typ": *

#set heading(numbering: none)
= Cele patru cuvinte: semafor, P, V, mutex

Tot ghidul se sprijină pe patru cuvinte. Le explic aici o singură dată. Mai departe le folosesc fără să le mai explic, așa că întoarce-te aici dacă uiți ceva.

== Firul de execuție

Un *fir* (în engleză _thread_) este o bucată de program care rulează *în același timp* cu altele. Toate firele văd aceleași variabile *partajate* (comune). Fiecare fir are și variabile *locale*, pe care nu le vede nimeni altcineva.

Nu știi niciodată în ce ordine rulează firele. Sistemul poate opri un fir *oriunde*, chiar între două instrucțiuni, și poate lăsa să ruleze altul. Toată sincronizarea există din cauza asta.

== Semaforul

#defn(t: "Semafor.")[Un *semafor* este o variabilă partajată care ține un număr întreg, mereu ≥ 0. Îi dai o valoare la început. După aceea, semaforul se poate folosi *doar* prin două operații, `P` și `V`. Nu poți citi valoarea și nu poți scrie `if (s == 0)`.]

Gândește-te la semafor ca la un *bol cu jetoane*. Valoarea este numărul de jetoane din bol.

== Operația P („iau un jeton”)

#defn(t: "P(s).")[Dacă în bol e cel puțin un jeton (`s > 0`), firul ia unul (`s` scade cu 1) și merge mai departe. Dacă bolul e gol (`s == 0`), firul *se oprește și doarme* până pune cineva un jeton. Apoi îl ia și merge mai departe.]

Un fir care doarme în `P` nu consumă procesorul. Stă pur și simplu, până e trezit.

== Operația V („pun un jeton”)

#defn(t: "V(s).")[Firul pune un jeton în bol (`s` crește cu 1). Dacă dormeau fire în `P(s)`, *unul* dintre ele se trezește și ia jetonul. `V` nu se oprește niciodată: firul care face `V` merge mereu mai departe.]

Trei lucruri importante despre `P` și `V`:
- Sunt *atomice*: nu pot fi întrerupte la jumătate. Două `V` făcute în același timp cresc valoarea cu 2, nu cu 1.
- `V` poate fi făcut de *oricine*, nu doar de firul care a făcut `P`. Pe asta se bazează aproape toate soluțiile.
- Nu știi *care* fir se trezește la `V`. Nu e neapărat cel care așteaptă de cel mai mult timp.

Numele vin din olandeză (Dijkstra, 1965): _proberen_ („a încerca”) și _verhogen_ („a crește”). În alte cărți sau limbaje găsești aceleași operații sub alte nume:

#tabel(columns: (auto, 1fr),
  [*La curs*], [*Același lucru, sub alt nume*],
  [`P(s)`], [`s.wait()`, `s.acquire()`, `sem_wait(&s)`, `down(s)`],
  [`V(s)`], [`s.signal()`, `s.release()`, `sem_post(&s)`, `up(s)`],
)

== Mutexul

#defn(t: "Mutex.")[Un *mutex* („excludere mutuală”) este un semafor care pornește cu valoarea *1*. Are un singur jeton. Îl folosești ca să lași *un singur fir odată* într-o bucată de cod:
```c
sem mutex = 1;
P(mutex);        // iau singurul jeton: ceilalți care vin acum dorm
count = count + 1;
V(mutex);        // pun jetonul înapoi: poate intra următorul
```]

Bucata dintre `P(mutex)` și `V(mutex)` se numește *secțiune critică*. Cât timp un fir e acolo, toți ceilalți care ajung la `P(mutex)` dorm.

*De ce e nevoie de mutex?* Rândul `count = count + 1` pare o singură operație, dar sunt trei: citește `count`, adună 1, scrie înapoi. Dacă două fire citesc amândouă 5 înainte să scrie vreunul, amândouă scriu 6. O adunare s-a pierdut. Asta se numește *condiție de cursă* (capitolul 1). Cu mutex-ul, al doilea fir citește abia după ce primul a scris.

#idee[În pseudocodul de la curs, „mutex” înseamnă *un semafor pornit de la 1*. Spre deosebire de lacătele din unele biblioteci, îl poate elibera (`V`) și alt fir decât cel care l-a luat (`P`). Câteva soluții (H#sub[2]O, râul, echipele) se bazează exact pe asta.]

== Ce valoare inițială aleg?

Valoarea de la început spune *câte `P`-uri pot trece înainte de primul `V`*. Asta e tot. Trei cazuri apar peste tot:

#tabel(columns: (auto, 1fr, 1fr),
  [*Pornește cu*], [*Înseamnă*], [*Exemplu*],
  [`1`], [mutex: un singur fir odată], [`sem mutex = 1;`],
  [`K`], [cel mult K fire odată (K locuri libere)], [`sem locuri = 3;`],
  [`0`], [„așteaptă până se întâmplă ceva”: primul `P` doarme până face cineva `V`], [`sem gata = 0;`],
)
