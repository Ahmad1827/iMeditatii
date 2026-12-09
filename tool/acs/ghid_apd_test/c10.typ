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

Rezolvă-le pe hârtie, cu ceasul pornit, exact în condițiile testului: fără notițe, 45 de minute fiecare. Abia apoi citește rezolvările.

== Testul simulat 1 (formatul cu o singură problemă)

#antet("Simulare 1", "45 de minute")[
  - Tipul testului este *closed book*.
  - Testul conține o singură cerință, pentru întreg punctajul. Nu se acordă puncte din oficiu.
]

#enunt[
*Problemă.* Scrieți pseudocodul pentru N fire de execuție care construiesc împreună un *sistem de fișiere* (un arbore oarecare). Fiecare nod e un director sau un fișier:

```c
struct Nod {
  int id; int tip;          // DIR sau FISIER
  struct Nod *parinte;
  List<Nod*> copii;         // doar pentru directoare; add(x) adaugă la final
  int nrFisiere = 0;        // doar pentru directoare: fișierele din tot subarborele
};
```

Fiecare fir primește o listă de triplete `(id, părinte, tip)`. Nodul `id` trebuie adăugat în lista `copii` a directorului `părinte`. Când se adaugă un *fișier*, `nrFisiere` trebuie incrementat pentru *fiecare* director de pe drumul de la părinte până la rădăcină. Rădăcina (id 0, director) există deja. Listele sunt ordonate astfel încât să nu apară blocaje din cauza așteptării creării unui director de către alt fir. Un director poate avea oricâți copii. Aveți `Nod *find(int id)`.

La final, un fir ales de voi afișează arborele cu `print(root)`.

Rezolvați folosind *semafoare*. Bariera sau blocarea tuturor firelor până termină toate: −25%. Soluția trebuie să maximizeze concurența: serializarea unor operații care nu ar genera condiții de cursă înseamnă 0 puncte; fiecare busy-waiting: −25%. *Enumerați problemele de sincronizare înainte de cod.*
]

=== Rezolvare

#probleme(
  [*Părintele nu există încă*: un nod se adaugă într-un director creat de alt fir, posibil încă necreat; oricâți copii pot aștepta același director.],
  [*Adăugarea simultană în lista `copii` a aceluiași director* (două `add` simultane pot pierde un element).],
  [*Actualizarea simultană a lui `nrFisiere`* pentru același director (mai ales rădăcina, pe care o actualizează toate fișierele): citire-modificare-scriere.],
  [*Blocajul* posibil dacă un fir ar ține mutex-ul unui director în timp ce îl ia pe al altuia (urcând spre rădăcină).],
  [*Afișarea* după ce toate firele au terminat, fără barieră.],
)

*Descrierea soluției.*
- S1: `creat[M]`, toate pe 0, rădăcina pe 1. Creatorul unui director face `V(creat[id])` o singură dată; cine are nevoie de un director face `P(creat[p]); V(creat[p])` (turnichet: oricâți copii). Fișierele nu au copii, deci nu semnalează nimic.
- S2: un mutex `mCopii` în fiecare director, în jurul lui `add`.
- S3: un mutex `mNr` în fiecare director, în jurul lui `nrFisiere++`. E separat de `mCopii`, ca adăugarea unui copil și actualizarea contorului să nu se blocheze reciproc.
- S4: urcând spre rădăcină, *nu țin niciodată două mutex-uri deodată*: iau `mNr` al directorului, incrementez, eliberez, apoi trec la părinte. Fără „hold and wait” nu poate apărea blocaj.
- S5: `count` + `countMutex` + `done`, iar firul 1 afișează.

```c
// Variabile partajate
sem creat[M] = {1, 0, ..., 0};          // S1: rădăcina există
sem countMutex = 1, done = 0;           // S5
int count = 0;
// în fiecare Nod director:  sem mCopii = 1, mNr = 1;   // S2, S3

process Fir[tid = 1 to N] {
  for (Triplet t in listaMea) {
    Nod *nou = new Nod(t.id, t.tip);     // inițializat complet, mutex-urile pe 1
    P(creat[t.parinte]);                 // S1: aștept directorul părinte...
    V(creat[t.parinte]);                 //     ...și las semnalul pentru ceilalți
    Nod *p = find(t.parinte);
    nou->parinte = p;
    P(p->mCopii);                        // S2
    p->copii.add(nou);
    V(p->mCopii);
    if (t.tip == DIR) {
      V(creat[t.id]);                    // S1: directorul meu poate primi copii
    } else {
      for (Nod *d = p; d != NULL; d = d->parinte) {   // S3 + S4: câte un mutex odată
        P(d->mNr);
        d->nrFisiere++;
        V(d->mNr);
      }
    }
  }
  P(countMutex);                         // S5
  count++;
  if (count == N) V(done);               // ultimul fir anunță
  V(countMutex);
  if (tid == 1) { P(done); print(root); }
}
```

#verificat[Un arbore cu 3 directoare și 5 fișiere pe 3 fire: toate nodurile ajung în arbore, iar `nrFisiere` al fiecărui director este exact numărul de fișiere din subarborele lui.]

