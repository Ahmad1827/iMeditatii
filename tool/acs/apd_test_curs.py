"""APD: the course test (seria CD, 14 December): synchronisation with semaphores in pseudocode.

Exec'd by apd.py, before write_course. Ids 400-499. Three kinds of exercises:
  - written problems ('scris'), as the test asks them: the synchronisation problems, then the
    pseudocode; the model answer is the guide's solution (tool/acs/ghid_apd_test, every one of
    them run under thousands of random schedules by check.py there) and the barem;
  - threads in the app's small language (fix / outcomes / schedule), for the patterns that
    fit in straight-line code: order, rendezvous, deadlock, lost updates under a multiplex;
  - grile on the rules of the test and the patterns.
"""
CT2 = '11. Test de curs: semafoare (Little Book of Semaphores)'
CHAPTERS.append(CT2)
SRC = 'Test de curs APD (seria CD)'
LBS = 'The Little Book of Semaphores'


def scris(id, title, diff, statement, model, barem, source=SRC, hint=''):
    total = sum(p for _, p in barem)
    assert abs(total - 10) < 1e-9, (id, total)
    spec = {'model': model.strip(), 'barem': [{'text': t, 'points': p} for t, p in barem]}
    st = statement.strip() + '\n\n**Problemă scrisă** (10p): scrie întâi problemele de sincronizare, apoi pseudocodul comentat (`sem s = 1;`, `P(s)`, `V(s)`, `process X[i = 1 to N]`). Compară apoi cu rezolvarea și baremul.'
    P.append(problem(id, title, CT2, diff, st, 'scris', spec, hint, model.strip(), source))


def tq(id, title, diff, st, right, wrong, hint, sol, source=SRC):
    P.append(quiz(id, title, CT2, diff, st, right, wrong, hint, sol, source))


def c(text):
    return '```\n' + text.strip('\n') + '\n```'


# =================================================================== the two examples from the course
scris(400, 'Exemplul 1: arborele construit în paralel', 'grea', '''
N fire construiesc împreună un **arbore binar obișnuit** (nu de căutare) din noduri `TreeNode {left, right, id}`. Fiecare fir primește o listă de perechi `(id, părinte)`: nodul `id` se adaugă ca fiu al nodului `părinte`. Listele sunt ordonate astfel încât să nu apară blocaje din cauza așteptării creării unui nod de către alt fir. Toate firele cunosc N, M (numărul de noduri) și `root` (id 0, creat deja, fără fii). La final, un fir ales de voi afișează arborele cu `print_inorder(root)`. Aveți `find(root, id)` (întoarce nodul sau `NULL`).

Rezolvați cu **semafoare**. Bariera sau blocarea tuturor firelor până termină toate: −25%. Serializarea unor operații care nu ar genera condiții de cursă: 0 puncte. Fiecare busy-waiting: −25%. **Enumerați problemele de sincronizare înainte de cod.**''', '''
**Probleme de sincronizare**
- S1: adăugarea unui fiu pentru un nod care nu a fost încă creat;
- S2: adăugarea simultană a doi fii la același nod (ambele fire văd `left == NULL`, unul îl suprascrie pe celălalt);
- S3: firul care afișează trebuie să aștepte ca arborele să fie complet, fără să le blocheze pe celelalte.

**Soluția**: S1, câte un semafor `creat[id]` pe nod (rădăcina pe 2, restul pe 0), cu `V` de două ori după creare (un nod binar are cel mult 2 fii); S2, un mutex `m` în fiecare nod; S3, `count` + `countMutex` + `done`, ultimul anunță, doar firul 1 așteaptă.

''' + c('''
sem creat[M] = {2, 0, ..., 0};   // S1: rădăcina există deja
sem countMutex = 1, done = 0;    // S3
int count = 0;
// în TreeNode: sem m = 1;        // S2

process Fir[tid = 1 to N] {
  for (Pereche p in listaMea) {
    TreeNode *nou = new TreeNode(p.id);  // inițializat complet
    P(creat[p.parinte]);                 // S1: aștept părintele
    TreeNode *par = find(root, p.parinte);
    P(par->m);                           // S2: mutex pe nod, nu global
    if (par->left == NULL) par->left = nou;
    else par->right = nou;
    V(par->m);
    V(creat[p.id]); V(creat[p.id]);      // S1: nodul meu poate primi 2 fii
  }
  P(countMutex);                         // S3
  count++;
  if (count == N) V(done);               // ultimul anunță
  V(countMutex);
  if (tid == 1) { P(done); print_inorder(root); }
}''') + '''

Echivalent pentru S1: turnichet (`creat[0] = 1`, un singur `V` după creare, iar cine așteaptă face `P(creat[p]); V(creat[p]);`). Un mutex global ar fi corect, dar ar serializa inserări care nu se încurcă: 0 puncte.''',
      [('problemele de sincronizare S1–S3, formulate clar', 2), ('S1: semafoare pe nod, inițializate corect, `V` după creare (2 sau turnichet)', 2.5),
       ('S2: excludere mutuală la nivel de nod (nu globală)', 2), ('S3: afișarea după toate, fără barieră, doar de un fir', 2), ('declarații, inițializări, comentarii', 1.5)],
      source='Test de curs APD · Exemplul 1')

scris(401, 'Exemplul 2, P1: foo de cel mult 3 fire', 'ușoară', '''
Completați pseudocodul astfel încât funcția `foo` să poată fi apelată de **maxim 3 fire de execuție simultan**. Pentru sincronizare se vor folosi semafoare. Soluția trebuie să maximizeze concurența și să nu impună alte restricții.

''' + c('''
process Apelant[tid = 1 to N] {
    foo();
}'''), '''
**Problema de sincronizare**: mai mult de 3 fire în `foo` în același timp.

''' + c('''
sem s = 3;                 // 3 locuri libere

process Apelant[tid = 1 to N] {
    P(s);                  // ocup un loc (aștept dacă sunt 3)
    foo();
    V(s);                  // eliberez locul
}''') + '''

Multiplexul. Greșit: `sem s = 1` (restricție în plus), `P(s)` de 3 ori, busy-waiting pe un contor, o barieră de 3 (un fir singur nu mai intră).''',
      [('semafor inițializat cu 3', 4), ('`P` înainte de `foo`, `V` după', 4), ('nicio restricție în plus (nu mutex, nu barieră)', 2)],
      source='Test de curs APD · Exemplul 2')

