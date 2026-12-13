#import "tpl.typ": *

= Problemele din capitolele 6 și 7

== Căutare – inserare – ștergere (6.1)

#p1
O listă înlănțuită e folosită de trei tipuri de fire. *Căutătorii* doar citesc: oricâți odată, chiar și în timpul unei inserări. *Inserătorii* adaugă la final: cel mult unul odată, dar în paralel cu căutătorii. *Ștergătorii* scot noduri de oriunde: singuri, fără nimeni altcineva.

#probleme(
  [doi inserători simultan strică sfârșitul listei;],
  [un ștergător nu are voie să lucreze în timp ce caută sau inserează cineva;],
  [căutătorii nu trebuie opriți de inserători (nici invers).],
)

#p2
```c
int cautatori = 0, inseratori = 0;    @@ Câți căutători și câți inserători sunt acum în listă.
sem mutexC = 1, mutexI = 1;           @@ Protejează cele două contoare.
sem mutexInserare = 1;                @@ S1: un singur inserător odată.
sem faraCautatori = 1;                @@ S2: 1 = niciun căutător în listă.
sem faraInseratori = 1;               @@ S2: 1 = niciun inserător în listă.

process Cautator {
    P(mutexC);                        @@ Lightswitch-ul căutătorilor:
    cautatori = cautatori + 1;
    if (cautatori == 1) P(faraCautatori);   @@^ primul căutător ia `faraCautatori` (îi oprește pe ștergători).
    V(mutexC);
    cauta();                          @@ S3: oricâți căutători, chiar cu un inserător în paralel.
    P(mutexC);
    cautatori = cautatori - 1;
    if (cautatori == 0) V(faraCautatori);   @@ Ultimul căutător îl eliberează.
    V(mutexC);
}

process Inserator {
    P(mutexI);                        @@ Lightswitch-ul inserătorilor:
    inseratori = inseratori + 1;
    if (inseratori == 1) P(faraInseratori); @@^ primul inserător ia `faraInseratori`.
    V(mutexI);
    P(mutexInserare);                 @@ S1: inserătorii lucrează câte unul.
    insereaza();
    V(mutexInserare);
    P(mutexI);
    inseratori = inseratori - 1;
    if (inseratori == 0) V(faraInseratori); @@ Ultimul inserător îl eliberează.
    V(mutexI);
}

process Stergator {
    P(faraCautatori);                 @@ S2: aștept să plece toți căutătorii…
    P(faraInseratori);                @@^ …și toți inserătorii. Mereu în ordinea asta.
    sterge();                         @@ Singur în listă.
    V(faraInseratori);
    V(faraCautatori);
}
```

#p4
#petest[E *exact raționamentul de la Exemplul 1*: pentru fiecare pereche de operații întrebi „se încurcă?” și le sincronizezi *doar* pe cele care se încurcă. Căutare + inserare nu se încurcă (inserarea adaugă la final un nod deja complet), deci nu le sincronizezi.]
#capcana[Dacă doi ștergători ar lua `faraCautatori` și `faraInseratori` în ordini diferite, s-ar putea bloca. Ia-le mereu în aceeași ordine.]
#verificat[3 căutători, 3 inserători, 2 ștergători: niciodată un ștergător cu altcineva, niciodată doi inserători.]

== Baia unisex (6.2) și podul babuinilor (6.3)

#p1
O baie e folosită de femei și de bărbați, dar niciodată de ambele sexe în același timp. Înăuntru pot fi cel mult 3 persoane. Un șir lung de femei nu are voie să-i țină pe bărbați afară la nesfârșit (și invers). Podul babuinilor e aceeași problemă: maimuțele trec pe o frânghie în ambele sensuri, nu simultan în sensuri opuse, cel mult 5 odată.

#probleme(
  [nu au voie simultan persoane de tipuri diferite;],
  [cel mult 3 de același tip;],
  [un șir continuu de femei nu are voie să blocheze la nesfârșit bărbații (și invers).],
)

