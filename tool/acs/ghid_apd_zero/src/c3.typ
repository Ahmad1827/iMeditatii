#import "tpl.typ": *

= Problemele clasice (cartea, cap. 4)

== Producător–consumator

#p1
M fire *producători* pun elemente într-un buffer (o coadă circulară cu k locuri). N fire *consumatori* scot elemente din el. Nimeni nu scoate dintr-un buffer gol și nimeni nu pune într-unul plin.

#probleme(
  [consumatorul nu are voie să ia dintr-un buffer gol (trebuie să aștepte);],
  [producătorul nu are voie să pună într-un buffer plin;],
  [doi producători (sau doi consumatori) nu au voie să scrie (citească) aceeași poziție și să strice indicii `ultim` / `prim`.],
)

#p2
```c
typeT buf[k];                       @@ Bufferul: k locuri, folosite în cerc.
int prim = 0, ultim = 0;            @@ `prim` = de unde scoate următorul consumator; `ultim` = unde pune următorul producător.
sem gol = k;                        @@ S2: câte locuri libere sunt. La început toate k.
sem plin = 0;                       @@ S1: câte elemente sunt în buffer. La început 0.
sem mutexP = 1;                     @@ S3: un singur producător odată la capătul `ultim`.
sem mutexC = 1;                     @@ S3: un singur consumator odată la capătul `prim`.

process Producator[i = 1 to M] {
    while (true) {
        typeT v = produce();        @@ Produc elementul *în afara* secțiunii critice: poate dura mult.
        P(gol);                     @@ S2: iau un loc liber. Dacă bufferul e plin, dorm aici.
        P(mutexP);                  @@ S3: doar eu scriu acum la capătul `ultim`.
        buf[ultim] = v;             @@ Pun elementul.
        ultim = (ultim + 1) % k;    @@ Mut capătul mai departe, în cerc.
        V(mutexP);
        V(plin);                    @@ S1: anunț că e un element în plus. Un consumator care dormea se trezește.
    }
}

process Consumator[i = 1 to N] {
    while (true) {
        P(plin);                    @@ S1: iau un element. Dacă bufferul e gol, dorm aici.
        P(mutexC);                  @@ S3: doar eu citesc acum de la capătul `prim`.
        typeT w = buf[prim];        @@ Scot elementul.
        prim = (prim + 1) % k;      @@ Mut capătul mai departe.
        V(mutexC);
        V(gol);                     @@ S2: anunț că s-a eliberat un loc.
        consuma(w);                 @@ Folosesc elementul *în afara* secțiunii critice.
    }
}
```

*De ce două semafoare-contor.* `gol` numără locurile libere, `plin` numără elementele. Producătorul consumă un loc și produce un element; consumatorul face invers. Mereu `gol + plin = k` (în afara momentelor de trecere).

*De ce două mutex-uri.* Producătorii lucrează la capătul `ultim`, consumatorii la capătul `prim`. Capete diferite nu se încurcă, deci un producător și un consumator pot lucra în același timp. Un singur mutex pentru ambii ar serializa ce nu trebuie. Cu un singur producător și un singur consumator, mutex-urile nici nu mai sunt necesare.

#p4
#capcana[
- *Ordinea `P(gol); P(mutexP)` contează.* Invers (`P(mutexP); P(gol)`), un producător care găsește bufferul plin doarme ținând mutex-ul. Aici tot merge, doar pentru că consumatorii au alt mutex. Cu un singur mutex comun ar fi blocaj: consumatorul n-ar mai putea intra să elibereze un loc.
- `produce()` și `consuma()` trebuie să fie *în afara* secțiunii critice, altfel serializezi munca propriu-zisă.
]
#verificat[3 producători, 2 consumatori, k = 2: fiecare element ajunge exact o dată. Fără `mutexP`, cu 2 producători, simulatorul găsește un element suprascris.]

== Cititori–scriitori

#p1
O resursă (de exemplu un fișier) e folosită de *cititori* și *scriitori*. Oricâți cititori pot citi în același timp. Un scriitor are nevoie de resursă doar pentru el.

