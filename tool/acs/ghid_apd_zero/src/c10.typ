#import "tpl.typ": *

#let antet(varianta, timp, reguli) = block(width: 100%, inset: 10pt, stroke: 1pt + albastru, radius: 3pt)[
  #grid(columns: (1fr, 1fr),
    [*Algoritmi Paraleli și Distribuiți* \ *Test Curs* (Varianta #varianta) \ Timp de lucru: *#timp*],
    [Numele: #box(width: 1fr, repeat[.]) \ \ Grupa: #box(width: 1fr, repeat[.])],
  )
  #line(length: 100%, stroke: 0.5pt + gri)
  #set text(9.5pt)
  #reguli
]

= Două teste simulate, cu barem

Rezolvă-le pe hârtie, cu ceasul pornit, exact ca la test: fără notițe, 45 de minute fiecare. Abia apoi citește rezolvările.

== Testul simulat 1 (formatul cu o singură problemă)

#antet("Simulare 1", "45 de minute")[
  - Tipul testului este *closed book*.
  - Testul conține o singură cerință, pentru întreg punctajul. Nu se acordă puncte din oficiu.
]

#enunt[
Scrieți pseudocodul pentru N fire care construiesc împreună un *sistem de fișiere* (un arbore oarecare). Fiecare nod e un director sau un fișier:

```c
struct Nod {
    int id; int tip;          // DIR sau FISIER
    struct Nod *parinte;      // NULL pentru rădăcină
    List<Nod*> copii;         // doar pentru directoare; add(x) adaugă la final
    int nrFisiere = 0;        // doar la directoare: fișierele din subarbore
};
```

Fiecare fir primește o listă de triplete `(id, părinte, tip)`. Nodul `id` trebuie adăugat în lista `copii` a directorului `părinte`. Când se adaugă un *fișier*, `nrFisiere` crește cu 1 pentru *fiecare* director de pe drumul de la părinte până la rădăcină. Rădăcina (id 0, director) există deja. Listele sunt ordonate astfel încât să nu apară blocaje din cauza așteptării unui director creat de alt fir. Un director poate avea oricâți copii. Aveți `Nod *find(int id)`.

La final, un fir ales de voi afișează arborele cu `print(root)`.

Rezolvați folosind *semafoare*. Bariera sau blocarea tuturor firelor până termină toate: −25%. Soluția trebuie să maximizeze concurența: serializarea unor operații care nu ar genera condiții de cursă înseamnă 0 puncte; fiecare busy-waiting: −25%. *Enumerați problemele de sincronizare înainte de cod.*
]

=== Rezolvare

#p1
Pe scurt: N fire adaugă noduri într-un arbore oarecare. La fiecare fișier adăugat, toate directoarele de deasupra lui își cresc contorul. Un fir afișează la final.

#probleme(
  [*Părintele nu există încă*: un nod se adaugă într-un director creat de alt fir, posibil încă necreat; oricâți copii pot aștepta același director.],
  [*Adăugarea simultană în lista `copii` a aceluiași director* (două `add` în același timp pot pierde un element).],
  [*Creșterea simultană a lui `nrFisiere`* pentru același director (mai ales rădăcina, pe care o actualizează toate fișierele): citește, modifică, scrie.],
  [*Blocajul* posibil dacă un fir ar ține mutex-ul unui director în timp ce îl ia pe al altuia (urcând spre rădăcină).],
  [*Afișarea* după ce termină toate firele, fără barieră.],
)

*Descrierea soluției.*
- S1: `creat[M]`, toate pe 0, rădăcina pe 1. Creatorul unui director face `V(creat[id])` o singură dată. Cine are nevoie de un director face `P(creat[p]); V(creat[p])` (turnichet: oricâți copii). Fișierele nu au copii, deci nu semnalează nimic.
- S2: un mutex `mCopii` în fiecare director, în jurul lui `add`.
- S3: un mutex `mNr` în fiecare director, în jurul lui `nrFisiere++`. E separat de `mCopii`, ca adăugarea unui copil și creșterea contorului să nu se aștepte una pe alta.
- S4: urcând spre rădăcină, *nu țin niciodată două mutex-uri deodată*: iau `mNr` al directorului, cresc, eliberez, apoi trec la părinte. Fără „țin unul și îl aștept pe altul”, nu poate apărea blocaj.
- S5: `count` + `countMutex` + `done`; firul 1 afișează.