scris(402, 'Exemplul 2, P2: H₂O', 'grea', '''
Două tipuri de fire: **Hidrogen** și **Oxigen**. O moleculă de apă se formează din 2 fire Hidrogen și 1 fir Oxigen; aderarea la moleculă se face apelând `bound()`. Fiecare fir așteaptă la o „barieră” ca numărul necesar de fire din fiecare tip să ajungă la ea înainte de a apela `bound()`. Formarea unei noi grupări de 3 fire se face abia după ce cele 3 din molecula curentă au executat `bound()`.
- un oxigen care ajunge și nu găsește hidrogeni așteaptă 2 hidrogeni;
- un hidrogen care ajunge singur așteaptă un hidrogen și un oxigen.

Scrieți pseudocodul pentru cele două tipuri de fire. Se vor folosi bariere și/sau semafoare.''', '''
**Probleme de sincronizare**
- S1: contoarele de atomi care așteaptă (`oxigen`, `hidrogen`) sunt partajate;
- S2: un atom așteaptă până există ceilalți doi ai moleculei;
- S3: molecula următoare nu începe până nu au apelat toți 3 `bound()`.

''' + c('''
int oxigen = 0, hidrogen = 0;
sem mutex = 1, semO = 0, semH = 0;
Bariera bariera(3);

process Oxigen[tid = 1 to N] {
  P(mutex);
  oxigen++;
  if (hidrogen >= 2) {                     // completez molecula
    V(semH); V(semH); hidrogen -= 2;       // trezesc 2 H
    V(semO); oxigen -= 1;                  // și pe mine
  } else V(mutex);                         // nu se formează: eliberez
  P(semO);
  bound();
  bariera.wait();                          // toți 3 au terminat bound()
  V(mutex);                                // oxigenul eliberează mutex-ul grupului
}

process Hidrogen[tid = 1 to 2N] {
  P(mutex);
  hidrogen++;
  if (hidrogen >= 2 && oxigen >= 1) {
    V(semH); V(semH); hidrogen -= 2;
    V(semO); oxigen -= 1;
  } else V(mutex);
  P(semH);
  bound();
  bariera.wait();
  // mutex-ul e eliberat de oxigen
}''') + '''

Cine completează molecula **nu** eliberează mutex-ul: astfel nu se poate forma altă moleculă până nu termină cea curentă. Oxigenul (unul pe moleculă) îl eliberează după barieră. Dacă mutex-ul ar fi eliberat imediat, atomii a două molecule s-ar putea amesteca la `bound()`.''',
      [('problemele de sincronizare', 1.5), ('contoare protejate de mutex', 1.5), ('cozile `semH`, `semO`: se trezesc exact 2 H și 1 O', 3),
       ('mutex-ul ținut până după barieră și eliberat o dată pe moleculă', 2.5), ('bariera de 3 după `bound()`, comentarii', 1.5)],
      source='Test de curs APD · Exemplul 2 (' + LBS + ', 5.6)')

# =================================================================== simple problems (guide ch. 8)
scris(403, 'Ping-pong', 'ușoară', 'Două fire, `Ping` și `Pong`, afișează fiecare de N ori „ping”, respectiv „pong”. Ieșirea trebuie să fie exact `ping pong ping pong …`, începând cu „ping”. Folosiți semafoare.', '''
**Probleme**: „pong” nu are voie înaintea „ping”-ului corespunzător; „ping”-ul următor nu are voie înaintea „pong”-ului anterior.

''' + c('''
sem sPing = 1, sPong = 0;          // ping începe

process Ping { for (i = 1; i <= N; i++) { P(sPing); print("ping"); V(sPong); } }
process Pong { for (i = 1; i <= N; i++) { P(sPong); print("pong"); V(sPing); } }'''),
      [('două semafoare, valorile inițiale 1 și 0', 4), ('fiecare: `P` pe al lui, `V` pe al celuilalt', 5), ('comentarii', 1)])

scris(404, 'init() o singură dată', 'medie', 'N fire apelează `init()` și apoi `work()`. `init()` trebuie executat **o singură dată**, de primul fir care ajunge, iar niciun fir nu are voie să înceapă `work()` înainte ca `init()` să se fi terminat. Fără busy-waiting.', '''
**Probleme**: doar primul fir execută `init()` (testul „am început?” e partajat); toate firele așteaptă terminarea lui `init()`.

''' + c('''
bool inceput = false;
sem mutex = 1, gata = 0;

process T[tid = 1 to N] {
  P(mutex);
  if (!inceput) {
    inceput = true;
    V(mutex);
    init();
    V(gata);             // init s-a terminat
  } else V(mutex);
  P(gata); V(gata);      // turnichet: trec toți
  work();
}''') + '''

`P(gata)` fără `V(gata)` ar lăsa să treacă un singur fir.''',
      [('flag protejat de mutex, testat și setat atomic', 3), ('`init()` în afara mutex-ului', 1), ('semnalizare `gata` după `init()`', 3), ('turnichet (`P; V`) ca să treacă toți', 3)])

scris(405, 'Ordine strictă după id', 'ușoară', 'N fire: fiecare face o muncă lungă `calcul()`, apoi `scrie()`. Apelurile `scrie()` trebuie să fie în ordinea id-urilor (1, 2, …, N), dar calculele trebuie să ruleze în paralel.', '''
**Problema**: `scrie()` al firului i abia după `scrie()` al firului i − 1.

''' + c('''
sem s[N + 1] = {1, 0, ..., 0};     // s[1] = 1

process T[tid = 1 to N] {
  calcul();             // în paralel
  P(s[tid]);            // aștept rândul meu
  scrie();
  V(s[tid + 1]);        // îi dau rândul următorului
}''') + '''

`P(s[tid])` înainte de `calcul()` ar serializa și calculele: 0 puncte.''',
      [('vector de semafoare, primul pe 1, restul pe 0', 4), ('`P(s[tid])` / `V(s[tid + 1])` în jurul lui `scrie()`', 4), ('`calcul()` în afara sincronizării', 2)])

scris(406, 'Afișare pe măsură ce termină', 'medie', 'P fire. Firele 1 … P − 1 fac fiecare un job de durată necunoscută. Firul 0 trebuie să afișeze „Thread-ul X a terminat” **imediat** după ce termină fiecare, în ordinea terminării. Doar firul 0 are voie să afișeze. Fără busy-waiting.', '''
**Probleme**: firul 0 trebuie să aștepte până termină cineva; firul 0 trebuie să afle cine (o coadă în care scriu mai multe fire).

''' + c('''
int coada[P], ultim = 0;
sem mutex = 1, gata = 0;           // gata = câte id-uri sunt în coadă

process T[tid = 0 to P - 1] {
  if (tid == 0) {
    int prim = 0;
    for (k = 1; k <= P - 1; k++) {
      P(gata);
      print("Thread-ul %d a terminat", coada[prim]);
      prim++;
    }
  } else {
    job();
    P(mutex);                      // mai mulți scriu în coadă
    coada[ultim] = tid; ultim++;
    V(mutex);
    V(gata);                       // după ce am scris
  }
}''') + '''

Producător–consumator cu P − 1 producători și un consumator; coada nu se umple, deci nu e nevoie de `gol`.''',
      [('semaforul `gata` (contor de evenimente)', 3), ('coada protejată de mutex la scriere', 3), ('`V(gata)` după scriere, firul 0 face `P(gata)` de P − 1 ori', 3), ('comentarii', 1)])

scris(407, 'Sume parțiale citite de un singur fir', 'ușoară', 'P fire calculează fiecare suma unei bucăți din vector în `partial[tid]`. Doar firul 0 citește sumele parțiale, după ce au fost toate calculate, și afișează totalul. **Firele nu au voie să incrementeze un contor partajat.**', '''
**Problema**: firul 0 trebuie să aștepte cele P − 1 sume, fără contor partajat și fără busy-waiting.

''' + c('''
int partial[P];
sem gata = 0;

process T[tid = 0 to P - 1] {
  partial[tid] = suma(bucata mea);
  if (tid != 0) V(gata);
  else {
    for (k = 1; k <= P - 1; k++) P(gata);   // nu wait(P - 1)!
    total = 0;
    for (k = 0; k < P; k++) total += partial[k];
    print(total);
  }
}''') + '''

Variantă: câte un semafor pe fir, `g[i]`, iar firul 0 face `P(g[i])` pentru fiecare.''',
      [('semafor pe 0 folosit ca numărător', 4), ('`V` după scrierea sumei parțiale', 3), ('`P` de P − 1 ori, într-un `for`', 3)])