#probleme(
  [un scriitor are nevoie de resursă în exclusivitate (nici alt scriitor, nici cititori);],
  [oricâți cititori pot citi simultan;],
  [(varianta corectă) scriitorii nu au voie să fie înfometați de un șir continuu de cititori.],
)

=== Varianta 1: lightswitch (cititorii au prioritate)

#p2
```c
int cititori = 0;                         @@ Câți cititori sunt înăuntru.
sem mutexC = 1;                           @@ Protejează `cititori`.
sem cameraGoala = 1;                      @@ S1: 1 = nu e nimeni la resursă.

process Cititor {
    P(mutexC);
    cititori = cititori + 1;
    if (cititori == 1) P(cameraGoala);    @@ S2: primul cititor ocupă resursa pentru toți cititorii.
    V(mutexC);
    citeste();                            @@ Oricâți cititori aici.
    P(mutexC);
    cititori = cititori - 1;
    if (cititori == 0) V(cameraGoala);    @@ Ultimul cititor o eliberează.
    V(mutexC);
}

process Scriitor {
    P(cameraGoala);                       @@ S1: scriitorul o ocupă singur.
    scrie();
    V(cameraGoala);
}
```

E corectă, dar *scriitorul poate fi înfometat*: dacă intră mereu un cititor nou înainte să plece ultimul, `cameraGoala` nu se mai eliberează niciodată.

=== Varianta 2: fără înfometare (turnichet)

#p2
```c
int cititori = 0;
sem mutexC = 1, cameraGoala = 1;
sem turnichet = 1;                        @@ S3: în plus față de varianta 1.

process Cititor {
    P(turnichet);                         @@ S3: dacă așteaptă un scriitor, el ține turnichetul și eu dorm aici.
    V(turnichet);                         @@^ Altfel trec și las turnichetul deschis.
    P(mutexC);                            @@ De aici, lightswitch-ul din varianta 1.
    cititori = cititori + 1;
    if (cititori == 1) P(cameraGoala);
    V(mutexC);
    citeste();
    P(mutexC);
    cititori = cititori - 1;
    if (cititori == 0) V(cameraGoala);
    V(mutexC);
}

process Scriitor {
    P(turnichet);                         @@ S3: opresc cititorii noi.
    P(cameraGoala);                       @@ S1: aștept să plece cititorii care erau deja înăuntru.
    V(turnichet);                         @@ Redeschid turnichetul: cititorii noi trec de el, dar dorm la `cameraGoala` cât scriu.
    scrie();
    V(cameraGoala);
}
```

Un scriitor care sosește ține turnichetul. Cititorii noi rămân la turnichet, iar cei din cameră termină și pleacă. Ultimul eliberează `cameraGoala`, iar scriitorul intră.

=== Varianta 3: prioritate la scriitori (cartea, 4.2.6)

Cât timp există *vreun* scriitor care așteaptă, nu mai intră cititori noi.

#p2
```c
int cititori = 0, scriitori = 0;          @@ Câți cititori sunt înăuntru; câți scriitori așteaptă sau scriu.
sem mutexC = 1, mutexS = 1;               @@ Protejează cele două contoare.
sem faraCititori = 1;                     @@ Cine îl ține oprește cititorii noi.
sem faraScriitori = 1;                    @@ Cine îl ține oprește scriitorii.

process Cititor {
    P(faraCititori);                      @@ Dacă un scriitor l-a luat, dorm aici.
    P(mutexC);                            @@ Lightswitch-ul cititorilor, pe `faraScriitori`:
    cititori = cititori + 1;
    if (cititori == 1) P(faraScriitori);  @@^ primul cititor îi oprește pe scriitori.
    V(mutexC);
    V(faraCititori);                      @@ Las următorul cititor să încerce.
    citeste();
    P(mutexC);
    cititori = cititori - 1;
    if (cititori == 0) V(faraScriitori);  @@ Ultimul cititor îi lasă pe scriitori.
    V(mutexC);
}

process Scriitor {
    P(mutexS);                            @@ Lightswitch-ul scriitorilor, pe `faraCititori`:
    scriitori = scriitori + 1;
    if (scriitori == 1) P(faraCititori);  @@^ primul scriitor îi oprește pe cititorii noi.
    V(mutexS);
    P(faraScriitori);                     @@ Scriitorii scriu câte unul.
    scrie();
    V(faraScriitori);
    P(mutexS);
    scriitori = scriitori - 1;
    if (scriitori == 0) V(faraCititori);  @@ Ultimul scriitor îi lasă din nou pe cititori.
    V(mutexS);
}
```