#p2
```c
sem turnichet = 1;                    @@ S3: ușa de la intrare. Cine așteaptă la baie o ține închisă.
sem gol = 1;                          @@ S1: 1 = baia e goală.
sem multiplexF = 3, multiplexB = 3;   @@ S2: cel mult 3 femei / cel mult 3 bărbați.
int femei = 0, barbati = 0;           @@ Lightswitch-urile: câte femei / câți bărbați sunt în baie.
sem mutexF = 1, mutexB = 1;           @@^ și mutex-urile lor.

process Femeie {
    P(turnichet);                     @@ S3: dacă așteaptă un bărbat, el ține ușa și eu dorm aici.
    P(mutexF);
    femei = femei + 1;
    if (femei == 1) P(gol);           @@ S1: prima femeie ocupă baia pentru femei (așteaptă să iasă bărbații).
    V(mutexF);
    V(turnichet);                     @@ Am intrat: las ușa pentru următoarea persoană.
    P(multiplexF);                    @@ S2: cel mult 3 femei.
    foloseste();
    V(multiplexF);
    P(mutexF);
    femei = femei - 1;
    if (femei == 0) V(gol);           @@ Ultima femeie eliberează baia.
    V(mutexF);
}

process Barbat {                      @@ Exact ca Femeie, cu `barbati`, `mutexB` și `multiplexB`.
    P(turnichet);
    P(mutexB);
    barbati = barbati + 1;
    if (barbati == 1) P(gol);
    V(mutexB);
    V(turnichet);
    P(multiplexB);
    foloseste();
    V(multiplexB);
    P(mutexB);
    barbati = barbati - 1;
    if (barbati == 0) V(gol);
    V(mutexB);
}
```

*De ce nu înfometează.* Un bărbat care vine când baia e plină de femei doarme în `P(gol)` *ținând turnichetul*. Femeile noi dorm la turnichet. Cele dinăuntru ies, ultima eliberează `gol`, iar bărbatul intră.

#p4
#corectat[Ghidul vechi scria doar `Femeie`, cu „Bărbat e simetric” și lightswitch-ul prescurtat. Aici sunt amândouă, complete.]
#capcana[`V(turnichet)` se face *după* lightswitch, nu înainte. Dacă ai elibera ușa înainte, nu ar mai opri pe nimeni.]
#idee[*Modus Hall* (6.4) e aceeași problemă, dar cu „majoritatea câștigă”: un grup trece doar dacă e mai numeros decât celălalt. Codul complet e în 12.3.]
#verificat[5 femei, 5 bărbați, cel mult 3: niciodată ambele sexe, niciodată peste 3.]

== Barul de sushi (7.1)

#p1
Un bar are 5 locuri. Dacă vii și e un loc liber, te așezi imediat. Dar dacă vii când *toate 5* sunt ocupate, aștepți să plece *tot grupul* înainte să te așezi (grupurile de prieteni stau împreună).

#probleme(
  [contoarele (câți mănâncă, câți așteaptă) sunt partajate;],
  [după ce s-au umplut cele 5 locuri, nimeni nu se mai așază până nu pleacă toți;],
  [cei care așteaptă trebuie așezați înaintea celor care vin după ei.],
)

