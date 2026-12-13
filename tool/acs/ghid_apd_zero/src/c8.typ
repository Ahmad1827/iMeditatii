#import "tpl.typ": *

= Antrenament: probleme simple (nivelul P1)

Fiecare problemă de aici se rezolvă în 5–10 minute, cu unul sau două tipare. Acoperă codul, scrie pe hârtie, apoi compară. Toate soluțiile au fost rulate prin simulator.

== Ping-pong

#p1
Două fire, `Ping` și `Pong`, afișează fiecare de N ori: `Ping` scrie „ping”, `Pong` scrie „pong”. Ieșirea trebuie să fie exact `ping pong ping pong …`, începând cu „ping”.

#probleme([„pong” nu are voie înainte de „ping”-ul lui;], [următorul „ping” nu are voie înainte de „pong”-ul dinainte.])

#p2
```c
sem sPing = 1;                    @@ Ping începe: are deja un jeton.
sem sPong = 0;                    @@ Pong așteaptă primul „ping”.

process Ping {
    for (i = 1; i <= N; i++) {
        P(sPing);                 @@ S2: aștept să fie rândul meu.
        print("ping");
        V(sPong);                 @@ S1: îi dau rândul lui Pong.
    }
}

process Pong {
    for (i = 1; i <= N; i++) {
        P(sPong);                 @@ S1: aștept „ping”-ul.
        print("pong");
        V(sPing);                 @@ S2: îi dau rândul înapoi lui Ping.
    }
}
```

Două semafoare de semnalizare care își pasează rândul. Valorile de la început spun cine începe.

*Generalizare: K fire în cerc* (A, B, C, A, B, C, …):

```c
sem s[K];                         @@ Câte un semafor pentru fiecare fir.
s[0] = 1;                         @@ Firul 0 începe.
for (i = 1; i < K; i++) s[i] = 0; @@^ Ceilalți așteaptă.

process T[i = 0 to K - 1] {
    for (r = 1; r <= N; r++) {
        P(s[i]);                  @@ Aștept rândul meu.
        print(i);
        V(s[(i + 1) % K]);        @@ Dau rândul următorului; după ultimul vine iar firul 0.
    }
}
```

#p4
#capcana[Ambele semafoare pe 0: nimeni nu începe, blocaj. Ambele pe 1: pot scrie amândouă primul.]

== init() o singură dată

#p1
N fire apelează fiecare `init()` și apoi `work()`. `init()` trebuie executat *o singură dată*, de primul fir care ajunge. *Niciun* fir nu are voie să înceapă `work()` înainte să se termine `init()`.

#probleme([doar primul fir face `init()` (variabila „a început cineva?” e partajată);], [toate firele, și cele care vin mai târziu, așteaptă să se termine `init()`.])

#p2
```c
bool inceput = false;             @@ S1: a început cineva `init()`?
sem mutex = 1;                    @@ S1: protejează `inceput`.
sem gata = 0;                     @@ S2: 0 = `init()` nu s-a terminat.

process T[tid = 1 to N] {
    P(mutex);
    if (!inceput) {               @@ Sunt primul:
        inceput = true;           @@^ notez că am început,
        V(mutex);                 @@^ eliberez mutex-ul (nu-l țin în timpul lui `init`),
        init();                   @@^ fac inițializarea
        V(gata);                  @@^ și anunț că s-a terminat.
    } else {
        V(mutex);                 @@ Nu sunt primul: doar eliberez mutex-ul.
    }
    P(gata);                      @@ S2: turnichet. Aștept sfârșitul lui `init()`…
    V(gata);                      @@^ …și las semnalul pentru următorul, oricât de târziu ar veni.
    work();
}
```

#p4
#capcana[`P(gata)` fără `V(gata)`: trece un singur fir. `V(gata)` de N ori în firul care face `init()` merge doar dacă știi N; turnichetul merge pentru oricâte fire.]

== Ordine strictă după id

#p1
N fire. Fiecare face un calcul lung, `calcul()`, apoi `scrie()`. Apelurile `scrie()` trebuie să vină în ordinea id-urilor (1, 2, …, N). Calculele trebuie să ruleze în paralel.

