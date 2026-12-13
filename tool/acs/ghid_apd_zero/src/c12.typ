#import "tpl.typ": *

= Completări: variantele din carte rămase

Aici sunt problemele pe care capitolele 3–5 le-au atins doar în câteva rânduri. Ordinea de importanță pentru test: *frizeria FIFO* (tiparul „un semafor pentru fiecare fir” poate apărea în orice problemă care cere „în ordinea sosirii”), apoi Modus Hall. Hilzer, Morris și vagoanele multiple sunt prea lungi pentru 45 de minute ca problemă întreagă, dar ideile lor pot apărea ca bucăți.

== Frizeria FIFO (5.3)

#p1
Frizeria din 4.2 (un frizer, n locuri; cine găsește frizeria plină pleacă), cu o cerință în plus: *clienții sunt tunși în ordinea în care au intrat*.

#probleme(
  [contorul de clienți e modificat de mai multe fire;],
  [frizerul doarme cât nu e niciun client;],
  [clienții trebuie serviți *în ordinea sosirii*;],
  [clientul nu pleacă înainte să termine frizerul (și frizerul nu ia alt client cât cel tuns e încă pe scaun).],
)

*De ce nu merge frizeria obișnuită.* Acolo toți clienții dorm la *același* semafor. La `V` se trezește *un* client oarecare: semafoarele nu promit ordinea sosirii. Simulatorul găsește imediat o ordine în care al treilea client e tuns înaintea primului.

*Ideea.* Fiecare client are *semaforul lui*, `eu[i]`, pornit de la 0. Sub mutex, clientul își pune id-ul într-o coadă. Frizerul scoate id-ul din capul cozii și face `V(eu[id])`: îl trezește exact pe cel care a venit primul.

#p2
```c
int clienti = 0;                      @@ S1: câți sunt în frizerie (pe scaun + în așteptare).
coada<int> coada;                     @@ S3: id-urile clienților care așteaptă, în ordinea sosirii.
sem mutex = 1;                        @@ S1: protejează `clienti` și `coada`.
sem client = 0;                       @@ S2: frizerul doarme aici până vine cineva.
sem eu[M];                            @@ S3: semaforul propriu al fiecărui client.
for (i = 0; i < M; i++) eu[i] = 0;    @@^
sem clientGata = 0, frizerGata = 0;   @@ S4: rendezvous la sfârșitul tunsului.

process Client[i = 0 to M - 1] {
    P(mutex);
    if (clienti == n) {               @@ Frizeria e plină:
        V(mutex);                     @@^
        pleaca();                     @@^ plec netuns.
        return;                       @@^
    }
    clienti = clienti + 1;
    coada.push(i);                    @@ S3: îmi iau locul la coadă, sub mutex.
    V(mutex);
    V(client);                        @@ S2: îl trezesc pe frizer.
    P(eu[i]);                         @@ S3: aștept să fiu chemat *eu*, nu oricine.
    seTunde();
    V(clientGata);                    @@ S4: m-am ridicat…
    P(frizerGata);                    @@^ …și aștept să termine frizerul.
    P(mutex);
    clienti = clienti - 1;            @@ Plec: un loc liber în plus.
    V(mutex);
}

process Frizer {
    while (true) {
        P(client);                    @@ S2: aștept un client.
        P(mutex);
        int id = coada.pop();         @@ S3: cel care așteaptă de cel mai mult timp.
        V(mutex);
        V(eu[id]);                    @@ Îl chem exact pe el.
        tunde();
        P(clientGata);                @@ S4
        V(frizerGata);
    }
}
```

#p4
#regula(t: "Tiparul de reținut: coada de semafoare.")[Când enunțul cere „în ordinea sosirii”, nu lăsa firele să doarmă la un semafor comun. Fiecare fir are `sem eu[i] = 0`. Își pune id-ul într-o coadă sub mutex și face `P(eu[i])`. Cel care eliberează scoate primul id din coadă (tot sub mutex) și face `V(eu[id])`. Așa construiești din semafoare obișnuite un semafor care respectă ordinea sosirii.]
#capcana[Nu face `P(eu[i])` *în interiorul* mutex-ului: frizerul are nevoie de mutex ca să te scoată din coadă, deci ar fi blocaj. Pune id-ul în coadă, eliberează mutex-ul, *apoi* dormi.]
#verificat[4 locuri și 7 clienți: ordinea tunderii e mereu ordinea intrării. Varianta cu un singur semafor comun pierde ordinea chiar din prima încercare.]

