#import "tpl.typ": *

= Antrenament: probleme medii (nivelul testului)

Fiecare problemă de aici are nivelul Exemplului 1 sau al Problemei 2 din Exemplul 2. Dă-ți 20–25 de minute pe problemă. Scrie *lista problemelor de sincronizare*, apoi codul comentat.

== Lista înlănțuită construită în paralel

#enunt[N fire construiesc împreună o listă simplu înlănțuită. Fiecare fir primește o listă de perechi `(id, dupa)`: nodul `id` trebuie inserat *imediat după* nodul `dupa` (între `dupa` și succesorul lui de acum). Nodul 0 (capul) există deja. Mai multe noduri pot fi inserate după același nod. Listele sunt ordonate astfel încât să nu apară blocaje. La final un fir afișează lista. Maximizați concurența; fără barieră și fără busy-waiting.]

#solutie[
#probleme(
  [inserarea după un nod care nu a fost încă creat;],
  [două inserări simultane după *același* nod: ambele citesc același `next` și una se pierde;],
  [afișarea după ce au terminat toate firele, fără să le blocheze pe celelalte.],
)

```c
sem creat[M] = {1, 0, ..., 0};     // S1: capul există
sem countMutex = 1, done = 0; int count = 0;   // S3
// în fiecare Nod:  sem m = 1;       // S2

process Fir[tid = 1 to N] {
  for (Pereche p in listaMea) {
    Nod *nou = new Nod(p.id);              // next = NULL, m = 1
    P(creat[p.dupa]); V(creat[p.dupa]);    // S1: turnichet (oricâți pot insera după el)
    Nod *d = find(head, p.dupa);
    P(d->m);                               // S2: doar eu modific d->next acum
    nou->next = d->next;
    d->next = nou;
    V(d->m);
    V(creat[p.id]);                        // S1: nodul meu există
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); afiseazaLista(head); }
}
```

*Diferența față de Exemplul 1:* acolo un nod are cel mult 2 fii, deci `V` de 2 ori. Aici oricâte inserări pot veni după același nod, deci *turnichet*: `V` o singură dată, iar fiecare face `P; V`.

#idee[Inserarea modifică doar `d->next` (nodul nou e încă privat). De aceea e suficient mutex-ul lui `d`, nu și al succesorului. Dacă ar exista și ștergeri, ar trebui blocate ambele noduri vecine, în ordinea din listă (de la cap spre coadă), ca să nu apară blocaje.]
]

== Arbore binar de căutare construit în paralel

#enunt[N fire inserează fiecare o listă de valori într-un arbore binar de căutare (rădăcina, cu valoarea 50, există deja). La final un fir afișează arborele în inordine. Maximizați concurența: două inserări în subarbori diferiți trebuie să poată rula simultan.]

#solutie[
#probleme(
  [două fire găsesc același loc liber (același fiu `NULL`) și unul suprascrie inserarea celuilalt;],
  [un fir parcurge un nod în timp ce altul îl modifică;],
  [afișarea după toate inserările.],
)

*Ideea: blocare „mână peste mână”* (_lock coupling_). Coborî în arbore ținând *mereu* mutex-ul nodului curent. Iei mutex-ul copilului *înainte* să-l eliberezi pe al părintelui. Ții cel mult două mutex-uri, mereu de sus în jos (fără blocaj), iar firele din subarbori diferiți se despart după primele niveluri.

```c
// în fiecare Nod: sem m = 1;
sem countMutex = 1, done = 0; int count = 0;

process Fir[tid = 1 to N] {
  for (x in valorileMele) {
    Nod *nou = new Nod(x);
    Nod *cur = root;
    P(cur->m);
    while (true) {
      Nod **fiu = (x < cur->val) ? &cur->left : &cur->right;
      if (*fiu == NULL) {          // locul e liber și doar eu îl văd acum
        *fiu = nou;
        V(cur->m);
        break;
      }
      P((*fiu)->m);                // iau copilul...
      V(cur->m);                   // ...abia apoi îl eliberez pe părinte
      cur = *fiu;
    }
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); print_inorder(root); }
}
```

#capcana[Dacă eliberezi părintele *înainte* să iei copilul, alt fir poate între timp să lege un nod nou acolo unde ai văzut `NULL`. Un singur mutex pe tot arborele e corect, dar serializat: 0 puncte.]
]

== Task-uri cu dependențe (graf aciclic)

#enunt[M task-uri numerotate 0 … M − 1. Fiecare task t are o listă de predecesori `pred[t]`: t poate porni doar după ce s-au terminat toți. N fire primesc fiecare o listă de task-uri de executat (ordonate astfel încât să nu apară blocaje). Un task poate fi predecesor pentru oricâte alte task-uri. La final firul 1 afișează „gata”.]