=== Varianta 4: cea de la curs (semafor binar divizat, pasarea ștafetei)

Cursul rezolvă aceeași problemă altfel: un singur mutex `e`, două cozi (`r` pentru cititori, `w` pentru scriitori) și patru contoare. Cine iese decide cine intră și îi *predă* mutex-ul.

#p2
```c
int nr = 0, nw = 0;           @@ Câți cititori citesc acum; câți scriitori scriu acum (0 sau 1).
int dr = 0, dw = 0;           @@ Câți cititori așteaptă („delayed readers”); câți scriitori așteaptă.
sem e = 1;                    @@ Mutex-ul care protejează cele patru contoare.
sem r = 0, w = 0;             @@ Cozile: aici dorm cititorii și scriitorii care nu pot intra.

process Cititor {
    P(e);
    if (nw > 0) {             @@ Scrie cineva acum: nu pot intra.
        dr = dr + 1;          @@^ Mă număr printre cititorii care așteaptă,
        V(e);                 @@^ eliberez mutex-ul
        P(r);                 @@^ și dorm. Când mă trezește cineva, *primesc* mutex-ul de la el.
    }
    nr = nr + 1;              @@ Intru (țin mutex-ul, fie luat de mine, fie primit).
    if (dr > 0) {             @@ Mai așteaptă cititori: îi las și pe ei, unul câte unul.
        dr = dr - 1;          @@^
        V(r);                 @@^ Ștafeta trece la următorul cititor (nu fac `V(e)`).
    } else V(e);              @@ Nu mai așteaptă nimeni: eliberez mutex-ul.
    citeste();
    P(e);
    nr = nr - 1;              @@ Plec.
    if (nr == 0 && dw > 0) {  @@ Sunt ultimul cititor și așteaptă un scriitor:
        dw = dw - 1;          @@^
        V(w);                 @@^ îi predau mutex-ul lui.
    } else V(e);
}

process Scriitor {
    P(e);
    if (nr > 0 || nw > 0) {   @@ Citește sau scrie cineva: nu pot intra.
        dw = dw + 1;          @@^
        V(e);                 @@^
        P(w);                 @@^ Dorm până îmi predă cineva mutex-ul.
    }
    nw = nw + 1;              @@ Intru.
    V(e);                     @@ Eliberez mutex-ul: ceilalți văd `nw == 1` și așteaptă.
    scrie();
    P(e);
    nw = nw - 1;              @@ Plec.
    if (dr > 0) {             @@ Așteaptă cititori: îl trezesc pe primul (el îi va trezi pe ceilalți).
        dr = dr - 1;
        V(r);
    } else if (dw > 0) {      @@ Altfel, dacă așteaptă un scriitor, îl trezesc pe el.
        dw = dw - 1;
        V(w);
    } else V(e);              @@ Nu așteaptă nimeni: eliberez mutex-ul.
}
```

#p4
#adaugat[Ghidul vechi doar pomenea varianta de la curs („semaforul binar divizat”). Aici e scrisă complet și a fost rulată prin simulator (4 cititori, 2 scriitori): niciodată un scriitor cu altcineva, nimic blocat.]
#capcana[
- La pasarea ștafetei, cel care trezește *nu* face `V(e)`. Dacă ar face și `V(e)`, și `V(r)`, ar fi două „chei” la mutex și ar intra doi deodată.
- Varianta 4, ca și varianta 1, poate înfometa scriitorii dacă vin mereu cititori noi. Contează *cine e trezit primul* la ieșire; asta se poate schimba ușor (de exemplu, scriitorul care iese trezește întâi un scriitor).
]
#petest[Pentru test ajung variantele 1–3: se scriu mai repede și se greșesc mai rar. Dacă enunțul spune „fără înfometare”, varianta 2 (turnichet) e cea mai sigură.]
#verificat[4 cititori, 2 scriitori, toate patru variantele: niciodată un scriitor cu altcineva, toate scrierile ajung.]