scris(408, 'foo (cel mult 3) și bar (singur)', 'medie', '`foo` poate fi apelată de cel mult 3 fire simultan. `bar` poate fi apelată de un singur fir odată și niciodată în timp ce cineva execută `foo`. Folosiți semafoare și maximizați concurența.', '''
**Probleme**: cel mult 3 în `foo`; cel mult 1 în `bar`; `foo` și `bar` niciodată simultan.

''' + c('''
sem gol = 1, locuri = 3, mutexFoo = 1;
int inFoo = 0;

process ApelantFoo {
  P(mutexFoo); inFoo++; if (inFoo == 1) P(gol); V(mutexFoo);   // lightswitch
  P(locuri); foo(); V(locuri);                                  // multiplex
  P(mutexFoo); inFoo--; if (inFoo == 0) V(gol); V(mutexFoo);
}
process ApelantBar { P(gol); bar(); V(gol); }'''),
      [('lightswitch pentru `foo` (contor, mutex, primul/ultimul)', 4), ('multiplex de 3 pentru `foo`', 3), ('`bar` cu `P(gol)` / `V(gol)`', 2), ('comentarii', 1)])

scris(409, 'Bariera de N, din semafoare', 'ușoară', 'N fire execută `faza1()` și apoi `faza2()`. Niciun fir nu începe `faza2()` până nu au terminat toate `faza1()`. Fără bariere: doar semafoare. (Fiecare fir trece o singură dată.)', '''
**Probleme**: numărarea firelor sosite; așteptarea fără busy-waiting; toate N trebuie să treacă, nu doar unul.

''' + c('''
int count = 0;
sem mutex = 1, turnichet = 0;

process T[tid = 1 to N] {
  faza1();
  P(mutex);
  count++;
  if (count == N) V(turnichet);   // ultimul deschide
  V(mutex);
  P(turnichet); V(turnichet);     // trec pe rând
  faza2();
}'''),
      [('contor protejat de mutex, testul `count == N` sub mutex', 4), ('turnichetul `P; V` (altfel trece unul singur)', 4), ('`P(turnichet)` în afara mutex-ului', 2)])

scris(410, 'Bariera reutilizabilă', 'grea', 'N fire lucrează în runde (`while`). La sfârșitul fiecărei runde, niciun fir nu începe runda următoare până nu au terminat toate runda curentă. Construiți bariera din semafoare, astfel încât să poată fi folosită în buclă.', '''
**Probleme**: numărarea sosirilor; așteptarea; un fir rapid nu are voie să treacă de două ori prin barieră înainte ca ceilalți să fi trecut o dată.

''' + c('''
int count = 0;
sem mutex = 1, t1 = 0, t2 = 0;

process T[i = 1 to N] {
  while (...) {
    runda();
    P(mutex); count++;
    if (count == N) for (k = 1; k <= N; k++) V(t1);   // faza 1
    V(mutex);
    P(t1);
    P(mutex); count--;
    if (count == 0) for (k = 1; k <= N; k++) V(t2);   // faza 2
    V(mutex);
    P(t2);
  }
}''') + '''

Cu un singur turnichet, un fir rapid trece, face încă o rundă și găsește turnichetul încă deschis.''',
      [('faza 1 corectă', 3), ('faza 2 (al doilea turnichet, resetarea contorului)', 4), ('explicația: de ce două faze', 2), ('`V` de N ori cu `for`, nu `signal(N)`', 1)], source=LBS + ', 3.7')

# =================================================================== classical problems
scris(411, 'Producători și consumatori, buffer de k', 'medie', 'M producători și N consumatori comunică printr-un buffer circular de k elemente. Producătorul așteaptă dacă bufferul e plin, consumatorul dacă e gol. Un producător și un consumator trebuie să poată lucra simultan.', '''
**Probleme**: nu iei din gol; nu pui în plin; doi producători (consumatori) nu modifică simultan `ultim` (`prim`).

''' + c('''
T buf[k]; int prim = 0, ultim = 0;
sem gol = k, plin = 0, mutexP = 1, mutexC = 1;

process Producator[i = 1 to M] {
  while (true) {
    v = produce();
    P(gol); P(mutexP);
    buf[ultim] = v; ultim = (ultim + 1) % k;
    V(mutexP); V(plin);
  }
}
process Consumator[i = 1 to N] {
  while (true) {
    P(plin); P(mutexC);
    w = buf[prim]; prim = (prim + 1) % k;
    V(mutexC); V(gol);
    consuma(w);
  }
}''') + '''

Ordinea `P(gol); P(mutexP)`: invers, un producător ar dormi ținând mutex-ul. Un singur mutex comun pentru ambele tipuri ar serializa capete care nu se încurcă.''',
      [('`gol = k`, `plin = 0` folosite corect', 4), ('mutex separat pentru producători și consumatori', 3), ('ordinea `P(contor); P(mutex)`', 2), ('`produce`/`consuma` în afara SC', 1)], source='Curs APD · ' + LBS + ', 4.1')

scris(412, 'Cititori și scriitori, fără înfometare', 'medie', 'Oricâți cititori pot citi simultan; un scriitor scrie singur (fără cititori, fără alt scriitor). Un șir continuu de cititori nu are voie să înfometeze scriitorii.', '''
**Probleme**: scriitorul exclusiv; cititorii împreună; înfometarea scriitorilor.

''' + c('''
int cititori = 0;
sem mutexC = 1, cameraGoala = 1, turnichet = 1;

process Cititor {
  P(turnichet); V(turnichet);
  P(mutexC); cititori++; if (cititori == 1) P(cameraGoala); V(mutexC);
  citeste();
  P(mutexC); cititori--; if (cititori == 0) V(cameraGoala); V(mutexC);
}
process Scriitor {
  P(turnichet);          // opresc cititorii noi
  P(cameraGoala);        // aștept să plece cei din cameră
  V(turnichet);
  scrie();
  V(cameraGoala);
}'''),
      [('lightswitch corect (primul închide, ultimul deschide, sub mutex)', 4), ('scriitorul cu `cameraGoala`', 2), ('turnichetul și explicația anti-înfometare', 3), ('comentarii', 1)], source=LBS + ', 4.2')

scris(413, 'Sălbaticii la masă', 'medie', 'Un trib mănâncă dintr-o oală cu M porții. Un sălbatic care găsește oala goală îl trezește pe bucătar și așteaptă să fie umplută. Bucătarul umple oala doar când e goală.', '''
**Probleme**: contorul de porții e partajat; bucătarul umple doar la cerere; sălbaticul așteaptă oala plină.

''' + c('''
int portii = 0;
sem mutex = 1, oalaGoala = 0, oalaPlina = 0;

process Bucatar { while (true) { P(oalaGoala); umpleOala(M); V(oalaPlina); } }

process Salbatic[i = 1 to N] {
  while (true) {
    P(mutex);
    if (portii == 0) { V(oalaGoala); P(oalaPlina); portii = M; }
    portii--;
    iaPortie();
    V(mutex);
    mananca();
  }
}'''),
      [('contor sub mutex', 3), ('rendezvous cu bucătarul (`V(oalaGoala); P(oalaPlina)`)', 4), ('un singur sălbatic trezește bucătarul (ține mutex-ul cât așteaptă)', 2), ('`mananca()` în afara SC', 1)], source=LBS + ', 5.1')