#p2
```c
int mananca = 0, asteapta = 0;        @@ Câți mănâncă acum; câți așteaptă.
bool trebuieSaAstepte = false;        @@ S2: true din momentul în care s-au umplut cele 5 locuri.
sem mutex = 1;                        @@ S1: protejează cele trei variabile.
sem bloc = 0;                         @@ Aici dorm cei care așteaptă.

process Client {
    P(mutex);
    if (trebuieSaAstepte) {           @@ Barul e „plin” (grupul n-a plecat încă):
        asteapta = asteapta + 1;      @@^ mă număr printre cei care așteaptă,
        V(mutex);                     @@^
        P(bloc);                      @@^ și dorm. Cine mă trezește m-a numărat deja la `mananca`.
    } else {                          @@ E loc:
        mananca = mananca + 1;        @@^ mă așez.
        trebuieSaAstepte = (mananca == 5);   @@^ Dacă am ocupat al 5-lea loc, ceilalți trebuie să aștepte.
        V(mutex);
    }
    mananca_sushi();
    P(mutex);
    mananca = mananca - 1;            @@ Plec.
    if (mananca == 0) {               @@ Sunt ultimul din grup:
        int n = min(5, asteapta);     @@^ câți dintre cei care așteaptă pot așeza (cel mult 5).
        asteapta = asteapta - n;      @@^ S3: îi scot eu din „așteaptă”…
        mananca = mananca + n;        @@^ …și îi trec eu la „mănâncă” („o fac eu pentru tine”).
        trebuieSaAstepte = (mananca == 5);   @@^ Dacă am așezat 5, barul e din nou plin.
        for (k = 1; k <= n; k++) V(bloc);    @@^ Abia acum îi trezesc.
    }
    V(mutex);
}
```

#p4
#capcana[Dacă *clientul trezit* și-ar actualiza singur `mananca` după `P(bloc)`, ar exista o fereastră. Între `V(bloc)` și momentul în care cel trezit reia mutex-ul, un client nou ar putea vedea `trebuieSaAstepte == false` și s-ar așeza înaintea celor care așteptau, peste limita de 5. Soluția de mai sus închide fereastra: cel care pleacă face numărătoarea pentru ei.]
#verificat[12 clienți: niciodată peste 5 la bar, nimeni nu se așază peste un grup „plin”.]

== Grădinița (7.2)

#p1
Regula: cel mult 3 copii pentru fiecare adult. Un copil intră doar dacă regula rămâne respectată după ce intră el. Un adult pleacă doar dacă regula rămâne respectată după ce pleacă el.

#probleme(
  [contoarele de copii și adulți sunt partajate;],
  [un copil care nu are loc așteaptă (până vine un adult sau pleacă un copil);],
  [un adult care nu poate pleca așteaptă (până pleacă destui copii).],
)

#p2
```c
int copii = 0, adulti = 0;            @@ Câți copii și câți adulți sunt în grădiniță.
int asteapta = 0, pleaca = 0;         @@ Câți copii așteaptă să intre; câți adulți așteaptă să plece.
sem mutex = 1;                        @@ S1: protejează cele patru contoare.
sem coadaCopii = 0, coadaAdulti = 0;  @@ S2, S3: aici dorm copiii și adulții care așteaptă.

process Adult {
    P(mutex);
    adulti = adulti + 1;              @@ Am intrat.
    if (asteapta > 0) {               @@ Așteaptă copii: cu mine e loc pentru încă 3.
        int n = min(3, asteapta);     @@^
        for (k = 1; k <= n; k++) V(coadaCopii);   @@^ Îi las să intre…
        asteapta = asteapta - n;      @@^ …și îi număr eu („o fac eu pentru tine”).
        copii = copii + n;            @@^
    }
    V(mutex);
    staCuCopiii();
    P(mutex);
    if (copii <= 3 * (adulti - 1)) {  @@ Dacă plec, regula rămâne respectată:
        adulti = adulti - 1;          @@^ plec.
        V(mutex);                     @@^
    } else {                          @@ Altfel rămân până pleacă destui copii:
        pleaca = pleaca + 1;          @@^ mă număr printre adulții care vor să plece,
        V(mutex);                     @@^
        P(coadaAdulti);               @@^ și dorm. Cine mă trezește m-a scăzut deja din `adulti`.
    }
}

process Copil {
    P(mutex);
    if (copii < 3 * adulti) {         @@ E loc pentru încă un copil:
        copii = copii + 1;            @@^ intru.
        V(mutex);                     @@^
    } else {                          @@ Nu e loc:
        asteapta = asteapta + 1;      @@^ mă pun la coadă
        V(mutex);                     @@^
        P(coadaCopii);                @@^ și dorm. Cine mă trezește m-a numărat deja în `copii`.
    }
    seJoaca();
    P(mutex);
    copii = copii - 1;                @@ Plec.
    if (asteapta > 0 && copii < 3 * adulti) {             @@ A rămas un loc și așteaptă un copil:
        asteapta = asteapta - 1;      @@^
        copii = copii + 1;            @@^
        V(coadaCopii);                @@^ îl las pe el să intre.
    } else if (pleaca > 0 && copii <= 3 * (adulti - 1)) { @@ Sau poate pleca un adult care aștepta:
        pleaca = pleaca - 1;          @@^
        adulti = adulti - 1;          @@^
        V(coadaAdulti);               @@^ îl las să plece.
    }
    V(mutex);
}
```

