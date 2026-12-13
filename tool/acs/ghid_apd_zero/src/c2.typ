#import "tpl.typ": *

= Tiparele de bază (cartea, cap. 3)

Orice soluție de la test e construită din tiparele de mai jos. Învață-le până le scrii fără să te gândești. Fiecare tipar are aceleași patru părți ca problemele.

== Semnalizarea („a înainte de b”)

#p1
Firul A are instrucțiunea `a1`. Firul B are instrucțiunea `b1`. Vrem ca `a1` să se execute *înainte* de `b1`, oricare fir ar porni primul.

#p2
```c
sem a1Gata = 0;            @@ Semaforul pornește de la 0: „`a1` încă nu s-a întâmplat”.

process A {
    a1();                  @@ A face ce are de făcut.
    V(a1Gata);             @@ Apoi pune un jeton: „gata, `a1` s-a terminat”.
}

process B {
    P(a1Gata);             @@ B ia jetonul. Dacă A n-a terminat încă, bolul e gol și B doarme aici.
    b1();                  @@ B ajunge aici doar după `V`-ul lui A, deci după `a1`.
}
```

*De ce merge în ambele ordini.* Dacă B ajunge primul, doarme în `P` până face A `V`. Dacă A ajunge primul, `V` lasă un jeton în bol, iar B îl ia fără să aștepte. Semaforul „ține minte” semnalul, deci nu se pierde.

#p4
#capcana[Valoarea inițială trebuie să fie 0. Cu 1, B ar trece din prima, chiar înainte de `a1`.]
#petest[Semnalizarea e răspunsul la orice „după ce”. Cu câte un semafor pe eveniment construiești orice ordine (secțiunea 2.11).]

== Rendezvous („ne întâlnim”)

#p1
A face `a1` și apoi `a2`. B face `b1` și apoi `b2`. Niciunul nu are voie să treacă la a doua instrucțiune până nu a terminat și celălalt prima instrucțiune. Adică `a1` înainte de `b2` și `b1` înainte de `a2`.

#p2
```c
sem aAjuns = 0, bAjuns = 0;   @@ Câte un semafor pentru fiecare fir: „A a ajuns la mijloc”, „B a ajuns la mijloc”. Amândouă pornesc de la 0.

process A {
    a1();
    V(aAjuns);                @@ A anunță: „am terminat `a1`”.
    P(bAjuns);                @@ A așteaptă anunțul lui B.
    a2();                     @@ Aici B a terminat sigur `b1`.
}

process B {
    b1();
    V(bAjuns);                @@ B anunță: „am terminat `b1`”.
    P(aAjuns);                @@ B așteaptă anunțul lui A.
    b2();                     @@ Aici A a terminat sigur `a1`.
}
```

#p4
#capcana[Dacă *amândouă* firele întâi așteaptă și abia apoi anunță (`P` înainte de `V`), fiecare doarme după celălalt: *blocaj sigur*. Regula: *întâi anunți, apoi aștepți.*]
#petest[Rendezvous-ul apare în frizerie (clientul și frizerul se așteaptă unul pe altul) și în coada de dansatori (2.8).]

== Mutex (excludere mutuală)

#p1
N fire cresc același contor. Vrem ca nicio creștere să nu se piardă.

#p2
```c
int count = 0;                @@ Contorul comun.
sem mutex = 1;                @@ Mutex-ul care îl protejează. Pornește de la 1: un singur fir odată.

process T[i = 1 to N] {
    P(mutex);                 @@ Intru în secțiunea critică. Dacă e cineva înăuntru, dorm.
    count = count + 1;        @@ Citesc, adun, scriu. Nimeni nu mă poate încurca acum.
    V(mutex);                 @@ Ies. Următorul fir poate intra.
}
```

#p4
#capcana[Secțiunea critică trebuie să fie *cât mai mică*: doar rândurile care citesc și scriu date comune. Calculele locale și afișările stau în afara ei. Folosește *câte un mutex pentru fiecare resursă independentă* (fiecare nod, fiecare cont), nu unul global.]
#petest[Un mutex global în jurul întregii lucrări = *0 puncte* (serializare).]

== Multiplex („cel mult K”)

#p1
Cel mult K fire au voie odată într-o zonă de cod. E *exact* Problema 1 din Exemplul 2, cu K = 3.