scris(414, 'Traversarea râului', 'grea', 'Hackeri și serfi trec un râu cu o barcă de exact 4 locuri. Combinațiile permise: 4 hackeri, 4 serfi sau 2 + 2 (niciodată 3 + 1). Fiecare apelează `board()`. După ce s-au urcat toți 4, unul dintre ei (căpitanul) apelează `rowBoat()`. Următorul echipaj se formează după plecarea bărcii.', '''
**Probleme**: contoarele celor care așteaptă; formarea unui echipaj valid; toți 4 urcați înainte de `rowBoat()`; echipajele nu se amestecă.

''' + c('''
int hackeri = 0, serfi = 0;
sem mutex = 1, coadaH = 0, coadaS = 0;
Bariera bariera(4);

process Hacker {                         // Serf e simetric
  bool capitan = false;
  P(mutex);
  hackeri++;
  if (hackeri == 4) {
    for (k = 1; k <= 4; k++) V(coadaH);
    hackeri = 0; capitan = true;
  } else if (hackeri == 2 && serfi >= 2) {
    V(coadaH); V(coadaH); V(coadaS); V(coadaS);
    serfi -= 2; hackeri = 0; capitan = true;
  } else V(mutex);
  P(coadaH);
  board();
  bariera.wait();
  if (capitan) { rowBoat(); V(mutex); }  // abia acum alt echipaj
}'''),
      [('contoare sub mutex', 2), ('cele două cazuri de formare (4 și 2 + 2)', 3), ('căpitanul ține mutex-ul până după barieră', 3), ('bariera de 4 înainte de `rowBoat()`', 2)], source=LBS + ', 5.7')

scris(415, 'Autobuzul', 'medie', 'Călătorii așteaptă în stație. Când vine autobuzul urcă toți cei care așteptau, dar cel mult 50. Cei care sosesc în timpul îmbarcării așteaptă autobuzul următor. Dacă nu așteaptă nimeni, autobuzul pleacă imediat.', '''
**Probleme**: contorul celor care așteaptă; cei sosiți în timpul îmbarcării nu urcă; cel mult 50; autobuzul pleacă după ce au urcat toți cei chemați.

''' + c('''
int asteapta = 0;
sem mutex = 1, autobuz = 0, urcat = 0;

process Autobuz {
  while (true) {
    P(mutex);                            // nimeni nu mai intră în stație
    n = min(asteapta, 50);
    for (k = 1; k <= n; k++) { V(autobuz); P(urcat); }
    asteapta = max(asteapta - 50, 0);    // „o fac eu pentru voi”
    V(mutex);
    pleaca();
  }
}
process Calator {
  P(mutex); asteapta++; V(mutex);
  P(autobuz);
  urca();
  V(urcat);
}'''),
      [('contor sub mutex', 2), ('autobuzul ține mutex-ul cât se urcă (cei noi așteaptă)', 3), ('`min(asteapta, 50)` și semnalizarea unul câte unul', 3), ('actualizarea contorului de către autobuz', 2)], source=LBS + ', 7.4')

scris(416, 'Baia unisex', 'grea', 'O baie folosită de femei și bărbați, niciodată de ambele sexe simultan. Cel mult 3 persoane odată. Fără înfometare: un șir de persoane de un sex nu are voie să blocheze la nesfârșit celălalt sex.', '''
**Probleme**: sexe diferite simultan; mai mult de 3; înfometarea.

''' + c('''
sem turnichet = 1, gol = 1, multiplexF = 3, multiplexB = 3;
int femei = 0; sem mutexF = 1;          // la fel pentru bărbați

process Femeie {
  P(turnichet);
  P(mutexF); femei++; if (femei == 1) P(gol); V(mutexF);   // prima ocupă baia
  V(turnichet);
  P(multiplexF);
  foloseste();
  V(multiplexF);
  P(mutexF); femei--; if (femei == 0) V(gol); V(mutexF);   // ultima o eliberează
}''') + '''

Un bărbat blocat în `P(gol)` ține turnichetul: femeile noi așteaptă, cele dinăuntru ies, ultima eliberează baia.''',
      [('lightswitch pe sex', 4), ('multiplex de 3', 2), ('turnichet anti-înfometare, la locul potrivit', 3), ('comentarii', 1)], source=LBS + ', 6.2')

# =================================================================== medium problems (guide ch. 9)
scris(417, 'Lista înlănțuită construită în paralel', 'grea', 'N fire construiesc o listă simplu înlănțuită. Fiecare fir primește perechi `(id, dupa)`: nodul `id` se inserează **imediat după** nodul `dupa`. Capul (0) există. După același nod se pot insera oricâte noduri. Listele sunt ordonate astfel încât să nu apară blocaje. La final un fir afișează lista. Maximizați concurența; fără barieră, fără busy-waiting.', '''
**Probleme**: S1 inserarea după un nod încă necreat; S2 două inserări simultane după același nod (se pierde una); S3 afișarea după toate.

''' + c('''
sem creat[M] = {1, 0, ..., 0};          // S1
sem countMutex = 1, done = 0; int count = 0;   // S3
// în Nod: sem m = 1;                    // S2

process Fir[tid = 1 to N] {
  for (Pereche p in listaMea) {
    Nod *nou = new Nod(p.id);
    P(creat[p.dupa]); V(creat[p.dupa]);  // turnichet: oricâți după același nod
    Nod *d = find(head, p.dupa);
    P(d->m);
    nou->next = d->next; d->next = nou;
    V(d->m);
    V(creat[p.id]);
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); afiseaza(head); }
}'''),
      [('problemele S1–S3', 2), ('S1 cu turnichet (oricâți așteaptă același nod)', 3), ('S2 mutex pe nod', 2), ('S3 fără barieră', 2), ('comentarii', 1)])

scris(418, 'Arbore binar de căutare construit în paralel', 'grea', 'N fire inserează fiecare o listă de valori într-un arbore binar de căutare (rădăcina există). La final un fir afișează arborele în inordine. Două inserări în subarbori diferiți trebuie să poată rula simultan.', '''
**Probleme**: două fire găsesc același fiu `NULL`; un nod parcurs în timp ce e modificat; afișarea după toate.

Blocare „mână peste mână”: iei mutex-ul copilului **înainte** să-l eliberezi pe al părintelui; mereu de sus în jos (fără blocaj).

''' + c('''
// în Nod: sem m = 1;
process Fir[tid = 1 to N] {
  for (x in valorileMele) {
    Nod *nou = new Nod(x), *cur = root;
    P(cur->m);
    while (true) {
      Nod **fiu = (x < cur->val) ? &cur->left : &cur->right;
      if (*fiu == NULL) { *fiu = nou; V(cur->m); break; }
      P((*fiu)->m);        // iau copilul...
      V(cur->m);           // ...apoi eliberez părintele
      cur = *fiu;
    }
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); print_inorder(root); }
}'''),
      [('mutex pe nod', 2), ('lock coupling: copilul luat înainte de eliberarea părintelui', 4), ('argumentul fără blocaj (de sus în jos)', 2), ('afișarea la final fără barieră', 2)])

scris(419, 'Task-uri cu dependențe', 'medie', 'M task-uri; task-ul t poate porni doar după ce s-au terminat toți predecesorii lui (`pred[t]`). N fire primesc fiecare o listă de task-uri (ordonate astfel încât să nu apară blocaje). Un task poate fi predecesor pentru oricâte altele. La final firul 1 afișează „gata”.', '''
**Probleme**: un task pornește înaintea unui predecesor; un task terminat poate fi așteptat de oricâte altele; afișarea finală.

''' + c('''
sem terminat[M] = {0, ..., 0};
sem countMutex = 1, done = 0; int count = 0;

process Fir[tid = 1 to N] {
  for (t in taskurileMele) {
    for (p in pred[t]) { P(terminat[p]); V(terminat[p]); }   // turnichet
    executa(t);
    V(terminat[t]);
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); print("gata"); }
}'''),
      [('semafor pe task', 3), ('turnichet (sau `V` de câte ori are succesori)', 3), ('`V(terminat[t])` după execuție', 2), ('afișarea la final fără barieră', 2)])

