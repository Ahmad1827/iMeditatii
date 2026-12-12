#import "tpl.typ": *

= Completări: variantele din carte rămase

Capitolele 3–5 au tratat aceste probleme doar în câteva rânduri. Aici le ai cu enunț, problemele de sincronizare și pseudocod complet, comentat. Ca restul ghidului, fiecare soluție a fost rulată în mii de întrețeseri aleatoare. Prioritatea pentru test: *frizeria FIFO* (tiparul „un semafor pentru fiecare fir” poate apărea în orice problemă care cere „în ordinea sosirii”), apoi Modus Hall. Hilzer, Morris și vagoanele multiple sunt prea lungi pentru 45 de minute ca problemă întreagă, dar ideile lor apar ca bucăți.

== Frizeria FIFO (5.3)

*Enunț.* Frizeria din secțiunea 4.2 a ghidului (un frizer, n locuri; cine găsește frizeria plină pleacă), cu o cerință în plus: *clienții sunt tunși în ordinea în care au intrat*.

#probleme(
  [contorul de clienți e modificat de mai multe fire;],
  [frizerul doarme cât nu e niciun client;],
  [clienții trebuie serviți *în ordinea sosirii*;],
  [clientul nu pleacă înainte ca frizerul să termine (și frizerul nu ia alt client cât cel tuns e încă pe scaun).],
)

*De ce nu merge frizeria obișnuită.* Acolo toți clienții așteaptă la *același* semafor `frizer`. La `V(frizer)` se trezește *un* client oarecare: semafoarele nu promit ordinea FIFO (capitolul 1). Simulatorul găsește imediat o întrețesere în care al treilea client e tuns înaintea primului.

*Ideea.* Fiecare client are *semaforul lui*, `eu[i]`, inițializat cu 0. Sub mutex, clientul își pune id-ul într-o coadă. Frizerul scoate id-ul din capul cozii și face `V(eu[id])`: trezește exact clientul care a venit primul.

```c
int clienti = 0;              // câți sunt în frizerie (pe scaun + în așteptare)
coada<int> coada;             // id-urile clienților care așteaptă, în ordinea sosirii
sem mutex = 1;                // S1: protejează clienti și coada
sem client = 0;               // S2: frizerul doarme până vine cineva
sem eu[M] = {0, ..., 0};      // S3: semaforul propriu al fiecărui client
sem clientGata = 0, frizerGata = 0;   // S4: rendezvous la sfârșitul tunsului

process Client[i = 0 to M - 1] {
  P(mutex);
  if (clienti == n) { V(mutex); pleaca(); return; }   // plin: pleacă netuns
  clienti++;
  coada.push(i);              // S3: îmi iau locul la coadă sub mutex
  V(mutex);
  V(client);                  // S2: trezesc frizerul
  P(eu[i]);                   // S3: aștept să fiu chemat EU, nu oricine
  seTunde();
  V(clientGata); P(frizerGata);   // S4
  P(mutex);
  clienti--;
  V(mutex);
}

process Frizer {
  while (true) {
    P(client);                // S2: aștept un client
    P(mutex);
    int id = coada.pop();     // S3: cel care așteaptă de cel mai mult timp
    V(mutex);
    V(eu[id]);                // îl chem exact pe el
    tunde();
    P(clientGata); V(frizerGata);   // S4
  }
}
```

#regula(t: "Tiparul de reținut: coada de semafoare.")[Când enunțul cere „în ordinea sosirii” (FIFO), nu lăsa firele să aștepte la un semafor comun. Fiecare fir are `sem eu[i] = 0`. Își pune id-ul într-o coadă sub mutex și face `P(eu[i])`. Cel care eliberează scoate primul id din coadă (tot sub mutex) și face `V(eu[id])`. Așa construiești, din semafoare slabe, un semafor FIFO.]

#capcana[Nu face `P(eu[i])` *în interiorul* mutexului: frizerul ar avea nevoie de mutex ca să te scoată din coadă, deci blocaj. Pune id-ul în coadă, eliberează mutexul, *apoi* așteaptă.]

#verificat[Simulatorul a rulat soluția cu 4 locuri și 7 clienți: ordinea tunderii e mereu ordinea intrării. Varianta cu un singur semafor comun pierde ordinea chiar din prima întrețesere.]

