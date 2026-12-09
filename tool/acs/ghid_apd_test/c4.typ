#import "tpl.typ": *

= Probleme mai puțin clasice (cartea, cap. 5)

Capitolul 5 e cel mai apropiat de test: Problema 2 din Exemplul 2 (H#sub[2]O) e luată de aici, cu tot cu soluție. Toate problemele au aceeași structură: *contoare protejate de un mutex + cozi (semafoare pe 0) + cineva care decide când se formează un grup*.

== Sălbaticii la masă (dining savages)

*Enunț.* Un trib mănâncă dintr-o oală cu M porții. Un sălbatic care găsește oala goală îl trezește pe bucătar și așteaptă să o umple. Bucătarul umple oala doar când e goală.

#probleme(
  [doi sălbatici iau simultan ultima porție (contorul `portii` e partajat);],
  [bucătarul nu are voie să umple oala decât când e goală (așteaptă semnalul);],
  [sălbaticul care a găsit oala goală așteaptă până e plină.],
)

```c
int portii = 0;
sem mutex = 1, oalaGoala = 0, oalaPlina = 0;

process Bucatar {                     process Salbatic[i = 1 to N] {
  while (true) {                        while (true) {
    P(oalaGoala);                         P(mutex);
    umpleOala(M);                         if (portii == 0) {
    V(oalaPlina);                           V(oalaGoala);    // trezesc bucătarul
  }                                         P(oalaPlina);    // aștept (ținând mutex-ul!)
}                                           portii = M;
                                          }
                                          portii--;
                                          iaPortie();
                                          V(mutex);
                                          mananca();          // în afara SC
                                        }
                                      }
```

Sălbaticul care așteaptă oala *ține mutex-ul*, iar ceilalți așteaptă la mutex. E corect: oricum nu au ce mânca. Așa nu trezește nimeni bucătarul de două ori.

== Frizeria (barbershop)

*Enunț.* Un frizer, un scaun de tuns, n scaune de așteptare. Fără clienți, frizerul doarme. Un client care găsește toate scaunele ocupate pleacă.

*Varianta din curs:*

```c
int scauneLibere = n;
sem clienti = 0, frizerGata = 0, scaune = 1;   // scaune = mutex pe contor

process Frizer {                        process Client[i = 1 to m] {
  while (true) {                          P(scaune);
    P(clienti);         // caută client     if (scauneLibere > 0) {
    P(scaune);                                scauneLibere--;    // se așază
    scauneLibere++;     // eliberează scaunul V(clienti);        // anunță frizerul
    V(frizerGata);      // e gata de tuns     V(scaune);
    V(scaune);                                P(frizerGata);     // așteaptă să fie tuns
    tunde();                                  seTunde();
  }                                         } else {
}                                             V(scaune);         // pleacă netuns
                                            }
                                        }
```

*Varianta din carte* adaugă rendezvous-ul de la sfârșit: clientul și frizerul se așteaptă reciproc și după tuns (`clientGata` / `frizerTerminat`), ca un client nou să nu fie tuns cât timp celălalt încă stă pe scaun. Tiparul: un *rendezvous la intrare* (`V(client); P(frizer)` / `P(client); V(frizer)`) și unul la ieșire.

#idee[*Frizeria lui Hilzer* (5.3) e varianta cu 3 frizeri, o canapea cu 4 locuri și o casă de marcat: aceleași tipare (multiplex pentru canapea, cozi FIFO, rendezvous la plată), doar mai multe. Dacă îți iese frizeria simplă, o poți construi și pe asta.]

== Moș Crăciun

*Enunț.* Moș Crăciun doarme. Îl trezesc fie *toți cei 9 reni* (întorși din vacanță), fie *3 spiriduși* care au nevoie de ajutor. Dacă vin și renii, și spiridușii, renii au prioritate. Doar câte 3 spiriduși îl pot aștepta odată; ceilalți așteaptă să plece grupul.