#p4
#precizat[Ghidul vechi spunea că soluția din carte, cu `P(multiplex)` de 3 ori la plecarea adultului, „folosește de fapt `wait(3)`, interzis la test”. Nu e chiar așa: trei `P` separate sunt *permise* (sunt trei operații, nu una). Problema reală a acelei soluții e alta: un adult care a apucat să ia 1–2 dintre cele 3 jetoane și doarme după al treilea le ține blocate, deși nu le folosește. Varianta cu contoare de mai sus evită asta.]
#verificat[În carte, când pleacă un copil, se verifică doar dacă poate pleca un adult; un copil care așteaptă e lăsat să intre doar de un adult *nou*. Simulatorul găsește scenariul: 3 copii la un adult, al 4-lea așteaptă, primii 3 pleacă, iar al 4-lea rămâne blocat deși are loc. Ramura `asteapta > 0` de mai sus (rândurile 41–44) rezolvă asta.]
#capcana[Când trezești pe cineva dintr-o coadă, actualizează contoarele *înainte* de `V`, sub mutex. Altfel alt fir poate vedea între timp un număr greșit.]

== Petrecerea din cămin (7.3)

#p1
Decanul intră într-o cameră doar dacă e goală (o percheziționează) sau dacă sunt *cel puțin 50* de studenți (oprește petrecerea). Cât timp e decanul înăuntru, nu intră niciun student, dar pot ieși. Decanul nu pleacă dintr-o petrecere până nu au ieșit toți. Dacă sunt între 1 și 49 de studenți, decanul așteaptă.

#probleme(
  [contorul de studenți și starea decanului sunt partajate;],
  [decanul așteaptă cât sunt între 1 și 49 de studenți;],
  [cât e decanul înăuntru, nu intră studenți;],
  [decanul pleacă dintr-o petrecere abia după ce au ieșit toți.],
)

