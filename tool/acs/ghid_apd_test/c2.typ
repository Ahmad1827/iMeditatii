#import "tpl.typ": *

= Tiparele de bază (cartea, cap. 3)

Toate soluțiile de la test se compun din tiparele de mai jos. Învață-le până le scrii fără să te gândești. Pentru fiecare: problema, codul, de ce merge și varianta greșită tipică.

== Semnalizarea („a înainte de b”)

*Problema.* Instrucțiunea `a1` din firul A trebuie să se execute înaintea instrucțiunii `b1` din firul B.

```c
sem a1Gata = 0;           // 0: evenimentul încă nu s-a produs

process A {                process B {
    a1;                        P(a1Gata);   // așteaptă a1
    V(a1Gata);                 b1;
}                          }
```

*De ce merge.* Dacă B ajunge primul, `P` îl blochează (valoarea e 0). Dacă A ajunge primul, `V` crește valoarea la 1, iar B trece direct. Semaforul „ține minte” semnalul, deci nu se pierde, oricare fir ar ajunge primul.

#idee[Semnalizarea e tiparul pentru orice „după ce”: un fir așteaptă un eveniment produs de altul. Cu un semafor pentru fiecare eveniment obții ordini oricât de complicate (secțiunea 2.11).]

== Rendezvous („ne întâlnim”)

*Problema.* A are `a1; a2`, B are `b1; b2`. Vrem `a1` înainte de `b2` și `b1` înainte de `a2`: niciunul nu trece mai departe până nu a ajuns și celălalt.

```c
sem aAjuns = 0, bAjuns = 0;

process A {                process B {
    a1;                        b1;
    V(aAjuns);   // anunț      V(bAjuns);   // anunț
    P(bAjuns);   // aștept     P(aAjuns);   // aștept
    a2;                        b2;
}                          }
```

#capcana[Dacă *ambele* fire întâi așteaptă și abia apoi anunță (`P(bAjuns); V(aAjuns);` în A și invers în B), fiecare stă în `P` după celălalt: *blocaj garantat*. Varianta în care unul anunță primul și celălalt așteaptă primul merge, dar poate face o comutare de context în plus. Regula: *întâi anunți, apoi aștepți.*]

== Mutex (excludere mutuală)

```c
sem mutex = 1;
process T[i = 1 to N] {
    P(mutex);
    count = count + 1;     // secțiunea critică: un singur fir aici
    V(mutex);
}
```

Secțiunea critică trebuie să fie *cât mai mică*: doar citirea-modificarea-scrierea datelor partajate. Calculele locale, `find`, afișările care nu țin de datele protejate stau în afara ei. Și cu *un mutex pentru fiecare resursă independentă* (fiecare nod, fiecare cont, fiecare bucket), nu unul global.

== Multiplex („cel mult K”)

*Problema.* Cel mult K fire au voie simultan într-o zonă. Este *exact* Problema 1 din Exemplul 2 (K = 3).

```c
sem locuri = 3;            // câte locuri libere sunt
process Apelant[tid = 1 to N] {
    P(locuri);   // iau un loc (aștept dacă sunt 3 înăuntru)
    foo();
    V(locuri);   // eliberez locul
}
```

Mutex-ul e multiplexul cu K = 1. Valoarea semaforului = numărul de locuri libere.

== Bariera (o singură dată)

*Problema.* N fire; niciunul nu execută „punctul critic” până nu au ajuns toate la el.

```c
int count = 0;
sem mutex = 1, bariera = 0;     // bariera e închisă la început

process T[i = 1 to N] {
    rendezvous();
    P(mutex);
    count = count + 1;
    if (count == N) V(bariera);   // ultimul deschide turnichetul
    V(mutex);
    P(bariera);   // turnichet: trec pe rând...
    V(bariera);   // ...și fiecare îl lasă deschis pentru următorul
    punctCritic();
}
```

*De ce merge.* Primele N − 1 fire rămân blocate în `P(bariera)`. Ultimul face `V`. Unul trece și imediat face `V`, care îl lasă pe următorul să treacă, și tot așa. Perechea `P(s); V(s)` se numește *turnichet*: lasă firele să treacă unul câte unul, cât timp e deschis.

#capcana[
- Fără `V(bariera)` după `P(bariera)`: trece un singur fir, ceilalți N − 2 rămân blocați. *Blocaj.*
- `if (count == N)` *în afara* mutex-ului: două fire pot vedea amândouă `count == N` (sau niciunul). Citește `count` doar sub mutex.
- `P(bariera)` *în interiorul* mutex-ului: primul fir se blochează ținând mutex-ul, iar ceilalți nu mai pot incrementa `count`. Blocaj.
]