== Frizeria lui Hilzer (5.4)

#p1
O frizerie cu *3 frizeri*, 3 scaune, o *canapea cu 4 locuri* și loc de stat în picioare. Încap în total *20 de clienți*; al 21-lea pleacă. Cine vine se așază pe canapea dacă e loc, altfel stă în picioare. Un loc eliberat pe canapea îl ia *cel care stă în picioare de cel mai mult timp*. Un frizer liber îl cheamă pe *cel care stă pe canapea de cel mai mult timp*. Există *o singură casă de marcat*. Clientul pleacă după ce primește chitanța.

#probleme(
  [cel mult 20 în frizerie (contor sub mutex);],
  [cel mult 4 pe canapea, ocupată *în ordinea sosirii*;],
  [frizerii cheamă clienții de pe canapea *în ordinea în care s-au așezat*;],
  [frizerul doarme cât nu e nimeni pe canapea;],
  [clientul se ridică abia când e chemat, plătește abia după tuns și pleacă abia după chitanță;],
  [o singură încasare odată (casa de marcat).],
)

*Ideea.* Sunt două cozi care respectă ordinea sosirii, deci tiparul de la frizeria FIFO de două ori: `asteaptaCanapea` (cei în picioare) și `asteaptaScaun` (cei de pe canapea), cu câte un semafor propriu pe client (`canapea[i]`, `scaun[i]`). Locul de pe canapea se dă prin *pasarea ștafetei*: cine se ridică îl dă direct primului din picioare. Așa nu poate „sări” peste coadă un client abia venit.

#p2
```c
int clienti = 0, peCanapea = 0;               @@ S1, S2: câți sunt în frizerie; câți stau pe canapea.
coada<int> asteaptaCanapea, asteaptaScaun;    @@ S2, S3: cine stă în picioare; cine stă pe canapea (în ordine).
sem mutex = 1;                                @@ S1–S3: protejează contoarele și cozile.
sem clientPeCanapea = 0;                      @@ S4: câți clienți așteaptă pe canapea. Frizerii dorm aici.
sem casa = 1;                                 @@ S6: casa de marcat.
sem canapea[M], scaun[M];                     @@ S2, S3: semafoarele proprii ale fiecărui client.
sem tuns[M], plata[M], chitanta[M];           @@ S5: pașii de la final, pentru fiecare client.
for (i = 0; i < M; i++) {                     @@ Inițializare: toate pe 0.
    canapea[i] = 0; scaun[i] = 0;
    tuns[i] = 0; plata[i] = 0; chitanta[i] = 0;
}

process Client[i = 0 to M - 1] {
    P(mutex);
    if (clienti == 20) {                      @@ S1: frizeria e plină:
        V(mutex);                             @@^
        pleaca();                             @@^ plec.
        return;                               @@^
    }
    clienti = clienti + 1;
    if (peCanapea < 4) {                      @@ S2: e loc pe canapea (și deci nu stă nimeni în picioare):
        peCanapea = peCanapea + 1;            @@^ mă așez…
        asteaptaScaun.push(i);                @@^ …și intru la coada pentru scaun.
        V(mutex);
    } else {                                  @@ Nu e loc:
        asteaptaCanapea.push(i);              @@^ stau în picioare, la rând,
        V(mutex);                             @@^
        P(canapea[i]);                        @@^ până îmi dă cineva locul (și mă pune la coada pentru scaun).
    }
    stauPeCanapea();
    V(clientPeCanapea);                       @@ S4: îi anunț pe frizeri.
    P(scaun[i]);                              @@ S3: aștept să mă cheme un frizer.
    P(mutex);                                 @@ Mă ridic de pe canapea: dau locul mai departe.
    if (!asteaptaCanapea.empty()) {           @@ Stă cineva în picioare:
        int j = asteaptaCanapea.pop();        @@^ S2: primul din picioare
        asteaptaScaun.push(j);                @@^ se așază acum (îl pun la coada pentru scaun)
        V(canapea[j]);                        @@^ și îi dau direct locul meu (ștafeta).
    } else {
        peCanapea = peCanapea - 1;            @@ Nu stă nimeni în picioare: locul rămâne liber.
    }
    V(mutex);
    stauPeScaun();
    P(tuns[i]);                               @@ S5: aștept să termine tunsul.
    V(plata[i]);                              @@ Plătesc.
    P(chitanta[i]);                           @@ S5: plec doar cu chitanța.
    P(mutex);
    clienti = clienti - 1;                    @@ S1: am plecat.
    V(mutex);
}

process Frizer[f = 1 to 3] {
    while (true) {
        P(clientPeCanapea);                   @@ S4: dorm până e cineva pe canapea.
        P(mutex);
        int j = asteaptaScaun.pop();          @@ S3: cel așezat de cel mai mult timp.
        V(mutex);
        V(scaun[j]);                          @@ Îl chem.
        tunde();
        V(tuns[j]);                           @@ Gata tunsul.
        P(plata[j]);                          @@ S5: aștept să plătească.
        P(casa);                              @@ S6: o singură încasare odată.
        incaseaza();
        V(casa);
        V(chitanta[j]);                       @@ Îi dau chitanța.
    }
}
```