#p2
```c
// Variabile partajate
sem creat[M];                             @@ S1: „directorul există”.
sem countMutex = 1, done = 0;             @@ S5
int count = 0;                            @@ S5
// în fiecare Nod director:  sem mCopii, mNr;   (puse pe 1 în constructor)

// Inițializare, înainte să pornească firele
creat[0] = 1;                             @@ S1: rădăcina există (un jeton: turnichet).
for (i = 1; i < M; i++) creat[i] = 0;
root->mCopii = 1; root->mNr = 1;          @@ Mutex-urile rădăcinii.
root->parinte = NULL;                     @@ Ca urcarea spre rădăcină (rândul 26) să se oprească.

process Fir[tid = 1 to N] {
    for (Triplet t in listaMea) {
        Nod *nou = new Nod(t.id, t.tip);  @@ Nod complet, cu mutex-urile pe 1. E doar al meu deocamdată.
        P(creat[t.parinte]);              @@ S1: aștept directorul părinte…
        V(creat[t.parinte]);              @@^ …și las semnalul pentru ceilalți (turnichet).
        Nod *p = find(t.parinte);
        nou->parinte = p;                 @@ Leg nodul de părinte *înainte* să-l fac vizibil.
        P(p->mCopii);                     @@ S2: doar eu modific lista de copii a lui p.
        p->copii.add(nou);
        V(p->mCopii);
        if (t.tip == DIR) {
            V(creat[t.id]);               @@ S1: directorul meu poate primi copii.
        } else {
            for (Nod *d = p; d != NULL; d = d->parinte) {   @@ S3, S4: urc din director în director până la rădăcină…
                P(d->mNr);                @@^ …luând câte un singur mutex odată.
                d->nrFisiere = d->nrFisiere + 1;
                V(d->mNr);                @@ Îl eliberez *înainte* să trec la părinte.
            }
        }
    }
    P(countMutex);                        @@ S5
    count = count + 1;
    if (count == N) V(done);              @@ Ultimul fir anunță.
    V(countMutex);
    if (tid == 1) {
        P(done);
        print(root);
    }
}
```

#p4
#precizat[Enunțul din ghidul vechi nu spunea ce valoare are `parinte` la rădăcină. Bucla de urcare se oprește la `NULL`, deci `root->parinte` trebuie să fie `NULL`. Acum scrie în enunț și în inițializare.]
#verificat[Un arbore cu 3 directoare și 5 fișiere pe 3 fire: toate nodurile ajung în arbore, iar `nrFisiere` al fiecărui director e exact numărul de fișiere din subarborele lui.]

#barem(
  ([problemele de sincronizare (S1–S5), formulate clar], 20),
  ([S1 cu turnichet (sau o justificare echivalentă pentru oricâți copii)], 20),
  ([S2: mutex pe director pentru lista de copii (nu global)], 15),
  ([S3 + S4: creșterea contoarelor pe drum, un mutex odată (fără blocaj, fără mutex global)], 25),
  ([S5: afișarea după toate, fără barieră], 10),
  ([declarații, inițializări, comentarii], 10),
)

#capcana[
- *Să iei toate mutex-urile de pe drum* (de la părinte la rădăcină) și să le eliberezi la final: e corect dacă le iei mereu în aceeași ordine, dar rădăcina e ținută tot drumul, deci serializezi toate fișierele.
- *`V(creat[id])` și pentru fișiere*: nu strică, dar arată că n-ai înțeles semaforul.
- *Un singur mutex pe nod pentru ambele câmpuri* e acceptabil (mai puțină concurență, dar nu serializare globală). Separat e mai bine; spune de ce.
]

#pagebreak()

== Testul simulat 2 (formatul cu două probleme)

#antet("Simulare 2", "45 de minute")[
  - Tipul testului este *closed book*.
  - Testul are două probleme, ambele obligatorii. Nota finală este *produsul* procentelor obținute pe cele două probleme.
]

#enunt[
*Problema 1.* Trei fire, `A`, `B` și `C`, execută fiecare de N ori `print(numele_firului)`. Sincronizați-le cu semafoare astfel încât ieșirea să fie exact `ABCABCABC…` (N repetiții).

*Problema 2.* O sală de lectură are 20 de locuri. Studenții (oricâți) vin să citească: intră dacă e loc, citesc, pleacă. Din când în când vine un *supraveghetor* care verifică sala. Pentru verificare sala trebuie să fie goală (niciun student), iar supraveghetorii verifică pe rând, câte unul. Din momentul în care a sosit un supraveghetor, niciun student nou nu mai intră până nu termină el verificarea (studenții deja intrați își termină cititul). Scrieți pseudocodul pentru `Student` și `Supraveghetor`, cu semafoare. Soluția trebuie să maximizeze concurența.
]