scris(420, 'Podul cu sens unic', 'grea', 'Un pod îngust; mașini din Nord și din Sud. Pe pod pot fi simultan cel mult 3 mașini, toate în același sens. Un șir continuu de mașini dintr-un sens nu are voie să le blocheze la nesfârșit pe cele din sensul opus.', '''
**Probleme**: sensuri opuse simultan; mai mult de 3; înfometarea unui sens. E baia unisex cu alte nume.

''' + c('''
sem turnichet = 1, podLiber = 1, locuriN = 3, locuriS = 3;
int peN = 0, peS = 0; sem mutexN = 1, mutexS = 1;

process MasinaNord {                     // MasinaSud simetrică
  P(turnichet);
  P(mutexN); peN++; if (peN == 1) P(podLiber); V(mutexN);
  V(turnichet);
  P(locuriN);
  traverseaza();
  V(locuriN);
  P(mutexN); peN--; if (peN == 0) V(podLiber); V(mutexN);
}'''),
      [('lightswitch pe sens', 4), ('multiplex de 3', 2), ('turnichet anti-înfometare', 3), ('comentarii', 1)])

scris(421, 'Echipe: 1 senior + 2 juniori', 'grea', 'Fire Senior și Junior. O echipă = 1 senior + 2 juniori. Fiecare membru apelează `join()`. După ce toți 3 au apelat `join()`, seniorul (doar el) apelează `start()`. Echipa următoare începe să se formeze abia după `start()`-ul echipei curente. Semafoare și bariere.', '''
**Probleme**: contoarele celor care așteaptă; așteptarea restului echipei; `start()` după toate `join()`; echipele nu se amestecă.

''' + c('''
int seniori = 0, juniori = 0;
sem mutex = 1, coadaS = 0, coadaJ = 0;
Bariera b(3);

process Senior {
  P(mutex); seniori++;
  if (juniori >= 2) { V(coadaS); V(coadaJ); V(coadaJ); seniori--; juniori -= 2; }
  else V(mutex);
  P(coadaS); join(); b.wait();
  start();
  V(mutex);                              // următoarea echipă
}
process Junior {
  P(mutex); juniori++;
  if (juniori >= 2 && seniori >= 1) { V(coadaS); V(coadaJ); V(coadaJ); seniori--; juniori -= 2; }
  else V(mutex);
  P(coadaJ); join(); b.wait();
}''') + '''

Structura de la H₂O; seniorul joacă rolul oxigenului.''',
      [('contoare sub mutex', 2), ('trezirea exactă 1 S + 2 J de către cel care completează', 3), ('bariera înainte de `start()`', 2), ('mutex-ul eliberat de senior după `start()`', 3)])

scris(422, 'Transferuri bancare', 'medie', 'M conturi, N fire; fiecare fir are o listă de transferuri `(din, in, suma)`. Un transfer e atomic. Transferurile între conturi disjuncte rulează în paralel. La final firul 1 afișează soldurile.', '''
**Probleme**: două transferuri pe același cont; blocajul la luarea a două mutex-uri; afișarea la final.

''' + c('''
sem m[M] = {1, ..., 1};
sem countMutex = 1, done = 0; int count = 0;

process Fir[tid = 1 to N] {
  for (Transfer t in listaMea) {
    a = min(t.din, t.in); b = max(t.din, t.in);
    P(m[a]); P(m[b]);                    // ordine globală: fără blocaj
    sold[t.din] -= t.suma; sold[t.in] += t.suma;
    V(m[b]); V(m[a]);
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); afiseaza(sold); }
}'''),
      [('mutex pe cont (nu global)', 3), ('ordinea globală a mutex-urilor, cu explicația', 4), ('afișarea la final fără barieră', 2), ('comentarii', 1)])

scris(423, 'Test simulat: sistemul de fișiere', 'grea', '''
N fire construiesc un arbore oarecare de directoare și fișiere. Un nod: `id`, `tip` (DIR/FISIER), `parinte`, `copii` (listă, doar la directoare), `nrFisiere` (la directoare: fișierele din tot subarborele). Fiecare fir primește triplete `(id, părinte, tip)`: nodul se adaugă în lista `copii` a părintelui. La un fișier nou, `nrFisiere` crește pentru **fiecare** director de pe drumul până la rădăcină. Rădăcina (0) există. Listele sunt ordonate astfel încât să nu apară blocaje; un director poate avea oricâți copii. La final un fir afișează arborele.

Semafoare; barieră: −25%; serializare: 0 puncte; busy-waiting: −25%. Enumerați problemele de sincronizare.''', '''
**Probleme**: S1 părintele încă necreat (oricâți copii îl așteaptă); S2 două `add` simultane în același director; S3 `nrFisiere++` simultan pe același director; S4 blocaj dacă ții două mutex-uri urcând; S5 afișarea la final.

''' + c('''
sem creat[M] = {1, 0, ..., 0};                     // S1
sem countMutex = 1, done = 0; int count = 0;       // S5
// în fiecare director: sem mCopii = 1, mNr = 1;    // S2, S3

process Fir[tid = 1 to N] {
  for (Triplet t in listaMea) {
    Nod *nou = new Nod(t.id, t.tip);
    P(creat[t.parinte]); V(creat[t.parinte]);       // turnichet
    Nod *p = find(t.parinte); nou->parinte = p;
    P(p->mCopii); p->copii.add(nou); V(p->mCopii);
    if (t.tip == DIR) V(creat[t.id]);
    else
      for (Nod *d = p; d != NULL; d = d->parinte) {
        P(d->mNr); d->nrFisiere++; V(d->mNr);       // S4: câte un mutex odată
      }
  }
  P(countMutex); count++; if (count == N) V(done); V(countMutex);
  if (tid == 1) { P(done); print(root); }
}'''),
      [('problemele S1–S5', 2), ('S1 cu turnichet', 2), ('S2 mutex pe director', 1.5), ('S3 + S4: urcarea cu un mutex odată, fără mutex global', 2.5), ('S5 fără barieră', 1), ('declarații, comentarii', 1)])

scris(424, 'Test simulat: sala de lectură', 'grea', 'O sală de lectură are 20 de locuri. Studenții vin să citească (intră dacă e loc). Un **supraveghetor** verifică sala doar când e goală, iar supraveghetorii verifică pe rând. Din momentul în care un supraveghetor a sosit, nu mai intră studenți noi până termină el (cei deja intrați termină). Semafoare; maximizați concurența.', '''
**Probleme**: cel mult 20 de studenți; supraveghetorul exclusiv (față de studenți și de alt supraveghetor); studenții împreună; după sosirea unui supraveghetor nu mai intră studenți (fără înfometare).

''' + c('''
sem turnichet = 1, salaGoala = 1, locuri = 20, mutexS = 1;
int studenti = 0;

process Student {
  P(turnichet); V(turnichet);
  P(mutexS); studenti++; if (studenti == 1) P(salaGoala); V(mutexS);
  P(locuri); citeste(); V(locuri);
  P(mutexS); studenti--; if (studenti == 0) V(salaGoala); V(mutexS);
}
process Supraveghetor {
  P(turnichet);      // opresc studenții noi
  P(salaGoala);      // aștept să plece toți
  verifica();
  V(turnichet);
  V(salaGoala);
}'''),
      [('problemele de sincronizare', 1.5), ('lightswitch pentru studenți', 3), ('supraveghetorul cu `salaGoala`', 1.5), ('turnichetul', 2.5), ('multiplexul de 20', 1.5)])

