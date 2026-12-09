#import "tpl.typ": *

= Testul: ce se cere și cum se punctează

== Organizarea

#tabel(columns: (auto, 1fr),
  [*Ce*], [*Detalii*],
  [Când], [Luni, 14 decembrie, în timpul cursului (16–18). Una sau două serii de studenți (16:00 și 17:00).],
  [Durată], [45–90 de minute (exemplele au 45 de minute).],
  [Tip], [*Closed book*: fără materiale, fără dispozitive, fără colaborare. Predai foaia cu subiectul împreună cu rezolvarea.],
  [Refacere], [Nu se poate reface și nu se poate da cu alte serii.],
  [Ce scrii], [*Pseudocod* cu semafoare (și, dacă cerința o permite, bariere). Nu se compilează nimic.],
  [Materia], [Sincronizarea cu semafoare. Profesorul a spus că *capitolele 4–7 din _The Little Book of Semaphores_* conțin probleme similare celor de la test; Problema 2 din Exemplul 2 e luată direct din carte (H#sub[2]O).],
)

== Cele două formate posibile

#grid(columns: (1fr, 1fr), gutter: 12pt,
  cutie("Formatul 1 (Exemplul 1)", albastru)[
    *O singură problemă de dificultate medie*, pentru tot punctajul. Nu se dau puncte din oficiu.

    Exemplul: N fire construiesc împreună un arbore binar din perechi `(id, părinte)`; la final un fir îl afișează. Se cere explicit lista problemelor de sincronizare *înainte* de cod.
  ],
  cutie("Formatul 2 (Exemplul 2)", mov)[
    *O problemă simplă + una medie*, ambele obligatorii. Fiecare primește un procent, iar *nota finală este produsul lor*.

    Exemplu: 75% × 90% = 67,5%. O problemă lăsată goală (0%) înseamnă *0 pe tot testul*, oricât de bine ai rezolvat-o pe cealaltă.
  ],
)

#capcana[La formatul 2, produsul pedepsește dezechilibrul: 100% × 50% = 50%, dar 80% × 80% = 64%. Nu sta 40 de minute pe problema grea până la perfecțiune: scrie întâi problema simplă complet (de obicei e un tipar de 3–5 rânduri), apoi pe cea medie.]

== Regulile de punctaj (din enunțurile exemplelor)

#tabel(columns: (1fr, auto),
  [*Ce faci*], [*Efect*],
  [Serializezi operații care *nu* ar genera condiții de cursă (de exemplu un singur mutex în jurul întregii lucrări)], [*0 puncte* pe problemă],
  [Folosești busy-waiting (`while (!gata);`, `while (count < N) {}`)], [*−25%* la fiecare utilizare],
  [Folosești o barieră sau blochezi toate firele până termină toate, când cerința nu o cere (Exemplul 1)], [*−25%*],
  [`wait(n)` / `acquire(n)` cu n ≠ 1, dacă cerința nu spune altfel], [nepermis (`signal(2)` e tolerat doar fiindcă e echivalent cu două `V`; scrie două `V`)],
  [Lipsesc comentariile din cod], [pierzi punctajul parțial pentru greșelile mici: corectorul nu poate înțelege ce ai vrut],
  [Impui restricții pe care enunțul nu le cere (Exemplul 2, P1)], [soluția nu „maximizează concurența”: depunctare],
)

#regula(t: "Ce înseamnă „maximizează concurența”.")[Două fire au voie să se aștepte unul pe altul *doar* dacă altfel ar apărea o condiție de cursă sau s-ar încălca o cerință a enunțului. Exemple de soluții care pierd puncte: un mutex global în jurul inserării într-un arbore (două inserări sub noduri diferite nu se încurcă), firele care termină devreme blocate la o barieră, afișarea făcută de un fir care îi ține pe toți ceilalți pe loc.]

== Cum arată o rezolvare completă

Soluțiile oficiale au trei părți. Scrie-le pe toate trei, în ordinea asta:

+ *Problemele de sincronizare* (obligatoriu, cerut explicit în Exemplul 1). O listă scurtă: ce poate merge prost dacă firele rulează fără sincronizare. Fiecare problemă e o *pereche (resursă, pericol)*:
  - „două fire adaugă simultan un fiu la același nod: unul îl suprascrie pe celălalt”;
  - „un fir adaugă un fiu unui nod care încă nu a fost creat”;
  - „firul care afișează trebuie să aștepte ca arborele să fie complet”.
+ *Descrierea soluției* (opțională, dar te salvează la punctajul parțial): pentru fiecare problemă de sincronizare, mecanismul care o rezolvă (semaforul, valoarea inițială, cine face `P`, cine face `V`).
+ *Pseudocodul*, cu *variabilele partajate declarate și inițializate* sus și *comentarii* pe fiecare linie de sincronizare.

#petest[Fiecare semafor din cod trebuie să corespundă unei probleme din listă. Dacă ai un semafor care nu rezolvă nicio problemă listată, fie lipsește o problemă din listă, fie semaforul e în plus (și probabil serializează ceva).]

== Rețeta în 6 pași (o aplici la orice problemă)

+ *Citește enunțul de două ori* și subliniază cuvintele de sincronizare: „maxim K”, „simultan”, „după ce”, „înainte ca”, „doar unul”, „toate”, „la final”, „în grupuri de”, „fără înfometare”.
+ *Identifică actorii*: ce tipuri de fire există, ce face fiecare, ce date partajează.
+ *Scrie lista problemelor de sincronizare.* Pentru fiecare: e excludere mutuală (mutex), limită de K (multiplex), ordine („după”: semnalizare), grupare (barieră, coadă), categorie care o exclude pe alta (lightswitch)?
+ *Alege tiparul* pentru fiecare (capitolul 2). Aproape orice soluție de test e o combinație de 2–4 tipare.
+ *Scrie codul* cu declarațiile sus. Pentru fiecare `P` întreabă-te: *cine face `V`-ul corespunzător și când?* Un `P` fără `V` sigur e un blocaj.
+ *Verifică pe un scenariu*: două fire care ajung exact în același timp; un fir foarte rapid care trece de două ori prin cod; ultimul fir care ajunge; ce se întâmplă dacă un fir întârzie oriunde între două instrucțiuni.

== Notația pe care o folosim

Pseudocodul de la curs seamănă cu C. În ghid scriem la fel ca în soluțiile oficiale:

```c
// Variabile partajate
sem mutex = 1, gata = 0;     // semafoare, cu valoarea inițială
sem creat[M] = {2, 0, ..., 0};  // vector de semafoare
int count = 0;              // variabilă partajată obișnuită
Bariera b(3);               // barieră pentru 3 fire (doar dacă e permisă)

process Fir[tid = 1 to N] {  // N fire, fiecare cu tid-ul lui
    P(mutex);                // așteaptă / decrementează
    count = count + 1;
    V(mutex);                // incrementează / trezește
    b.wait();                // așteaptă la barieră
}
```

#tabel(columns: (auto, 1fr),
  [*Echivalențe*], [*Înseamnă același lucru*],
  [`P(s)`], [`s.wait()`, `s.acquire()`, `sem_wait(&s)`, `down(s)`],
  [`V(s)`], [`s.signal()`, `s.release()`, `sem_post(&s)`, `up(s)`],
  [`Bariera b(N); b.wait()`], [`pthread_barrier_wait`, `CyclicBarrier.await()`],
)