#probleme([`scrie()` al firului i vine abia după `scrie()` al firului i − 1.])

#p2
```c
sem s[N + 2];                         @@ Câte un semafor pentru fiecare fir (pozițiile 1 … N + 1).
s[1] = 1;                             @@ Firul 1 poate scrie imediat.
for (i = 2; i <= N + 1; i++) s[i] = 0;  @@^ Ceilalți așteaptă. `s[N + 1]` primește doar `V`-ul ultimului fir.

process T[tid = 1 to N] {
    calcul();                         @@ În paralel, fără sincronizare.
    P(s[tid]);                        @@ S1: aștept rândul meu.
    scrie();
    V(s[tid + 1]);                    @@ Dau rândul următorului.
}
```

#p4
#capcana[Dacă pui `P(s[tid])` *înainte* de `calcul()`, serializezi și calculele: 0 puncte. Sincronizezi doar ce trebuie ordonat.]
#corectat[Ghidul vechi avea două scăpări aici. (1) Scria `sem s[N + 1] = {1, 0, 0, ..., 0}`, ceea ce pune jetonul pe `s[0]`, deși firele sunt numerotate de la 1, iar comentariul spunea `s[1] = 1`. Luat literal, firul 1 ar aștepta la `s[1] = 0` și nimeni n-ar porni: blocaj. (2) Vectorul avea pozițiile 0 … N, dar ultimul fir face `V(s[N + 1])`, care iese din vector. Aici jetonul e pus explicit pe `s[1]`, iar vectorul are N + 2 poziții. (Alternativ: `if (tid < N) V(s[tid + 1]);`.)]

== Afișare pe măsură ce termină

#p1
(După un test practic din anii trecuți.) P fire. Firele 1 … P − 1 fac fiecare un job de durată necunoscută. Firul 0 trebuie să afișeze „Thread-ul X a terminat” *imediat* după ce termină fiecare, în ordinea în care termină. Doar firul 0 are voie să afișeze.

#probleme([firul 0 trebuie să aștepte până termină *cineva* (fără busy-waiting);], [firul 0 trebuie să afle *cine* a terminat: o coadă comună, în care scriu mai multe fire.])

#p2
E producător–consumator cu P − 1 producători și un singur consumator. Coada are P − 1 locuri, deci nu se umple niciodată, iar semaforul `gol` nu mai e necesar.

```c
int coada[P];                     @@ Aici își scriu firele id-ul când termină.
int ultim = 0;                    @@ Prima poziție liberă din coadă.
sem mutex = 1;                    @@ S2: un singur fir scrie odată în coadă.
sem gata = 0;                     @@ S1: câte id-uri sunt în coadă și n-au fost afișate.

process T[tid = 0 to P - 1] {
    if (tid == 0) {
        int prim = 0;             @@ Local: doar firul 0 citește din coadă.
        for (k = 1; k <= P - 1; k++) {
            P(gata);              @@ S1: dorm până termină cineva.
            print("Thread-ul %d a terminat", coada[prim]);
            prim = prim + 1;
        }
    } else {
        job();
        P(mutex);                 @@ S2: mai multe fire scriu în coadă.
        coada[ultim] = tid;       @@^
        ultim = ultim + 1;        @@^
        V(mutex);
        V(gata);                  @@ S1: anunț *după* ce am scris.
    }
}
```

*De ce citirea nu are nevoie de mutex.* Firul 0 citește poziția `prim` abia după al `prim + 1`-lea `V(gata)`. Până atunci, cel puțin `prim + 1` fire au trecut prin secțiunea critică și au completat pozițiile 0 … `prim`. Și singurul care modifică `prim` e firul 0.

#p4
#capcana[`V(gata)` *înainte* de a scrie în coadă: firul 0 s-ar putea trezi și ar citi o poziție încă necompletată.]

== Histograma

#p1
Un vector `v` cu N valori între 0 și B − 1 și P fire. Construiți histograma `hist[B]`: de câte ori apare fiecare valoare. La final, firul 0 o afișează.

