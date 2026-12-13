#import "tpl.typ": *

= Probleme mai puțin clasice (cartea, cap. 5)

Capitolul 5 din carte e cel mai apropiat de test: Problema 2 din Exemplul 2 (H#sub[2]O) e luată de aici, cu tot cu soluție. Toate problemele au aceeași structură: *contoare protejate de un mutex + cozi (semafoare pornite de la 0) + cineva care decide când se formează un grup*.

== Sălbaticii la masă (dining savages)

#p1
Un trib de sălbatici mănâncă dintr-o oală care ține M porții. Un sălbatic care găsește oala goală îl trezește pe bucătar și așteaptă până o umple. Bucătarul umple oala doar când e goală.

#probleme(
  [doi sălbatici iau simultan ultima porție (contorul `portii` e partajat);],
  [bucătarul nu are voie să umple oala decât când e goală (așteaptă semnalul);],
  [sălbaticul care a găsit oala goală așteaptă până e plină.],
)

#p2
```c
int portii = 0;                   @@ Câte porții sunt în oală. La început e goală.
sem mutex = 1;                    @@ S1: protejează `portii`.
sem oalaGoala = 0;                @@ S2: bucătarul doarme aici până îl trezește cineva.
sem oalaPlina = 0;                @@ S3: sălbaticul doarme aici până termină bucătarul.

process Bucatar {
    while (true) {
        P(oalaGoala);             @@ S2: dorm până îmi spune cineva că oala e goală.
        umpleOala(M);             @@ Pun M porții.
        V(oalaPlina);             @@ S3: îl anunț pe sălbaticul care așteaptă.
    }
}

process Salbatic[i = 1 to N] {
    while (true) {
        P(mutex);                 @@ S1: doar eu mă uit acum în oală.
        if (portii == 0) {        @@ Oala e goală:
            V(oalaGoala);         @@^ îl trezesc pe bucătar
            P(oalaPlina);         @@^ și aștept să umple oala. *Țin mutex-ul* în timpul ăsta.
            portii = M;           @@^ Oala e plină: actualizez contorul.
        }
        portii = portii - 1;      @@ Iau o porție.
        iaPortie();
        V(mutex);
        mananca();                @@ Mănânc *în afara* secțiunii critice.
    }
}
```

#p4
#idee[Sălbaticul care așteaptă oala *ține mutex-ul*, iar ceilalți așteaptă la mutex. Aici e corect: oricum n-ar avea ce mânca. Și așa nimeni nu-l trezește pe bucătar de două ori.]
#capcana[Dacă ai elibera mutex-ul înainte de `P(oalaPlina)`, alt sălbatic ar vedea tot `portii == 0` și l-ar trezi pe bucătar a doua oară: oala s-ar umple de două ori.]
#verificat[3 sălbatici, M = 4: nicio porție luată din oala goală, bucătarul umple doar oala goală.]

== Frizeria (barbershop)

#p1
O frizerie are un frizer, un scaun de tuns și n scaune de așteptare. Când nu sunt clienți, frizerul doarme. Un client care găsește toate scaunele de așteptare ocupate pleacă netuns.

#probleme(
  [contorul scaunelor libere e modificat de mai multe fire;],
  [frizerul doarme cât nu e niciun client;],
  [clientul așteaptă până e chemat la tuns (frizerul și clientul se „întâlnesc”).],
)

=== Varianta din curs

#p2
```c
int scauneLibere = n;             @@ Câte scaune de așteptare sunt libere.
sem scaune = 1;                   @@ S1: mutex pe `scauneLibere`.
sem clienti = 0;                  @@ S2: câți clienți așteaptă. Frizerul doarme aici.
sem frizerGata = 0;               @@ S3: clientul doarme aici până îl cheamă frizerul.

process Frizer {
    while (true) {
        P(clienti);               @@ S2: aștept un client (dorm dacă nu e niciunul).
        P(scaune);
        scauneLibere = scauneLibere + 1;   @@ Clientul se ridică de pe scaunul de așteptare: un loc liber în plus.
        V(frizerGata);            @@ S3: îl chem pe client la tuns.
        V(scaune);
        tunde();
    }
}

process Client[i = 1 to m] {
    P(scaune);                    @@ S1: mă uit dacă e loc.
    if (scauneLibere > 0) {       @@ E loc:
        scauneLibere = scauneLibere - 1;   @@^ mă așez.
        V(clienti);               @@^ S2: îl anunț pe frizer că a venit un client.
        V(scaune);
        P(frizerGata);            @@^ S3: aștept să mă cheme.
        seTunde();
    } else {                      @@ Nu e loc:
        V(scaune);                @@^ eliberez mutex-ul
        pleaca();                 @@^ și plec netuns.
    }
}
```