#p4
*Detalii care contează.*
- Dacă `peCanapea < 4`, coada `asteaptaCanapea` e sigur goală. Un loc eliberat cât stă cineva în picioare nu se mai eliberează (`peCanapea` nu scade), ci trece prin ștafetă. De aceea un client nou nu poate lua locul unuia care așteaptă.
- `asteaptaScaun.push` se face *în același mutex* în care clientul primește locul pe canapea. Ordinea la scaune e deci exact ordinea așezării pe canapea.
- Frizerul care a tuns încasează tot el: cu semafoare nu poți aștepta „ori un client nou, ori o plată” în același timp. Casa de marcat e un mutex obișnuit.
- Plata e legată de clientul tuns (`plata[j]`, `chitanta[j]`), deci un frizer nu poate încasa de la clientul altui frizer.

#verificat[20 de locuri, canapea de 4, 3 frizeri și 24 de clienți (și 6 / 2 / 2 / 9): pe canapea nu sunt niciodată peste 4 oameni, nu sunt niciodată două încasări deodată, ordinea la canapea și la scaune e mereu ordinea sosirii, nimic nu se blochează.]

== Modus Hall (6.4)

#p1
Două tabere de studenți, *heathens* și *prudes*, traversează o pajiște. Pe pajiște nu au voie membri ai ambelor tabere în același timp. Pajiștea „aparține” taberei care o folosește. Când cealaltă tabără devine *mai numeroasă* (cei care așteaptă sunt mai mulți decât cei de pe pajiște), nu mai intră nimeni nou din tabăra care o deține. Ultimul care iese predă pajiștea, iar intră *toți* cei care așteaptă din cealaltă tabără.

#probleme(
  [pe pajiște nu au voie membri ai ambelor tabere în același timp;],
  [contoarele (pe pajiște, în așteptare) și starea sunt modificate de toți;],
  [când cealaltă tabără e majoritară, tabăra curentă nu mai lasă oameni noi să intre („majoritatea câștigă”);],
  [ultimul care iese trebuie să-i lase să intre pe toți cei care așteaptă din cealaltă tabără.],
)

*Ideea.* O *mașină de stări sub un mutex*. Starea e una dintre: `NEUTRU`; `H` (pajiștea e a heathens); `P` (a prudes); `SPRE_H` (heathens au devenit majoritari: prudes de pe pajiște termină, dar nu mai intră alții); `SPRE_P`. Fiecare fir decide sub mutex dacă intră direct sau se pune la coada taberei lui (`coadaH` / `coadaP`, pornite de la 0). Cine iese ultimul face câte un `V` pentru fiecare om care așteaptă din cealaltă tabără și actualizează el contoarele, în locul lor (pasarea ștafetei).