# =================================================================== threads, in the app's language
fix(430, 'Rendezvous', CT2, 'ușoară',
    'Fiecare fir scrie valoarea lui, apoi o citește pe a celuilalt. Niciun fir nu are voie să citească înainte ca celălalt să fi scris (rendezvous).',
    '''
shared x = 0, y = 0, ra = 0, rb = 0
thread A:
  x = 1
  ra = y
thread B:
  y = 2
  rb = x
''', {'ra': 2, 'rb': 1}, '''
shared x = 0, y = 0, ra = 0, rb = 0
sem aAjuns = 0, bAjuns = 0
thread A:
  x = 1
  V(aAjuns)
  P(bAjuns)
  ra = y
thread B:
  y = 2
  V(bAjuns)
  P(aAjuns)
  rb = x
''', 'Două semafoare pe 0. Fiecare fir întâi **anunță** că a ajuns (`V`), apoi **așteaptă** (`P`) anunțul celuilalt.',
    forbid=('lock',), source=LBS + ', 3.3')

fix(431, 'Ping-pong de două ori', CT2, 'ușoară',
    'Fiecare fir adaugă cifra lui la `x` de două ori. Vrem ca rezultatul să fie `1212`: A, B, A, B.',
    '''
shared x = 0
thread A:
  x = x * 10 + 1
  x = x * 10 + 1
thread B:
  x = x * 10 + 2
  x = x * 10 + 2
''', {'x': 1212}, '''
shared x = 0
sem sA = 1, sB = 0
thread A:
  P(sA)
  x = x * 10 + 1
  V(sB)
  P(sA)
  x = x * 10 + 1
  V(sB)
thread B:
  P(sB)
  x = x * 10 + 2
  V(sA)
  P(sB)
  x = x * 10 + 2
  V(sA)
''', 'Două semafoare care își pasează rândul: `sA = 1` (A începe), `sB = 0`.', forbid=('lock',))

fix(432, 'ABC de două ori', CT2, 'medie',
    'Trei fire adaugă fiecare cifra lui de două ori. Vrem `123123`: A, B, C, A, B, C.',
    '''
shared x = 0
thread A:
  x = x * 10 + 1
  x = x * 10 + 1
thread B:
  x = x * 10 + 2
  x = x * 10 + 2
thread C:
  x = x * 10 + 3
  x = x * 10 + 3
''', {'x': 123123}, '''
shared x = 0
sem sA = 1, sB = 0, sC = 0
thread A:
  P(sA)
  x = x * 10 + 1
  V(sB)
  P(sA)
  x = x * 10 + 1
  V(sB)
thread B:
  P(sB)
  x = x * 10 + 2
  V(sC)
  P(sB)
  x = x * 10 + 2
  V(sC)
thread C:
  P(sC)
  x = x * 10 + 3
  V(sA)
  P(sC)
  x = x * 10 + 3
  V(sA)
''', 'Un semafor pe fir; doar al lui A pornește de la 1. Fiecare face `P` pe al lui și `V` pe al următorului (C → A).', forbid=('lock',))

fix(433, 'În ordinea id-urilor', CT2, 'ușoară',
    'Trei fire scriu fiecare cifra lui. Rezultatul trebuie să fie `123`, oricum ar porni firele.',
    '''
shared x = 0
thread T3:
  x = x * 10 + 3
thread T1:
  x = x * 10 + 1
thread T2:
  x = x * 10 + 2
''', {'x': 123}, '''
shared x = 0
sem s2 = 0, s3 = 0
thread T3:
  P(s3)
  x = x * 10 + 3
thread T1:
  x = x * 10 + 1
  V(s2)
thread T2:
  P(s2)
  x = x * 10 + 2
  V(s3)
''', 'Firul i așteaptă semnalul firului i − 1 și îl anunță pe i + 1. Primul nu așteaptă pe nimeni.', forbid=('lock',))

fix(434, 'Sume parțiale, citite de T0', CT2, 'medie',
    'Două fire scriu câte o sumă parțială; `T0` le adună. `T0` nu are voie să citească înainte să fie gata amândouă. Fără contor partajat: folosește un semafor.',
    '''
shared p1 = 0, p2 = 0, total = 0
thread T1:
  p1 = 5
thread T2:
  p2 = 7
thread T0:
  total = p1 + p2
''', {'total': 12}, '''
shared p1 = 0, p2 = 0, total = 0
sem gata = 0
thread T1:
  p1 = 5
  V(gata)
thread T2:
  p2 = 7
  V(gata)
thread T0:
  P(gata)
  P(gata)
  total = p1 + p2
''', 'Un singur semafor pe 0: fiecare fir face `V` după ce a scris, iar `T0` face `P` de două ori.', forbid=('lock',))

fix(435, 'Bariera din semafoare (2 fire)', CT2, 'medie',
    'Faza 2 (citirea valorii celuilalt) abia după ce ambele fire au terminat faza 1. Fără `barrier`: doar semafoare.',
    '''
shared x = 0, y = 0, ra = 0, rb = 0
thread A:
  x = 3
  ra = x + y
thread B:
  y = 4
  rb = x * y
''', {'ra': 7, 'rb': 12}, '''
shared x = 0, y = 0, ra = 0, rb = 0
sem aGata = 0, bGata = 0
thread A:
  x = 3
  V(aGata)
  P(bGata)
  ra = x + y
thread B:
  y = 4
  V(bGata)
  P(aGata)
  rb = x * y
''', 'Pentru două fire, bariera e un rendezvous.', forbid=('lock',))

outcomes(436, 'Multiplexul nu protejează datele', CT2, 'medie',
         'Trei fire incrementează `x`, dar zona e protejată de un multiplex de 2, nu de un mutex.',
         '''
shared x = 0
sem s = 2
thread A:
  P(s)
  x = x + 1
  V(s)
thread B:
  P(s)
  x = x + 1
  V(s)
thread C:
  P(s)
  x = x + 1
  V(s)
''', 'x', [1, 2, 3],
         'Două fire pot fi simultan în zonă. Un fir care a citit `0` poate scrie după ce celelalte două au terminat.',
         '`3` fără suprapuneri; `2` când două fire se suprapun. Chiar și `1`: B citește 0, A face `x = 1` și pleacă, C intră (e loc) și face `x = 2`, apoi B scrie `1`. Multiplexul limitează câți intră; pentru date partajate ai nevoie de un mutex.')

schedule(437, 'wait(2) scris ca două P', CT2, 'medie',
         'Un multiplex de 2 locuri. Fiecare fir are nevoie de **ambele** locuri și le ia unul câte unul (`P` de două ori), ca înlocuitor pentru `wait(2)`.',
         '''
shared x = 0
sem s = 2
thread A:
  P(s)
  P(s)
  x = x + 1
  V(s)
  V(s)
thread B:
  P(s)
  P(s)
  x = x + 1
  V(s)
  V(s)
''', 'Ce se întâmplă dacă fiecare fir apucă un singur loc?',
         'Ordinea `A B`: fiecare ia un loc și așteaptă al doilea, pe care îl ține celălalt. De aceea testul nu permite `wait(n)`: scris ca `P` repetat, nu e atomic. Dacă un fir are nevoie de mai multe unități, le iei sub un mutex (`P(m); P(s); P(s); V(m);`) sau regândești semaforul.', deadlock=True)

schedule(438, 'Filozofii (3), toți iau stânga', CT2, 'medie',
         'Trei filozofi, trei furculițe (semafoare pe 1). Fiecare ia furculița din stânga, apoi pe cea din dreapta.',
         '''
shared mese = 0
sem f0 = 1, f1 = 1, f2 = 1
thread F0:
  P(f0)
  P(f1)
  mese = mese + 1
  V(f1)
  V(f0)
thread F1:
  P(f1)
  P(f2)
  mese = mese + 1
  V(f2)
  V(f1)
thread F2:
  P(f2)
  P(f0)
  mese = mese + 1
  V(f0)
  V(f2)
''', 'Fiecare trebuie să apuce furculița din stânga înainte ca vreunul să o ia pe cea din dreapta.',
         'Ordinea `F0 F1 F2`: fiecare ține furculița lui și așteaptă furculița vecinului: așteptare circulară. Remediul: ultimul ia furculițele în ordine inversă (`P(f0); P(f2)`) sau un „chelner” de 2.', deadlock=True)