== Bariera reutilizabilă (în buclă)

*Problema.* Firele rulează în runde (`while`), cu o barieră la sfârșitul fiecărei runde. Un fir rapid nu are voie să treacă prin barieră de două ori înainte ca ceilalți să fi trecut o dată.

Soluția din carte (bariera în două faze, cu turnichete „preîncărcate”):

```c
int count = 0;
sem mutex = 1, turnichet1 = 0, turnichet2 = 0;

process T[i = 1 to N] {
    while (...) {
        rundă();

        // faza 1: așteaptă să ajungă toți
        P(mutex);
        count = count + 1;
        if (count == N)
            for (k = 1; k <= N; k++) V(turnichet1);  // deschid pentru toți N
        V(mutex);
        P(turnichet1);

        punctCritic();

        // faza 2: așteaptă să plece toți (ca să se poată refolosi)
        P(mutex);
        count = count - 1;
        if (count == 0)
            for (k = 1; k <= N; k++) V(turnichet2);
        V(mutex);
        P(turnichet2);
    }
}
```

*De ce două faze.* Cu un singur turnichet, un fir rapid trece, face încă o rundă și ajunge la barieră *cât timp turnichetul e încă deschis* pentru cei din runda veche. Trece și el, cu o rundă înaintea celorlalți. Faza a doua îl ține până pleacă toți din faza întâi. Simulatorul găsește întrețeserea în care, cu un singur turnichet, un fir ajunge în runda 2 când altul e încă în runda 1.

#petest[`V` de N ori într-un `for` e permis. Ce nu e permis e `V(turnichet1, N)` sau `signal(N)` scris ca o singură operație, dacă enunțul nu o permite explicit.]

== Turnichetul (anti-înfometare)

```c
sem turnichet = 1;
// toți cei care vin trec prin el:
P(turnichet); V(turnichet);
```

Cât timp e deschis (1), toți trec. Un fir care vrea să *oprească* noii veniți face `P(turnichet)` și îl ține. Cei care vin după el rămân la turnichet, iar cei deja intrați își termină treaba. Așa scapi de înfometare la cititori-scriitori (3.2), la baia unisex și la pod (5.2).

Același tipar „`P(s); V(s)`” pe un semafor inițializat cu 0 înseamnă: *aștept un eveniment care, odată produs, rămâne valabil pentru toți*. De exemplu „nodul p a fost creat”: oricâte fire pot afla asta mai târziu (Problemele 9.1 și 9.3).

== Coada (lideri și urmăritori)

*Problema.* Două tipuri de fire (lideri, urmăritori) intră în perechi: un lider și un urmăritor. Fiecare pereche dansează, iar următoarea pereche intră abia după ce a terminat cea curentă.

```c
int lideri = 0, urmatori = 0;      // câți așteaptă din fiecare tip
sem mutex = 1, coadaL = 0, coadaU = 0, rendez = 0;

process Lider {                         process Urmator {
    P(mutex);                               P(mutex);
    if (urmatori > 0) {                     if (lideri > 0) {
        urmatori--;                             lideri--;
        V(coadaU);  // îl iau pe el              V(coadaL);
    } else {                                } else {
        lideri++;                               urmatori++;
        V(mutex);                               V(mutex);
        P(coadaL);  // aștept un urmăritor       P(coadaU);
    }                                       }
    danseaza();                             danseaza();
    P(rendez);   // aștept partenerul       V(rendez);
    V(mutex);    // abia acum vine altă pereche
}                                       }
```

Aici apare un tipar important: *mutex-ul e ținut de la formarea perechii până la sfârșitul dansului* și e eliberat de lider. Liderul a fost trezit de un urmăritor care ținea mutex-ul. E aceeași idee ca în H#sub[2]O (Exemplul 2).

== Lightswitch („primul aprinde, ultimul stinge”)

*Problema.* Firele de un tip pot fi oricâte simultan într-o cameră, dar exclud alt tip: cititorii exclud scriitorii, mașinile dintr-un sens le exclud pe cele din sensul opus.

```c
// un lightswitch = un contor + mutex-ul lui
int cititori = 0;
sem mutexC = 1;
sem cameraGoala = 1;        // 1 = nu e nimeni înăuntru

// intrare (lock):
P(mutexC);
cititori++;
if (cititori == 1) P(cameraGoala);   // primul închide camera pentru celălalt tip
V(mutexC);

    ... în cameră (oricâți cititori) ...

// ieșire (unlock):
P(mutexC);
cititori--;
if (cititori == 0) V(cameraGoala);   // ultimul o redeschide
V(mutexC);
```