#p2
```c
int peH = 0, peP = 0;                 @@ Câți sunt pe pajiște din fiecare tabără.
int astH = 0, astP = 0;               @@ Câți așteaptă din fiecare tabără.
int stare = NEUTRU;                   @@ NEUTRU, H, P, SPRE_H sau SPRE_P.
sem mutex = 1;                        @@ S2: protejează contoarele și starea.
sem coadaH = 0, coadaP = 0;           @@ S1, S4: aici așteaptă fiecare tabără.

process Heathen[i = 1 to NH] {
    P(mutex);
    if (stare == NEUTRU || stare == H) {          @@ Pajiștea e liberă sau e a noastră:
        stare = H;                                @@^ e a noastră,
        peH = peH + 1;                            @@^ intru direct.
        V(mutex);                                 @@^
    } else {                                      @@ Stare P, SPRE_P sau SPRE_H: aștept.
        astH = astH + 1;
        if (stare == P && astH > peP)             @@ S3: am devenit mai mulți decât prudes de pe pajiște…
            stare = SPRE_H;                       @@^ …deci prudes noi nu mai intră.
        V(mutex);
        P(coadaH);                                @@ S4: mă lasă ultimul prude (și m-a numărat deja în `peH`).
    }

    traverseaza();

    P(mutex);
    peH = peH - 1;
    if (peH == 0) {                               @@ Sunt ultimul heathen de pe pajiște: decid cine o ia acum.
        if (astP > 0) {                           @@ S4: așteaptă prudes, le predau pajiștea.
            stare = P;
            peP = astP;                           @@ Îi număr eu pe toți…
            for (k = 1; k <= astP; k++) V(coadaP);   @@^ …și îi trezesc, câte un `V` pentru fiecare.
            astP = 0;
            if (astH > peP) stare = SPRE_H;       @@ Între timp am devenit noi majoritari: prudes noi nu mai intră.
        } else {
            stare = NEUTRU;                       @@ Nu așteaptă nimeni: pajiștea e liberă.
        }
    } else if (stare == H && astP > peH) {        @@ S3: am plecat eu și acum ei sunt mai mulți:
        stare = SPRE_P;                           @@^ heathens noi nu mai intră.
    }
    V(mutex);
}

process Prude[i = 1 to NP] {          @@ Exact ca Heathen, cu H și P schimbate peste tot.
    P(mutex);
    if (stare == NEUTRU || stare == P) {
        stare = P;
        peP = peP + 1;
        V(mutex);
    } else {
        astP = astP + 1;
        if (stare == H && astP > peH)
            stare = SPRE_P;
        V(mutex);
        P(coadaP);
    }

    traverseaza();

    P(mutex);
    peP = peP - 1;
    if (peP == 0) {
        if (astH > 0) {
            stare = H;
            peH = astH;
            for (k = 1; k <= astH; k++) V(coadaH);
            astH = 0;
            if (astP > peH) stare = SPRE_P;
        } else {
            stare = NEUTRU;
        }
    } else if (stare == P && astH > peP) {
        stare = SPRE_H;
    }
    V(mutex);
}
```

#p4
#corectat[Ghidul vechi scria doar `Heathen`, cu „`Prude` e simetric”. Aici sunt amândouă.]
#capcana[Nu face `V(coadaP)` o singură dată sperând că „se trezesc toți”: un `V` trezește *un* fir. Și nu scrie `signal(astP)`: la test `signal(n)` cu n ≠ 1 nu e permis. Folosește bucla de `V`-uri.]
#idee[Comparația cu baia unisex (5.2): acolo turnichetul împiedică înfometarea, aici o împiedică regula majorității. Cartea mai folosește două semafoare, `heathenTurn` și `prudeTurn`, pe post de turnichet. Varianta de aici le înlocuiește cu starea `SPRE_…`, verificată sub mutex, și e mai ușor de scris corect pe foaie.]
#verificat[4 + 4 și 2 + 6 studenți, fiecare traversând de mai multe ori: niciodată ambele tabere pe pajiște, nimic blocat, iar la final starea revine la `NEUTRU`, cu toate contoarele 0.]

== Mutexul fără înfometare (Morris, 4.3)

#p1
Un mutex obișnuit (`sem m = 1`) permite înfometarea: un fir care așteaptă poate fi depășit la nesfârșit, pentru că `V` poate trezi mereu pe altcineva. Construiește din semafoare obișnuite un mutex la care fiecare fir care așteaptă intră după un număr limitat de depășiri.

