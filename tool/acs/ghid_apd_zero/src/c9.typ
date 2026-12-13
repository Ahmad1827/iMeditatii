#import "tpl.typ": *

= Antrenament: probleme medii (nivelul testului)

Fiecare problemă de aici are nivelul Exemplului 1 sau al Problemei 2 din Exemplul 2. Dă-ți 20–25 de minute pe problemă. Scrie *lista problemelor de sincronizare*, apoi codul comentat.

== Lista înlănțuită construită în paralel

#p1
N fire construiesc împreună o listă simplu înlănțuită. Fiecare fir primește perechi `(id, dupa)`: nodul `id` trebuie pus *imediat după* nodul `dupa`. Capul listei (nodul 0) există deja. După același nod se pot insera oricâte noduri. La final un fir afișează lista. Fără barieră, fără busy-waiting, cu concurență maximă.

#probleme(
  [inserarea după un nod care nu a fost încă creat;],
  [două inserări în același timp după *același* nod: amândouă citesc același `next`, iar una se pierde;],
  [afișarea după ce au terminat toate firele, fără să le blocheze pe celelalte.],
)

#p2
```c
sem creat[M];                             @@ S1: câte un semafor pe nod: „nodul există”.
sem countMutex = 1, done = 0;             @@ S3: „ultimul anunță”.
int count = 0;
// în fiecare Nod:  sem m;  (mutex-ul nodului, pus pe 1 în constructor)

// Inițializare, înainte să pornească firele
creat[0] = 1;                             @@ Capul există: un jeton.
for (i = 1; i < M; i++) creat[i] = 0;     @@ Celelalte noduri încă nu.
head->m = 1;

process Fir[tid = 1 to N] {
    for (Pereche p in listaMea) {
        Nod *nou = new Nod(p.id);         @@ Nod complet: `next = NULL`, `m = 1`. E doar al meu deocamdată.
        P(creat[p.dupa]);                 @@ S1: aștept să existe nodul `dupa`…
        V(creat[p.dupa]);                 @@^ …și pun jetonul înapoi (turnichet): oricâți pot insera după el.
        Nod *d = find(head, p.dupa);
        P(d->m);                          @@ S2: doar eu modific `d->next` acum.
        nou->next = d->next;              @@ Noul nod arată spre vechiul succesor…
        d->next = nou;                    @@^ …și `d` arată spre noul nod.
        V(d->m);
        V(creat[p.id]);                   @@ S1: nodul meu există.
    }
    P(countMutex);                        @@ S3
    count = count + 1;
    if (count == N) V(done);
    V(countMutex);
    if (tid == 1) {
        P(done);
        afiseazaLista(head);
    }
}
```

#p4
#idee[*Diferența față de Exemplul 1:* acolo un nod are cel mult 2 fii, deci `V` de 2 ori. Aici după același nod pot veni oricâte inserări, deci *turnichet*: creatorul face `V` o dată, iar fiecare face `P` și apoi `V`.]
#idee[Inserarea modifică doar `d->next` (nodul nou e încă doar al tău). De aceea ajunge mutex-ul lui `d`, nu și al succesorului. Dacă ar exista și ștergeri, ar trebui blocate ambele noduri vecine, în ordinea din listă (de la cap spre coadă), ca să nu apară blocaje.]

== Arbore binar de căutare construit în paralel

#p1
N fire inserează fiecare o listă de valori într-un arbore binar de căutare. Rădăcina, cu valoarea 50, există deja. La final un fir afișează arborele în inordine. Două inserări în subarbori diferiți trebuie să poată rula în același timp.

#probleme(
  [două fire găsesc același loc liber (același fiu `NULL`), iar unul șterge inserarea celuilalt;],
  [un fir trece printr-un nod în timp ce altul îl modifică;],
  [afișarea după toate inserările.],
)

*Ideea: blocarea „mână peste mână”.* Cobori în arbore ținând *mereu* mutex-ul nodului în care ești. Iei mutex-ul copilului *înainte* să-l eliberezi pe al părintelui. Ții cel mult două mutex-uri, mereu de sus în jos, deci nu apare blocaj. Firele care merg în subarbori diferiți se despart după primele niveluri.