== Mutex fără înfometare

#p1
Un mutex obișnuit nu promite că un fir care așteaptă va intra vreodată: alte fire îl pot depăși la nesfârșit. Problema cere un mutex la care fiecare fir intră după un număr limitat de depășiri.

#p2 #p3
Codul complet și explicația rând cu rând sunt în *secțiunea 12.4* (algoritmul lui Morris). Ideea, pe scurt: firele se adună într-o primă „cameră de așteptare”. Apoi trec toate, unul câte unul, într-o a doua cameră. Cât timp se golește a doua cameră, nu mai trece nimeni din prima. Așa fiecare „val” e servit înaintea celui următor.

#p4
#petest[Ideea de reținut: *turnichetul ține pe loc noii veniți până trec cei vechi*.]

== Problema filozofilor

#p1
Cinci filozofi stau la o masă rotundă. Între fiecare doi vecini e o furculiță, deci 5 furculițe în total. Ca să mănânce, un filozof are nevoie de ambele furculițe de lângă el.

#probleme(
  [doi vecini nu pot mânca simultan (o furculiță e folosită de un singur filozof);],
  [fără blocaj: dacă toți iau furculița din stânga, toți așteaptă după cea din dreapta;],
  [filozofii care nu sunt vecini trebuie să poată mânca în paralel.],
)

=== Soluția 1 (cursul): ultimul filozof ia furculițele invers

#p2
```c
sem f[5];                                 @@ Câte un mutex pe furculiță.
for (i = 0; i < 5; i++) f[i] = 1;         @@^ Toate libere la început.

process Filozof[i = 0 to 3] {             @@ Filozofii 0, 1, 2, 3.
    while (true) {
        P(f[i]);                          @@ Iau întâi furculița cu numărul mai mic (i)…
        P(f[i + 1]);                      @@^ …apoi pe cea cu numărul mai mare (i + 1).
        mananca();
        V(f[i]);                          @@ Pun furculițele înapoi.
        V(f[i + 1]);                      @@^
        gandeste();
    }
}

process Filozof[i = 4] {                  @@ Filozoful 4 are furculițele 4 și 0.
    while (true) {
        P(f[0]);                          @@ Și el ia întâi furculița cu numărul mai mic: 0…
        P(f[4]);                          @@^ …apoi pe 4. Adică *invers* față de ceilalți.
        mananca();
        V(f[0]);
        V(f[4]);
        gandeste();
    }
}
```

Toți iau întâi furculița cu numărul mai mic. E ordinea resurselor (2.13), deci nu se poate forma un cerc de așteptare.

=== Soluția 2 (cartea): „chelnerul”

#p2
```c
sem chelner = 4;                          @@ Multiplex: cel mult 4 filozofi la masă odată.
sem f[5];
for (i = 0; i < 5; i++) f[i] = 1;

process Filozof[i = 0 to 4] {
    while (true) {
        P(chelner);                       @@ Mă așez la masă (dacă nu sunt deja 4).
        P(f[i]);                          @@ Furculița din stânga.
        P(f[(i + 1) % 5]);                @@ Furculița din dreapta.
        mananca();
        V(f[i]);
        V(f[(i + 1) % 5]);
        V(chelner);                       @@ Mă ridic de la masă.
        gandeste();
    }
}
```

Cu 4 filozofi la masă și 5 furculițe, măcar unul are ambele furculițe, deci nu se blochează toți.

#p4
#capcana[„Un mutex în jurul mesei” e corect, dar lasă un singur filozof să mănânce: serializare, deci 0 puncte.]
#verificat[Varianta naivă (toți iau întâi stânga) se blochează. Ambele soluții merg cu 5 filozofi × 3 mese.]

== Fumătorii

#p1
Ca să faci o țigară îți trebuie trei ingrediente: tutun, hârtie și chibrituri. Un *agent* pune pe masă două dintre ele. Trei fumători au fiecare *un* ingredient, în cantitate nelimitată. Trebuie să se trezească exact fumătorul care are ingredientul lipsă.

Codul agenților e dat și nu se schimbă: trei fire, fiecare pune o pereche de ingrediente.

