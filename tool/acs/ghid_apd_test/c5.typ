#import "tpl.typ": *

= Problemele din capitolele 6 și 7

== Căutare – inserare – ștergere (6.1)

*Enunț.* O listă înlănțuită cu trei tipuri de fire: *căutătorii* doar citesc (oricâți simultan, chiar și în timpul unei inserări); *inserătorii* adaugă la final (cel mult unul odată, dar în paralel cu căutătorii); *ștergătorii* scot din orice poziție (în exclusivitate față de toți).

```c
sem mutexInserare = 1;        // un singur inserător
sem faraCautatori = 1;        // 1 = niciun căutător înăuntru
sem faraInseratori = 1;
// swCautatori, swInseratori: lightswitch-uri

process Cautator {
  lock(swCautatori, faraCautatori);
  cauta();
  unlock(swCautatori, faraCautatori);
}
process Inserator {
  lock(swInseratori, faraInseratori);
  P(mutexInserare);
  insereaza();
  V(mutexInserare);
  unlock(swInseratori, faraInseratori);
}
process Stergator {
  P(faraCautatori); P(faraInseratori);    // mereu în aceeași ordine
  sterge();
  V(faraInseratori); V(faraCautatori);
}
```

Exact *tipul de raționament de la Exemplul 1*: pentru fiecare pereche de operații întrebi „se încurcă?”, și le sincronizezi *doar* pe cele care se încurcă.

== Baia unisex (6.2) și podul babuinilor (6.3)

*Enunț.* O baie folosită de femei și bărbați, dar niciodată de ambele sexe simultan. Cel mult 3 persoane odată. Fără înfometare. Podul babuinilor e identic: maimuțele traversează pe o frânghie în ambele sensuri, nu simultan în sensuri opuse, cel mult 5 pe frânghie.

#probleme(
  [nu au voie simultan persoane de tipuri diferite;],
  [cel mult 3 de același tip;],
  [un șir continuu de femei nu are voie să blocheze la nesfârșit bărbații (și invers).],
)

```c
sem turnichet = 1, gol = 1;
sem multiplexF = 3, multiplexB = 3;
// swFemei, swBarbati: lightswitch-uri (contor + mutex fiecare)

process Femeie {                        // Barbat e simetric
  P(turnichet);                         // S3: dacă așteaptă un bărbat, stau aici
  lock(swFemei, gol);                   // S1: prima femeie „ocupă” baia
  V(turnichet);
  P(multiplexF);                        // S2: cel mult 3
  foloseste();
  V(multiplexF);
  unlock(swFemei, gol);                 // ultima femeie o eliberează
}
```

*De ce nu înfometează.* Un bărbat care vine când baia e plină de femei rămâne blocat în `lock(swBarbati, gol)` *ținând turnichetul*. Femeile noi rămân la turnichet, cele dinăuntru ies, iar ultima eliberează `gol` și bărbatul intră.

#idee[*Modus Hall* (6.4) e același lucru, dar cu „majoritatea câștigă”: un grup trece doar dacă e mai numeros decât celălalt. Se rezolvă cu contoarele celor două tabere, un mutex și o variabilă de stare (`neutru`, `heathensRule`, `prudesRule`, `transitionToHeathens` …), iar fiecare fir decide sub mutex în ce stare trece. E o mașină de stări protejată de un mutex, cu câte o coadă pentru fiecare tabără.]

== Barul de sushi (7.1)

*Enunț.* Un bar cu 5 locuri. Dacă vii și e un loc liber, te așezi imediat. Dar dacă vii când *toate 5* sunt ocupate, aștepți ca *tot grupul* să plece înainte să te așezi (grupurile de prieteni stau împreună).