#p2
```c
// în fiecare Nod: sem m;  (pus pe 1 în constructor)
sem countMutex = 1, done = 0;             @@ S3
int count = 0;

process Fir[tid = 1 to N] {
    for (x in valorileMele) {
        Nod *nou = new Nod(x);            @@ Nod complet, doar al meu deocamdată.
        Nod *cur = root;                  @@ Încep de la rădăcină…
        P(cur->m);                        @@^ …și o blochez.
        while (true) {
            if (x < cur->val) {           @@ Valoarea mea merge la stânga.
                if (cur->left == NULL) {  @@ S1: locul e liber și doar eu îl văd acum (țin `cur->m`):
                    cur->left = nou;      @@^ leg nodul…
                    V(cur->m);            @@^ …eliberez părintele…
                    break;                @@^ …și am terminat cu valoarea asta.
                }
                Nod *urm = cur->left;     @@ Altfel cobor la stânga.
                P(urm->m);                @@ S2: iau întâi copilul…
                V(cur->m);                @@^ …abia apoi eliberez părintele.
                cur = urm;
            } else {                      @@ La dreapta: exact la fel.
                if (cur->right == NULL) {
                    cur->right = nou;
                    V(cur->m);
                    break;
                }
                Nod *urm = cur->right;
                P(urm->m);
                V(cur->m);
                cur = urm;
            }
        }
    }
    P(countMutex);                        @@ S3
    count = count + 1;
    if (count == N) V(done);
    V(countMutex);
    if (tid == 1) {
        P(done);
        print_inorder(root);
    }
}
```

#p4
#capcana[Dacă eliberezi părintele *înainte* să iei copilul, alt fir poate lega între timp un nod nou exact unde ai văzut `NULL`. Un singur mutex pe tot arborele e corect, dar serializat: 0 puncte.]
#precizat[Ghidul vechi scria coborârea cu un pointer la pointer (`Nod **fiu`). Aici e scrisă cu două ramuri, stânga și dreapta. Face exact același lucru, dar e mai ușor de citit.]

== Task-uri cu dependențe (graf aciclic)

#p1
M task-uri, numerotate 0 … M − 1. Fiecare task t are o listă de predecesori, `pred[t]`: t poate porni doar după ce s-au terminat toți. N fire primesc fiecare o listă de task-uri de executat (ordonate astfel încât să nu apară blocaje). Un task poate fi predecesor pentru oricâte alte task-uri. La final firul 1 afișează „gata”.

#probleme(
  [un task pornește înainte să se termine un predecesor (oricare fir l-ar executa);],
  [un task terminat poate fi așteptat de oricâte task-uri (semnalul trebuie să rămână valabil);],
  [afișarea finală, după toate task-urile.],
)

#p2
```c
sem terminat[M];                          @@ S1: „task-ul t s-a terminat”.
for (t = 0; t < M; t++) terminat[t] = 0;  @@^ La început, niciunul.
sem countMutex = 1, done = 0;             @@ S3
int count = 0;

process Fir[tid = 1 to N] {
    for (t in taskurileMele) {
        for (p in pred[t]) {
            P(terminat[p]);               @@ S1: aștept predecesorul p…
            V(terminat[p]);               @@^ S2: …și las semnalul pentru ceilalți (turnichet).
        }
        executa(t);
        V(terminat[t]);                   @@ Anunț că t s-a terminat.
    }
    P(countMutex);                        @@ S3
    count = count + 1;
    if (count == N) V(done);
    V(countMutex);
    if (tid == 1) {
        P(done);
        print("gata");
    }
}
```

*Variantă cu numărare exactă.* Dacă știi `nrSucc[t]` (câte task-uri depind de t), creatorul face `V` de exact atâtea ori, iar cei care așteaptă fac doar `P`, ca la Exemplul 1 cu cei 2 fii:

```c
sem terminat[M];
for (t = 0; t < M; t++) terminat[t] = 0;
sem countMutex = 1, done = 0;
int count = 0;

process Fir[tid = 1 to N] {
    for (t in taskurileMele) {
        for (p in pred[t]) P(terminat[p]);                  @@ Doar `P`: fiecare succesor își ia jetonul lui și nu-l pune înapoi.
        executa(t);
        for (k = 1; k <= nrSucc[t]; k++) V(terminat[t]);    @@ Câte un jeton pentru fiecare succesor al lui t.
    }
    P(countMutex);
    count = count + 1;
    if (count == N) V(done);
    V(countMutex);
    if (tid == 1) {
        P(done);
        print("gata");
    }
}
```

#p4
#capcana[Doar `P(terminat[p])` fără `V` și cu un singur `V` de la creator: dacă p are doi succesori, al doilea așteaptă pentru totdeauna.]

