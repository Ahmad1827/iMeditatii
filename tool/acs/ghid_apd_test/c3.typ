#import "tpl.typ": *

= Problemele clasice (cartea, cap. 4)

== Producător–consumator

#probleme(
  [consumatorul nu are voie să ia dintr-un buffer gol (trebuie să aștepte);],
  [producătorul nu are voie să pună într-un buffer plin;],
  [doi producători (sau doi consumatori) nu au voie să scrie (citească) simultan aceeași poziție și să strice indicii `ultim` / `prim`.],
)

*Ideea.* Două semafoare-contor care se completează: `gol` numără locurile libere (inițial k), `plin` numără elementele (inițial 0). Invariant: `gol + plin = k` (în afara momentelor de tranziție). Producătorul consumă un loc gol și produce un element plin, iar consumatorul invers.

*Varianta din curs: M producători, N consumatori, buffer circular de k elemente.*

```c
typeT buf[k];
int prim = 0, ultim = 0;               // partajate
sem gol = k, plin = 0;                 // contoare (S1, S2)
sem mutexP = 1, mutexC = 1;            // S3: un mutex pentru fiecare capăt

process Producator[i = 1 to M] {      process Consumator[i = 1 to N] {
  while (true) {                         while (true) {
    v = produce();   // în afara SC         P(plin);      // există element?
    P(gol);          // există loc?          P(mutexC);
    P(mutexP);                               w = buf[prim];
    buf[ultim] = v;                          prim = (prim + 1) % k;
    ultim = (ultim + 1) % k;                 V(mutexC);
    V(mutexP);                               V(gol);       // un loc liber în plus
    V(plin);         // un element în plus   consuma(w);   // în afara SC
  }                                      }
}                                      }
```

*De ce două mutex-uri.* Un producător și un consumator lucrează la capete diferite ale cozii (`ultim`, respectiv `prim`), deci pot lucra simultan. Un singur mutex pentru ambii ar serializa ce nu trebuie. Cu un singur producător și un singur consumator, mutex-urile nu mai sunt necesare.

#capcana[
- *Ordinea `P(gol); P(mutexP)` contează.* Invers (`P(mutexP); P(gol)`), un producător care găsește bufferul plin doarme ținând mutex-ul. Merge doar pentru că consumatorii au alt mutex. Cu un mutex comun ar fi blocaj: consumatorul nu mai poate intra să elibereze un loc.
- `produce()` și `consuma()` *în afara* secțiunii critice: altfel serializezi munca propriu-zisă.
]

#verificat[3 producători, 2 consumatori, k = 2: toate elementele ajung exact o dată. Fără `mutexP`, cu 2 producători, simulatorul găsește un element suprascris.]

== Cititori–scriitori

#probleme(
  [un scriitor are nevoie de resursă în exclusivitate (nici alt scriitor, nici cititori);],
  [oricâți cititori pot citi simultan;],
  [(varianta corectă) scriitorii nu au voie să fie înfometați de un șir continuu de cititori.],
)

*Varianta 1: lightswitch (cititorii au prioritate).*

```c
int cititori = 0;
sem mutexC = 1, cameraGoala = 1;

process Cititor {                      process Scriitor {
    P(mutexC);                             P(cameraGoala);
    cititori++;                            scrie();
    if (cititori == 1) P(cameraGoala);     V(cameraGoala);
    V(mutexC);                         }
    citeste();
    P(mutexC);
    cititori--;
    if (cititori == 0) V(cameraGoala);
    V(mutexC);
}
```

Corectă, dar *scriitorul poate fi înfometat*: cât timp intră mereu un cititor nou înainte să plece ultimul, `cameraGoala` nu se mai eliberează.

*Varianta 2: fără înfometare (turnichet).*

```c
sem turnichet = 1;    // în plus

process Cititor {                      process Scriitor {
    P(turnichet); V(turnichet);            P(turnichet);    // opresc cititorii noi
    lock(swCititori, cameraGoala);         P(cameraGoala);  // aștept să plece cei din cameră
    citeste();                             V(turnichet);
    unlock(swCititori, cameraGoala);       scrie();
}                                          V(cameraGoala);
                                       }
```

Un scriitor care sosește ține turnichetul: cititorii noi rămân la turnichet, iar cei din cameră termină și pleacă. Ultimul eliberează `cameraGoala`.

*Varianta 3: prioritate la scriitori (cartea, 4.2.6).* Cât timp există *vreun* scriitor care așteaptă, nu mai intră cititori:

```c
sem faraCititori = 1, faraScriitori = 1;
// swCititori, swScriitori: două lightswitch-uri

process Cititor {                         process Scriitor {
    P(faraCititori);                          lock(swScriitori, faraCititori);  // primul scriitor îi oprește pe cititori
    lock(swCititori, faraScriitori);          P(faraScriitori);                 // scriitorii scriu unul câte unul
    V(faraCititori);                          scrie();
    citeste();                                V(faraScriitori);
    unlock(swCititori, faraScriitori);        unlock(swScriitori, faraCititori);
}                                         }
```

