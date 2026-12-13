#import "tpl.typ": *

= Exemplul 1 rezolvat pe larg: arborele construit în paralel

== Enunțul, pe scurt

#p1
N fire construiesc împreună un *arbore binar* (nu de căutare). Fiecare fir primește o listă de perechi `(id, părinte)`: nodul `id` trebuie pus ca fiu al nodului `părinte`. Rădăcina (nodul 0) există deja. La final, un fir ales de tine afișează arborele cu `print_inorder(root)`.

Detalii din enunț:
- Un nod e `TreeNode {left, right, id}`. Ai funcția `find(root, id)`, care întoarce nodul sau `NULL`.
- Listele sunt ordonate astfel încât să nu apară blocaje din cauza așteptării unui nod creat de alt fir.
- Toate firele cunosc N, M (numărul total de noduri) și `root`.
- Reguli: doar *semafoare*. Barieră sau blocarea tuturor firelor până termină toate: *−25%*. Serializarea unor operații care nu se încurcă: *0 puncte*. Fiecare busy-waiting: *−25%*. *Enumerați problemele de sincronizare înainte de cod.*

== Gândirea, pas cu pas

*Actorii:* N fire identice, fiecare cu lista lui. *Datele comune:* arborele, adică câmpurile `left` și `right` ale fiecărui nod.

Ia fiecare operație a unui fir și întreabă-te: ce se poate strica dacă alt fir face ceva în același timp?

#tabel(columns: (0.34fr, 0.46fr, 0.2fr),
  [*Operația*], [*Ce se poate strica*], [*Tipar*],
  [`find(root, părinte)`], [părintele nu a fost încă adăugat de alt fir, deci `find` întoarce `NULL`], [semnalizare, un semafor pe nod],
  [`if (p.left == NULL)` \ `  p.left = nou;` \ `else p.right = nou;`], [două fire adaugă în același timp un fiu la *același* nod: amândouă văd `left == NULL`, iar al doilea îl șterge pe primul], [mutex pe nod],
  [`print_inorder(root)`], [afișarea începe înainte să fie adăugate toate nodurile], [„ultimul anunță”],
)

Ce *nu* se încurcă (deci nu sincronizezi, altfel pierzi tot punctajul):
- două inserări sub *părinți diferiți*: modifică noduri diferite;
- crearea nodului nou (`new TreeNode(id)`): nodul e doar al tău până îl legi în arbore;
- `find` în timp ce alt fir leagă un nod în altă parte: citește pointeri care sunt fie `NULL`, fie un nod complet. De aceea nodul nou se pregătește complet *înainte* să fie legat.

== Rezolvarea, așa cum o scrii la test

#probleme(
  [*Adăugarea unui fiu la un nod care nu a fost încă creat*: firul trebuie să aștepte până există părintele.],
  [*Adăugarea simultană a doi fii la același nod*: testul `left == NULL` și atribuirea trebuie făcute de un singur fir odată, pentru fiecare nod.],
  [*Afișarea*: firul care afișează trebuie să aștepte să fie gata arborele, fără să le blocheze pe celelalte.],
)

*Descrierea soluției.*
- *S1:* un vector de semafoare `creat[M]`. Toate pornesc de la 0, în afară de rădăcină, care pornește de la 2 (există deja și poate primi 2 fii). Înainte să adaug un fiu la `p`, fac `P(creat[p])`. După ce am adăugat nodul `id`, fac `V(creat[id])` *de două ori*: nodul poate primi cel mult 2 fii, deci cel mult 2 fire vor aștepta după el.
- *S2:* un mutex `m` *în fiecare nod*, luat în jurul testului și al atribuirii.
- *S3:* un contor `count`, protejat de `countMutex`. Fiecare fir îl crește când își termină lista. Ultimul face `V(done)`. Doar firul 1 face `P(done)` și afișează.

