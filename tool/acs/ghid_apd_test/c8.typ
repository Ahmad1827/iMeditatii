#import "tpl.typ": *

= Antrenament: probleme simple (nivelul P1)

Fiecare problemă de aici se rezolvă în 5–10 minute cu unul sau două tipare. Acoperă soluția, scrie pe hârtie, apoi compară. Toate soluțiile sunt verificate cu simulatorul.

== Ping-pong

#enunt[Două fire, `Ping` și `Pong`, afișează fiecare de N ori: `Ping` afișează „ping”, `Pong` afișează „pong”. Ieșirea trebuie să fie exact `ping pong ping pong …`, începând cu „ping”.]

#solutie[
#probleme([„pong” nu are voie înainte de „ping”-ul corespunzător;], [„ping” următor nu are voie înainte de „pong”-ul anterior.])

```c
sem sPing = 1, sPong = 0;     // ping începe

process Ping {                     process Pong {
  for (i = 1; i <= N; i++) {         for (i = 1; i <= N; i++) {
    P(sPing);                          P(sPong);
    print("ping");                     print("pong");
    V(sPong);    // e rândul lui Pong   V(sPing);
  }                                  }
}                                  }
```

Două semafoare de semnalizare care își pasează rândul. Valorile inițiale spun cine începe. *Generalizare:* K fire în cerc (A, B, C, A, B, C …) cu `s[0] = 1` și restul 0, iar firul i face `P(s[i]) … V(s[(i + 1) % K])`.
]

== init() o singură dată

#enunt[N fire apelează fiecare `init()` și apoi `work()`. `init()` trebuie executat *o singură dată*, de primul fir care ajunge, iar *niciun* fir nu are voie să înceapă `work()` înainte ca `init()` să se fi terminat.]

#solutie[
#probleme([doar primul fir execută `init()` (testul „am început?” e partajat);], [toate firele, inclusiv cele care vin după, așteaptă terminarea lui `init()`.])

```c
bool inceput = false;
sem mutex = 1, gata = 0;

process T[tid = 1 to N] {
  P(mutex);
  if (!inceput) {
    inceput = true;
    V(mutex);           // nu țin mutex-ul în timpul lui init (ceilalți pot trece la gata)
    init();
    V(gata);            // init s-a terminat
  } else {
    V(mutex);
  }
  P(gata); V(gata);     // turnichet: trec toți, oricât de târziu ar veni
  work();
}
```

#capcana[`P(gata)` fără `V(gata)`: trece un singur fir. `V(gata)` de N ori în firul care face `init()` merge doar dacă știi N. Turnichetul merge pentru oricâte fire.]
]

== Ordine strictă după id

#enunt[N fire, fiecare face o muncă lungă `calcul()`, apoi `scrie()`. Apelurile `scrie()` trebuie să fie în ordinea id-urilor (1, 2, …, N), dar calculele trebuie să ruleze în paralel.]

#solutie[
#probleme([`scrie()` al firului i abia după `scrie()` al firului i − 1.])

```c
sem s[N + 1] = {1, 0, 0, ..., 0};   // s[1] = 1: primul poate scrie imediat

process T[tid = 1 to N] {
  calcul();               // în paralel, fără sincronizare
  P(s[tid]);              // aștept rândul meu
  scrie();
  V(s[tid + 1]);          // îi dau rândul următorului
}
```

#capcana[Dacă pui `P(s[tid])` *înainte* de `calcul()`, serializezi și calculele, deci 0 puncte. Sincronizezi doar ce trebuie ordonat.]
]

== Afișare pe măsură ce termină

#enunt[(După un test practic din anii trecuți.) P fire. Firele 1 … P − 1 fac fiecare un job de durată necunoscută. Firul 0 trebuie să afișeze „Thread-ul X a terminat” *imediat* după ce termină fiecare, în ordinea terminării. Doar firul 0 are voie să afișeze.]

#solutie[
#probleme([firul 0 trebuie să aștepte până termină *cineva* (fără busy-waiting);], [firul 0 trebuie să afle *cine* a terminat: o coadă partajată în care scriu mai multe fire.])

Producător–consumator cu P − 1 producători și un consumator. Coada are P − 1 locuri, deci nu se umple niciodată și semaforul `gol` nu mai e necesar.

```c
int coada[P], ultim = 0;      // partajate
sem mutex = 1, gata = 0;      // gata numără câte id-uri sunt în coadă

process T[tid = 0 to P - 1] {
  if (tid == 0) {
    int prim = 0;             // local: doar firul 0 citește
    for (k = 1; k <= P - 1; k++) {
      P(gata);                // aștept să termine cineva
      print("Thread-ul %d a terminat", coada[prim]);
      prim++;
    }
  } else {
    job();
    P(mutex);                 // mai mulți scriu în coadă
    coada[ultim] = tid;
    ultim++;
    V(mutex);
    V(gata);                  // anunț după ce am scris
  }
}
```

*De ce citirea nu are nevoie de mutex.* Firul 0 citește poziția `prim` abia după al `prim + 1`-lea `V(gata)`. Până atunci, cel puțin `prim + 1` fire au trecut prin secțiunea critică și au completat pozițiile 0 … `prim`. Și singurul care modifică `prim` e firul 0.
]

== Histograma

#enunt[Un vector v cu N valori între 0 și B − 1 și P fire. Construiți histograma `hist[B]` (de câte ori apare fiecare valoare). La final, firul 0 o afișează.]