```c
int spiridusi = 0, reni = 0;
sem mosSem = 0, reniSem = 0, spirSem = 0;
sem spirTex = 1;     // doar un grup de 3 spiriduși odată
sem mutex = 1;

process Mos {
  while (true) {
    P(mosSem);
    P(mutex);
    if (reni >= 9) {
      pregatesteSania();
      for (k = 1; k <= 9; k++) V(reniSem);
      reni -= 9;
    } else if (spiridusi == 3) {
      ajutaSpiridusii();
      for (k = 1; k <= 3; k++) V(spirSem);     // îi anunț pe cei 3
    }
    V(mutex);
  }
}

process Ren[i = 1 to 9] {               process Spiridus[i = 1 to S] {
  P(mutex);                               P(spirTex);
  reni++;                                 P(mutex);
  if (reni == 9) V(mosSem);   // ultimul  spiridusi++;
  V(mutex);                               if (spiridusi == 3) V(mosSem);  // al treilea îl trezește
  P(reniSem);                             else V(spirTex);                // lasă următorul spiriduș
  seInhama();                             V(mutex);
}                                         P(spirSem);       // aștept ajutorul
                                          primesteAjutor();
                                          P(mutex);
                                          spiridusi--;
                                          if (spiridusi == 0) V(spirTex); // ultimul din grup redeschide
                                          V(mutex);
                                        }
```

#verificat[În carte spiridușii *nu* așteaptă ajutorul (lipsesc `spirSem` și `P(spirSem)`). Atunci un spiriduș care trece singur prin tot codul, înainte să vină ceilalți doi, coboară `spiridusi` la 0 și face `V(spirTex)` a doua oară. `spirTex` ajunge la 2 și la Moș intră mai mult de 3 spiriduși: simulatorul găsește întrețeserea. Cu `P(spirSem)` (aici) e corect. Merită spus la test: „spiridușii așteaptă până îi ajută Moș”.]

== Apa: H#sub[2]O (Exemplul 2, Problema 2)

*Enunț.* Fire de tip Hidrogen și Oxigen. Ca să formeze o moleculă, fiecare apelează `bound()`. Toate cele 3 fire dintr-o moleculă (2 H + 1 O) trebuie să ajungă la barieră înainte ca vreunul să apeleze `bound()`. O moleculă nouă se formează abia după ce cele 3 din molecula curentă au apelat `bound()`.

#probleme(
  [contoarele de atomi care așteaptă (`oxigen`, `hidrogen`) sunt partajate;],
  [un atom trebuie să aștepte până există restul moleculei (2 H + 1 O);],
  [cele 3 fire dintr-o moleculă trec împreună: niciun fir din molecula următoare nu are voie să apeleze `bound()` înainte ca molecula curentă să termine.],
)

Soluția oficială (din carte), cu comentarii:

```c
int oxigen = 0, hidrogen = 0;       // câți așteaptă din fiecare tip
sem mutex = 1;                      // S1, și S3: ținut cât se formează molecula
sem semO = 0, semH = 0;             // S2: cozile de așteptare
Bariera bariera(3);                 // S3: cele 3 trec împreună

process Oxigen[tid = 1 to N] {
  P(mutex);
  oxigen++;
  if (hidrogen >= 2) {              // pot forma o moleculă acum
    V(semH); V(semH);  hidrogen -= 2;    // trezesc 2 hidrogeni
    V(semO);           oxigen -= 1;      // și pe mine
  } else {
    V(mutex);                       // nu se formează: eliberez și aștept
  }
  P(semO);
  bound();
  bariera.wait();
  V(mutex);       // oxigenul eliberează mutex-ul luat de cel care a format molecula
}

process Hidrogen[tid = 1 to 2N] {
  P(mutex);
  hidrogen++;
  if (hidrogen >= 2 && oxigen >= 1) {
    V(semH); V(semH);  hidrogen -= 2;
    V(semO);           oxigen -= 1;
  } else {
    V(mutex);
  }
  P(semH);
  bound();
  bariera.wait();
  // mutex-ul e eliberat de oxigenul din moleculă
}
```