#probleme([două fire cresc în același timp același `hist[b]`;], [afișarea vine după ce au terminat toate.])

#p2
```c
int hist[B];                          @@ Histograma comună.
sem m[B];                             @@ S1: câte un mutex pe fiecare valoare („bucket”).
sem countMutex = 1, done = 0;         @@ S2: „ultimul anunță”.
int count = 0;
for (b = 0; b < B; b++) { hist[b] = 0; m[b] = 1; }   @@ Inițializare, înainte de fire.

process T[tid = 0 to P - 1] {
    int local[B];                     @@ Histograma mea, locală: nu are nevoie de sincronizare.
    for (b = 0; b < B; b++) local[b] = 0;
    for (i = tid * N / P; i < (tid + 1) * N / P; i++)   @@ Bucata mea din vector.
        local[v[i]] = local[v[i]] + 1;                  @@^ Număr local, fără mutex.
    for (b = 0; b < B; b++)
        if (local[b] > 0) {
            P(m[b]);                  @@ S1: o singură adunare pe bucket, nu câte una pe element.
            hist[b] = hist[b] + local[b];
            V(m[b]);
        }
    P(countMutex);                    @@ S2: mă număr printre cele care au terminat.
    count = count + 1;
    if (count == P) V(done);
    V(countMutex);
    if (tid == 0) {
        P(done);                      @@ S2: firul 0 așteaptă toate firele (inclusiv pe el).
        afiseaza(hist);
    }
}
```

#p4
#idee[Un mutex pe fiecare `v[i]` (`P(m[v[i]]); hist[v[i]]++; V(m[v[i]]);`) e corect, dar face N operații de sincronizare. Histograma locală reduce totul la cel mult B adunări pe fir: mai multă concurență, mai puține așteptări. Un singur mutex pe tot `hist` serializează și acele B adunări (acceptabil, dar mai slab).]

== Sume parțiale citite de un singur fir

#p1
(După un test practic.) P fire calculează fiecare suma unei bucăți din vector, în `partial[tid]`. Doar firul 0 are voie să citească sumele parțiale, după ce au fost calculate toate, și afișează suma totală. *Firele nu au voie să crească un contor comun.*

#probleme([firul 0 trebuie să aștepte toate cele P − 1 sume, fără contor comun și fără busy-waiting.])

#p2
```c
int partial[P];                       @@ Suma fiecărui fir.
sem gata = 0;                         @@ S1: câte sume parțiale sunt gata. Semaforul ține loc de contor.

process T[tid = 0 to P - 1] {
    partial[tid] = sumaBucatiiMele(tid);   @@ Fiecare scrie doar în poziția lui: nu se încurcă.
    if (tid != 0) {
        V(gata);                      @@ S1: anunț că suma mea e gata.
    } else {
        for (k = 1; k <= P - 1; k++) P(gata);   @@ S1: aștept P − 1 anunțuri (un `P` pe rând, nu `wait(P − 1)`).
        int total = 0;
        for (k = 0; k < P; k++) total = total + partial[k];
        print(total);
    }
}
```

*Variantă cu un semafor pe fir:*

```c
int partial[P];
sem g[P];                             @@ Câte un semafor pentru fiecare fir.
for (i = 0; i < P; i++) g[i] = 0;

process T[tid = 0 to P - 1] {
    partial[tid] = sumaBucatiiMele(tid);
    if (tid != 0) {
        V(g[tid]);                    @@ „Suma mea e gata.”
    } else {
        for (k = 1; k < P; k++) P(g[k]);   @@ Aștept fiecare fir, pe rând.
        int total = 0;
        for (k = 0; k < P; k++) total = total + partial[k];
        print(total);
    }
}
```

#p4
#idee[Semaforul *este* contorul, dar unul pe care îl crește atomic sistemul. Așa respecți regula „fără contor comun”.]

== Stația de încărcare