#probleme(
  [excludere mutuală în secțiunea critică;],
  [contoarele celor două „camere” sunt modificate de mai multe fire;],
  [un fir care așteaptă nu are voie să fie depășit la nesfârșit.],
)

*Ideea (algoritmul lui Morris).* Două camere de așteptare și două turnichete. Firele se strâng în camera 1. Când se deschide turnichetul `t1`, trec *toate*, unul câte unul, în camera 2. Ultimul care trece închide `t1` și deschide `t2`. Din camera 2 intră pe rând în secțiunea critică. Cât timp se golește camera 2, nimeni nu poate trece din camera 1 în camera 2. Fiecare „val” e servit complet înaintea următorului.

#p2
```c
int camera1 = 0, camera2 = 0;         @@ Câte fire sunt în fiecare cameră.
sem mutex = 1;                        @@ S2: protejează `camera1` (`camera2` e protejat de turnichete).
sem t1 = 1;                           @@ Turnichetul 1: deschis la început.
sem t2 = 0;                           @@ Turnichetul 2: închis la început.

process Fir[i = 1 to N] {
    P(mutex);
    camera1 = camera1 + 1;            @@ Intru în camera 1.
    V(mutex);

    P(t1);                            @@ Trec, câte unul, spre camera 2.
    camera2 = camera2 + 1;            @@ Doar cine ține `t1` modifică aici `camera2`.
    P(mutex);
    camera1 = camera1 - 1;            @@ Am ieșit din camera 1.
    if (camera1 == 0) {               @@ Am fost ultimul din camera 1:
        V(mutex);                     @@^
        V(t2);                        @@^ închid `t1` (nu-l dau mai departe) și deschid `t2`.
    } else {                          @@ Mai sunt alții în camera 1:
        V(mutex);                     @@^
        V(t1);                        @@^ le țin `t1` deschis.
    }

    P(t2);                            @@ S1: din camera 2 intră câte unul.
    camera2 = camera2 - 1;
    sectiuneCritica();
    if (camera2 == 0)                 @@ Valul s-a terminat:
        V(t1);                        @@^ redeschid camera 1.
    else                              @@ Mai sunt fire în camera 2:
        V(t2);                        @@^ intră următorul.
}
```

*De ce nu înfometează.* Un fir din camera 1 așteaptă cel mult valul din camera 2. Când se deschide `t1`, trece în valul următor, împreună cu toți cei din camera 1. Deci fiecare fir e depășit de cel mult două ori de același alt fir: o dată în valul curent, o dată în valul lui.

#p4
#petest[Ca problemă întreagă e puțin probabil la 45 de minute. Poate apărea întrebarea „de ce un mutex obișnuit nu garantează lipsa înfometării?” sau ideea *ultimul trece și deschide pentru ceilalți* (`if (camera1 == 0) V(t2) else V(t1)`). E pasarea ștafetei din capitolul 2.]
#verificat[4 fire, fiecare intră de 3 ori: niciodată două fire în secțiunea critică, nicio blocare, iar niciun fir nu e depășit de mai mult de două ori de același alt fir.]

== Roller coaster cu mai multe vagoane (5.8.4)

#p1
Ca la roller coaster (4.6), dar sunt *m vagoane*, fiecare cu C locuri. Doar un vagon se încarcă odată și doar unul se descarcă odată. Vagoanele nu se pot depăși: se încarcă în ordinea 0, 1, …, m − 1, 0, … și se descarcă în aceeași ordine. Cât timp un vagon se încarcă, celelalte pot fi pe traseu.

#probleme(
  [vagonul pleacă doar plin; pasagerii urcă doar în vagonul care se încarcă;],
  [vagoanele se încarcă pe rând, în ordine;],
  [vagoanele se descarcă pe rând, în aceeași ordine;],
  [pasagerul coboară *din vagonul lui*, nu din cel care se descarcă întâmplător;],
  [contoarele de urcați / coborâți sunt modificate de mai mulți pasageri.],
)