== Frizeria lui Hilzer (5.4)

*Enunț.* O frizerie cu *3 frizeri* și 3 scaune, o *canapea cu 4 locuri* și loc de stat în picioare. Încap în total *20 de clienți*; al 21-lea pleacă. Un client nou se așază pe canapea dacă e loc, altfel stă în picioare. Când se eliberează un loc pe canapea, îl ia *cel care stă în picioare de cel mai mult timp*. Când un frizer e liber, îl cheamă pe *cel care stă pe canapea de cel mai mult timp*. Există *o singură casă de marcat*: doar un frizer încasează la un moment dat. Clientul pleacă după ce primește chitanța.

#probleme(
  [cel mult 20 în frizerie (contor sub mutex);],
  [cel mult 4 pe canapea, ocupată *în ordinea sosirii*;],
  [frizerii cheamă clienții de pe canapea *în ordinea în care s-au așezat*;],
  [frizerul doarme cât nu e nimeni pe canapea;],
  [clientul se ridică abia când e chemat, plătește abia după tuns și pleacă abia după chitanță;],
  [o singură încasare odată (casa de marcat).],
)

*Ideea.* Sunt două cozi FIFO, deci tiparul de la frizeria FIFO de două ori: `asteaptaCanapea` (cei în picioare) și `asteaptaScaun` (cei de pe canapea), cu câte un semafor propriu pe client (`canapea[i]`, `scaun[i]`). Locul de pe canapea se dă prin *pasarea ștafetei*: cine se ridică îl dă direct primului din picioare. Așa nu poate „sări” peste coadă un client abia venit.

```c
int clienti = 0, peCanapea = 0;
coada<int> asteaptaCanapea, asteaptaScaun;
sem mutex = 1;                      // S1–S3: contoarele și cozile
sem clientPeCanapea = 0;            // S4: câți clienți așteaptă pe canapea
sem casa = 1;                       // S6: casa de marcat
sem canapea[M] = {0, ...}, scaun[M] = {0, ...};      // S2, S3: semafoare proprii
sem tuns[M] = {0, ...}, plata[M] = {0, ...}, chitanta[M] = {0, ...};   // S5

process Client[i = 0 to M - 1] {
  P(mutex);
  if (clienti == 20) { V(mutex); pleaca(); return; }  // S1: plin
  clienti++;
  if (peCanapea < 4) {              // S2: e loc liber (și deci nimeni în picioare)
    peCanapea++;
    asteaptaScaun.push(i);          // S3: m-am așezat: intru la coada pentru scaun
    V(mutex);
  } else {
    asteaptaCanapea.push(i);        // S2: stau în picioare, la rând
    V(mutex);
    P(canapea[i]);                  // cine se ridică îmi dă locul (și mă pune la coadă)
  }
  stauPeCanapea();
  V(clientPeCanapea);               // S4: anunț frizerii
  P(scaun[i]);                      // S3: aștept să mă cheme un frizer
  P(mutex);                         // mă ridic: dau locul mai departe
  if (!asteaptaCanapea.empty()) {
    int j = asteaptaCanapea.pop();  // S2: primul din picioare
    asteaptaScaun.push(j);          // el s-a așezat acum
    V(canapea[j]);                  // ștafeta: locul trece direct la el
  } else {
    peCanapea--;                    // nimeni în picioare: locul rămâne liber
  }
  V(mutex);
  stauPeScaun();
  P(tuns[i]);                       // S5: aștept să termine tunsul
  V(plata[i]);                      // plătesc
  P(chitanta[i]);                   // S5: pleacă doar cu chitanța
  P(mutex);
  clienti--;                        // S1
  V(mutex);
}

process Frizer[f = 1 to 3] {
  while (true) {
    P(clientPeCanapea);             // S4: dorm până e cineva pe canapea
    P(mutex);
    int j = asteaptaScaun.pop();    // S3: cel așezat de cel mai mult timp
    V(mutex);
    V(scaun[j]);                    // îl chem
    tunde();
    V(tuns[j]);
    P(plata[j]);                    // S5: aștept să plătească
    P(casa);                        // S6: o singură încasare odată
    incaseaza();
    V(casa);
    V(chitanta[j]);
  }
}
```