schedule(439, 'Producător și consumator cu un singur mutex', CT2, 'grea',
         'Bufferul are un loc (`gol = 1`). Producătorul pune două valori, consumatorul le ia. Ambele fire iau **întâi mutex-ul comun**, apoi semaforul-contor.',
         '''
shared buf = 0, got = 0
sem m = 1, gol = 1, plin = 0
thread Prod:
  P(m)
  P(gol)
  buf = 1
  V(m)
  V(plin)
  P(m)
  P(gol)
  buf = 2
  V(m)
  V(plin)
thread Cons:
  P(m)
  P(plin)
  got = got + buf
  V(m)
  V(gol)
  P(m)
  P(plin)
  got = got + buf
  V(m)
  V(gol)
''', 'Un fir care se blochează la contor ținând mutex-ul îl oprește și pe cel care l-ar debloca.',
         'De exemplu: Prod pune `1` și eliberează mutex-ul, apoi ia din nou mutex-ul și se blochează la `P(gol)` (bufferul e plin) ținând `m`; Cons se blochează la `P(m)`. Corect: `P(gol)` **înainte** de `P(m)`.', deadlock=True)

schedule(440, 'Turnichetul uitat', CT2, 'medie',
         'Evenimentul `creat` e semnalat o singură dată. A îl așteaptă corect, cu turnichet (`P; V`). B uită `V`-ul de după `P`.',
         '''
shared folosit = 0
sem creat = 0
thread Creator:
  V(creat)
thread A:
  P(creat)
  V(creat)
  folosit = folosit + 1
thread B:
  P(creat)
  folosit = folosit + 1
''', 'Contează cine trece primul.',
         'Dacă B trece primul, consumă semnalul și nu-l mai dă mai departe: A rămâne blocat pentru totdeauna. Dacă trece A primul, merge. O greșeală care apare doar uneori. Corect: toți fac `P(creat); V(creat)`.', deadlock=True)

# =================================================================== grile
tq(450, 'Formatul cu două probleme', 'ușoară', 'La formatul cu două probleme (Exemplul 2), iei 100% pe prima și 50% pe a doua. Ce notă primești (din punctajul testului)?',
   '50%', ['75%', '100%', '25%'], 'Nota finală este produsul celor două procente.', '`100% × 50% = 50%`. Media ar da 75%, dar testul folosește produsul: o problemă slabă trage în jos tot testul.')
tq(451, 'Produsul și problema goală', 'ușoară', 'Rezolvi perfect problema medie (100%) și lași goală problema simplă. Ce primești?',
   '0%', ['50%', '100%', 'jumătate din punctajul problemei medii'], 'Produsul.', '`0% × 100% = 0`. Scrie întâi problema simplă.')
tq(452, 'Serializarea', 'ușoară', 'Ce se întâmplă, după enunțul Exemplului 1, cu o soluție care pune un singur mutex în jurul întregii inserări în arbore?',
   'primește 0 puncte', ['pierde 25%', 'e punctată integral, fiind corectă', 'pierde 50%'],
   'O soluție care serializează operații care nu ar genera condiții de cursă…', 'Inserările sub părinți diferiți nu se încurcă; un mutex global le serializează: 0 puncte, deși rezultatul e corect.')
tq(453, 'Busy-waiting', 'ușoară', 'Câte puncte pierzi pentru fiecare `while (gata == 0);` din soluție (Exemplul 1)?',
   '25% la fiecare utilizare', ['nimic, dacă e corect', '25% o singură dată', 'tot punctajul'], 'Enunțul o spune explicit.', '„Fiecare utilizare a unui busy-waiting se va depuncta cu 25%”. Se scrie cu `P` pe un semafor.')
tq(454, 'wait(n)', 'medie', 'Ce spune Exemplul 2 despre `wait(n)` / `acquire(n)` cu n ≠ 1?',
   'nu se folosesc decât dacă cerința o permite; `signal(2)` e tolerat fiindcă e echivalent cu două `signal()`',
   ['se pot folosi oricând', 'sunt interzise doar la bariere', 'sunt permise doar pentru semafoare binare'], 'Observațiile de la finalul soluției.',
   'Pentru `V` multiplu scrie `V` de mai multe ori (sau un `for`); pentru `P` multiplu, `P` într-un `for`, cu grijă: între două `P`-uri pot interveni alții.')
tq(455, 'Valoarea inițială a multiplexului', 'ușoară', 'Funcția `foo` poate fi apelată de cel mult 4 fire simultan, cu `P(s); foo(); V(s);`. Cu cât se inițializează `s`?',
   '4', ['0', '1', '3'], 'Valoarea inițială = câte `P`-uri trec înainte de primul `V`.', 'Patru fire trec; al cincilea se blochează până iese cineva.')
tq(456, 'Semaforul de semnalizare', 'ușoară', 'Firul B trebuie să execute `b1` după ce A a executat `a1`. Cum se inițializează semaforul și cine face ce?',
   '`s = 0`; A: `a1; V(s);` · B: `P(s); b1;`', ['`s = 1`; A: `P(s); a1;` · B: `b1; V(s);`', '`s = 0`; A: `P(s); a1;` · B: `V(s); b1;`', '`s = 1`; A: `a1; V(s);` · B: `P(s); b1;`'],
   'Semaforul pe 0 = evenimentul încă nu s-a produs.', 'Cu `s = 1`, B ar trece imediat, înainte de `a1`.')
tq(457, 'creat[0] = 2', 'medie', 'În soluția Exemplului 1, de ce e inițializat `creat[0]` (rădăcina) cu 2, iar celelalte cu 0?',
   'rădăcina există deja și poate primi cel mult 2 fii', ['rădăcina are 2 fire care o creează', 'ca să nu apară blocaj la afișare', 'pentru că arborele are cel puțin 2 noduri'],
   '`creat[p]` = câte fire mai pot adăuga un fiu la p.', 'Un nod binar are cel mult 2 fii, deci după creare primește 2 `V`. Rădăcina e creată de la început.')
tq(458, 'Mutex-ul pe nod', 'medie', 'Ce problemă rezolvă mutex-ul din fiecare nod, în Exemplul 1?',
   'două fire care adaugă simultan un fiu la același nod (ambele văd `left == NULL`)', ['adăugarea unui fiu la un nod necreat', 'afișarea înainte de final', 'blocajul dintre fire'],
   'Testul `left == NULL` și atribuirea.', 'Fără el, ambele fire scriu în `left` și un fiu se pierde. Un mutex global ar rezolva tot asta, dar ar serializa.')
tq(459, 'Afișarea la final', 'medie', 'În Exemplul 1, care e soluția bună pentru „un fir afișează după ce termină toate”?',
   'un contor sub mutex; ultimul fir face `V(done)`; doar firul ales face `P(done)`', ['o barieră la care așteaptă toate firele', 'firul ales face `while (count < N);`', 'fiecare fir face `P(done); V(done)` la final'],
   'Doar firul care afișează trebuie să aștepte.', 'Bariera (sau turnichetul pentru toți) blochează toate firele: −25%. Bucla e busy-waiting: −25%.')