== Podul cu sens unic

#p1
Un pod îngust. Mașinile vin din Nord și din Sud. Pe pod pot fi cel mult 3 mașini odată, *toate în același sens*. Un șir lung de mașini dintr-un sens nu are voie să le blocheze la nesfârșit pe cele din sensul opus.

#probleme(
  [mașini în sensuri opuse în același timp pe pod;],
  [mai mult de 3 mașini pe pod;],
  [înfometarea unui sens.],
)

E baia unisex (5.2) cu alte nume: un *lightswitch pe sens* (prima mașină dintr-un sens „ocupă” podul, ultima îl eliberează), un *multiplex de 3* pe sens și un *turnichet* comun.

#p2
```c
sem turnichet = 1;                    @@ S3: cine așteaptă podul ține turnichetul.
sem podLiber = 1;                     @@ S1: 1 = podul e gol.
sem locuriN = 3, locuriS = 3;         @@ S2: cel mult 3 pe sens.
int peN = 0, peS = 0;                 @@ Lightswitch-urile: câte mașini din fiecare sens sunt pe pod.
sem mutexN = 1, mutexS = 1;           @@^ și mutex-urile lor.

process MasinaNord {
    P(turnichet);                     @@ S3
    P(mutexN);
    peN = peN + 1;
    if (peN == 1) P(podLiber);        @@ S1: prima mașină din Nord ocupă podul.
    V(mutexN);
    V(turnichet);
    P(locuriN);                       @@ S2
    traverseaza();
    V(locuriN);
    P(mutexN);
    peN = peN - 1;
    if (peN == 0) V(podLiber);        @@ Ultima din Nord eliberează podul.
    V(mutexN);
}

process MasinaSud {                   @@ La fel, cu `peS`, `mutexS`, `locuriS`.
    P(turnichet);
    P(mutexS);
    peS = peS + 1;
    if (peS == 1) P(podLiber);
    V(mutexS);
    V(turnichet);
    P(locuriS);
    traverseaza();
    V(locuriS);
    P(mutexS);
    peS = peS - 1;
    if (peS == 0) V(podLiber);
    V(mutexS);
}
```

#p4
#corectat[Ghidul vechi scria doar `MasinaNord`, cu „`MasinaSud` e simetrică”. Aici sunt amândouă.]
#capcana[Pune `P(locuriN)` *după* lightswitch. Dacă iei locul înainte, ții un loc „pe pod” cât încă aștepți la turnichet: alte mașini din sensul tău așteaptă un loc pe care nu-l folosește nimeni. Nu e blocaj, dar pierzi concurență.]

== Echipe: 1 senior + 2 juniori

#p1
Fire `Senior` și fire `Junior`. O echipă are exact 1 senior și 2 juniori. Fiecare membru apelează `join()`. După ce *toți 3* au apelat `join()`, seniorul (doar el) apelează `start()`. Echipa următoare începe să se formeze abia după `start()`-ul echipei curente. Se pot folosi semafoare și bariere.

#probleme(
  [contoarele de seniori și juniori care așteaptă sunt partajate;],
  [un fir așteaptă până există ceilalți doi membri ai echipei;],
  [`start()` după ce au terminat toți 3 `join()`;],
  [echipele nu se amestecă: următoarea abia după `start()`.],
)

#p2
E structura de la H#sub[2]O. Seniorul joacă rolul oxigenului: el eliberează mutex-ul, după `start()`.

```c
int seniori = 0, juniori = 0;         @@ S1: câți așteaptă din fiecare tip.
sem mutex = 1;                        @@ S1, S4: ținut cât se formează echipa.
sem coadaS = 0, coadaJ = 0;           @@ S2: cozile.
Bariera b(3);                         @@ S3: toți 3 au terminat `join()`.

process Senior {
    P(mutex);
    seniori = seniori + 1;
    if (juniori >= 2) {               @@ Sunt 2 juniori: formez echipa.
        V(coadaS);                    @@^ Un senior (eu)…
        V(coadaJ);                    @@^ …și 2 juniori.
        V(coadaJ);                    @@^
        seniori = seniori - 1;        @@^ Îi scot eu din numărătoare.
        juniori = juniori - 2;        @@^ Nu eliberez mutex-ul.
    } else {
        V(mutex);                     @@ Nu se poate încă: eliberez și aștept.
    }
    P(coadaS);                        @@ S2
    join();
    b.wait();                         @@ S3: aștept să termine `join()` toți 3.
    start();                          @@ Doar seniorul.
    V(mutex);                         @@ S4: abia acum se poate forma echipa următoare.
}

process Junior {
    P(mutex);
    juniori = juniori + 1;
    if (juniori >= 2 && seniori >= 1) {   @@ Cu mine sunt 2 juniori și există un senior: formez echipa.
        V(coadaS);                    @@^
        V(coadaJ);                    @@^
        V(coadaJ);                    @@^
        seniori = seniori - 1;        @@^
        juniori = juniori - 2;        @@^
    } else {
        V(mutex);
    }
    P(coadaJ);
    join();
    b.wait();                         @@ Juniorul nu eliberează mutex-ul: îl eliberează seniorul.
}
```