*Detalii care contează.*
- Dacă `peCanapea < 4`, coada `asteaptaCanapea` e sigur goală: un loc eliberat cât stă cineva în picioare nu se mai eliberează (`peCanapea` nu scade), ci trece prin ștafetă. De aceea un client nou nu poate lua locul unuia care așteaptă.
- `asteaptaScaun.push` se face *în același mutex* în care clientul primește locul pe canapea. Ordinea la scaune e deci exact ordinea așezării pe canapea.
- Frizerul care a tuns încasează tot el (cu semafoare nu poți aștepta „ori un client nou, ori o plată” în același timp). Casa de marcat e un mutex obișnuit.
- Plata e legată de clientul tuns (`plata[j]`, `chitanta[j]`), deci un frizer nu poate încasa de la clientul altui frizer.

#verificat[Rulată cu 20 de locuri, canapea de 4, 3 frizeri și 24 de clienți (și cu 6 / 2 / 2 / 9): canapeaua nu are niciodată peste 4 oameni, niciodată două încasări deodată, ordinea la canapea și la scaune e mereu ordinea sosirii, nimic nu se blochează.]

== Modus Hall (6.4)

*Enunț.* Două tabere de studenți, *heathens* și *prudes*, traversează o pajiște. Pe pajiște nu au voie simultan membri ai ambelor tabere. Pajiștea „aparține” taberei care o folosește. Când cealaltă tabără devine *mai numeroasă* (cei care așteaptă sunt mai mulți decât cei de pe pajiște), nu mai intră nimeni nou din tabăra care o deține. Ultimul care iese predă pajiștea și intră *toți* cei care așteaptă din cealaltă tabără.

#probleme(
  [nu au voie simultan pe pajiște membri ai ambelor tabere;],
  [contoarele (pe pajiște, în așteptare) și starea sunt modificate de toți;],
  [când cealaltă tabără e majoritară, tabăra curentă nu mai lasă oameni noi să intre („majoritatea câștigă”);],
  [ultimul care iese trebuie să-i lase să intre pe toți cei care așteaptă din cealaltă tabără.],
)

*Ideea.* O *mașină de stări sub un mutex*. Starea e una dintre `NEUTRU`, `H` (pajiștea e a heathens), `P` (a prudes), `SPRE_H` (heathens au devenit majoritari; prudes de pe pajiște termină, dar nu mai intră alții), `SPRE_P`. Fiecare fir decide sub mutex: intră direct sau se pune la coada taberei lui (`coadaH` / `coadaP`, inițializate cu 0). Cine iese ultimul face câte un `V` pentru fiecare om care așteaptă din cealaltă tabără. Este pasarea ștafetei: tot el actualizează și contoarele, în locul lor.

```c
int peH = 0, peP = 0;                 // câți sunt pe pajiște din fiecare tabără
int astH = 0, astP = 0;               // câți așteaptă din fiecare tabără
stare = NEUTRU;                       // NEUTRU, H, P, SPRE_H, SPRE_P
sem mutex = 1;                        // S2: contoarele și starea
sem coadaH = 0, coadaP = 0;           // S1, S4: aici așteaptă fiecare tabără

process Heathen[i = 1 to NH] {        // Prude e simetric (H <-> P)
  P(mutex);
  if (stare == NEUTRU || stare == H) {          // pajiștea e liberă sau a noastră
    stare = H;
    peH++;
    V(mutex);
  } else {                                      // P, SPRE_P sau SPRE_H: aștept
    astH++;
    if (stare == P && astH > peP)               // S3: suntem mai mulți
      stare = SPRE_H;                           //     prudes nu mai intră
    V(mutex);
    P(coadaH);                                  // S4: ultimul prude mă lasă (și m-a numărat în peH)
  }

  traverseaza();

  P(mutex);
  peH--;
  if (peH == 0) {                               // sunt ultimul de pe pajiște
    if (astP > 0) {                             // S4: predau pajiștea
      stare = P;
      peP = astP;                               // îi număr eu pe toți
      for (k = 1; k <= astP; k++) V(coadaP);    // câte un V pentru fiecare
      astP = 0;
      if (astH > peP) stare = SPRE_H;           // între timp am devenit noi majoritari
    } else {
      stare = NEUTRU;
    }
  } else if (stare == H && astP > peH) {        // S3: am plecat eu și ei au devenit mai mulți
    stare = SPRE_P;
  }
  V(mutex);
}
```