Celălalt tip (scriitorul) face simplu `P(cameraGoala); scrie(); V(cameraGoala);`. În ghid scriem prescurtat `lock(sw, cameraGoala)` și `unlock(sw, cameraGoala)`. La test *scrie codul întreg* măcar o dată și explică notația.

#capcana[Primul cititor se blochează în `P(cameraGoala)` *ținând `mutexC`*. E voit: ceilalți cititori care vin așteaptă la `mutexC` până intră primul. Dar dacă ai pune `P(cameraGoala)` după `V(mutexC)`, al doilea cititor ar vedea `cititori == 2` și ar intra peste scriitor.]

== „Ultimul anunță” (afișarea la final)

*Problema.* Toate firele lucrează; *un singur fir* (ales de tine) trebuie să facă ceva după ce au terminat toate (să afișeze). Ceilalți *nu* trebuie ținuți pe loc. Este a treia problemă din Exemplul 1.

```c
int count = 0;
sem countMutex = 1, done = 0;

process T[tid = 1 to N] {
    lucreaza();
    P(countMutex);
    count++;
    if (count == N) V(done);   // ultimul care termină anunță
    V(countMutex);
    if (tid == 1) {            // doar firul 1 așteaptă
        P(done);
        afiseaza();
    }
}
```

O variantă fără contor, când știi câți termină: fiecare fir face `V(gata)`, iar firul care afișează face `P(gata)` de N − 1 ori, într-un `for` (Problema 8.6).

#capcana[Cu o barieră (sau un `P(done); V(done)` pentru toți) blochezi *toate* firele până termină toate. Exemplul 1 depunctează asta cu 25%.]

== Un semafor pentru fiecare element (dependențe)

Când operația X trebuie să aștepte *un anumit* eveniment (nodul p a fost creat, task-ul t s-a terminat), folosești un *vector de semafoare*, câte unul pe element:

```c
sem creat[M] = {0, 0, ..., 0};
// cine creează nodul i:      V(creat[i]);
// cine are nevoie de nodul p: P(creat[p]);  ...
```

Trei variante, după câți au nevoie de eveniment:

#tabel(columns: (auto, 1fr, 1fr),
  [*Câți așteaptă*], [*Cum*], [*Exemplu*],
  [exact K (cunoscut)], [creatorul face `V` de K ori; fiecare face `P`], [arbore binar: K = 2 (Exemplul 1)],
  [oricâți], [creatorul face `V` o dată; fiecare face `P; V` (turnichet)], [listă, arbore oarecare, graf de task-uri],
  [unul], [`V` o dată, `P` o dată], [ordinea strictă a firelor (8.3)],
)

Și un *mutex pentru fiecare element* pe care îl modifică mai multe fire (fiecare nod, fiecare cont), nu unul global. Asta face diferența dintre 100% și 0% la „maximizarea concurenței”.

== Pasarea ștafetei și „o fac eu pentru tine”

Uneori firul care eliberează o resursă *decide* cine intră și pregătește starea pentru el:

- *pasarea ștafetei* (cursul, la cititori-scriitori): firul trezit nu reia mutex-ul, ci îl *moștenește* de la cel care l-a trezit (`V(coada)` în loc de `V(mutex)`). Cel trezit continuă ca și cum ar ține mutex-ul și îl eliberează el la final.
- *„o fac eu pentru tine”* (barul de sushi, autobuzul): cel care eliberează actualizează contoarele *în numele* celor pe care îi trezește (`asteptand -= n; mananca += n;`), apoi face `V` de n ori. Cei treziți nu mai ating contoarele.

Ambele elimină o fereastră în care un fir nou-venit ar putea „sări peste rând” între `V`-ul celui care pleacă și `P`-ul celui trezit.

== Ordinea resurselor (fără blocaj la două lock-uri)

```c
// transfer(a, b, suma): am nevoie de ambele conturi
prim = min(a, b); doi = max(a, b);
P(m[prim]); P(m[doi]);      // mereu în ordinea id-urilor
sold[a] -= suma; sold[b] += suma;
V(m[doi]); V(m[prim]);
```

Dacă firul 1 face `transfer(0, 1)` și firul 2 face `transfer(1, 0)` luând lock-urile „în ordinea transferului”, fiecare poate lua unul și să-l aștepte pe celălalt. Cu ordinea globală (după id), așteptarea circulară devine imposibilă. Aceeași idee rezolvă problema filozofilor (3.4).