#barem(
  ([problemele de sincronizare (S1–S5), formulate clar], 20),
  ([S1 cu turnichet (sau o justificare echivalentă pentru oricâți copii)], 20),
  ([S2: mutex pe director pentru lista de copii (nu global)], 15),
  ([S3 + S4: actualizarea contoarelor pe drum, un mutex odată (fără blocaj, fără mutex global)], 25),
  ([S5: afișarea după toate, fără barieră], 10),
  ([declarații, inițializări, comentarii], 10),
)

#capcana[
- *Să iei toate mutex-urile de pe drum* (de la părinte la rădăcină) și să le eliberezi la final: corect dacă le iei mereu în aceeași ordine, dar rădăcina e ținută pe tot drumul, deci serializezi toate fișierele.
- *`V(creat[id])` și pentru fișiere*: inofensiv, dar arată că n-ai înțeles semaforul.
- *Un singur mutex pe nod pentru ambele câmpuri* e acceptabil (mai puțină concurență, dar nu serializare globală). Separat e mai bine; spune de ce.
]

#pagebreak()

== Testul simulat 2 (formatul cu două probleme)

#antet("Simulare 2", "45 de minute")[
  - Tipul testului este *closed book*.
  - Testul cuprinde două probleme, ambele obligatorii. Nota finală este *produsul* procentelor obținute pe cele două probleme.
]

#enunt[
*Problema 1.* Trei fire de execuție, `A`, `B` și `C`, execută fiecare de N ori `print(numele_firului)`. Sincronizați-le cu semafoare astfel încât ieșirea să fie exact `ABCABCABC…` (N repetiții).

*Problema 2.* O sală de lectură are 20 de locuri. Studenții (oricâți) vin să citească: intră dacă e loc, citesc, pleacă. Din când în când vine un *supraveghetor* care verifică sala: pentru verificare sala trebuie să fie goală (niciun student) și supraveghetorii verifică pe rând, câte unul. Din momentul în care un supraveghetor a sosit, niciun student nou nu mai intră până nu termină el verificarea (studenții deja intrați își termină cititul). Scrieți pseudocodul pentru `Student` și `Supraveghetor`. Se vor folosi semafoare. Soluția trebuie să maximizeze concurența.
]

=== Rezolvare: Problema 1

#probleme([`B` doar după `A` din aceeași rundă, `C` doar după `B`;], [`A` din runda următoare doar după `C`.])

```c
sem sA = 1, sB = 0, sC = 0;      // A începe

process A { for (i = 1; i <= N; i++) { P(sA); print("A"); V(sB); } }
process B { for (i = 1; i <= N; i++) { P(sB); print("B"); V(sC); } }
process C { for (i = 1; i <= N; i++) { P(sC); print("C"); V(sA); } }
```

#barem(([trei semafoare cu valorile inițiale corecte], 40), ([fiecare fir: `P` pe al lui, `V` pe al următorului; ciclul C → A], 50), ([comentarii], 10))

=== Rezolvare: Problema 2

#probleme(
  [cel mult 20 de studenți simultan;],
  [supraveghetorul verifică doar sala goală (exclus față de studenți) și câte unul;],
  [oricâți studenți simultan (până la 20): nu se exclud între ei;],
  [după sosirea unui supraveghetor nu mai intră studenți noi (fără înfometarea supraveghetorului).],
)

Cititori–scriitori fără înfometare (3.2, varianta 2) + multiplex:

```c
sem turnichet = 1;        // S4: supraveghetorul îl ține
sem salaGoala = 1;        // S2: 1 = niciun student înăuntru
sem locuri = 20;          // S1
int studenti = 0; sem mutexS = 1;   // S3: lightswitch pentru studenți

process Student {
  P(turnichet); V(turnichet);       // S4: dacă așteaptă un supraveghetor, stau aici
  P(mutexS);
  studenti++;
  if (studenti == 1) P(salaGoala);  // primul student ocupă sala
  V(mutexS);
  P(locuri);                        // S1
  citeste();
  V(locuri);
  P(mutexS);
  studenti--;
  if (studenti == 0) V(salaGoala);  // ultimul o eliberează
  V(mutexS);
}

process Supraveghetor {
  P(turnichet);                     // S4: opresc studenții noi
  P(salaGoala);                     // S2: aștept să plece toți (și alt supraveghetor)
  verifica();
  V(turnichet);
  V(salaGoala);
}
```

#verificat[6 studenți, 2 supraveghetori, 3 locuri: niciodată un supraveghetor cu studenți sau cu alt supraveghetor, niciodată mai mult de 3 studenți.]

#barem(
  ([problemele de sincronizare], 15),
  ([lightswitch pentru studenți (contor + mutex + primul/ultimul)], 30),
  ([supraveghetorul cu `salaGoala`], 15),
  ([turnichetul (anti-înfometare)], 25),
  ([multiplexul de 20, la locul potrivit], 15),
)

#idee[Unde e `V(turnichet)` la supraveghetor contează puțin pentru corectitudine. Dacă îl pui imediat după `P(salaGoala)`, studenții noi trec de turnichet și așteaptă la `salaGoala`: tot nu intră până nu termină verificarea. Important e ca supraveghetorul să ia turnichetul *înainte* de `P(salaGoala)`.]