#solutie[
#probleme(
  [un task pornește înainte să se termine un predecesor al lui (indiferent ce fir îl execută);],
  [un task terminat poate fi așteptat de oricâte task-uri (semnalul trebuie să rămână valabil);],
  [afișarea finală după toate task-urile.],
)

```c
sem terminat[M] = {0, ..., 0};
sem countMutex = 1, done = 0; int count = 0;

process Fir[tid = 1 to N] {
  for (t in taskurileMele) {
    for (p in pred[t]) {
      P(terminat[p]);          // aștept predecesorul p
      V(terminat[p]);          // și las semnalul pentru ceilalți (turnichet)
    }
    executa(t);
    V(terminat[t]);            // anunț că t s-a terminat
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); print("gata"); }
}
```

Variantă cu numărare exactă: dacă știi `nrSucc[t]` (câte task-uri depind de t), poți face `V(terminat[t])` de `nrSucc[t]` ori și doar `P` la așteptare, ca la Exemplul 1 cu cei 2 fii.
]

== Podul cu sens unic

#enunt[Un pod îngust. Mașinile vin din Nord și din Sud. Pe pod pot fi simultan cel mult 3 mașini, *toate în același sens*. Un șir continuu de mașini dintr-un sens nu are voie să le blocheze la nesfârșit pe cele din sensul opus.]

#solutie[
#probleme(
  [mașini în sensuri opuse simultan pe pod;],
  [mai mult de 3 mașini pe pod;],
  [înfometarea unui sens.],
)

E baia unisex (5.2) cu alte nume: un *lightswitch pe sens* (prima mașină dintr-un sens „ocupă” podul pentru sensul ei, ultima îl eliberează), un *multiplex de 3* pe sens și un *turnichet* comun.

```c
sem turnichet = 1, podLiber = 1;
sem locuriN = 3, locuriS = 3;
int peN = 0, peS = 0; sem mutexN = 1, mutexS = 1;

process MasinaNord {                     // MasinaSud e simetrică
  P(turnichet);                          // S3
  P(mutexN);
  peN++;
  if (peN == 1) P(podLiber);             // S1: prima din sens ocupă podul
  V(mutexN);
  V(turnichet);
  P(locuriN);                            // S2
  traverseaza();
  V(locuriN);
  P(mutexN);
  peN--;
  if (peN == 0) V(podLiber);             // ultima din sens îl eliberează
  V(mutexN);
}
```

#capcana[Pune `P(locuriN)` *după* lightswitch. Dacă iei locul înainte, ții un loc „pe pod” în timp ce încă aștepți la turnichet: alte mașini din sensul tău așteaptă un loc pe care nu-l folosește nimeni. Nu e blocaj, dar pierzi concurență.]
]

== Echipe: 1 senior + 2 juniori

#enunt[Fire Senior și fire Junior. O echipă se formează din exact 1 senior și 2 juniori. Fiecare membru apelează `join()`. După ce *toți 3* au apelat `join()`, seniorul (și doar el) apelează `start()`. Echipa următoare începe să se formeze abia după `start()`-ul echipei curente. Folosiți semafoare și bariere.]

#solutie[
#probleme(
  [contoarele de seniori și juniori care așteaptă sunt partajate;],
  [un fir așteaptă până există ceilalți doi membri ai echipei;],
  [`start()` după ce au terminat toți 3 `join()`;],
  [echipele nu se amestecă: următoarea abia după `start()`.],
)

Structura de la H#sub[2]O. Seniorul joacă rolul oxigenului: el eliberează mutex-ul, după `start()`.

```c
int seniori = 0, juniori = 0;
sem mutex = 1, coadaS = 0, coadaJ = 0;
Bariera b(3);

process Senior {                         process Junior {
  P(mutex);                                P(mutex);
  seniori++;                               juniori++;
  if (juniori >= 2) {                      if (juniori >= 2 && seniori >= 1) {
    V(coadaS); V(coadaJ); V(coadaJ);         V(coadaS); V(coadaJ); V(coadaJ);
    seniori--; juniori -= 2;                 seniori--; juniori -= 2;
  } else V(mutex);                         } else V(mutex);
  P(coadaS);                               P(coadaJ);
  join();                                  join();
  b.wait();          // S3                 b.wait();
  start();           // doar seniorul    }
  V(mutex);          // S4: următoarea echipă
}
```
]

== Pipeline în trei etape

#enunt[Un fir `Cititor` produce N elemente. T fire `Procesor` iau elemente, le prelucrează și le dau mai departe. Un fir `Scriitor` le scrie. Între etape sunt două buffere circulare de câte K locuri. Toate firele trebuie să se termine la final.]