=== Rezolvare: Problema 1

#p1
Trei fire scriu pe rând: A, apoi B, apoi C, apoi iar A, de N ori.

#probleme([`B` doar după `A` din aceeași rundă, `C` doar după `B`;], [`A` din runda următoare doar după `C`.])

#p2
```c
sem sA = 1;                       @@ A începe: are deja un jeton.
sem sB = 0, sC = 0;               @@ B și C așteaptă.

process A {
    for (i = 1; i <= N; i++) {
        P(sA);                    @@ S2: aștept rândul meu (primul e gratuit).
        print("A");
        V(sB);                    @@ S1: e rândul lui B.
    }
}

process B {
    for (i = 1; i <= N; i++) {
        P(sB);                    @@ S1: aștept după A.
        print("B");
        V(sC);                    @@ S1: e rândul lui C.
    }
}

process C {
    for (i = 1; i <= N; i++) {
        P(sC);                    @@ S1: aștept după B.
        print("C");
        V(sA);                    @@ S2: închid cercul: e iar rândul lui A.
    }
}
```

#p4
#barem(([trei semafoare cu valorile inițiale corecte], 40), ([fiecare fir: `P` pe al lui, `V` pe al următorului; ciclul C → A], 50), ([comentarii], 10))

=== Rezolvare: Problema 2

#p1
Studenții sunt „cititorii” (oricâți, până la 20), supraveghetorul e „scriitorul” (singur în sală). Supraveghetorul nu are voie să fie înfometat.

#probleme(
  [cel mult 20 de studenți odată;],
  [supraveghetorul verifică doar sala goală (fără studenți) și câte unul;],
  [oricâți studenți odată (până la 20): nu se exclud între ei;],
  [după ce sosește un supraveghetor nu mai intră studenți noi (fără înfometarea supraveghetorului).],
)

#p2
Cititori–scriitori fără înfometare (3.2, varianta 2) + multiplex:

```c
sem turnichet = 1;                @@ S4: supraveghetorul îl ține cât așteaptă.
sem salaGoala = 1;                @@ S2: 1 = niciun student și niciun supraveghetor înăuntru.
sem locuri = 20;                  @@ S1: 20 de locuri libere.
int studenti = 0;                 @@ S3: lightswitch pentru studenți…
sem mutexS = 1;                   @@^ …și mutex-ul lui.

process Student {
    P(turnichet);                 @@ S4: dacă așteaptă un supraveghetor, dorm aici…
    V(turnichet);                 @@^ …altfel trec și las turnichetul deschis.
    P(mutexS);
    studenti = studenti + 1;
    if (studenti == 1) P(salaGoala);   @@ S2: primul student ocupă sala pentru studenți.
    V(mutexS);
    P(locuri);                    @@ S1: iau un loc.
    citeste();
    V(locuri);
    P(mutexS);
    studenti = studenti - 1;
    if (studenti == 0) V(salaGoala);   @@ Ultimul student eliberează sala.
    V(mutexS);
}

process Supraveghetor {
    P(turnichet);                 @@ S4: opresc studenții noi.
    P(salaGoala);                 @@ S2: aștept să plece toți (și alt supraveghetor).
    verifica();
    V(turnichet);                 @@ Studenții pot veni din nou…
    V(salaGoala);                 @@^ …și sala e liberă.
}
```

#p4
#verificat[6 studenți, 2 supraveghetori, 3 locuri: niciodată un supraveghetor cu studenți sau cu alt supraveghetor, niciodată peste 3 studenți.]

#barem(
  ([problemele de sincronizare], 15),
  ([lightswitch pentru studenți (contor + mutex + primul / ultimul)], 30),
  ([supraveghetorul cu `salaGoala`], 15),
  ([turnichetul (anti-înfometare)], 25),
  ([multiplexul de 20, la locul potrivit], 15),
)

#idee[Unde pui `V(turnichet)` la supraveghetor contează puțin. Dacă îl pui imediat după `P(salaGoala)`, studenții noi trec de turnichet și dorm la `salaGoala`: tot nu intră până nu termină el. Important e ca supraveghetorul să ia turnichetul *înainte* de `P(salaGoala)`.]