#p2
```c
int studenti = 0;                     @@ Câți studenți sunt în cameră.
int decan = NU_E;                     @@ Starea decanului: NU_E, ASTEAPTA sau IN_CAMERA.
sem mutex = 1;                        @@ S1: protejează `studenti` și `decan`.
sem turn = 1;                         @@ S3: turnichet. Decanul îl ține cât e în cameră.
sem intra = 0;                        @@ S2: decanul doarme aici cât așteaptă. Primește mutex-ul de la un student.
sem liber = 0;                        @@ S4: decanul doarme aici până iese ultimul student. Primește și aici mutex-ul.

process Decan {
    P(mutex);
    if (studenti > 0 && studenti < 50) {   @@ S2: între 1 și 49: aștept.
        decan = ASTEAPTA;             @@^
        V(mutex);                     @@^
        P(intra);                     @@^ Mă trezește un student și îmi *predă* mutex-ul (nu-l mai iau eu).
    }
    if (studenti >= 50) {             @@ Petrecere:
        decan = IN_CAMERA;            @@^
        opresteParty();               @@^
        P(turn);                      @@^ S3: nu mai intră studenți.
        V(mutex);                     @@^ Eliberez mutex-ul, ca studenții să poată ieși.
        P(liber);                     @@^ S4: aștept să iasă toți. Ultimul îmi predă mutex-ul.
        V(turn);                      @@^ Redeschid turnichetul.
    } else {                          @@ Camera e goală:
        perchezitie();                @@^ o percheziționez.
    }
    decan = NU_E;                     @@ Plec. Aici țin mutex-ul în toate cazurile.
    V(mutex);
}

process Student {
    P(mutex);
    if (decan == IN_CAMERA) {         @@ S3: decanul e înăuntru:
        V(mutex);                     @@^
        P(turn);                      @@^ aștept să plece (el ține turnichetul)…
        V(turn);                      @@^ …și las turnichetul deschis pentru ceilalți.
        P(mutex);                     @@^
    }
    studenti = studenti + 1;          @@ Intru.
    if (studenti == 50 && decan == ASTEAPTA) V(intra);   @@ S2: am ajuns la 50 și decanul așteaptă: îi predau mutex-ul.
    else V(mutex);                    @@ Altfel eliberez mutex-ul normal.
    petrece();
    P(mutex);
    studenti = studenti - 1;          @@ Ies.
    if (studenti == 0 && decan == ASTEAPTA) V(intra);         @@ Camera s-a golit și decanul așteaptă: îi predau mutex-ul (va percheziționa).
    else if (studenti == 0 && decan == IN_CAMERA) V(liber);   @@ S4: sunt ultimul și decanul e în cameră: îi predau mutex-ul.
    else V(mutex);
}
```

#p4
#idee[E *pasarea ștafetei* în forma pură: `V(intra)` și `V(liber)` înlocuiesc `V(mutex)`. Decanul continuă ca și cum ar ține mutex-ul. De aceea, la rândul 26, decanul eliberează mutex-ul în toate trei cazurile.]
#capcana[Studentul care predă mutex-ul (`V(intra)` sau `V(liber)`) *nu* mai face și `V(mutex)`. Altfel ar fi două „chei” la mutex.]
#verificat[5 studenți, petrecere de la 3: decanul nu intră niciodată cu 1–2 studenți, niciun student nu intră cât e decanul înăuntru.]

== Autobuzul (7.4)

#p1
Călătorii așteaptă în stație. Când vine autobuzul, urcă toți cei care așteptau, dar cel mult 50. Cei care sosesc în timpul îmbarcării așteaptă următorul autobuz. Dacă nu așteaptă nimeni, autobuzul pleacă imediat.

#probleme(
  [contorul de călători care așteaptă e partajat;],
  [în timpul îmbarcării nu mai intră nimeni în stație;],
  [urcă cel mult 50, și doar cei care așteptau.],
)

#p2
```c
int asteapta = 0;                     @@ Câți călători sunt în stație.
sem mutex = 1;                        @@ S1, S2: protejează `asteapta`. Autobuzul îl ține cât se urcă.
sem autobuz = 0;                      @@ Călătorii dorm aici până vine autobuzul.
sem urcat = 0;                        @@ Autobuzul doarme aici până urcă un călător.

process Autobuz {
    while (true) {
        P(mutex);                     @@ S2: cât se urcă, nu mai intră nimeni în stație.
        int n = min(asteapta, 50);    @@ S3: câți urcă.
        for (k = 1; k <= n; k++) {
            V(autobuz);               @@ Las un călător să urce…
            P(urcat);                 @@^ …și aștept să urce.
        }
        asteapta = max(asteapta - 50, 0);   @@ Îi scot eu pe cei urcați din numărătoare („o fac eu pentru voi”).
        V(mutex);
        pleaca();                     @@ Dacă `n == 0`, autobuzul pleacă imediat.
    }
}

process Calator {
    P(mutex);
    asteapta = asteapta + 1;          @@ Am ajuns în stație.
    V(mutex);
    P(autobuz);                       @@ Aștept autobuzul.
    urca();
    V(urcat);                         @@ Anunț autobuzul că am urcat.
}
```