=== Varianta din carte (cu rendezvous la sfârșit)

Cartea adaugă o „întâlnire” și după tuns: clientul și frizerul se așteaptă unul pe altul. Așa, un client nou nu e chemat cât timp cel de dinainte încă stă pe scaun.

#p2
```c
int clienti = 0;                  @@ Câți clienți sunt în frizerie (pe scaunul de tuns + în așteptare).
sem mutex = 1;                    @@ S1: protejează `clienti`.
sem client = 0;                   @@ S2: frizerul doarme aici până vine un client.
sem frizer = 0;                   @@ S3: clientul doarme aici până îl cheamă frizerul.
sem clientGata = 0, frizerGata = 0;   @@ Rendezvous-ul de la sfârșit: „am terminat” de la fiecare.

process Client[i = 1 to m] {
    P(mutex);
    if (clienti == n + 1) {       @@ Frizeria e plină (n scaune de așteptare + scaunul de tuns):
        V(mutex);                 @@^
        pleaca();                 @@^ plec netuns.
        return;                   @@^
    }
    clienti = clienti + 1;        @@ Intru.
    V(mutex);
    V(client);                    @@ Rendezvous la intrare: anunț frizerul…
    P(frizer);                    @@^ …și aștept să mă cheme.
    seTunde();
    V(clientGata);                @@ Rendezvous la ieșire: anunț că m-am ridicat…
    P(frizerGata);                @@^ …și aștept să termine și frizerul.
    P(mutex);
    clienti = clienti - 1;        @@ Plec din frizerie: un loc liber în plus.
    V(mutex);
}

process Frizer {
    while (true) {
        P(client);                @@ Aștept un client.
        V(frizer);                @@ Îl chem.
        tunde();
        P(clientGata);            @@ Aștept să se ridice…
        V(frizerGata);            @@^ …și îi spun că am terminat.
    }
}
```

#p4
#adaugat[Ghidul vechi doar descria varianta din carte. Aici e scrisă complet. Simulatorul a rulat-o cu 2 scaune și 6 clienți: niciodată doi clienți tunși deodată, fiecare client fie e tuns, fie pleacă.]
#capcana[Clientul face `V(client)` *înainte* de `P(frizer)` (întâi anunți, apoi aștepți). Invers, ar putea dormi amândoi.]
#corectat[Ghidul vechi spunea aici că „Frizeria lui Hilzer” e secțiunea 5.3 din carte. E *5.4* (5.3 e frizeria FIFO). Ambele sunt rezolvate complet în capitolul 12 (12.1 și 12.2).]

== Moș Crăciun

#p1
Moș Crăciun doarme. Îl trezesc fie *toți cei 9 reni*, întorși din vacanță, fie *3 spiriduși* care au nevoie de ajutor. Dacă vin și renii, și spiridușii, renii au prioritate. Doar câte 3 spiriduși îl pot aștepta odată; ceilalți așteaptă să plece grupul.

#probleme(
  [contoarele de reni și de spiriduși sunt partajate;],
  [Moș doarme până îl trezește al 9-lea ren sau al 3-lea spiriduș;],
  [renii așteaptă să fie înhămați; spiridușii așteaptă ajutorul;],
  [doar un grup de 3 spiriduși odată.],
)

#p2
```c
int spiridusi = 0, reni = 0;      @@ S1: câți spiriduși și câți reni au venit.
sem mutex = 1;                    @@ S1: protejează contoarele.
sem mosSem = 0;                   @@ S2: Moș doarme aici.
sem reniSem = 0;                  @@ S3: renii așteaptă aici să fie înhămați.
sem spirSem = 0;                  @@ S3: spiridușii așteaptă aici ajutorul.
sem spirTex = 1;                  @@ S4: „ușa” spiridușilor: doar un grup de 3 odată.

process Mos {
    while (true) {
        P(mosSem);                @@ S2: dorm până mă trezește cineva.
        P(mutex);
        if (reni >= 9) {          @@ Renii au prioritate: dacă sunt toți 9, mă ocup de ei.
            pregatesteSania();
            for (k = 1; k <= 9; k++) V(reniSem);   @@ S3: îi las pe toți 9 să se înhame.
            reni = reni - 9;
        } else if (spiridusi == 3) {               @@ Altfel, dacă așteaptă 3 spiriduși…
            ajutaSpiridusii();
            for (k = 1; k <= 3; k++) V(spirSem);   @@^ …îi ajut și îi anunț pe toți 3.
        }
        V(mutex);
    }
}

process Ren[i = 1 to 9] {
    P(mutex);
    reni = reni + 1;              @@ Am venit din vacanță.
    if (reni == 9) V(mosSem);     @@ S2: sunt ultimul ren, îl trezesc pe Moș.
    V(mutex);
    P(reniSem);                   @@ S3: aștept să mă înhame.
    seInhama();
}

process Spiridus[i = 1 to S] {
    P(spirTex);                   @@ S4: intru în grupul curent (dacă e deja plin, aștept aici).
    P(mutex);
    spiridusi = spiridusi + 1;
    if (spiridusi == 3) V(mosSem);   @@ S2: sunt al treilea, îl trezesc pe Moș. *Nu* deschid ușa: grupul e plin.
    else V(spirTex);              @@ Nu suntem încă 3: las următorul spiriduș să intre în grup.
    V(mutex);
    P(spirSem);                   @@ S3: aștept ajutorul lui Moș.
    primesteAjutor();
    P(mutex);
    spiridusi = spiridusi - 1;    @@ Plec.
    if (spiridusi == 0) V(spirTex);  @@ S4: sunt ultimul din grup, redeschid ușa pentru grupul următor.
    V(mutex);
}
```