#p4
#capcana[Dacă și juniorii ar face `V(mutex)`, ar fi 3 „chei” pe echipă și s-ar putea forma mai multe echipe deodată.]

== Pipeline în trei etape

#p1
Un fir `Cititor` produce N elemente. T fire `Procesor` iau elemente, le prelucrează și le dau mai departe. Un fir `Scriitor` le scrie. Între etape sunt două buffere circulare de câte K locuri. Toate firele trebuie să se termine la final.

#probleme(
  [în fiecare buffer: nu iei din gol, nu pui în plin;],
  [mai mulți procesori iau din primul buffer și pun în al doilea în același timp (indicii `prim`, `ultim`);],
  [terminarea: procesorii nu știu câte elemente vor primi.],
)

*Ideea.* Două producător–consumator (3.1), plus *„pastile otrăvite”*: după cele N elemente, cititorul pune T valori speciale `STOP`. Un procesor care primește `STOP` îl dă mai departe și se oprește. Scriitorul se oprește după T de `STOP`.

#p2
```c
// două buffere, numerotate 0 și 1; fiecare cu datele lui
typeT buf[2][K];                          @@ `buf[0]` e între Cititor și Procesori; `buf[1]` între Procesori și Scriitor.
int prim[2], ultim[2];                    @@ Capetele fiecărui buffer.
sem gol[2], plin[2];                      @@ S1: locuri libere / elemente, pentru fiecare buffer.
sem mutexP[2], mutexC[2];                 @@ S2: un mutex pe fiecare capăt al fiecărui buffer.
for (b = 0; b < 2; b++) {                 @@ Inițializare, înainte de fire.
    prim[b] = 0; ultim[b] = 0;
    gol[b] = K; plin[b] = 0;
    mutexP[b] = 1; mutexC[b] = 1;
}

pune(b, x) {                              @@ Producătorul din 3.1, pentru bufferul b.
    P(gol[b]);                            @@^ Aștept un loc liber.
    P(mutexP[b]);
    buf[b][ultim[b]] = x;
    ultim[b] = (ultim[b] + 1) % K;
    V(mutexP[b]);
    V(plin[b]);                           @@ Un element în plus.
}

typeT ia(b) {                             @@ Consumatorul din 3.1, pentru bufferul b.
    P(plin[b]);                           @@^ Aștept un element.
    P(mutexC[b]);
    typeT x = buf[b][prim[b]];
    prim[b] = (prim[b] + 1) % K;
    V(mutexC[b]);
    V(gol[b]);                            @@ Un loc liber în plus.
    return x;
}

process Cititor {
    for (i = 1; i <= N; i++) pune(0, citeste(i));   @@ Cele N elemente.
    for (k = 1; k <= T; k++) pune(0, STOP);         @@ S3: câte o „pastilă” pentru fiecare procesor.
}

process Procesor[j = 1 to T] {
    while (true) {
        typeT x = ia(0);
        if (x == STOP) {                  @@ S3: am primit pastila:
            pune(1, STOP);                @@^ o dau mai departe
            break;                        @@^ și mă opresc.
        }
        pune(1, prelucreaza(x));
    }
}

process Scriitor {
    int stopuri = 0;
    while (stopuri < T) {                 @@ S3: mă opresc după T pastile (câte una de la fiecare procesor).
        typeT x = ia(1);
        if (x == STOP) stopuri = stopuri + 1;
        else scrie(x);
    }
}
```