#p4
#capcana[Un călător care sosește în timpul îmbarcării doarme la `P(mutex)` (autobuzul îl ține). Nu apucă să se numere, deci nu poate urca în autobuzul ăsta. Exact ce cere enunțul.]
#verificat[7 călători, 3 locuri: niciodată peste 3 într-un autobuz, nimeni nu urcă fără să fi așteptat.]

== Faneuil Hall (7.5)

#p1
Imigranții intră în sală, se înregistrează și așteaptă judecătorul. Când intră judecătorul, nimeni nu mai intră și nu mai iese. Când toți imigranții din sală s-au înregistrat, judecătorul îi confirmă și pleacă. Spectatorii intră și ies oricând, dar nu cât e judecătorul în sală.

#probleme(
  [nimeni nu intră și nu iese cât e judecătorul în sală;],
  [contoarele (intrați, înregistrați) sunt partajate;],
  [judecătorul confirmă doar după ce s-au înregistrat toți cei din sală;],
  [imigranții primesc certificatul doar după confirmare.],
)

#p2
```c
int intrati = 0, inregistrati = 0;    @@ Câți imigranți au intrat în sală; câți s-au înregistrat.
bool judecator = false;               @@ E judecătorul în sală?
sem faraJudecator = 1;                @@ S1: ușa. Judecătorul o ține cât e în sală.
sem mutex = 1;                        @@ S2: protejează `inregistrati` și `judecator`.
sem confirmat = 0;                    @@ S4: imigranții dorm aici până îi confirmă judecătorul.
sem totiInreg = 0;                    @@ S3: judecătorul doarme aici până se înregistrează toți.

process Imigrant {
    P(faraJudecator);                 @@ S1: intru doar dacă nu e judecătorul.
    intra();
    intrati = intrati + 1;            @@ `intrati` e protejat de `faraJudecator` (cine o ține e singur la ușă).
    V(faraJudecator);
    P(mutex);
    seInregistreaza();
    inregistrati = inregistrati + 1;
    if (judecator && intrati == inregistrati) V(totiInreg);   @@ S3: judecătorul așteaptă și eu sunt ultimul: îi predau mutex-ul.
    else V(mutex);
    P(confirmat);                     @@ S4: aștept confirmarea.
    primesteCertificat();
    P(faraJudecator);                 @@ S1: ies doar după ce a plecat judecătorul.
    iese();
    V(faraJudecator);
}

process Judecator {
    P(faraJudecator);                 @@ S1: intru; nimeni nu mai intră și nu mai iese.
    P(mutex);
    judecator = true;
    if (intrati > inregistrati) {     @@ S3: nu s-au înregistrat toți:
        V(mutex);                     @@^
        P(totiInreg);                 @@^ aștept. Ultimul care se înregistrează îmi predă mutex-ul.
    }
    for (k = 1; k <= inregistrati; k++) V(confirmat);   @@ S4: îi confirm pe toți.
    intrati = 0;                      @@ Pregătesc contoarele pentru următoarea vizită.
    inregistrati = 0;                 @@^
    judecator = false;
    V(mutex);
    V(faraJudecator);                 @@ Plec: ușa se redeschide.
}

process Spectator {
    P(faraJudecator);
    intra();
    V(faraJudecator);
    priveste();
    P(faraJudecator);
    iese();
    V(faraJudecator);
}
```

#p4
#precizat[Imigrantul citește `intrati` sub `mutex`, dar alți imigranți îl modifică sub `faraJudecator`. Nu e o cursă: rândul 16 se uită la `intrati` doar dacă `judecator` e true, iar atunci judecătorul ține `faraJudecator`, deci nimeni nu poate modifica `intrati`.]
#capcana[Ultimul imigrant care se înregistrează face `V(totiInreg)` *în loc de* `V(mutex)` (pasarea ștafetei). Dacă le-ar face pe amândouă, ar fi două chei la mutex.]
#verificat[4 imigranți, 2 spectatori: nimeni nu intră sau iese cât e judecătorul înăuntru, judecătorul confirmă doar după ce s-au înregistrat toți.]