#solutie[
#probleme([două fire incrementează simultan același `hist[b]`;], [afișarea după ce au terminat toate.])

```c
int hist[B] = {0};
sem m[B] = {1, ..., 1};             // un mutex pe bucket
sem countMutex = 1, done = 0; int count = 0;

process T[tid = 0 to P - 1] {
  int local[B] = {0};                // histograma mea, fără sincronizare
  for (i = tid * N / P; i < (tid + 1) * N / P; i++) local[v[i]]++;
  for (b = 0; b < B; b++)
    if (local[b] > 0) {
      P(m[b]); hist[b] += local[b]; V(m[b]);   // câte o adunare pe bucket
    }
  P(countMutex); count++; if (count == P) V(done); V(countMutex);
  if (tid == 0) { P(done); afiseaza(hist); }
}
```

#idee[Un mutex pe fiecare `v[i]` („`P(m[v[i]]); hist[v[i]]++; V(m[v[i]])`”) e corect, dar face N operații de sincronizare. Histograma locală reduce totul la cel mult B adunări pe fir: mai multă concurență, mai puține așteptări. Un singur mutex pe tot vectorul `hist` serializează și acele B adunări (acceptabil, dar mai slab).]
]

== Sume parțiale citite de un singur fir

#enunt[(După un test practic.) P fire calculează fiecare suma unei bucăți din vector, în `partial[tid]`. Doar firul 0 are voie să citească sumele parțiale, după ce au fost toate calculate, și afișează suma totală. *Firele nu au voie să incrementeze un contor partajat.*]

#solutie[
#probleme([firul 0 trebuie să aștepte toate cele P − 1 sume, fără contor partajat și fără busy-waiting.])

```c
int partial[P];
sem gata = 0;          // numără câte sume parțiale sunt gata

process T[tid = 0 to P - 1] {
  partial[tid] = suma(bucata mea);
  if (tid != 0) V(gata);
  else {
    for (k = 1; k <= P - 1; k++) P(gata);   // aștept P - 1 semnale (nu wait(P-1)!)
    total = 0;
    for (k = 0; k < P; k++) total += partial[k];
    print(total);
  }
}
```

Semaforul e contorul, dar unul pe care îl incrementează atomic sistemul. Variantă cu un semafor pe fir: `sem g[P]`, firul i face `V(g[i])`, firul 0 face `P(g[i])` pentru fiecare i.
]

== Stația de încărcare

#enunt[O stație are K prize. Mașinile (N fire) se încarcă, dar cel mult K simultan. Stația ține un afișaj cu numărul de prize libere (`libere`), actualizat la fiecare intrare și ieșire.]

#solutie[
#probleme([cel mult K mașini simultan;], [`libere` e citit și modificat de mai multe fire.])

```c
sem prize = K, mutex = 1;
int libere = K;

process Masina[i = 1 to N] {
  P(prize);                        // aștept o priză
  P(mutex); libere--; afiseaza(libere); V(mutex);
  incarca();
  P(mutex); libere++; afiseaza(libere); V(mutex);
  V(prize);
}
```

#capcana[`libere` *nu* înlocuiește semaforul: `if (libere > 0) …` urmat de `libere--` e o cursă, iar „așteaptă dacă `libere == 0`” ar fi busy-waiting. Semaforul face așteptarea, contorul e doar pentru afișaj.]
]

== foo (cel mult 3) și bar (singur)

#enunt[Funcția `foo` poate fi apelată de cel mult 3 fire simultan. Funcția `bar` poate fi apelată de un singur fir odată, și niciodată în timp ce cineva execută `foo`.]

#solutie[
#probleme([cel mult 3 în `foo`;], [cel mult 1 în `bar`;], [`foo` și `bar` niciodată simultan.])

```c
sem gol = 1;                     // 1 = nimeni în foo sau bar
sem locuri = 3;                  // multiplexul pentru foo
int inFoo = 0; sem mutexFoo = 1; // lightswitch pentru foo

process ApelantFoo {                     process ApelantBar {
  P(mutexFoo);                             P(gol);
  inFoo++;                                 bar();
  if (inFoo == 1) P(gol);  // primul       V(gol);
  V(mutexFoo);                           }
  P(locuri);
  foo();
  V(locuri);
  P(mutexFoo);
  inFoo--;
  if (inFoo == 0) V(gol);  // ultimul
  V(mutexFoo);
}
```

Lightswitch (`foo` e „cititorul”, `bar` e „scriitorul”) plus multiplex. Dacă enunțul ar cere ca `bar` să nu fie înfometat, adaugi turnichetul (ca la cititori–scriitori, varianta 2).
]

== Bariera de N, construită din semafoare

#enunt[N fire execută `faza1()` și apoi `faza2()`. Niciun fir nu începe `faza2()` până nu au terminat toate `faza1()`. Nu aveți voie să folosiți bariere, doar semafoare. (Fiecare fir trece o singură dată.)]

#solutie[
#probleme([numărarea firelor sosite (contor partajat);], [așteptarea până ajung toate, fără busy-waiting;], [toate cele N trebuie să treacă, nu doar unul.])

```c
int count = 0;
sem mutex = 1, turnichet = 0;

process T[tid = 1 to N] {
  faza1();
  P(mutex);
  count++;
  if (count == N) V(turnichet);   // ultimul deschide
  V(mutex);
  P(turnichet);                   // trec pe rând
  V(turnichet);                   // și îl las pe următorul
  faza2();
}
```

Dacă se repetă în buclă, vezi bariera reutilizabilă (2.6).
]
