#import "tpl.typ": *

= Exemplul 2 rezolvat: multiplexul și H#sub[2]O

== Problema 1: `foo` de cel mult 3 fire simultan

#p1
Avem `process Apelant[tid = 1 to N] { foo(); }`. Completați codul astfel încât `foo` să fie apelată de cel mult 3 fire în același timp. Soluția trebuie să maximizeze concurența și să nu pună alte restricții.

#probleme([mai mult de 3 fire în `foo` în același timp.])

#p2
```c
sem s = 3;                    @@ S1: trei jetoane = trei locuri libere în `foo`.

process Apelant[tid = 1 to N] {
    P(s);                     @@ S1: iau un loc. Dacă sunt deja 3 fire în `foo`, dorm aici.
    foo();                    @@ Aici sunt cel mult 3 fire.
    V(s);                     @@ S1: las locul liber pentru următorul.
}
```

#p4
#tabel(columns: (1fr, 1fr),
  [*Variantă greșită*], [*De ce pierde puncte*],
  [`sem s = 1;`], [un singur fir în `foo`: restricție în plus, nu maximizează concurența],
  [`sem s = 3;`, dar `P(s)` de 3 ori la intrare (sau `wait(3)`)], [un fir ocupă toate locurile; `wait(n)` nu e permis],
  [contor `in` cu `while (in >= 3);`], [busy-waiting, plus cursă pe `in` (fără mutex)],
  [o barieră de 3], [obligă firele să intre câte 3 deodată: un fir rămas singur nu mai intră niciodată],
  [mutex + contor + semafor de așteptare], [corect dacă e făcut bine, dar complicat: multiplexul face exact asta, într-un singur semafor],
)
#petest[E un multiplex de 3 rânduri. La formatul cu două probleme, scrie-l *primul*, complet și comentat: dacă P1 are 0%, tot testul are 0.]

== Problema 2: H#sub[2]O

#p1
Enunțul, soluția oficială și explicația ei rând cu rând sunt în secțiunea 4.4. Pe scurt, la test scrii întâi:

#probleme(
  [contoarele de atomi care așteaptă sunt partajate (excludere mutuală);],
  [un atom așteaptă până există ceilalți doi atomi ai moleculei (H așteaptă 1 H + 1 O; O așteaptă 2 H);],
  [molecula următoare se formează abia după ce cele 3 fire ale moleculei curente au apelat `bound()`: niciun atom dintr-o moleculă nouă nu are voie să se amestece printre ei.],
)

#precizat[*Atenție la enunț.* Textul spune: „toate cele 3 fire au ajuns la barieră înainte ca oricare să apeleze `bound`”. Dar soluția oficială (din carte) apelează `bound()` *înainte* de `bariera.wait()`. Ce garantează de fapt soluția oficială: cele 3 fire *au fost alese împreună* (sub mutex) înainte ca vreunul să apeleze `bound()`, iar bariera de după `bound()` face ca molecula următoare să nu înceapă până nu termină cele 3 `bound()`. Dacă vrei să respecți textul cuvânt cu cuvânt, pui *încă o barieră înainte* de `bound()`. E corect și nu strică nimic. Codul complet e mai jos.]

#p2
Varianta cu două bariere (respectă textul cuvânt cu cuvânt):

```c
int oxigen = 0, hidrogen = 0;     @@ S1: câți atomi din fiecare tip așteaptă.
sem mutex = 1;                    @@ S1, S3: ținut cât se formează și se leagă molecula.
sem semO = 0, semH = 0;           @@ S2: cozile de așteptare.
Bariera inainte(3);               @@ Bariera nouă: toți 3 au ajuns, *înainte* de `bound()`.
Bariera dupa(3);                  @@ Bariera din soluția oficială: toți 3 au terminat `bound()`.

process Oxigen[tid = 1 to N] {
    P(mutex);
    oxigen = oxigen + 1;
    if (hidrogen >= 2) {          @@ Pot forma molecula: trezesc 2 H și 1 O (pe mine).
        V(semH);                  @@^
        V(semH);                  @@^
        hidrogen = hidrogen - 2;  @@^
        V(semO);                  @@^
        oxigen = oxigen - 1;      @@^ Nu eliberez mutex-ul.
    } else {
        V(mutex);                 @@ Nu se poate: eliberez mutex-ul înainte să dorm.
    }
    P(semO);                      @@ S2: aștept să fiu ales.
    inainte.wait();               @@ Toți 3 au ajuns la barieră…
    bound();                      @@^ …abia apoi apelează `bound()`. Exact ce spune textul.
    dupa.wait();                  @@ S3: toți 3 au terminat `bound()`.
    V(mutex);                     @@ S3: oxigenul deschide drumul moleculei următoare.
}

process Hidrogen[tid = 1 to 2N] {
    P(mutex);
    hidrogen = hidrogen + 1;
    if (hidrogen >= 2 && oxigen >= 1) {   @@ Pot forma molecula.
        V(semH);                  @@^
        V(semH);                  @@^
        hidrogen = hidrogen - 2;  @@^
        V(semO);                  @@^
        oxigen = oxigen - 1;      @@^
    } else {
        V(mutex);
    }
    P(semH);
    inainte.wait();
    bound();
    dupa.wait();                  @@ Hidrogenul nu eliberează mutex-ul: îl eliberează oxigenul.
}
```

#p4
*Ce caută corectorul:*
+ contoarele modificate doar sub mutex;
+ firul care completează molecula trezește exact 2 H și 1 O și scade contoarele *pentru ei*;
+ mutex-ul *nu* se eliberează când se formează molecula, ci după barieră, de către un singur fir (oxigenul);
+ bariera de 3 după `bound()`;
+ în ramura `else`, `V(mutex)` înainte de a dormi în coadă (altfel blocaj: dormi ținând mutex-ul și nimeni nu mai poate completa molecula).

#barem(
  ([P2: problemele de sincronizare identificate], 15),
  ([contoare + mutex], 15),
  ([cozile `semH`/`semO`, cu trezirea a exact 2 H + 1 O], 30),
  ([mutex-ul ținut până după barieră și eliberat o singură dată pe moleculă], 25),
  ([barieră corect folosită, comentarii], 15),
)

#verificat[Varianta cu două bariere, 4 molecule: niciun atom nu apelează `bound()` înainte să ajungă toți 3 ai moleculei lui, iar fiecare grup de 3 `bound()` are 2 H și 1 O.]
#capcana[Nota finală e *produsul*. Cu P1 = 100% și P2 = 60%, iei 60%. Cu P1 = 0%, iei 0, oricât de bun ar fi P2.]