== Cantina (7.6)

#p1
Studenții își iau mâncarea, mănâncă și pleacă. Regula: *nu ai voie să pleci dacă lași singur la masă pe cineva care încă mănâncă*. Dacă ar rămâne exact un coleg care mănâncă, aștepți: fie să mai vină cineva la masă, fie să termine și el, ca să plecați împreună.

#probleme(
  [contoarele (câți mănâncă, câți vor să plece) sunt partajate;],
  [un student care ar lăsa singur pe cineva care mănâncă trebuie să aștepte;],
  [studentul care așteaptă trebuie eliberat când vine altcineva la masă sau când termină și colegul.],
)

#p2
```c
int mananca = 0;                      @@ Câți studenți mănâncă acum.
int gataDePlecare = 0;                @@ Câți au terminat și vor să plece (inclusiv cel care așteaptă).
sem mutex = 1;                        @@ S1: protejează cele două contoare.
sem okSaPlece = 0;                    @@ S2: aici doarme studentul care nu are voie încă să plece.

process Student {
    iaMancare();
    P(mutex);
    mananca = mananca + 1;            @@ M-am așezat și mănânc.
    if (mananca == 2 && gataDePlecare == 1) {   @@ S3: cineva aștepta să plece ca să nu-l lase singur pe celălalt; acum sunt și eu la masă…
        V(okSaPlece);                 @@^ …deci îl las să plece
        gataDePlecare = gataDePlecare - 1;      @@^ și îl scot eu din numărătoare.
    }
    V(mutex);
    mananca_();                       @@ Mănânc.
    P(mutex);
    mananca = mananca - 1;            @@ Am terminat de mâncat…
    gataDePlecare = gataDePlecare + 1;  @@^ …și vreau să plec.
    if (mananca == 1 && gataDePlecare == 1) {   @@ S2: aș lăsa singur pe singurul care mai mănâncă:
        V(mutex);                     @@^
        P(okSaPlece);                 @@^ aștept. Cine mă trezește m-a scos deja din `gataDePlecare`.
    } else if (mananca == 0 && gataDePlecare == 2) {   @@ S3: colegul aștepta după mine, iar acum nu mai mănâncă nimeni:
        V(okSaPlece);                 @@^ îl eliberez
        gataDePlecare = gataDePlecare - 2;  @@^ și plecăm amândoi.
        V(mutex);
    } else {                          @@ Pot pleca fără grijă: mă scot din `gataDePlecare` și eliberez mutex-ul.
        gataDePlecare = gataDePlecare - 1;  @@^
        V(mutex);
    }
    pleaca();
}
```

#p4
#adaugat[Ghidul vechi avea aici doar ideea, în cuvinte. Codul de mai sus e soluția din carte (7.6), rescrisă în notația cursului. Simulatorul a rulat-o cu 6 studenți: nimeni nu pleacă lăsând singur un coleg care mănâncă și nimic nu se blochează.]
#precizat[Ghidul vechi formula regula și ca „nu te așezi singur cu cineva care tocmai pleacă”. Soluția nu garantează asta și nici nu poate: un student care a primit deja voie să plece (sub mutex) poate fi încă la masă când se așază unul nou. Regula pe care o respectă codul e cea de la *plecare*: în momentul în care cineva primește voie să plece, nu rămâne la masă un singur coleg care încă mănâncă. Un student care vine la o masă goală are voie să mănânce singur.]
#capcana[Studentul trezit nu mai atinge contoarele: le-a actualizat deja cel care l-a trezit (rândurile 12 și 24). Același tipar ca la sushi.]