```c
int mananca = 0, asteapta = 0;
bool trebuieSaAstepte = false;      // true de când s-au umplut cele 5 locuri
sem mutex = 1, bloc = 0;

process Client {
  P(mutex);
  if (trebuieSaAstepte) {
    asteapta++;
    V(mutex);
    P(bloc);                         // mă așază cel care pleacă ultimul
  } else {
    mananca++;
    trebuieSaAstepte = (mananca == 5);
    V(mutex);
  }
  mananca_sushi();
  P(mutex);
  mananca--;
  if (mananca == 0) {                // ultimul din grup îi așază pe cei care așteaptă
    n = min(5, asteapta);
    asteapta -= n;
    mananca += n;                    // „o fac eu pentru tine”
    trebuieSaAstepte = (mananca == 5);
    for (k = 1; k <= n; k++) V(bloc);
  }
  V(mutex);
}
```

#capcana[Varianta în care clientul trezit actualizează el `mananca` după `P(bloc)` are o fereastră: între `V(bloc)` și momentul în care cel trezit reia mutex-ul, un client nou poate vedea `trebuieSaAstepte == false` și se așază înaintea celor care așteptau, peste limită. Soluția de mai sus închide fereastra: cel care pleacă face numărătoarea pentru ei.]

== Grădinița (7.2)

*Enunț.* Regula: cel mult 3 copii pentru fiecare adult. Un copil intră doar dacă regula rămâne respectată după intrarea lui. Un adult pleacă doar dacă regula rămâne respectată după plecarea lui.

*Soluția din carte cu `P(multiplex)` de 3 ori la plecarea unui adult* folosește de fapt `wait(3)`, care e interzis la test. Varianta cu contoare (cartea, 7.2.3), completată:

```c
int copii = 0, adulti = 0, asteapta = 0, pleaca = 0;
sem mutex = 1, coadaCopii = 0, coadaAdulti = 0;

process Adult {
  P(mutex);
  adulti++;
  if (asteapta > 0) {                     // adultul nou aduce copiii care așteaptă
    n = min(3, asteapta);
    for (k = 1; k <= n; k++) V(coadaCopii);
    asteapta -= n; copii += n;
  }
  V(mutex);
  // ... stă cu copiii ...
  P(mutex);
  if (copii <= 3 * (adulti - 1)) {        // poate pleca
    adulti--; V(mutex);
  } else {                                // rămâne până pleacă destui copii
    pleaca++; V(mutex);
    P(coadaAdulti);
  }
}

process Copil {
  P(mutex);
  if (copii < 3 * adulti) { copii++; V(mutex); }
  else { asteapta++; V(mutex); P(coadaCopii); }
  // ... se joacă ...
  P(mutex);
  copii--;
  if (asteapta > 0 && copii < 3 * adulti) {             // a rămas un loc: intră un copil care aștepta
    asteapta--; copii++; V(coadaCopii);
  } else if (pleaca > 0 && copii <= 3 * (adulti - 1)) { // sau poate pleca un adult
    pleaca--; adulti--; V(coadaAdulti);
  }
  V(mutex);
}
```

#verificat[În carte, la plecarea unui copil, se verifică doar dacă poate pleca un adult. Un copil care așteaptă e lăsat să intre doar de un adult nou. Simulatorul găsește scenariul: 3 copii la un adult, al 4-lea așteaptă, primii 3 pleacă, iar al 4-lea rămâne blocat deși are loc. Ramura `asteapta > 0` de mai sus rezolvă asta.]

== Petrecerea din cămin (7.3)

*Enunț.* Decanul intră într-o cameră doar dacă e goală (o percheziționează) sau dacă sunt *cel puțin 50* de studenți (oprește petrecerea). Cât timp e decanul înăuntru, nu intră niciun student, dar pot ieși. Decanul nu pleacă dintr-o petrecere până nu au ieșit toți. Dacă sunt între 1 și 49 de studenți, decanul așteaptă.