*De ce e grea.* Un fumător care face `P(tutun); P(hartie)` poate lua tutunul, în timp ce altul ia hârtia. Atunci niciunul nu mai are ce-i trebuie: blocaj. *Soluția:* trei fire ajutătoare, „pusherii”, câte unul pe ingredient. Ei țin minte ce e pe masă și trezesc fumătorul potrivit.

#p2
```c
// date de enunț (nu se schimbă)
sem agent = 1;                            @@ Agentul pune o pereche doar după ce s-a făcut țigara precedentă.
sem tutun = 0, hartie = 0, chibrit = 0;   @@ Câte un semafor pentru fiecare ingredient pus pe masă.

process AgentA {                          @@ Agentul A pune tutun și hârtie.
    while (true) { P(agent); V(tutun); V(hartie); }
}
process AgentB {                          @@ Agentul B pune hârtie și chibrituri.
    while (true) { P(agent); V(hartie); V(chibrit); }
}
process AgentC {                          @@ Agentul C pune tutun și chibrituri.
    while (true) { P(agent); V(tutun); V(chibrit); }
}

// soluția
bool eTutun = false, eHartie = false, eChibrit = false;  @@ „Tabla de scor”: ce ingredient e pe masă și n-a fost încă folosit.
sem mutex = 1;                                           @@ Protejează tabla de scor.
sem fumTutun = 0, fumHartie = 0, fumChibrit = 0;         @@ Aici doarme fiecare fumător. `fumTutun` = fumătorul care ARE tutun.

process PusherTutun {
    while (true) {
        P(tutun);                         @@ Aștept să apară tutun pe masă.
        P(mutex);
        if (eHartie) {                    @@ Hârtia e deja pe masă: tutun + hârtie…
            eHartie = false;
            V(fumChibrit);                @@^ …deci îl trezesc pe cel care are chibrituri.
        } else if (eChibrit) {            @@ Chibriturile sunt deja pe masă: tutun + chibrit…
            eChibrit = false;
            V(fumHartie);                 @@^ …deci îl trezesc pe cel care are hârtie.
        } else {
            eTutun = true;                @@ Sunt primul pusher: țin minte că e tutun pe masă.
        }
        V(mutex);
    }
}

process PusherHartie {
    while (true) {
        P(hartie);
        P(mutex);
        if (eTutun) {                     @@ hârtie + tutun: lipsesc chibriturile.
            eTutun = false;
            V(fumChibrit);
        } else if (eChibrit) {            @@ hârtie + chibrit: lipsește tutunul.
            eChibrit = false;
            V(fumTutun);
        } else {
            eHartie = true;
        }
        V(mutex);
    }
}

process PusherChibrit {
    while (true) {
        P(chibrit);
        P(mutex);
        if (eTutun) {                     @@ chibrit + tutun: lipsește hârtia.
            eTutun = false;
            V(fumHartie);
        } else if (eHartie) {             @@ chibrit + hârtie: lipsește tutunul.
            eHartie = false;
            V(fumTutun);
        } else {
            eChibrit = true;
        }
        V(mutex);
    }
}

process FumatorCuTutun {
    while (true) {
        P(fumTutun);                      @@ Dorm până pun pusherii hârtie + chibrit.
        faTigara();
        V(agent);                         @@ Îi spun agentului că poate pune altă pereche.
        fumeaza();                        @@ Fumez *după* `V(agent)`: ceilalți nu mă așteaptă.
    }
}
process FumatorCuHartie {
    while (true) { P(fumHartie); faTigara(); V(agent); fumeaza(); }
}
process FumatorCuChibrituri {
    while (true) { P(fumChibrit); faTigara(); V(agent); fumeaza(); }
}
```

#p4
#corectat[Ghidul vechi scria doar `PusherTutun` și `FumatorCuChibrituri`, cu „la fel pentru celelalte”. Aici sunt scrise toate cele 3 agenți, 3 pusheri și 3 fumători.]
#petest[Tiparul de reținut: *tabla de scor*. Variabile booleene sub un mutex. Primul care vine notează, al doilea decide și trezește firul potrivit.]
#verificat[3 runde: de fiecare dată se trezește exact fumătorul căruia îi lipsea ingredientul.]