#p4
#verificat[În carte spiridușii *nu* așteaptă ajutorul (lipsesc `spirSem` și `P(spirSem)`). Atunci un spiriduș care trece singur prin tot codul, înainte să vină ceilalți doi, coboară `spiridusi` la 0 și face `V(spirTex)` a doua oară. `spirTex` ajunge la 2, iar la Moș intră mai mult de 3 spiriduși: simulatorul găsește ordinea. Cu `P(spirSem)` (aici) e corect. La test merită scris: „spiridușii așteaptă până îi ajută Moș”.]
#capcana[Al treilea spiriduș *nu* face `V(spirTex)`: ușa rămâne închisă până pleacă tot grupul.]

== Apa: H#sub[2]O (Exemplul 2, Problema 2)

#p1
Avem fire *Hidrogen* și fire *Oxigen*. O moleculă de apă e formată din 2 H și 1 O. Fiecare atom apelează `bound()`. Cele 3 fire dintr-o moleculă trebuie să fie „împreună” înainte de `bound()`. O moleculă nouă începe abia după ce cele 3 din molecula curentă au apelat `bound()`.

#probleme(
  [contoarele de atomi care așteaptă (`oxigen`, `hidrogen`) sunt partajate;],
  [un atom trebuie să aștepte până există restul moleculei (2 H + 1 O);],
  [cele 3 fire dintr-o moleculă trec împreună: niciun fir din molecula următoare nu are voie să apeleze `bound()` înainte ca molecula curentă să termine.],
)

#p2
Soluția oficială (din carte):

```c
int oxigen = 0, hidrogen = 0;     @@ S1: câți atomi din fiecare tip așteaptă.
sem mutex = 1;                    @@ S1 și S3: protejează contoarele și e ținut cât se formează molecula.
sem semO = 0, semH = 0;           @@ S2: cozile. Aici dorm oxigenii și hidrogenii.
Bariera bariera(3);               @@ S3: cele 3 fire ale moleculei trec împreună.

process Oxigen[tid = 1 to N] {
    P(mutex);
    oxigen = oxigen + 1;          @@ Mă număr.
    if (hidrogen >= 2) {          @@ Există 2 H care așteaptă: pot forma o moleculă acum.
        V(semH);                  @@^ Trezesc 2 hidrogeni…
        V(semH);                  @@^
        hidrogen = hidrogen - 2;  @@^ …și îi scot eu din numărătoare.
        V(semO);                  @@^ Mă „trezesc” și pe mine (un jeton în coada oxigenilor)…
        oxigen = oxigen - 1;      @@^ …și mă scot din numărătoare. *Nu* eliberez mutex-ul.
    } else {
        V(mutex);                 @@ Nu se poate forma molecula: eliberez mutex-ul și aștept.
    }
    P(semO);                      @@ S2: aștept să fiu ales într-o moleculă.
    bound();
    bariera.wait();               @@ S3: aștept să termine `bound()` toți 3.
    V(mutex);                     @@ Oxigenul (unul pe moleculă) eliberează mutex-ul. Acum se poate forma molecula următoare.
}

process Hidrogen[tid = 1 to 2N] {
    P(mutex);
    hidrogen = hidrogen + 1;
    if (hidrogen >= 2 && oxigen >= 1) {   @@ Cu mine sunt 2 H și există un O: formez molecula.
        V(semH);                  @@^ Trezesc 2 hidrogeni (posibil inclusiv pe mine)…
        V(semH);                  @@^
        hidrogen = hidrogen - 2;  @@^
        V(semO);                  @@^ …și un oxigen.
        oxigen = oxigen - 1;      @@^ Nu eliberez mutex-ul.
    } else {
        V(mutex);
    }
    P(semH);                      @@ S2: aștept să fiu ales.
    bound();
    bariera.wait();               @@ S3. Hidrogenul nu face `V(mutex)`: îl face oxigenul.
}
```

