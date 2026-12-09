#import "tpl.typ": *

= Exemplul 1 rezolvat pe larg: arborele construit în paralel

== Enunțul, pe scurt

N fire construiesc împreună un *arbore binar obișnuit* (nu de căutare) din noduri `TreeNode {left, right, id}`. Fiecare fir primește o listă de perechi `(id, părinte)`: nodul `id` trebuie adăugat ca fiu al nodului `părinte`. Se garantează că listele sunt ordonate astfel încât să nu apară blocaje din cauza așteptării unui nod creat de alt fir. Toate firele cunosc N, M (numărul total de noduri) și `root` (nodul 0, deja creat, fără fii). La final, un fir ales de tine afișează arborele cu `print_inorder(root)`. Ai la dispoziție `find(root, id)`, care întoarce nodul sau `NULL`.

Constrângeri: *semafoare*; barieră sau blocarea tuturor firelor până termină toate: *−25%*; serializarea unor operații care nu se încurcă: *0 puncte*; busy-waiting: *−25%* la fiecare utilizare; *enumerați problemele de sincronizare înainte de cod*.

== Gândirea, pas cu pas

*Actorii:* N fire identice, fiecare cu lista lui. *Datele partajate:* arborele (câmpurile `left`, `right` ale fiecărui nod).

Ce poate merge prost? Te uiți la *fiecare operație* a unui fir și te întrebi ce se întâmplă dacă alt fir face ceva în același timp:

#tabel(columns: (auto, 1fr, auto),
  [*Operația*], [*Pericolul*], [*Tipar*],
  [`find(root, părinte)`], [părintele nu a fost încă adăugat de alt fir: `find` întoarce `NULL`], [semnalizare, semafor pe nod],
  [`if (p.left == NULL) p.left = nou; else p.right = nou;`], [două fire adaugă simultan un fiu la *același* nod: ambele văd `left == NULL`, al doilea îl suprascrie pe primul], [mutex pe nod],
  [`print_inorder(root)`], [afișarea începe înainte ca toate nodurile să fie adăugate], [„ultimul anunță”],
)

Ce *nu* se încurcă (deci nu trebuie sincronizat, altfel pierzi tot punctajul):
- două inserări sub *părinți diferiți*: modifică noduri diferite;
- crearea nodului nou (`new TreeNode(id)`): e local până îl legi în arbore;
- `find` în timp ce alt fir leagă un nod în altă parte: citește pointeri care sunt fie `NULL`, fie un nod complet inițializat (de aceea nodul se inițializează *înainte* să fie legat).

== Rezolvarea, așa cum o scrii la test

#probleme(
  [*Adăugarea unui fiu pentru un nod care nu a fost încă creat*: firul trebuie să aștepte până când părintele există în arbore.],
  [*Adăugarea simultană a doi fii la același nod*: testul `left == NULL` și atribuirea trebuie să fie atomice pentru fiecare nod.],
  [*Afișarea*: firul care afișează trebuie să aștepte ca arborele să fie complet, fără să le blocheze pe celelalte.],
)

*Descrierea soluției.*
- *S1:* vectorul `creat[M]` de semafoare, toate pe 0, cu excepția rădăcinii (pe 2, fiindcă există deja și poate primi 2 fii). Înainte să adaug un fiu la `p`, fac `P(creat[p])`. După ce am adăugat nodul `id`, fac `V(creat[id])` *de două ori*: nodul poate primi cel mult 2 fii, deci cel mult 2 fire vor aștepta după el.
- *S2:* un semafor `m` (mutex, inițial 1) *în fiecare nod*, luat în jurul testului și al atribuirii fiului.
- *S3:* contorul `count` (protejat de `countMutex`), incrementat de fiecare fir când își termină lista. Ultimul face `V(done)`. Doar firul 1 face `P(done)` și afișează.

```c
// Variabile partajate
sem creat[M] = {2, 0, 0, ..., 0};     // S1: rădăcina există deja (2 fii posibili)
sem countMutex = 1, done = 0;         // S3
int count = 0;
// în TreeNode adaug câmpul:  sem m = 1;   // S2: mutex-ul nodului

process Fir[tid = 1 to N] {
  for (Pereche p in listaMea) {
    TreeNode *nou = new TreeNode(p.id);   // nod complet inițializat (m = 1)
    P(creat[p.parinte]);                  // S1: aștept să existe părintele
    TreeNode *par = find(root, p.parinte);
    P(par->m);                            // S2: un singur fir modifică nodul acesta
    if (par->left == NULL) par->left = nou;
    else                   par->right = nou;
    V(par->m);
    V(creat[p.id]);                       // S1: nodul meu poate primi
    V(creat[p.id]);                       //     acum cel mult 2 fii
  }
  P(countMutex);                          // S3: număr firele care au terminat
  count++;
  if (count == N) V(done);                // ultimul anunță
  V(countMutex);
  if (tid == 1) {                         // doar firul 1 așteaptă și afișează
    P(done);
    print_inorder(root);
  }
}
```

