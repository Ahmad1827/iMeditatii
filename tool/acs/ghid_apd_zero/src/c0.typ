#import "tpl.typ": *

= Testul: ce se cere și cum se punctează

== Organizarea

#tabel(columns: (auto, 1fr),
  [*Ce*], [*Detalii*],
  [Când], [Luni, 14 decembrie, la ora de curs (16–18). Pot fi două serii, la 16:00 și la 17:00.],
  [Durată], [Între 45 și 90 de minute. Exemplele de pe Moodle au 45 de minute.],
  [Tip], [*Closed book*: fără notițe, fără telefon, fără colegi. Predai foaia cu subiectul împreună cu rezolvarea.],
  [Refacere], [Nu se reface și nu se poate da cu altă serie.],
  [Ce scrii], [*Pseudocod* cu semafoare: cod care seamănă cu C. Nu se compilează. Uneori ai voie și cu bariere, dacă scrie în enunț.],
  [Materia], [Sincronizarea cu semafoare. Profesorul a spus că problemele seamănă cu cele din *capitolele 4–7 din _The Little Book of Semaphores_*. Problema 2 din Exemplul 2 (H#sub[2]O) e chiar din carte.],
)

== Cele două formate posibile

#grid(columns: (1fr, 1fr), gutter: 12pt,
  cutie("Formatul 1 (ca Exemplul 1)", albastru)[
    *O singură problemă*, de dificultate medie, pentru toată nota. Nu ai puncte din oficiu.

    Exemplul de pe Moodle: N fire construiesc împreună un arbore. Enunțul cere să scrii lista problemelor de sincronizare *înainte* de cod.
  ],
  cutie("Formatul 2 (ca Exemplul 2)", mov)[
    *Două probleme*: una simplă și una medie. Le faci pe amândouă. Fiecare primește un procent, iar *nota finală e produsul lor*.

    Exemplu: 75% × 90% = 67,5%. Dacă lași una goală (0%), iei *0 pe tot testul*.
  ],
)

#capcana[Produsul pedepsește dezechilibrul: 100% × 50% = 50%, dar 80% × 80% = 64%. Scrie întâi problema simplă, complet (de obicei are 3–5 rânduri). Abia apoi treci la cea medie.]

== Regulile de punctaj

Regulile de mai jos sunt scrise în enunțurile exemplelor. Țin cont de ele toate soluțiile din ghid.

#tabel(columns: (1fr, auto),
  [*Ce faci*], [*Ce pățești*],
  [*Serializezi* operații care nu se încurcă. „Serializezi” înseamnă: le obligi să ruleze una după alta, deși ar putea rula în același timp. Exemplu: un singur mutex în jurul întregii lucrări.], [*0 puncte* pe problemă],
  [*Busy-waiting*: o buclă care se învârte până se schimbă o variabilă, de exemplu `while (!gata);` sau `while (count < N) {}`.], [*−25%* pentru fiecare buclă],
  [O *barieră* (sau oprești toate firele până termină toate) când enunțul nu o cere.], [*−25%*],
  [`wait(n)` / `acquire(n)` cu n ≠ 1: iei n jetoane deodată.], [nepermis. Scrie `P` de n ori, într-un `for`.],
  [Cod fără comentarii.], [pierzi punctajul parțial: corectorul nu înțelege ce ai vrut],
  [Pui restricții pe care enunțul nu le cere.], [nu „maximizezi concurența”: depunctare],
)

#regula(t: "„Maximizează concurența” înseamnă:")[Un fir are voie să aștepte după altul *doar* dacă altfel s-ar strica ceva (o variabilă, o regulă din enunț). Orice altă așteptare e în plus și se depunctează. Exemple care pierd puncte: un mutex pe tot arborele, deși două inserări în locuri diferite nu se încurcă; o barieră care ține pe loc firele care au terminat devreme.]

== Cum arată o rezolvare completă

Soluțiile oficiale au trei părți. Scrie-le pe toate, în ordinea asta:

+ *Problemele de sincronizare.* O listă scurtă cu ce poate merge prost dacă firele rulează fără nicio sincronizare. Fiecare punct spune *ce resursă* și *ce pericol*. De exemplu:
  - „două fire adaugă în același timp un fiu la același nod, iar unul îl șterge pe al celuilalt”;
  - „un fir adaugă un fiu unui nod care încă nu există”;
  - „firul care afișează trebuie să aștepte până e gata arborele”.