#p2
```c
// Variabile partajate
sem creat[M];                             @@ S1: câte un semafor pe nod: „câte fire mai pot adăuga un fiu la nodul ăsta”.
sem countMutex = 1;                       @@ S3: protejează `count`.
sem done = 0;                             @@ S3: firul 1 doarme aici până termină toate.
int count = 0;                            @@ S3: câte fire și-au terminat lista.
// în TreeNode adaug câmpul  sem m;  (mutex-ul nodului, pus pe 1 în constructor)

// Inițializare, înainte să pornească firele
creat[0] = 2;                             @@ Rădăcina există deja și poate primi 2 fii.
for (i = 1; i < M; i++) creat[i] = 0;     @@ Celelalte noduri nu există încă.
root->m = 1;                              @@ Mutex-ul rădăcinii (celelalte noduri îl primesc în constructor).

process Fir[tid = 1 to N] {
    for (Pereche p in listaMea) {         @@ Iau perechile mele, pe rând.
        TreeNode *nou = new TreeNode(p.id);   @@ Pregătesc nodul complet: `left = right = NULL`, `m = 1`. E doar al meu până îl leg.
        P(creat[p.parinte]);              @@ S1: aștept să existe părintele (și îmi iau unul din cele 2 „locuri de fiu”).
        TreeNode *par = find(root, p.parinte);   @@ Acum `find` sigur îl găsește.
        P(par->m);                        @@ S2: doar eu modific nodul ăsta acum.
        if (par->left == NULL) par->left = nou;   @@ Pun fiul în primul loc liber…
        else par->right = nou;            @@^ …sau în al doilea.
        V(par->m);                        @@ S2: am terminat cu nodul.
        V(creat[p.id]);                   @@ S1: nodul meu există și poate primi…
        V(creat[p.id]);                   @@^ …cel mult 2 fii, deci 2 jetoane.
    }
    P(countMutex);                        @@ S3: mă număr printre firele care au terminat.
    count = count + 1;
    if (count == N) V(done);              @@ Sunt ultimul: anunț.
    V(countMutex);
    if (tid == 1) {                       @@ Doar firul 1 așteaptă. Celelalte se termină imediat.
        P(done);                          @@^
        print_inorder(root);              @@^ Arborele e complet.
    }
}
```

#verificat[Un arbore cu 8 noduri (0 → 1, 2; 1 → 3, 4; 2 → 5; 5 → 6, 7), împărțit pe 3 fire: în orice ordine, toate nodurile ajung în arbore, niciun nod nu primește un al treilea fiu, iar afișarea vede toate nodurile.]

== De ce fiecare detaliu e așa

*De ce 2 la rădăcină și `V` de două ori?* `creat[p]` numără „câte fire mai au voie să adauge un fiu la p”. Un nod binar are cel mult 2 fii, deci după creare se fac 2 `V`. Rădăcina există de la început, deci pornește direct cu 2.

*Alternativa la fel de bună: turnichetul.* `creat[p]` pornește de la 0 (rădăcina de la 1). Creatorul face *un* singur `V`. Fiecare fir care are nevoie de p face `P(creat[p]); V(creat[p]);`. Merge pentru oricâți fii (arbore oarecare, listă, graf). Codul complet; diferă doar rândurile 7, 14–15 și 21:

```c
sem creat[M];
sem countMutex = 1, done = 0;
int count = 0;
// în TreeNode:  sem m;   (pus pe 1 în constructor)

// Inițializare, înainte să pornească firele
creat[0] = 1;                             @@ Rădăcina există: *un* jeton (nu 2).
for (i = 1; i < M; i++) creat[i] = 0;
root->m = 1;

process Fir[tid = 1 to N] {
    for (Pereche p in listaMea) {
        TreeNode *nou = new TreeNode(p.id);
        P(creat[p.parinte]);              @@ Aștept să existe părintele…
        V(creat[p.parinte]);              @@^ …și pun jetonul înapoi, ca să afle și alții (turnichet).
        TreeNode *par = find(root, p.parinte);
        P(par->m);
        if (par->left == NULL) par->left = nou;
        else par->right = nou;
        V(par->m);
        V(creat[p.id]);                   @@ Un singur `V`: „nodul meu există”. Oricâte fire pot afla asta.
    }
    P(countMutex);
    count = count + 1;
    if (count == N) V(done);
    V(countMutex);
    if (tid == 1) {
        P(done);
        print_inorder(root);
    }
}
```