```c
int studenti = 0;
int decan = NU_E;                 // NU_E, ASTEAPTA, IN_CAMERA
sem mutex = 1, turn = 1, liber = 0, intra = 0;

process Decan {
  P(mutex);
  if (studenti > 0 && studenti < 50) {
    decan = ASTEAPTA;
    V(mutex);
    P(intra);                     // primește mutex-ul de la un student
  }
  if (studenti >= 50) {
    decan = IN_CAMERA;
    opresteParty();
    P(turn);                      // nu mai intră studenți
    V(mutex);
    P(liber);                     // primește mutex-ul de la ultimul student
    V(turn);
  } else {
    perchezitie();
  }
  decan = NU_E;
  V(mutex);
}

process Student {
  P(mutex);
  if (decan == IN_CAMERA) {
    V(mutex);
    P(turn); V(turn);             // aștept să plece decanul
    P(mutex);
  }
  studenti++;
  if (studenti == 50 && decan == ASTEAPTA) V(intra);   // pasez mutex-ul decanului
  else V(mutex);
  petrece();
  P(mutex);
  studenti--;
  if (studenti == 0 && decan == ASTEAPTA) V(intra);
  else if (studenti == 0 && decan == IN_CAMERA) V(liber);
  else V(mutex);
}
```

E *pasarea ștafetei* în forma pură: `V(intra)` și `V(liber)` înlocuiesc `V(mutex)`, iar decanul continuă ca și cum ar ține mutex-ul.

== Autobuzul (7.4)

*Enunț.* Călătorii așteaptă în stație. Când vine autobuzul, urcă toți cei care așteptau, dar cel mult 50. Cei care sosesc în timpul îmbarcării așteaptă următorul autobuz. Autobuzul pleacă imediat dacă nu așteaptă nimeni.

```c
int asteapta = 0;
sem mutex = 1, autobuz = 0, urcat = 0;

process Autobuz {
  while (true) {
    P(mutex);                       // în timpul îmbarcării nu mai intră nimeni în stație
    n = min(asteapta, 50);
    for (k = 1; k <= n; k++) {
      V(autobuz);                   // las un călător să urce
      P(urcat);                     // și aștept să urce
    }
    asteapta = max(asteapta - 50, 0);   // „o fac eu pentru voi”
    V(mutex);
    pleaca();
  }
}

process Calator {
  P(mutex);
  asteapta++;
  V(mutex);
  P(autobuz);
  urca();
  V(urcat);
}
```

== Faneuil Hall (7.5)

*Enunț.* Imigranții intră în sală, se înregistrează și așteaptă judecătorul. Judecătorul intră, iar cât timp e înăuntru nu mai intră și nu mai iese nimeni. Când toți imigranții din sală s-au înregistrat, judecătorul îi confirmă și pleacă. Spectatorii intră și ies oricând, dar nu cât timp e judecătorul în sală.

```c
int intrati = 0, inregistrati = 0;
bool judecator = false;
sem farajudecator = 1, mutex = 1, confirmat = 0, totiInreg = 0;

process Imigrant {
  P(farajudecator); intra(); intrati++; V(farajudecator);
  P(mutex);
  seInregistreaza(); inregistrati++;
  if (judecator && intrati == inregistrati) V(totiInreg);   // pasez mutex-ul judecătorului
  else V(mutex);
  P(confirmat);
  primesteCertificat();
  P(farajudecator); iese(); V(farajudecator);
}

process Judecator {
  P(farajudecator);                 // nimeni nu mai intră sau iese
  P(mutex);
  judecator = true;
  if (intrati > inregistrati) { V(mutex); P(totiInreg); }   // revin cu mutex-ul
  for (k = 1; k <= inregistrati; k++) V(confirmat);
  intrati = inregistrati = 0;
  judecator = false;
  V(mutex);
  V(farajudecator);
}

process Spectator {
  P(farajudecator); intra(); V(farajudecator);
  priveste();
  P(farajudecator); iese(); V(farajudecator);
}
```

== Cantina (7.6)

*Enunț.* Studenții mănâncă, apoi pleacă. Niciun student nu are voie să rămână singur la masă: nu te așezi singur cu cineva care tocmai pleacă și nu pleci lăsând pe cineva singur. Ideea soluției: contoare `mananca` și `gataDePlecare`, un mutex și o coadă `okSaPlece`. Un student care ar lăsa singur pe cineva care încă mănâncă așteaptă. Când al doilea termină de mâncat, îl eliberează pe primul (`V(okSaPlece)`) și pleacă împreună. Același tipar: *contoare sub mutex, iar cel care schimbă starea decide cine pleacă*.