#idee[Cursul folosește pentru aceeași problemă tehnica *semaforului binar divizat* cu „pasarea ștafetei” (semafoarele `e`, `r`, `w` și contoarele `nr`, `nw`, `dr`, `dw`). Ideea e aceeași: cine iese decide cine intră. Pentru test ajung variantele de mai sus, care se scriu mai repede și se greșesc mai rar.]

#verificat[4 cititori, 2 scriitori, toate trei variantele: niciodată scriitor cu altcineva, toate scrierile ajung.]

== Mutex fără înfometare

Un mutex obișnuit nu garantează că un fir care așteaptă va intra vreodată, pentru că alții îl pot depăși la nesfârșit. Soluția din carte (algoritmul lui Morris) folosește *două camere de așteptare* și două turnichete: firele se adună în prima cameră, apoi trec toate în a doua, iar cât timp se golește a doua nu mai intră nimeni nou în prima. Așa fiecare „val” e servit înaintea celui următor. Ideea de reținut pentru test: *turnichetul ține pe loc noii veniți până trec cei vechi*.

== Problema filozofilor

#probleme(
  [doi vecini nu pot mânca simultan (o furculiță e folosită de un singur filozof);],
  [fără blocaj: dacă toți iau furculița din stânga, toți așteaptă după cea din dreapta;],
  [filozofii care nu sunt vecini trebuie să poată mânca în paralel.],
)

*Soluția 1 (cursul): ultimul filozof ia furculițele în ordine inversă* (ordinea resurselor):

```c
sem f[5] = {1, 1, 1, 1, 1};      // furculițele

process Filozof[i = 0 to 3] {        process Filozof[i = 4] {
  while (true) {                       while (true) {
    P(f[i]); P(f[i + 1]);                P(f[0]); P(f[4]);   // invers!
    mananca();                           mananca();
    V(f[i]); V(f[i + 1]);                V(f[0]); V(f[4]);
    gandeste();                          gandeste();
  }                                    }
}                                    }
```

Toți iau întâi furculița cu indicele mai mic, deci nu se poate forma cercul de așteptare.

*Soluția 2 (cartea): „chelnerul”*, un multiplex care lasă cel mult 4 filozofi la masă. Cu 4 filozofi și 5 furculițe, măcar unul are ambele furculițe.

```c
sem chelner = 4;
P(chelner); P(f[i]); P(f[(i + 1) % 5]);
mananca();
V(f[i]); V(f[(i + 1) % 5]); V(chelner);
```

#capcana[Soluția „un mutex în jurul mesei” e corectă, dar lasă un singur filozof să mănânce: serializare, deci 0 puncte la test.]

#verificat[varianta naivă (toți iau întâi stânga) se blochează; ambele soluții merg cu 5 filozofi × 3 mese.]

== Fumătorii

*Enunț.* Un agent pune pe masă două ingrediente din trei (tutun, hârtie, chibrituri). Trei fumători au fiecare *un* ingredient în cantitate nelimitată. Trebuie să se trezească exact fumătorul care are ingredientul lipsă. Codul agenților e fix (3 fire, fiecare pune o pereche și face `P(agent)` înainte):

```c
sem agent = 1, tutun = 0, hartie = 0, chibrit = 0;
process AgentA { while (true) { P(agent); V(tutun); V(hartie); } }  // la fel B, C
```

*De ce e grea.* Un fumător care face `P(tutun); P(hartie)` poate lua tutunul, în timp ce altul ia hârtia: blocaj. *Soluția: pusheri*, câte un fir intermediar pentru fiecare ingredient, care țin minte ce e pe masă și trezesc fumătorul potrivit.

```c
bool eTutun = false, eHartie = false, eChibrit = false;
sem mutex = 1;
sem fumTutun = 0, fumHartie = 0, fumChibrit = 0;   // fumătorul care ARE ingredientul

process PusherTutun {                // la fel pentru hârtie și chibrituri
  while (true) {
    P(tutun);
    P(mutex);
    if (eHartie)       { eHartie = false;  V(fumChibrit); }  // tutun + hârtie
    else if (eChibrit) { eChibrit = false; V(fumHartie); }   // tutun + chibrit
    else eTutun = true;              // primul venit: țin minte
    V(mutex);
  }
}

process FumatorCuChibrituri {
  while (true) { P(fumChibrit); faTigara(); V(agent); fumeaza(); }
}
```

Tiparul de reținut: *tabla de scor*. Variabile booleene protejate de un mutex, iar al doilea sosit decide și trezește firul potrivit.
