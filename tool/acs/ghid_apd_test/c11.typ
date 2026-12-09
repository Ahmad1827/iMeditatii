#import "tpl.typ": *

= Greșelile care costă și foaia de memorat

== Cele 12 greșeli cele mai frecvente

#tabel(columns: (auto, 1fr, 1fr),
  [*\#*], [*Greșeala*], [*Corect*],
  [1], [un mutex global în jurul întregii lucrări], [un mutex pe fiecare resursă independentă (nod, cont, bucket)],
  [2], [`while (!gata);` sau `while (count < N);`], [`P(gata)` pe un semafor pe care altcineva face `V`],
  [3], [barieră ca să aștepte un singur fir], [„ultimul anunță”: `count` + `done`, doar firul ales face `P(done)`],
  [4], [`P(s)` în loc de `P(s); V(s)` când mai mulți așteaptă același eveniment], [turnichet, sau `V` de exact atâtea ori câți așteaptă],
  [5], [`if (count == N)` citit în afara mutex-ului], [testul sub același mutex cu incrementarea],
  [6], [aștepți (`P` pe o coadă) ținând un mutex de care are nevoie cel care te-ar trezi], [`V(mutex)` înainte de `P(coada)`, sau pasarea ștafetei (cel care te trezește îți dă mutex-ul)],
  [7], [două mutex-uri luate în ordini diferite de fire diferite], [ordine globală (după id, de sus în jos în arbore)],
  [8], [`wait(3)` / `signal(N)`], [`for` cu `P` sau `V` de câte ori trebuie],
  [9], [variabile partajate nedeclarate sau neinițializate], [bloc „Variabile partajate” sus, cu valorile inițiale],
  [10], [semafor citit ca variabilă (`if (s == 0)`)], [contor separat, sub mutex],
  [11], [lucrul propriu-zis (`produce`, `calcul`, `foo`) în secțiunea critică], [secțiunea critică doar în jurul datelor partajate],
  [12], [fără lista problemelor de sincronizare / fără comentarii], [lista întâi, apoi un comentariu `// S1`, `// S2` lângă fiecare `P`/`V`],
)

== Foaia de memorat: tiparele

#tabel(columns: (auto, auto, 1fr),
  [*Tipar*], [*Inițial*], [*Cod*],
  [semnalizare], [`s = 0`], [A: `a1; V(s);` · B: `P(s); b1;`],
  [rendezvous], [`aA = bA = 0`], [A: `V(aA); P(bA);` · B: `V(bA); P(aA);`],
  [mutex], [`m = 1`], [`P(m); SC; V(m);`],
  [multiplex], [`s = K`], [`P(s); zona; V(s);`],
  [turnichet], [`t = 0` sau `1`], [`P(t); V(t);`],
  [barieră (o dată)], [`m = 1, b = 0`], [`P(m); c++; if (c == N) V(b); V(m); P(b); V(b);`],
  [barieră reutilizabilă], [`t1 = t2 = 0`], [faza 1: ultimul face `V(t1)` × N, toți `P(t1)`; faza 2: ultimul (c == 0) `V(t2)` × N, toți `P(t2)`],
  [lightswitch], [`m = 1, gol = 1`], [intrare: `P(m); c++; if (c == 1) P(gol); V(m);` · ieșire: `P(m); c--; if (c == 0) V(gol); V(m);`],
  [ultimul anunță], [`m = 1, done = 0`], [`P(m); c++; if (c == N) V(done); V(m); if (eu) { P(done); … }`],
  [dependență], [`creat[i] = 0`], [creatorul: `V(creat[i])` × K · cine așteaptă: `P(creat[i])` (sau turnichet)],
  [ordinea resurselor], [`m[i] = 1`], [`P(m[min]); P(m[max]);`],
  [grup (H#sub[2]O)], [`mutex = 1, cozi = 0`], [sub mutex: contoare; cel care completează face `V` pe cozi și ține mutex-ul; după barieră, unul singur face `V(mutex)`],
  [coadă (perechi)], [`mutex = 1, cozi = 0, rdv = 0`], [cine găsește partener face `V(coadaLui)` și ține mutex-ul; după rendezvous, liderul face `V(mutex)`],
)

== Foaia de memorat: problemele din carte

#tabel(columns: (auto, 1fr),
  [*Problema*], [*Tiparele*],
  [producător–consumator], [`gol = k`, `plin = 0` (contoare) + `mutexP`, `mutexC`],
  [cititori–scriitori], [lightswitch pe `cameraGoala`; + turnichet (fără înfometare); 2 lightswitch-uri (prioritate scriitori)],
  [filozofi], [ordinea resurselor (ultimul invers) sau multiplex de N − 1],
  [fumători], [pusheri: tablă de scor (booleene sub mutex), al doilea venit trezește fumătorul],
  [sălbatici], [contor sub mutex, rendezvous cu bucătarul ținând mutex-ul],
  [frizerie], [contor de scaune sub mutex + rendezvous client–frizer],
  [Moș Crăciun], [contoare, `mosSem`, cozi pentru reni și spiriduși, `spirTex` pentru grupul de 3],
  [H#sub[2]O, râul, echipe], [contoare + cozi + mutex ținut de grup + barieră],
  [roller coaster], [`V` × C pe coada de urcare, „ultimul urcat anunță”, la fel la coborâre],
  [căutare–inserare–ștergere], [2 lightswitch-uri + mutex de inserare; ștergătorul ia ambele],
  [baie unisex, pod], [turnichet + lightswitch pe tip + multiplex pe tip],
  [sushi, autobuz], [„o fac eu pentru tine”: cel care eliberează actualizează contoarele pentru cei treziți],
  [petrecere, Faneuil], [pasarea ștafetei: `V(coada)` în loc de `V(mutex)`],
)

== Lista de verificare înainte să predai

+ Am scris *problemele de sincronizare* (S1, S2, …) înainte de cod?
+ Toate variabilele partajate sunt *declarate și inițializate*?
+ Fiecare `P` are un `V` corespunzător, pe toate drumurile (inclusiv în `else`)?
+ Am vreun `P` în timp ce țin un mutex? Cel care face `V`-ul are nevoie de acel mutex?
+ Am vreo buclă care așteaptă o condiție (busy-waiting)?
+ Am serializat ceva ce nu se încurcă (mutex global, barieră inutilă)?
+ Am folosit `wait(n)` / `signal(n)`?
+ Fiecare `P`/`V` are un comentariu care spune ce problemă rezolvă?
+ La formatul cu două probleme: am scris *ambele*?