*Pas cu pas.*
+ Fiecare atom intră sub mutex și se numără.
+ Atomul care *completează* o moleculă trezește exact 2 H și 1 O (poate și pe el) și scade contoarele *pentru ei* („o fac eu pentru tine”). Apoi *nu* eliberează mutex-ul.
+ Atomii care vin între timp așteaptă la `P(mutex)`. Deci nu se poate forma altă moleculă cât timp cea curentă nu a terminat.
+ Cei 3 apelează `bound()`, apoi se așteaptă la barieră.
+ Oxigenul (exact unul pe moleculă) eliberează mutex-ul. Începe molecula următoare.

#p4
#capcana[
- Dacă atomul care formează molecula ar face `V(mutex)` imediat, s-ar putea forma și molecula următoare. Atunci un H din a doua moleculă ar putea apela `bound()` printre atomii primei. Simulatorul găsește ordinea `H O H H H …` în care tripletele se amestecă.
- Mutex-ul e luat de un fir (cel care formează molecula) și eliberat de *altul* (oxigenul). E legal: e un semafor.
- În ramura `else`, `V(mutex)` trebuie pus *înainte* de `P(semO)` / `P(semH)`. Altfel dormi ținând mutex-ul și nimeni nu mai poate completa molecula.
- `signal(2)` din soluția oficială înseamnă două `V`. La test scrie `V(semH); V(semH);`.
]
#petest[Vezi baremul estimat în 7.2.]
#verificat[4 molecule (4 O, 8 H), în orice ordine de sosire: fiecare grup de 3 apeluri `bound()` consecutive are exact 2 H și 1 O.]

== Traversarea râului

#p1
Hackeri (Linux) și serfi (Microsoft) trec râul cu o barcă de exact 4 locuri. Barca nu pleacă cu 3 de un tip și 1 de celălalt, pentru că s-ar certa. Se poate doar 4 + 0, 2 + 2 sau 0 + 4. Un fir din barcă, căpitanul, apelează `rowBoat()`.

#probleme(
  [contoarele de hackeri și serfi care așteaptă sunt partajate;],
  [un fir urcă doar când există un echipaj permis (4 + 0, 2 + 2, 0 + 4);],
  [cei 4 dintr-o barcă pleacă împreună, iar barca următoare se formează abia după ce a plecat aceasta.],
)

#p2
```c
int hackeri = 0, serfi = 0;       @@ S1: câți așteaptă din fiecare tip.
sem mutex = 1;                    @@ S1 și S3: protejează contoarele; e ținut cât se formează barca.
sem coadaH = 0, coadaS = 0;       @@ S2: aici dorm hackerii și serfii.
Bariera bariera(4);               @@ S3: cei 4 din barcă se așteaptă.

process Hacker[i = 1 to NH] {
    bool capitan = false;         @@ Variabilă locală: sunt eu căpitanul?
    P(mutex);
    hackeri = hackeri + 1;
    if (hackeri == 4) {           @@ Suntem 4 hackeri: barcă 4 + 0.
        for (k = 1; k <= 4; k++) V(coadaH);   @@^ Trezesc 4 hackeri (cu mine).
        hackeri = 0;              @@^ Îi scot eu din numărătoare.
        capitan = true;           @@^ Eu am format barca, deci sunt căpitan. Țin mutex-ul.
    } else if (hackeri == 2 && serfi >= 2) {  @@ Suntem 2 hackeri și sunt 2 serfi: barcă 2 + 2.
        V(coadaH); V(coadaH);     @@^ 2 hackeri…
        V(coadaS); V(coadaS);     @@^ …și 2 serfi.
        serfi = serfi - 2;        @@^
        hackeri = 0;              @@^
        capitan = true;           @@^
    } else {
        V(mutex);                 @@ Nu se formează barca: eliberez mutex-ul (căpitanul nu-l eliberează).
    }
    P(coadaH);                    @@ S2: aștept să fiu ales într-o barcă.
    board();                      @@ Urc.
    bariera.wait();               @@ S3: aștept să urce toți 4.
    if (capitan) {
        rowBoat();                @@ Căpitanul vâslește…
        V(mutex);                 @@^ …și abia acum se poate forma alt echipaj.
    }
}

process Serf[i = 1 to NS] {       @@ Exact ca Hacker, cu rolurile schimbate.
    bool capitan = false;
    P(mutex);
    serfi = serfi + 1;
    if (serfi == 4) {             @@ 4 serfi: barcă 0 + 4.
        for (k = 1; k <= 4; k++) V(coadaS);
        serfi = 0;
        capitan = true;
    } else if (serfi == 2 && hackeri >= 2) {  @@ 2 serfi + 2 hackeri.
        V(coadaS); V(coadaS);
        V(coadaH); V(coadaH);
        hackeri = hackeri - 2;
        serfi = 0;
        capitan = true;
    } else {
        V(mutex);
    }
    P(coadaS);
    board();
    bariera.wait();
    if (capitan) {
        rowBoat();
        V(mutex);
    }
}
```