#capcana[Nu face `V(coadaP)` o singură dată sperând că „se trezesc toți”: un `V` trezește *un* fir. Și nu scrie `signal(astP)`: la test `signal(n)` cu n ≠ 1 nu e permis. Folosește bucla de `V`-uri.]

#idee[Comparația cu baia unisex (6.2): acolo turnichetul împiedică înfometarea, aici o împiedică regula majorității. Cartea folosește în plus două semafoare `heathenTurn` / `prudeTurn` pe post de turnichet. Versiunea de aici le înlocuiește cu starea `SPRE_…`, verificată sub mutex, și e mai ușor de scris corect pe foaie.]

#verificat[Rulată cu 4 + 4 și cu 2 + 6 studenți, fiecare traversând de mai multe ori: niciodată ambele tabere pe pajiște, nimic blocat, iar la final starea revine la `NEUTRU` cu toate contoarele 0.]

== Mutexul fără înfometare (Morris, 4.3)

*Enunț.* Un mutex obișnuit (`sem m = 1`) permite înfometarea: un fir care așteaptă poate fi depășit la nesfârșit, pentru că `V` poate trezi mereu pe altcineva. Construiește din semafoare *slabe* un mutex la care fiecare fir care așteaptă intră după un număr limitat de depășiri.

#probleme(
  [excludere mutuală în secțiunea critică;],
  [contoarele celor două „camere” sunt modificate de mai multe fire;],
  [un fir care așteaptă nu are voie să fie depășit la nesfârșit.],
)

*Ideea (algoritmul lui Morris).* Două camere de așteptare și două turnichete. Firele se strâng în camera 1. Când turnichetul `t1` se deschide, *toate* trec, unul câte unul, în camera 2. Ultimul care trece închide `t1` și deschide `t2`. Din camera 2 intră pe rând în secțiunea critică. Cât timp se golește camera 2, nimeni nu poate trece din camera 1 în camera 2. Fiecare „val” e servit complet înaintea următorului.

```c
int camera1 = 0, camera2 = 0;
sem mutex = 1;            // S2: protejează camera1 (camera2 e protejată de turnichete)
sem t1 = 1, t2 = 0;       // turnichetele: t1 deschis, t2 închis

process Fir[i = 1 to N] {
  P(mutex);
  camera1++;              // intru în camera 1
  V(mutex);

  P(t1);                  // trec, câte unul, în camera 2
  camera2++;              // doar cine ține t1 modifică camera2 aici
  P(mutex);
  camera1--;
  if (camera1 == 0) {     // am fost ultimul din camera 1
    V(mutex);
    V(t2);                // închid t1 (nu-l dau mai departe), deschid t2
  } else {
    V(mutex);
    V(t1);                // mai vin alții: le țin t1 deschis
  }

  P(t2);                  // S1: din camera 2 intră câte unul
  camera2--;
  sectiuneCritica();
  if (camera2 == 0)
    V(t1);                // valul s-a terminat: redeschid camera 1
  else
    V(t2);                // următorul din camera 2
}
```

*De ce nu înfometează.* Un fir din camera 1 așteaptă cel mult valul curent din camera 2. Odată ce se deschide `t1`, el trece în valul următor, împreună cu toți cei din camera 1. Fiecare fir e deci depășit de cel mult două ori de același alt fir: o dată în valul curent, o dată în valul lui.

#petest[Ca problemă întreagă e puțin probabil la 45 de minute. Ce poate apărea: întrebarea „de ce un mutex obișnuit nu garantează lipsa înfometării?” sau ideea *ultimul trece și deschide pentru ceilalți* (`if (camera1 == 0) V(t2) else V(t1)`). E pasarea ștafetei de la capitolul 2.]

#verificat[Rulat cu 4 fire, fiecare intrând de 3 ori: niciodată două fire în secțiunea critică, nicio blocare, și niciun fir nu e depășit de mai mult de două ori de același alt fir.]

== Roller coaster cu mai multe vagoane (5.8.4)