#p1
O stație are K prize. N mașini vin să se încarce, dar cel mult K odată. Stația are un afișaj cu numărul de prize libere (`libere`), actualizat la fiecare intrare și ieșire.

#probleme([cel mult K mașini odată;], [`libere` e citit și modificat de mai multe fire.])

#p2
```c
sem prize = K;                        @@ S1: K jetoane = K prize libere.
sem mutex = 1;                        @@ S2: protejează `libere`.
int libere = K;                       @@ Doar pentru afișaj.

process Masina[i = 1 to N] {
    P(prize);                         @@ S1: aștept o priză.
    P(mutex);
    libere = libere - 1;              @@ S2: actualizez afișajul, sub mutex.
    afiseaza(libere);                 @@^
    V(mutex);
    incarca();                        @@ În afara mutex-ului: mai multe mașini se încarcă deodată.
    P(mutex);
    libere = libere + 1;              @@ S2: plec.
    afiseaza(libere);
    V(mutex);
    V(prize);                         @@ S1: eliberez priza.
}
```

#p4
#capcana[`libere` *nu* înlocuiește semaforul: `if (libere > 0)` urmat de `libere--` e o cursă, iar „aștept cât `libere == 0`” ar fi busy-waiting. Semaforul face așteptarea; contorul e doar pentru afișaj.]

== foo (cel mult 3) și bar (singur)

#p1
Funcția `foo` poate fi apelată de cel mult 3 fire odată. Funcția `bar` poate fi apelată de un singur fir odată, și niciodată în timp ce cineva execută `foo`.

#probleme([cel mult 3 în `foo`;], [cel mult 1 în `bar`;], [`foo` și `bar` niciodată în același timp.])

#p2
```c
sem gol = 1;                          @@ S2, S3: 1 = nimeni în `foo` sau în `bar`.
sem locuri = 3;                       @@ S1: multiplexul pentru `foo`.
int inFoo = 0;                        @@ Lightswitch pentru `foo`: câți sunt în `foo`.
sem mutexFoo = 1;                     @@^ și mutex-ul lui.

process ApelantFoo {
    P(mutexFoo);
    inFoo = inFoo + 1;
    if (inFoo == 1) P(gol);           @@ S3: primul apelant de `foo` îl oprește pe `bar`.
    V(mutexFoo);
    P(locuri);                        @@ S1: cel mult 3.
    foo();
    V(locuri);
    P(mutexFoo);
    inFoo = inFoo - 1;
    if (inFoo == 0) V(gol);           @@ Ultimul eliberează.
    V(mutexFoo);
}

process ApelantBar {
    P(gol);                           @@ S2, S3: singur, și fără nimeni în `foo`.
    bar();
    V(gol);
}
```

#p4
#idee[Lightswitch (`foo` e „cititorul”, `bar` e „scriitorul”) plus multiplex. Dacă enunțul ar cere ca `bar` să nu fie înfometat, adaugi turnichetul (cititori–scriitori, varianta 2).]

== Bariera de N, construită din semafoare

#p1
N fire fac `faza1()` și apoi `faza2()`. Niciun fir nu începe `faza2()` până nu au terminat toate `faza1()`. Nu ai voie să folosești bariere, doar semafoare. Fiecare fir trece o singură dată.

#probleme([numărarea firelor sosite (contor comun);], [așteptarea până ajung toate, fără busy-waiting;], [trebuie să treacă toate cele N, nu doar unul.])

#p2
```c
int count = 0;                        @@ S1: câte fire au terminat `faza1`.
sem mutex = 1;                        @@ S1: protejează `count`.
sem turnichet = 0;                    @@ S2: închis la început.

process T[tid = 1 to N] {
    faza1();
    P(mutex);
    count = count + 1;
    if (count == N) V(turnichet);     @@ S2: ultimul deschide.
    V(mutex);
    P(turnichet);                     @@ S3: trec pe rând…
    V(turnichet);                     @@^ …și îl las deschis pentru următorul.
    faza2();
}
```

#p4
#petest[E bariera din 2.5. Dacă se repetă în buclă, ai nevoie de bariera reutilizabilă (2.6).]