#p4
#corectat[Ghidul vechi scria doar `Hacker`, cu „Serf e simetric”. Aici e scris și `Serf`, complet.]
#idee[E aceeași structură ca H#sub[2]O: cel care completează grupul îi trezește pe toți, ține mutex-ul și îl eliberează după barieră.]
#capcana[`hackeri = 0` (nu `hackeri − 2`) în ramura 2 + 2: dacă erau 3 hackeri, cu mine 4, s-ar fi format deja barca 4 + 0. Deci aici sunt exact 2.]
#verificat[6 hackeri + 6 serfi și 8 + 4: fiecare barcă are 4 + 0, 2 + 2 sau 0 + 4.]

== Roller coaster

#p1
Un vagon cu C locuri pleacă doar plin. Pasagerii urcă, vagonul face tura, apoi pasagerii coboară. Următorii urcă abia după ce au coborât toți cei de dinainte.

#probleme(
  [pasagerii urcă doar când vagonul e la încărcare, și doar C;],
  [vagonul pleacă abia când au urcat toți C;],
  [pasagerii coboară doar când vagonul e la descărcare;],
  [vagonul se încarcă din nou abia după ce au coborât toți;],
  [contoarele de urcați / coborâți sunt modificate de mai mulți pasageri.],
)

#p2
```c
int urcati = 0, coborati = 0;     @@ S5: câți au urcat / coborât în tura asta.
sem mutex = 1, mutex2 = 1;        @@ S5: protejează cele două contoare.
sem coadaUrcare = 0;              @@ S1: pasagerii dorm aici până pot urca.
sem coadaCoborare = 0;            @@ S3: pasagerii dorm aici până pot coborî.
sem totiSus = 0, totiJos = 0;     @@ S2, S4: vagonul doarme aici.

process Vagon {
    while (true) {
        load();
        for (k = 1; k <= C; k++) V(coadaUrcare);    @@ S1: las exact C pasageri să urce.
        P(totiSus);               @@ S2: aștept să urce toți.
        run();                    @@ Tura.
        unload();
        for (k = 1; k <= C; k++) V(coadaCoborare);  @@ S3: las cei C pasageri să coboare.
        P(totiJos);               @@ S4: aștept să coboare toți.
    }
}

process Pasager {
    P(coadaUrcare);               @@ S1: aștept să pot urca.
    board();
    P(mutex);
    urcati = urcati + 1;
    if (urcati == C) {            @@ Sunt ultimul care a urcat:
        V(totiSus);               @@^ îl anunț pe vagon
        urcati = 0;               @@^ și pregătesc contorul pentru tura următoare.
    }
    V(mutex);
    P(coadaCoborare);             @@ S3: aștept descărcarea.
    unboard();
    P(mutex2);
    coborati = coborati + 1;
    if (coborati == C) {          @@ Sunt ultimul care a coborât:
        V(totiJos);               @@^ anunț vagonul.
        coborati = 0;             @@^
    }
    V(mutex2);
}
```

#p4
#capcana[Fără `urcati = 0`, în tura a doua contorul ar porni de la C și nu ar mai ajunge niciodată la C: vagonul ar dormi pentru totdeauna.]
#corectat[Ghidul vechi descria aici varianta cu mai multe vagoane doar cu semafoarele `incarcare[i]` și `descarcare[i]`. Așa e *greșită*: cu o singură `coadaCoborare`, un pasager poate coborî din alt vagon decât cel în care a urcat. Trebuie câte o coadă de coborâre pentru fiecare vagon. Varianta corectă, completă, e în 12.5.]
#verificat[C = 3, 3 ture: niciodată mai mult de C în vagon, nimeni nu coboară înainte de tură.]