*Enunț.* Ca la roller coaster (capitolul 4), dar sunt *m vagoane*, fiecare cu C locuri. Doar un vagon se încarcă odată și doar unul se descarcă odată. Vagoanele nu se pot depăși pe șină: se încarcă în ordinea 0, 1, …, m−1, 0, … și se descarcă în aceeași ordine. Cât timp un vagon se încarcă, celelalte pot fi pe traseu.

#probleme(
  [vagonul pleacă doar plin; pasagerii urcă doar în vagonul care se încarcă;],
  [vagoanele se încarcă pe rând, în ordine;],
  [vagoanele se descarcă pe rând, în aceeași ordine;],
  [pasagerul coboară *din vagonul lui*, nu din cel care se descarcă întâmplător;],
  [contoarele de urcați / coborâți sunt modificate de mai mulți pasageri.],
)

*Ideea.* Câte un semafor pe vagon pentru „e rândul tău la încărcare” (`incarcare[i]`) și unul pentru „e rândul tău la descărcare” (`descarcare[i]`). Doar `incarcare[0]` și `descarcare[0]` pornesc cu 1. Vagonul `i` predă rândul cu `V(incarcare[(i + 1) % m])`. Pentru S4 fiecare vagon are *coada lui de coborâre*.

```c
int urcati = 0, coborati = 0;
int vagonCurent;                          // vagonul care se încarcă acum
sem mutex = 1, mutex2 = 1;                // S5
sem coadaUrcare = 0, totiSus = 0, totiJos = 0;
sem coadaCoborare[m] = {0, ..., 0};       // S4: câte o coadă pe vagon
sem incarcare[m] = {1, 0, ..., 0};        // S2: rândul la încărcare
sem descarcare[m] = {1, 0, ..., 0};       // S3: rândul la descărcare

process Vagon[i = 0 to m - 1] {
  while (true) {
    P(incarcare[i]);                      // S2: aștept să-mi vină rândul
    vagonCurent = i;                      // pasagerii află în ce vagon urcă
    for (k = 1; k <= C; k++) V(coadaUrcare);
    P(totiSus);                           // S1: plin
    V(incarcare[(i + 1) % m]);            // S2: următorul vagon poate încărca
    run();
    P(descarcare[i]);                     // S3: aștept să-mi vină rândul
    for (k = 1; k <= C; k++) V(coadaCoborare[i]);   // S4: doar pasagerii MEI
    P(totiJos);
    V(descarcare[(i + 1) % m]);           // S3: următorul vagon poate descărca
  }
}

process Pasager {
  P(coadaUrcare);
  int v = vagonCurent;                    // vagonul meu (nu se schimbă până urcăm toți C)
  board();
  P(mutex);
  urcati++;
  if (urcati == C) { V(totiSus); urcati = 0; }
  V(mutex);
  P(coadaCoborare[v]);                    // S4: cobor doar când se descarcă vagonul MEU
  unboard();
  P(mutex2);
  coborati++;
  if (coborati == C) { V(totiJos); coborati = 0; }
  V(mutex2);
}
```

#capcana[Cu o singură `coadaCoborare` (ca la un vagon) soluția e *greșită*: cât timp un pasager din vagonul 1 încă așteaptă să coboare, cele C `V`-uri ale vagonului 2 îl pot trezi pe el, deci coboară din alt vagon. Simulatorul găsește întrețeserea imediat. Cu mai multe vagoane, coada de coborâre trebuie să fie *per vagon*.]

#idee[`vagonCurent` se poate citi fără mutex: vagonul îl scrie înainte de primul `V(coadaUrcare)` și nu-l schimbă până nu urcă toți C pasagerii (`P(totiSus)`). Următorul vagon nu-l poate suprascrie, pentru că nu are încă `incarcare[(i + 1) % m]`. `totiSus` și `totiJos` pot rămâne comune: se încarcă un singur vagon odată și se descarcă un singur vagon odată.]

#verificat[Rulat cu 3 vagoane de câte 2 locuri și 6 ture: vagoanele se încarcă și se descarcă mereu în ordinea 0, 1, 2, 0, 1, 2, fiecare pleacă plin, iar fiecare pasager coboară din vagonul în care a urcat.]