*Cum funcționează, pas cu pas.*
+ Fiecare atom intră sub mutex și se numără.
+ Atomul care *completează* o moleculă (al doilea H când există un O, sau O-ul când există 2 H) trezește exact 2 H și 1 O (posibil inclusiv pe el) și scade contoarele *pentru ei* („o fac eu pentru tine”). Apoi *nu* eliberează mutex-ul.
+ Ceilalți atomi care vin între timp așteaptă la `P(mutex)`. Deci nu se poate forma altă moleculă cât timp cea curentă nu a terminat.
+ Cei 3 apelează `bound()`, apoi se așteaptă la barieră (toți 3 au terminat `bound()`).
+ Oxigenul (exact unul pe moleculă) eliberează mutex-ul și începe molecula următoare.

#capcana[
- Dacă atomul care formează molecula ar face `V(mutex)` imediat, se poate forma molecula următoare. Atunci un H din a doua moleculă poate apela `bound()` între atomii primeia, iar „cele 3 din molecula curentă” nu mai sunt 3. Simulatorul găsește ordinea `H O H H H …` în care tripletele se amestecă.
- Mutex-ul e luat de un fir (cel care formează molecula) și eliberat de *altul* (oxigenul). E legal: e un semafor, nu un lock cu proprietar.
- `signal(2)` din soluția oficială e echivalent cu două `V`. La test scrie `V(semH); V(semH);`.
]

#verificat[4 molecule (4 O, 8 H) în orice ordine de sosire: fiecare grup de 3 apeluri `bound()` consecutive are exact 2 H și 1 O.]

== Traversarea râului

*Enunț.* Hackeri (Linux) și serfi (Microsoft) trec râul cu o barcă de exact 4 locuri. Barca nu pleacă cu 3 de un tip și 1 de celălalt (se bat). Combinațiile permise: 4 + 0, 2 + 2, 0 + 4. Un fir din barcă (căpitanul) apelează `rowBoat()`.

```c
int hackeri = 0, serfi = 0;
sem mutex = 1, coadaH = 0, coadaS = 0;
Bariera bariera(4);

process Hacker {                      // Serf e simetric
  bool capitan = false;               // variabilă locală
  P(mutex);
  hackeri++;
  if (hackeri == 4) {
    for (k = 1; k <= 4; k++) V(coadaH);
    hackeri = 0; capitan = true;
  } else if (hackeri == 2 && serfi >= 2) {
    V(coadaH); V(coadaH); V(coadaS); V(coadaS);
    serfi -= 2; hackeri = 0; capitan = true;
  } else {
    V(mutex);                         // căpitanul ține mutex-ul
  }
  P(coadaH);
  board();
  bariera.wait();                     // toți 4 s-au urcat
  if (capitan) {
    rowBoat();
    V(mutex);                         // abia acum se poate forma alt echipaj
  }
}
```

Aceeași structură ca H#sub[2]O: cel care completează grupul îi trezește pe toți, ține mutex-ul și îl eliberează după barieră.

== Roller coaster

*Enunț.* Un vagon cu C locuri pleacă doar plin. Pasagerii coboară înainte să urce următorii.

```c
int urcati = 0, coborati = 0;
sem mutex = 1, mutex2 = 1;
sem coadaUrcare = 0, coadaCoborare = 0, totiSus = 0, totiJos = 0;

process Vagon {
  while (true) {
    load();
    for (k = 1; k <= C; k++) V(coadaUrcare);    // las C pasageri să urce
    P(totiSus);
    run();
    unload();
    for (k = 1; k <= C; k++) V(coadaCoborare);
    P(totiJos);
  }
}

process Pasager {
  P(coadaUrcare);
  board();
  P(mutex);
  urcati++;
  if (urcati == C) { V(totiSus); urcati = 0; }  // ultimul urcat anunță vagonul
  V(mutex);
  P(coadaCoborare);
  unboard();
  P(mutex2);
  coborati++;
  if (coborati == C) { V(totiJos); coborati = 0; }
  V(mutex2);
}
```

Varianta cu mai multe vagoane (5.8.4) adaugă câte un semafor pe vagon pentru „rândul la încărcare” și „rândul la descărcare” (vagoanele pleacă și se întorc în ordine): `incarcare[i]`, `descarcare[i]`, cu `V(incarcare[(i + 1) % m])` după ce vagonul i a încărcat.