#verificat[Un arbore cu 8 noduri (0 → 1, 2; 1 → 3, 4; 2 → 5; 5 → 6, 7), împărțit pe 3 fire: în orice întrețesere toate nodurile ajung în arbore, niciun nod nu primește un al treilea fiu, iar afișarea vede toate nodurile.]

== De ce fiecare detaliu e așa

*De ce 2 la rădăcină și `V` de două ori?* `creat[p]` numără „câte fire mai au voie să adauge un fiu la p”. Un nod binar are cel mult 2 fii, deci după creare se fac 2 `V`. Rădăcina e creată de la început, deci pornește direct cu 2.

*Alternativa la fel de bună: turnichetul.* `creat[p]` pornește de la 0 (rădăcina de la 1), creatorul face *un* `V`, iar fiecare fir care are nevoie de p face `P(creat[p]); V(creat[p]);`. Merge pentru oricâți fii (arbore oarecare, listă, graf). Simulatorul confirmă că ambele variante sunt corecte.

*De ce un mutex pe nod și nu unul global?* Unul global ar serializa inserările sub părinți diferiți, care nu se încurcă: *0 puncte*. Simulatorul confirmă că varianta cu mutex global e *corectă*, deci nu o să vezi greșeala în rezultate, ci în punctaj.

*De ce nu barieră la final?* Bariera ar ține toate firele până termină toate. Enunțul spune explicit că asta costă 25%. Cu `count` + `done` doar firul de afișare așteaptă.

*De ce `count` sub mutex?* `count++` e citire-modificare-scriere. Fără mutex, două fire pot scrie aceeași valoare, `count` nu ajunge niciodată la N și firul 1 așteaptă la nesfârșit.

*De ce nu `if (count == N)` după `V(countMutex)`?* Atunci două fire ar putea vedea amândouă `count == N`, deci două `V(done)` (inofensiv aici), sau, mai rău, un fir poate citi o valoare veche.

#capcana[
- *Fără mutexul pe nod:* simulatorul găsește întrețeserea în care două fire văd `left == NULL` și un fiu se pierde.
- *`P(par->m)` înainte de `P(creat[...])`:* nu ai încă nodul. Ordinea e: aștepți să existe, îl găsești, îl blochezi.
- *Busy-waiting cu `find`:* `while (find(root, p.parinte) == NULL);` costă 25%, iar dacă îl folosești pentru fiecare pereche, de mai multe ori.
- *Nu uita să spui unde e inițializat `m`* (în constructor sau imediat după `new`). Soluția oficială o spune într-o observație.
]

== Ce barem să te aștepți

Baremul nu e public. Pe structura soluției oficiale, o împărțire rezonabilă:

#barem(
  ([lista problemelor de sincronizare (toate trei, formulate clar)], 20),
  ([S1: așteptarea creării părintelui (semafoare pe nod, inițializate corect, `V` după creare)], 25),
  ([S2: excluderea mutuală la nivel de nod (nu globală)], 20),
  ([S3: afișarea după terminarea tuturor, fără barieră, doar de un fir], 20),
  ([declarații, inițializări, comentarii, cod coerent], 15),
)

== Variații probabile (exersează-le)

#tabel(columns: (1fr, 1fr),
  [*Dacă se schimbă…*], [*Schimbi…*],
  [arbore *oarecare* (oricâți fii, listă de fii)], [`creat[]` ca turnichet (`P; V`); mutex pe nod în jurul adăugării în listă],
  [arbore *de căutare* (inserezi valori, nu știi părintele)], [blocarea „mână peste mână” pe drumul de la rădăcină (Problema 9.2)],
  [*listă* înlănțuită, „inserează după nodul d”], [la fel ca arborele oarecare (Problema 9.1)],
  [*graf* de dependențe între task-uri], [un semafor pe task, turnichet pentru fiecare predecesor (Problema 9.3)],
  [fiecare nod ține un *contor din subarbore*], [după inserare, urci spre rădăcină cu câte un mutex odată (Testul simulat 1)],
  [afișează *fiecare fir* ce a adăugat, în ordinea firelor], [ordine strictă cu `s[tid]` (Problema 8.3)],
)