#p2
```c
sem locuri = 3;               @@ Trei jetoane = trei locuri libere.

process Apelant[tid = 1 to N] {
    P(locuri);                @@ Iau un loc. Dacă sunt deja 3 fire înăuntru, bolul e gol și dorm.
    foo();                    @@ Aici sunt cel mult 3 fire odată.
    V(locuri);                @@ Las locul liber. Dacă cineva dormea în `P`, se trezește.
}
```

#p4
#idee[Mutex-ul e un multiplex cu K = 1. Valoarea semaforului = câte locuri sunt libere acum.]
#capcana[`sem locuri = 1` ar lăsa un singur fir: restricție în plus. `P(locuri)` de 3 ori la intrare ar lua toate locurile pentru un singur fir.]

== Bariera (o singură dată)

#p1
N fire. Fiecare face `rendezvous()` și apoi `punctCritic()`. Niciun fir nu are voie la `punctCritic()` până nu au terminat toate `rendezvous()`.

#p2
```c
int count = 0;                    @@ Câte fire au ajuns la barieră.
sem mutex = 1;                    @@ Protejează `count`.
sem bariera = 0;                  @@ Bariera e închisă la început (0 jetoane).

process T[i = 1 to N] {
    rendezvous();                 @@ Partea de dinainte de barieră.
    P(mutex);                     @@ Intru să mă număr.
    count = count + 1;            @@ Încă un fir a ajuns.
    if (count == N) V(bariera);   @@ Dacă sunt ultimul, pun primul jeton: deschid bariera.
    V(mutex);                     @@ Ies din secțiunea critică *înainte* să aștept.
    P(bariera);                   @@ Aștept un jeton. Primele N − 1 fire dorm aici.
    V(bariera);                   @@ Am trecut, așa că pun jetonul înapoi pentru următorul fir.
    punctCritic();                @@ Ajung aici doar după ce au sosit toate cele N.
}
```

*Cum trec toate.* Ultimul fir pune un jeton. Un fir îl ia, trece și pune imediat altul la loc. Îl ia următorul, și tot așa. Perechea `P(s); V(s)` se numește *turnichet*: lasă firele să treacă unul câte unul, cât timp e deschis.

#p4
#capcana[
- Fără `V(bariera)` după `P(bariera)`: trece un singur fir, iar ceilalți N − 2 dorm pentru totdeauna. *Blocaj.*
- `if (count == N)` pus *după* `V(mutex)`: alt fir poate schimba `count` între timp. Citește `count` doar sub mutex.
- `P(bariera)` *înainte* de `V(mutex)`: primul fir doarme ținând mutex-ul, iar ceilalți nu se mai pot număra. Blocaj.
]

== Bariera reutilizabilă (în buclă)

#p1
Firele lucrează în runde, iar la sfârșitul fiecărei runde e o barieră. Un fir rapid nu are voie să treacă de două ori prin barieră înainte să treacă ceilalți o dată.

#p2
```c
int count = 0;                              @@ Câte fire sunt acum între cele două faze.
sem mutex = 1;                              @@ Protejează `count`.
sem turnichet1 = 0, turnichet2 = 0;         @@ Două turnichete, amândouă închise la început.

process T[i = 1 to N] {
    for (r = 1; r <= RUNDE; r++) {          @@ Fiecare fir face RUNDE runde.
        runda();                            @@ Lucrul dintr-o rundă.

        // faza 1: așteaptă să ajungă toate
        P(mutex);
        count = count + 1;                  @@ Încă un fir a ajuns.
        if (count == N)                     @@ Ultimul care ajunge…
            for (k = 1; k <= N; k++) V(turnichet1);   @@^ …pune N jetoane, câte unul pentru fiecare fir.
        V(mutex);
        P(turnichet1);                      @@ Fiecare fir ia un jeton. Nu mai pune înapoi: jetoanele sunt exact N.

        punctCritic();                      @@ Aici au ajuns toate firele din runda asta.

        // faza 2: așteaptă să plece toate, ca bariera să se poată refolosi
        P(mutex);
        count = count - 1;                  @@ Încă un fir a trecut de punctul critic.
        if (count == 0)                     @@ Ultimul care trece…
            for (k = 1; k <= N; k++) V(turnichet2);   @@^ …deschide al doilea turnichet pentru toate N.
        V(mutex);
        P(turnichet2);                      @@ Nimeni nu începe runda următoare până nu termină toate faza 1.
    }
}
```

*De ce două faze.* Cu un singur turnichet, un fir rapid trece, face încă o rundă și ajunge din nou la barieră *cât timp turnichetul e încă deschis* pentru cei din runda veche. Ar trece și el, cu o rundă înaintea celorlalți. Faza a doua îl ține pe loc până pleacă toate firele din faza întâi.