+ *Descrierea soluției* (opțională, dar te ajută la punctajul parțial). Pentru fiecare problemă: ce semafor o rezolvă, cu ce valoare pornește, cine face `P`, cine face `V`.
+ *Pseudocodul*. Sus declari variabilele partajate, cu valorile inițiale. Lângă fiecare `P` și `V` scrii un comentariu scurt, de exemplu `// S1`.

#petest[Fiecare semafor din cod trebuie să rezolve o problemă din listă. Dacă un semafor nu rezolvă nimic din listă, ori ai uitat o problemă, ori semaforul e în plus (și probabil serializează ceva).]

== Rețeta în 6 pași

+ *Citește enunțul de două ori.* Subliniază cuvintele care cer sincronizare: „cel mult K”, „simultan”, „după ce”, „înainte ca”, „doar unul”, „toate”, „la final”, „în grupuri de”, „fără înfometare”.
+ *Găsește actorii*: ce tipuri de fire sunt, ce face fiecare, ce date folosesc împreună.
+ *Scrie lista problemelor.* Pentru fiecare, întreabă-te ce fel de problemă e: un singur fir odată (mutex)? cel mult K (multiplex)? o ordine, „după ce” (semnalizare)? un grup care pleacă împreună (barieră, coadă)? un tip de fir care exclude alt tip (lightswitch)?
+ *Alege tiparul* pentru fiecare problemă (capitolul 2). Aproape orice soluție de test combină 2–4 tipare.
+ *Scrie codul*, cu declarațiile sus. La fiecare `P` întreabă-te: *cine face `V`-ul pereche și când?* Un `P` fără `V` e un blocaj sigur.
+ *Verifică pe câteva scenarii*: două fire ajung exact în același timp; un fir foarte rapid trece de două ori prin cod; ultimul fir care ajunge; un fir oprit între oricare două rânduri.

== Notația pe care o folosim

Pseudocodul de la curs seamănă cu C. Iată toate elementele, într-un singur exemplu:

```c
// Variabile partajate (le văd toate firele)
sem mutex = 1, gata = 0;            @@ Două semafoare, cu valorile de la început. `mutex` pornește de la 1, `gata` de la 0.
sem creat[M];                       @@ Un vector de M semafoare. Valorile lor le dăm mai jos.
int count = 0;                      @@ O variabilă partajată obișnuită. O protejăm noi cu `mutex`.
Bariera b(3);                       @@ O barieră pentru 3 fire. O folosești doar dacă enunțul permite bariere.

// Inițializare: rulează o singură dată, înainte să pornească firele
creat[0] = 2;                       @@ Valoarea de pornire a unui semafor se poate da *doar aici*, înainte de fire. După ce pornesc firele, semaforul se schimbă doar prin `P` și `V`.
for (i = 1; i < M; i++) creat[i] = 0; @@^ Așa scriem în ghid ce în ghidul vechi apărea ca `{2, 0, ..., 0}`: fără „…”, cu un `for`.

process Fir[tid = 1 to N] {         @@ Pornesc N fire care rulează același cod în același timp. Fiecare are numărul lui, `tid`, de la 1 la N.
    int x = 0;                      @@ Variabilă locală: fiecare fir are propriul `x`. Nu are nevoie de sincronizare.
    P(mutex);                       @@ Intră în secțiunea critică (vezi „Cele patru cuvinte”).
    count = count + 1;              @@ Modifică variabila partajată. Doar un fir odată ajunge aici.
    V(mutex);                       @@ Iese din secțiunea critică.
    for (k = 1; k <= 3; k++) V(gata);  @@ Trei `V` la rând, scrise cu un `for`. E permis. Interzis e doar `V(gata, 3)` sau `signal(3)` ca o singură operație.
    b.wait();                       @@ Așteaptă la barieră până ajung 3 fire. Apoi trec toate 3.
}
```

#corectat[Ghidul vechi scria vectorii de semafoare ca `sem creat[M] = {2, 0, ..., 0};` și prescurta lightswitch-ul cu `lock(sw, s)` / `unlock(sw, s)`. Aici nu mai există prescurtări: vectorii se inițializează cu un `for`, iar fiecare lightswitch e scris întreg, rând cu rând.]