*Ideea.* Câte un semafor pe vagon pentru „e rândul tău la încărcare” (`incarcare[i]`) și unul pentru „e rândul tău la descărcare” (`descarcare[i]`). Doar `incarcare[0]` și `descarcare[0]` pornesc de la 1. Vagonul `i` predă rândul cu `V(incarcare[(i + 1) % m])`. Pentru S4, fiecare vagon are *coada lui de coborâre*.

#p2
```c
int urcati = 0, coborati = 0;             @@ S5: câți au urcat / coborât din vagonul curent.
int vagonCurent;                          @@ Vagonul care se încarcă acum.
sem mutex = 1, mutex2 = 1;                @@ S5: protejează cele două contoare.
sem coadaUrcare = 0;                      @@ S1: pasagerii dorm aici până pot urca.
sem totiSus = 0, totiJos = 0;             @@ Vagonul doarme aici.
sem coadaCoborare[m];                     @@ S4: câte o coadă de coborâre pe vagon.
sem incarcare[m], descarcare[m];          @@ S2, S3: „e rândul tău”.
for (i = 0; i < m; i++) {                 @@ Inițializare:
    coadaCoborare[i] = 0;
    incarcare[i] = 0; descarcare[i] = 0;
}
incarcare[0] = 1; descarcare[0] = 1;      @@^ vagonul 0 începe și la încărcare, și la descărcare.

process Vagon[i = 0 to m - 1] {
    while (true) {
        P(incarcare[i]);                  @@ S2: aștept să-mi vină rândul la încărcare.
        vagonCurent = i;                  @@ Pasagerii află în ce vagon urcă.
        for (k = 1; k <= C; k++) V(coadaUrcare);   @@ S1: las C pasageri să urce.
        P(totiSus);                       @@ S1: plin.
        V(incarcare[(i + 1) % m]);        @@ S2: următorul vagon poate încărca.
        run();
        P(descarcare[i]);                 @@ S3: aștept să-mi vină rândul la descărcare.
        for (k = 1; k <= C; k++) V(coadaCoborare[i]);   @@ S4: trezesc doar pasagerii *mei*.
        P(totiJos);
        V(descarcare[(i + 1) % m]);       @@ S3: următorul vagon poate descărca.
    }
}

process Pasager {
    P(coadaUrcare);                       @@ S1: aștept să pot urca.
    int v = vagonCurent;                  @@ Vagonul meu (nu se schimbă până urcăm toți C).
    board();
    P(mutex);
    urcati = urcati + 1;
    if (urcati == C) {                    @@ Sunt ultimul care a urcat: anunț vagonul și pregătesc contorul pentru vagonul următor.
        V(totiSus);                       @@^
        urcati = 0;                       @@^
    }
    V(mutex);
    P(coadaCoborare[v]);                  @@ S4: cobor doar când se descarcă vagonul *meu*.
    unboard();
    P(mutex2);
    coborati = coborati + 1;
    if (coborati == C) {                  @@ Sunt ultimul care a coborât: anunț vagonul și pregătesc contorul.
        V(totiJos);                       @@^
        coborati = 0;                     @@^
    }
    V(mutex2);
}
```

#p4
#capcana[Cu o singură `coadaCoborare` (ca la un singur vagon) soluția e *greșită*: cât timp un pasager din vagonul 1 încă așteaptă să coboare, cele C `V`-uri ale vagonului 2 îl pot trezi pe el, deci coboară din alt vagon. Simulatorul găsește imediat ordinea. Cu mai multe vagoane, coada de coborâre trebuie să fie *pe vagon*.]
#idee[`vagonCurent` se poate citi fără mutex: vagonul îl scrie înainte de primul `V(coadaUrcare)` și nu-l schimbă până nu urcă toți C pasagerii (`P(totiSus)`). Următorul vagon nu-l poate suprascrie, pentru că nu are încă `incarcare[(i + 1) % m]`. `totiSus` și `totiJos` pot rămâne comune: se încarcă un singur vagon odată și se descarcă un singur vagon odată.]
#verificat[3 vagoane de câte 2 locuri și 6 ture: vagoanele se încarcă și se descarcă mereu în ordinea 0, 1, 2, 0, 1, 2, fiecare pleacă plin, iar fiecare pasager coboară din vagonul în care a urcat.]