#p4
#petest[`V` de N ori într-un `for` e permis. Nepermis e `V(turnichet1, N)` sau `signal(N)` ca o singură operație.]
#corectat[Ghidul vechi scria bucla rundelor ca `while (...)`. Aici e scrisă complet, cu un număr de runde.]
#verificat[Simulatorul găsește ordinea în care, cu un singur turnichet, un fir ajunge în runda 2 când altul e încă în runda 1. Cu două faze, nu se întâmplă niciodată.]

== Turnichetul (anti-înfometare)

#p1
Vrem o „ușă” prin care trec toate firele, una câte una. Dar un fir trebuie să o poată *închide*, ca să oprească noii veniți.

#p2
```c
sem turnichet = 1;            @@ Ușa e deschisă la început (un jeton).

process Oricine {
    P(turnichet);             @@ Iau jetonul: trec prin ușă.
    V(turnichet);             @@ Îl pun imediat înapoi: ușa rămâne deschisă pentru următorul.
    restulCodului();
}

process CelCareInchide {
    P(turnichet);             @@ Iau jetonul și *nu-l pun înapoi*. Cine vine acum doarme la ușă.
    astept();                 @@ Cei care trecuseră deja își termină treaba.
    V(turnichet);             @@ Redeschid ușa.
}
```

#p4
#idee[Același tipar, `P(s); V(s)`, pe un semafor care pornește de la *0* înseamnă: „aștept un eveniment care, odată produs, rămâne valabil pentru toți”. De exemplu „nodul p a fost creat”. Oricâte fire pot afla asta mai târziu (Problemele 9.1 și 9.3).]
#petest[Turnichetul scapă de înfometare la cititori–scriitori (3.2), la baia unisex (5.2), la pod (9.4) și la sala de lectură (10.2).]

== Coada (lideri și urmăritori)

#p1
Două tipuri de fire, *lideri* și *urmăritori*, intră pe ringul de dans în perechi: un lider cu un urmăritor. O pereche nouă intră abia după ce perechea de dinainte a terminat de dansat.

#p2
```c
int lideri = 0, urmatori = 0;     @@ Câți lideri și câți urmăritori așteaptă un partener.
sem mutex = 1;                    @@ Protejează contoarele. E ținut și cât dansează o pereche.
sem coadaL = 0, coadaU = 0;       @@ Cozile: aici dorm liderii și urmăritorii care n-au partener.
sem rendez = 0;                   @@ Liderul așteaptă aici să termine și urmăritorul dansul.

process Lider {
    P(mutex);                     @@ Intru să văd dacă am partener.
    if (urmatori > 0) {           @@ Așteaptă deja un urmăritor:
        urmatori = urmatori - 1;  @@^ îl scot din numărătoare
        V(coadaU);                @@^ și îl trezesc. *Nu* eliberez mutex-ul.
    } else {                      @@ Nu e niciun urmăritor:
        lideri = lideri + 1;      @@^ mă număr printre cei care așteaptă,
        V(mutex);                 @@^ eliberez mutex-ul (altfel nu m-ar putea găsi nimeni)
        P(coadaL);                @@^ și dorm până mă trezește un urmăritor.
    }
    danseaza();                   @@ Aici liderul ține mutex-ul (l-a luat el sau l-a primit de la urmăritorul care l-a trezit).
    P(rendez);                    @@ Aștept să termine și partenerul.
    V(mutex);                     @@ Abia acum poate intra altă pereche.
}

process Urmator {
    P(mutex);
    if (lideri > 0) {             @@ Așteaptă deja un lider:
        lideri = lideri - 1;      @@^ îl scot din numărătoare
        V(coadaL);                @@^ și îl trezesc. Mutex-ul rămâne luat; îl va elibera liderul.
    } else {
        urmatori = urmatori + 1;  @@ Nu e niciun lider: mă număr,
        V(mutex);                 @@^ eliberez mutex-ul
        P(coadaU);                @@^ și dorm până mă trezește un lider.
    }
    danseaza();
    V(rendez);                    @@ Anunț liderul că am terminat.
}
```

#p4
#idee[Mutex-ul e ținut *de la formarea perechii până la sfârșitul dansului*. Îl ia un fir și îl eliberează altul (liderul). E aceeași idee ca la H#sub[2]O (Exemplul 2).]
#capcana[În ramura `else`, `V(mutex)` trebuie pus *înainte* de `P(coada…)`. Dacă dormi ținând mutex-ul, nimeni nu mai poate intra să te trezească: blocaj.]