tq(460, 'De ce două faze', 'medie', 'De ce are bariera reutilizabilă două turnichete (două faze)?',
   'ca un fir rapid să nu treacă de barieră a doua oară înainte ca ceilalți să fi plecat din prima', ['ca să fie mai rapidă', 'pentru că un semafor nu poate depăși valoarea N', 'ca să evite busy-waiting-ul'],
   'Ce se întâmplă cu un singur turnichet, în buclă?', 'Cu un singur turnichet, un fir rapid face încă o rundă și găsește turnichetul deschis: ajunge cu o rundă înaintea celorlalți.')
tq(461, 'Lightswitch', 'medie', 'În lightswitch-ul cititorilor, de ce stă `if (cititori == 1) P(cameraGoala);` în interiorul mutex-ului?',
   'altfel al doilea cititor ar putea intra (văzând 2) cât timp primul încă așteaptă camera, peste un scriitor', ['ca să nu apară busy-waiting', 'ca scriitorul să nu fie înfometat', 'pentru că `P` nu se poate apela în afara unui mutex'],
   'Ce se întâmplă dacă primul cititor eliberează mutex-ul înainte de `P(cameraGoala)`?', 'Primul cititor se blochează ținând mutex-ul, deci ceilalți așteaptă după el: intră toți abia când camera e a cititorilor.')
tq(462, 'Turnichetul la cititori–scriitori', 'medie', 'Ce problemă rezolvă turnichetul adăugat la cititori–scriitori?',
   'înfometarea scriitorilor', ['blocajul cititorilor', 'condiția de cursă pe contorul de cititori', 'faptul că doi scriitori scriu simultan'],
   'Un scriitor care sosește îl ține.', 'Cititorii noi rămân la turnichet, cei dinăuntru ies, iar scriitorul intră.')
tq(463, 'H₂O: cine eliberează mutex-ul', 'grea', 'În soluția H₂O (Exemplul 2), cine face `V(mutex)` după ce s-a format o moleculă?',
   'oxigenul din moleculă, după barieră', ['firul care a format molecula, imediat', 'fiecare hidrogen, după `bound()`', 'ultimul fir care trece de barieră'],
   'Mutex-ul e ținut cât timp molecula își termină `bound()`.', 'Cel care completează molecula nu eliberează mutex-ul; oxigenul (exact unul pe moleculă) îl eliberează după `bariera.wait()`. E legal: e un semafor.')
tq(464, 'H₂O: de ce mutex-ul e ținut', 'grea', 'Ce s-ar întâmpla în H₂O dacă firul care formează molecula ar face `V(mutex)` imediat?',
   's-ar putea forma molecula următoare, iar atomii a două molecule s-ar amesteca la `bound()`', ['blocaj', 'nimic, ar fi doar mai rapid', 'un oxigen ar rămâne mereu în coadă'],
   'Ce garantează mutex-ul ținut?', 'Atomii moleculei următoare ar putea fi treziți și ar apela `bound()` printre cei ai moleculei curente.')
tq(465, 'Filozofii', 'medie', 'Care dintre soluțiile următoare la problema filozofilor e corectă **și** lasă doi filozofi nevecini să mănânce simultan?',
   'ultimul filozof ia furculițele în ordine inversă', ['un mutex în jurul mesei', 'toți iau întâi stânga, apoi dreapta', 'fiecare ia furculițele cu `P` pe ambele într-o singură operație'],
   'Ordinea resurselor.', 'Mutex-ul pe masă e corect, dar serializează. Toți-stânga se blochează. Nu există `P` atomic pe două semafoare.')
tq(466, 'Producător–consumator: ordinea', 'medie', 'Producătorul face `P(mutex); P(gol);` cu un mutex comun cu consumatorul. Ce se poate întâmpla?',
   'blocaj: producătorul doarme cu bufferul plin ținând mutex-ul, iar consumatorul nu mai poate lua', ['nimic, ordinea nu contează', 'se pierde un element', 'busy-waiting'],
   'Cine îl poate debloca pe producător?', 'Doar un consumator (cu `V(gol)`), care are nevoie de mutex. Corect: `P(gol); P(mutex);`.')
tq(467, 'Turnichet sau V de K ori', 'medie', 'Într-o listă construită în paralel, după același nod se pot insera oricâte noduri. Cum se semnalizează „nodul d a fost creat”?',
   'creatorul face `V(creat[d])` o dată; fiecare care are nevoie face `P(creat[d]); V(creat[d])`', ['creatorul face `V(creat[d])` de 2 ori', 'fiecare face doar `P(creat[d])`', 'o barieră după fiecare inserare'],
   'Câți așteaptă evenimentul?', 'Nu știm câți: turnichetul lasă evenimentul „aprins” pentru toți.')
tq(468, 'Ordinea mutex-urilor', 'ușoară', 'Cum eviți blocajul la un transfer care ia mutex-urile a două conturi?',
   'iei mutex-urile mereu în ordinea crescătoare a id-urilor', ['iei întâi contul din care se scot banii', 'folosești un singur mutex pentru toate conturile', 'eliberezi mutex-urile în aceeași ordine în care le-ai luat'],
   'Așteptarea circulară.', 'Cu o ordine globală nu se poate forma un cerc de așteptare. Un mutex global e corect, dar serializează.')
tq(469, 'Ce nu poți face cu un semafor', 'ușoară', 'Care dintre operațiile următoare **nu** există pentru un semafor?',
   'citirea valorii (`if (s == 0)`)', ['`P(s)`', '`V(s)`', 'inițializarea cu o valoare oarecare ≥ 0'],
   'Doar două operații, plus inițializarea.', 'Valoarea nu se poate citi. Pentru un număr ții un contor separat, sub mutex.')
tq(470, 'Moș Crăciun', 'grea', 'În soluția din carte la Moș Crăciun, spiridușii nu îl așteaptă pe Moș după ce îl trezesc (lipsește un `P` pe un semafor `spirSem`). Ce se poate întâmpla?',
   'un spiriduș trece singur prin tot codul și redeschide `spirTex` încă o dată: intră mai mult de 3 spiriduși', ['blocaj al renilor', 'Moș nu mai e trezit niciodată', 'nimic, e doar mai lent'],
   'Urmărește valorile lui `spirTex`.', 'Spiridușul coboară `spiridusi` la 0 și face `V(spirTex)` deși a făcut deja un `V`: `spirTex` ajunge la 2. Remediul: spiridușii fac `P(spirSem)` și Moș face `V(spirSem)` de 3 ori.', LBS + ', 5.4')
tq(471, 'Sushi: „o fac eu pentru tine”', 'grea', 'La barul de sushi, de ce actualizează ultimul client care pleacă contoarele (`asteapta -= n; mananca += n;`) în locul clienților pe care îi trezește?',
   'ca un client nou să nu se poată așeza între `V(bloc)` și momentul în care cel trezit reia mutex-ul', ['ca să evite busy-waiting-ul', 'pentru că clienții treziți nu au acces la contoare', 'ca să nu fie nevoie de mutex'],
   'Ce fereastră se închide?', 'Dacă fiecare client trezit și-ar actualiza singur contoarele, un nou-venit ar putea vedea `trebuieSaAstepte == false` și s-ar așeza înaintea lor, peste limită.', LBS + ', 7.1')
tq(472, 'Lista problemelor de sincronizare', 'ușoară', 'Ce trebuie să scrii, după enunțul Exemplului 1, **înainte** de cod?',
   'lista problemelor de sincronizare care ar putea apărea', ['complexitatea soluției', 'demonstrația că nu apare blocaj', 'numărul de semafoare folosite'],
   '„Enumerați … înainte de a scrie codul care le tratează!”', 'Fiecare semafor din cod trebuie să corespundă unei probleme din listă.')

# =================================================================== check: every id in range, the chapter in order
assert all(400 <= int(p['id']) < 500 for p in P if p['chapter'] == CT2)