Simulatorul confirmă că ambele variante sunt corecte.

*De ce un mutex pe nod și nu unul global?* Unul global ar serializa inserările sub părinți diferiți, care nu se încurcă: *0 puncte*. Varianta cu mutex global dă rezultatul *corect* (simulatorul o confirmă), deci n-o să vezi greșeala în rezultat, ci în punctaj.

*De ce nu barieră la final?* Bariera ar ține toate firele până termină toate. Enunțul spune explicit că asta costă 25%. Cu `count` + `done`, doar firul care afișează așteaptă.

*De ce `count` sub mutex?* `count = count + 1` înseamnă citește, adună, scrie. Fără mutex, două fire pot scrie aceeași valoare. Atunci `count` nu mai ajunge la N, iar firul 1 doarme pentru totdeauna.

*De ce `if (count == N)` tot sub mutex?* Dacă l-ai muta după `V(countMutex)`, ai citi `count` fără mutex, în timp ce alte fire îl modifică. Corectorul vede o citire nesincronizată a unei variabile partajate și depunctează.

#precizat[Ghidul vechi spunea că, mutat după mutex, testul ar putea face ca „un fir să citească o valoare veche”. Mai exact: fiecare fir citește după propria creștere, iar `count` doar crește, deci *cel puțin un* fir vede N și firul 1 nu rămâne blocat. Ce se poate întâmpla e ca mai multe fire să vadă N și să facă fiecare câte un `V(done)` (inofensiv aici). Greșeala e de principiu: citești o variabilă partajată fără sincronizare.]

#p4
#capcana[
- *Fără mutex-ul din nod:* simulatorul găsește ordinea în care două fire văd `left == NULL`, iar un fiu se pierde.
- *`P(par->m)` înainte de `P(creat[...])`:* încă nu ai nodul. Ordinea e: aștepți să existe, îl găsești, îl blochezi.
- *Busy-waiting cu `find`:* `while (find(root, p.parinte) == NULL);` costă 25%, iar dacă îl faci pentru fiecare pereche, de mai multe ori.
- *Spune unde se inițializează `m`* (în constructor sau imediat după `new`). Soluția oficială o spune într-o observație.
]

== Ce barem să te aștepți

Baremul nu e public. După structura soluției oficiale, o împărțire rezonabilă:

#barem(
  ([lista problemelor de sincronizare (toate trei, formulate clar)], 20),
  ([S1: așteptarea creării părintelui (semafoare pe nod, inițializate corect, `V` după creare)], 25),
  ([S2: excluderea mutuală la nivel de nod (nu globală)], 20),
  ([S3: afișarea după ce termină toate, fără barieră, de un singur fir], 20),
  ([declarații, inițializări, comentarii, cod coerent], 15),
)

== Variații probabile (exersează-le)

#tabel(columns: (1fr, 1fr),
  [*Dacă se schimbă…*], [*Schimbi…*],
  [arbore *oarecare* (oricâți fii, listă de fii)], [`creat[]` ca turnichet (`P` apoi `V`); mutex pe nod în jurul adăugării în listă],
  [arbore *de căutare* (inserezi valori, nu știi părintele)], [blocarea „mână peste mână” pe drumul de la rădăcină (Problema 9.2)],
  [*listă* înlănțuită, „inserează după nodul d”], [la fel ca arborele oarecare (Problema 9.1)],
  [*graf* de dependențe între task-uri], [un semafor pe task, turnichet pentru fiecare predecesor (Problema 9.3)],
  [fiecare nod ține un *contor din subarbore*], [după inserare urci spre rădăcină, cu câte un mutex odată (Testul simulat 1)],
  [*fiecare fir* afișează ce a adăugat, în ordinea firelor], [ordine strictă cu `s[tid]` (Problema 8.3)],
)