#p4
#corectat[Ghidul vechi scria bufferele cu indici în nume (`gol_b`, `buf_b`) și funcțiile pe un singur rând. Aici sunt vectori cu două poziții, cu inițializarea scrisă întreagă.]
#capcana[O singură pastilă `STOP` pentru T procesori: unul se oprește, ceilalți T − 1 dorm pentru totdeauna în `ia(0)`.]

== Tabelă de dispersie cu cititori și scriitori

#p1
O tabelă de dispersie cu B bucket-uri (liste). Fire care fac `get(k)` (citesc bucket-ul `h(k)`) și fire care fac `put(k, v)` (modifică bucket-ul `h(k)`). Oricâte `get` pe același bucket odată; un `put` e singur pe bucket-ul lui; operațiile pe bucket-uri diferite sunt complet independente.

#probleme(
  [`put` și orice altă operație pe același bucket în același timp;],
  [`get`-urile pe același bucket trebuie să poată rula împreună;],
  [bucket-urile diferite nu au voie să se blocheze unul pe altul.],
)

#p2
Cititori–scriitori (varianta 1), câte o instanță pentru fiecare bucket:

```c
int cititori[B];                          @@ Câte `get` sunt acum pe fiecare bucket.
sem mutexC[B];                            @@ Protejează `cititori[b]`.
sem bucketLiber[B];                       @@ S1: 1 = nimeni pe bucket.
for (b = 0; b < B; b++) {                 @@ S3: câte un set pentru fiecare bucket.
    cititori[b] = 0; mutexC[b] = 1; bucketLiber[b] = 1;
}

typeV get(k) {
    int b = h(k);                         @@ Bucket-ul cheii.
    P(mutexC[b]);
    cititori[b] = cititori[b] + 1;
    if (cititori[b] == 1) P(bucketLiber[b]);   @@ S2: primul cititor ocupă bucket-ul pentru cititori.
    V(mutexC[b]);
    typeV v = cauta(b, k);                @@ Oricâte `get` pe bucket aici.
    P(mutexC[b]);
    cititori[b] = cititori[b] - 1;
    if (cititori[b] == 0) V(bucketLiber[b]);   @@ Ultimul îl eliberează.
    V(mutexC[b]);
    return v;
}

put(k, v) {
    int b = h(k);
    P(bucketLiber[b]);                    @@ S1: singur pe bucket.
    insereazaSauActualizeaza(b, k, v);
    V(bucketLiber[b]);
}
```

#p4
#capcana[Un singur `bucketLiber` pentru toată tabela ar serializa `put`-uri pe bucket-uri diferite: pierzi concurență (S3).]

== Transferuri bancare

#p1
M conturi, N fire. Fiecare fir are o listă de transferuri `(din, in, suma)`. Un transfer trebuie să fie atomic: nimeni nu vede banii „pe drum”. Transferurile între perechi de conturi diferite trebuie să ruleze în paralel. La final firul 1 afișează soldurile și totalul (care trebuie să rămână același).

#probleme(
  [două transferuri care ating același cont în același timp (cursă pe sold);],
  [blocajul la luarea a două mutex-uri (A ia `m[0]` și așteaptă `m[1]`, B invers);],
  [afișarea după toate transferurile.],
)

#p2
```c
sem m[M];                                 @@ S1: câte un mutex pe cont.
for (i = 0; i < M; i++) m[i] = 1;
sem countMutex = 1, done = 0;             @@ S3
int count = 0;

process Fir[tid = 1 to N] {
    for (Transfer t in listaMea) {
        int a = min(t.din, t.in);         @@ S2: aflu care cont are numărul mai mic (`a`) și care pe cel mai mare (`b`).
        int b = max(t.din, t.in);         @@^
        P(m[a]);                          @@ S2: iau întâi mutex-ul cu numărul mai mic.
        P(m[b]);
        sold[t.din] = sold[t.din] - t.suma;   @@ S1: țin ambele conturi: nimeni nu vede banii „pe drum”.
        sold[t.in] = sold[t.in] + t.suma;     @@^
        V(m[b]);
        V(m[a]);
    }
    P(countMutex);                        @@ S3
    count = count + 1;
    if (count == N) V(done);
    V(countMutex);
    if (tid == 1) {
        P(done);
        afiseaza(sold);
    }
}
```

#p4
#verificat[Cu mutex-urile luate „în ordinea transferului” (`m[din]`, apoi `m[in]`), simulatorul găsește blocajul pentru transferurile 0 → 1 și 1 → 0.]
#capcana[Un singur mutex pentru toate conturile e corect, dar serializat: 0 puncte.]