== Lightswitch („primul aprinde, ultimul stinge”)

#p1
Firele de un tip (cititorii) pot sta oricâte în cameră în același timp, dar exclud alt tip (scriitorul). E ca lumina dintr-o cameră: primul care intră o aprinde, ultimul care iese o stinge.

#p2
```c
int cititori = 0;                         @@ Câți cititori sunt în cameră.
sem mutexC = 1;                           @@ Protejează contorul `cititori`.
sem cameraGoala = 1;                      @@ 1 = nu e nimeni în cameră. Cine îl ia, „ocupă” camera.

process Cititor {
    // intrare
    P(mutexC);
    cititori = cititori + 1;              @@ Mă număr.
    if (cititori == 1) P(cameraGoala);    @@ Sunt primul cititor: ocup camera pentru toți cititorii. Dacă e un scriitor înăuntru, aștept aici.
    V(mutexC);
    citeste();                            @@ Oricâți cititori pot fi aici deodată.
    // ieșire
    P(mutexC);
    cititori = cititori - 1;              @@ Plec.
    if (cititori == 0) V(cameraGoala);    @@ Sunt ultimul cititor: eliberez camera.
    V(mutexC);
}

process Scriitor {
    P(cameraGoala);                       @@ Scriitorul ocupă camera doar pentru el.
    scrie();
    V(cameraGoala);                       @@ O eliberează.
}
```

#p4
#capcana[Primul cititor poate dormi în `P(cameraGoala)` *ținând `mutexC`*. E voit: ceilalți cititori așteaptă la `mutexC` până intră primul. Dacă ai muta `P(cameraGoala)` după `V(mutexC)`, al doilea cititor ar vedea `cititori == 2` și ar intra peste scriitor.]
#corectat[Ghidul vechi scria lightswitch-ul prescurtat, `lock(sw, cameraGoala)` și `unlock(sw, cameraGoala)`. Aici și în tot ghidul el apare întreg: rândurile de intrare (contor++, primul ocupă) și cele de ieșire (contor−−, ultimul eliberează).]

== „Ultimul anunță” (afișarea la final)

#p1
Toate firele lucrează. *Un singur fir* (ales de tine) trebuie să afișeze ceva după ce au terminat toate. Celelalte fire *nu* au voie să fie ținute pe loc. E a treia problemă din Exemplul 1.

#p2
```c
int count = 0;                    @@ Câte fire au terminat.
sem countMutex = 1;               @@ Protejează `count`.
sem done = 0;                     @@ 0 = încă n-au terminat toate.

process T[tid = 1 to N] {
    lucreaza();                   @@ Fiecare fir își face treaba, în paralel.
    P(countMutex);
    count = count + 1;            @@ Încă un fir a terminat.
    if (count == N) V(done);      @@ Ultimul care termină anunță.
    V(countMutex);
    if (tid == 1) {               @@ Doar firul 1 așteaptă. Celelalte se termină imediat.
        P(done);                  @@^ Doarme până la anunțul ultimului fir.
        afiseaza();               @@^ Acum au terminat toate.
    }
}
```

#p4
#idee[Variantă fără contor: fiecare fir face `V(gata)`, iar firul care afișează face `P(gata)` de N − 1 ori, într-un `for` (Problema 8.6).]
#capcana[O barieră (sau `P(done); V(done)` pentru toate firele) blochează *toate* firele până termină toate. Exemplul 1 depunctează asta cu 25%.]

== Un semafor pentru fiecare element (dependențe)

#p1
O operație trebuie să aștepte *un anumit* eveniment: „nodul p a fost creat”, „task-ul t s-a terminat”. Folosim un *vector de semafoare*, câte unul pentru fiecare element.

#p2
```c
sem creat[M];                         @@ Câte un semafor pentru fiecare nod.
for (i = 0; i < M; i++) creat[i] = 0; @@ Inițializare, înainte de fire: niciun nod nu e încă creat.

process Creator {                     // firul care creează nodul i
    creeaza(i);
    V(creat[i]);                      @@ Anunță: „nodul i există”.
}

process CelCareAsteapta {             // firul care are nevoie de nodul p
    P(creat[p]);                      @@ Doarme până există nodul p.
    V(creat[p]);                      @@ Pune jetonul înapoi, ca să afle și alții că p există (turnichet).
    foloseste(p);
}
```

Trei variante, după câte fire au nevoie de eveniment:

#tabel(columns: (auto, 1fr, 1fr),
  [*Câte așteaptă*], [*Cum*], [*Exemplu*],
  [exact K (știi cât)], [creatorul face `V` de K ori; fiecare face doar `P`], [arbore binar: K = 2 (Exemplul 1)],
  [oricâte], [creatorul face `V` o dată; fiecare face `P` și apoi `V` (turnichet)], [listă, arbore oarecare, graf de task-uri],
  [unul], [`V` o dată, `P` o dată], [ordinea strictă a firelor (8.3)],
)

#p4
#petest[Pe lângă semaforul „există”, pune *câte un mutex pe fiecare element* pe care îl modifică mai multe fire (fiecare nod, fiecare cont), nu unul global. Asta face diferența dintre 100% și 0% la „maximizează concurența”.]

== Pasarea ștafetei și „o fac eu pentru tine”

#p1
Uneori firul care eliberează o resursă *decide* cine intră după el și pregătește totul pentru acela. Sunt două variante ale aceleiași idei.

- *Pasarea ștafetei.* Firul trezit nu mai ia mutex-ul, ci îl *moștenește* de la cel care l-a trezit. Cel care pleacă face `V(coada)` *în loc de* `V(mutex)`. Cel trezit continuă ca și cum ar ține mutex-ul și îl eliberează el la final.
- *„O fac eu pentru tine”.* Cel care eliberează actualizează contoarele *în numele* celor pe care îi trezește, apoi face `V` de câte ori trebuie. Cei treziți nu mai ating contoarele.

#p2
Două bucăți din soluții complete, ca să vezi forma. Fiecare apare întreagă și explicată mai târziu (5.5 și 5.3).

```c
// pasarea ștafetei (petrecerea din cămin, 5.5): studentul care pleacă
P(mutex);
studenti = studenti - 1;                              @@ Plec din cameră.
if (studenti == 0 && decan == IN_CAMERA) V(liber);    @@ Sunt ultimul și decanul așteaptă: îi dau lui mutex-ul, prin `liber`. *Nu* fac `V(mutex)`.
else V(mutex);                                        @@ Altfel, eliberez mutex-ul normal.
```

```c
// „o fac eu pentru tine” (barul de sushi, 5.3): ultimul client care pleacă
if (mananca == 0) {
    n = min(5, asteapta);                     @@ Câți clienți care așteaptă pot așeza (cel mult 5).
    asteapta = asteapta - n;                  @@ Îi scot eu din „așteaptă”…
    mananca = mananca + n;                    @@^ …și îi trec eu la „mănâncă”, înainte să-i trezesc.
    for (k = 1; k <= n; k++) V(bloc);         @@ Abia acum îi trezesc, câte un `V` pentru fiecare.
}
```

#p4
#idee[Ambele închid o „fereastră”: momentul dintre `V`-ul celui care pleacă și trezirea celui care așteaptă. Fără ele, un fir abia venit ar putea „sări peste rând” exact în acel moment.]

== Ordinea resurselor (fără blocaj la două mutex-uri)

#p1
Un transfer bancar `transfer(a, b, suma)` are nevoie de mutex-urile a două conturi deodată. Dacă un fir face transferul 0 → 1 și altul 1 → 0, se pot bloca unul pe altul.

#p2
```c
sem m[M];                                   @@ Câte un mutex pentru fiecare cont.
for (i = 0; i < M; i++) m[i] = 1;           @@^ Toate pornesc de la 1 (inițializare, înainte de fire).

transfer(a, b, suma) {
    int prim = min(a, b), doi = max(a, b);  @@ Aflu care cont are numărul mai mic.
    P(m[prim]);                             @@ Iau *mereu* întâi mutex-ul cu numărul mai mic…
    P(m[doi]);                              @@^ …și apoi pe cel cu numărul mai mare.
    sold[a] = sold[a] - suma;               @@ Mut banii. Țin ambele conturi, deci nimeni nu vede banii „pe drum”.
    sold[b] = sold[b] + suma;               @@^
    V(m[doi]);                              @@ Eliberez ambele mutex-uri.
    V(m[prim]);                             @@^
}
```

#p4
#capcana[Dacă iei mutex-urile „în ordinea transferului” (`m[a]`, apoi `m[b]`), firul 1 (0 → 1) ia `m[0]`, firul 2 (1 → 0) ia `m[1]`, și fiecare îl așteaptă pe al celuilalt. *Blocaj.* Cu ordinea după număr, nu se poate forma un cerc de așteptare.]
#petest[Aceeași idee rezolvă problema filozofilor (3.4) și coborârea în arbore (9.2).]