#solutie[
#probleme(
  [în fiecare buffer: nu iei din gol, nu pui în plin;],
  [mai mulți procesori iau din primul buffer și pun în al doilea simultan (indicii `prim`, `ultim`);],
  [terminarea: procesorii nu știu câte elemente vor primi.],
)

Două instanțe de producător–consumator și *„pastile otrăvite”*: după cele N elemente, cititorul pune T valori speciale `STOP`. Un procesor care primește `STOP` îl dă mai departe și se oprește. Scriitorul se oprește după T de `STOP`.

```c
// pentru fiecare buffer b ∈ {1, 2}: buf_b[K], prim_b, ultim_b,
// sem gol_b = K, plin_b = 0, mutexP_b = 1, mutexC_b = 1;
pune(b, x)  { P(gol_b); P(mutexP_b); buf_b[ultim_b] = x; ultim_b = (ultim_b + 1) % K; V(mutexP_b); V(plin_b); }
ia(b)       { P(plin_b); P(mutexC_b); x = buf_b[prim_b]; prim_b = (prim_b + 1) % K; V(mutexC_b); V(gol_b); return x; }

process Cititor {
  for (i = 1; i <= N; i++) pune(1, citeste(i));
  for (k = 1; k <= T; k++) pune(1, STOP);     // câte o „pastilă” pentru fiecare procesor
}

process Procesor[j = 1 to T] {
  while (true) {
    x = ia(1);
    if (x == STOP) { pune(2, STOP); break; }  // o dau mai departe și mă opresc
    pune(2, prelucreaza(x));
  }
}

process Scriitor {
  int stopuri = 0;
  while (stopuri < T) {                       // mă opresc după T pastile
    x = ia(2);
    if (x == STOP) stopuri++;
    else scrie(x);
  }
}
```
]

== Tabelă de dispersie cu cititori și scriitori

#enunt[O tabelă de dispersie cu B bucket-uri (liste). Fire care fac `get(k)` (citesc bucket-ul `h(k)`) și fire care fac `put(k, v)` (modifică bucket-ul `h(k)`). Oricâte `get` pe același bucket simultan; un `put` exclusiv pe bucket-ul lui; operațiile pe bucket-uri diferite complet independente.]

#solutie[
#probleme(
  [`put` și orice altă operație pe același bucket simultan;],
  [`get`-urile pe același bucket trebuie să poată rula împreună;],
  [bucket-urile diferite nu au voie să se blocheze reciproc (granularitate).],
)

Cititori–scriitori, câte o instanță pentru fiecare bucket:

```c
int cititori[B] = {0};
sem mutexC[B] = {1, ...}, bucketLiber[B] = {1, ...};

get(k) { b = h(k);
  P(mutexC[b]); cititori[b]++; if (cititori[b] == 1) P(bucketLiber[b]); V(mutexC[b]);
  v = cauta(b, k);
  P(mutexC[b]); cititori[b]--; if (cititori[b] == 0) V(bucketLiber[b]); V(mutexC[b]);
  return v; }

put(k, v) { b = h(k);
  P(bucketLiber[b]); insereazaSauActualizeaza(b, k, v); V(bucketLiber[b]); }
```
]

== Transferuri bancare

#enunt[M conturi, N fire. Fiecare fir are o listă de transferuri `(din, in, suma)`. Un transfer trebuie să fie atomic (nimeni nu vede banii „pe drum”). Transferurile între perechi de conturi disjuncte trebuie să ruleze în paralel. La final firul 1 afișează soldurile și totalul (care trebuie să rămână constant).]

#solutie[
#probleme(
  [două transferuri care ating același cont simultan (cursă pe sold);],
  [blocajul la luarea a două mutex-uri (A ia `m[0]` și așteaptă `m[1]`, B invers);],
  [afișarea după toate transferurile.],
)

```c
sem m[M] = {1, ..., 1};
sem countMutex = 1, done = 0; int count = 0;

process Fir[tid = 1 to N] {
  for (Transfer t in listaMea) {
    a = min(t.din, t.in); b = max(t.din, t.in);
    P(m[a]); P(m[b]);            // S2: mereu în ordinea crescătoare a id-urilor
    sold[t.din] -= t.suma;
    sold[t.in]  += t.suma;
    V(m[b]); V(m[a]);
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); afiseaza(sold); }
}
```

#verificat[Cu mutex-urile luate „în ordinea transferului” (`m[din]`, apoi `m[in]`), simulatorul găsește blocajul pentru transferurile 0 → 1 și 1 → 0.]
]
