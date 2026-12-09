#import "tpl.typ": *

= Exemplul 2 rezolvat: multiplexul și H#sub[2]O

== Problema 1: `foo` de cel mult 3 fire simultan

*Enunț.* Completați `process Apelant[tid = 1 to N] { foo(); }` astfel încât `foo` să poată fi apelată de cel mult 3 fire simultan. Soluția trebuie să maximizeze concurența și să nu impună alte restricții.

#probleme([mai mult de 3 fire în `foo` în același timp.])

```c
sem s = 3;                 // 3 locuri libere în foo

process Apelant[tid = 1 to N] {
  P(s);                    // ocup un loc (aștept dacă sunt deja 3)
  foo();
  V(s);                    // eliberez locul
}
```

#tabel(columns: (1fr, 1fr),
  [*Variantă greșită*], [*De ce pierde puncte*],
  [`sem s = 1;`], [un singur fir în `foo`: restricție în plus, nu maximizează concurența],
  [`sem s = 3;` dar `P(s)` de 3 ori la intrare (sau `wait(3)`)], [un fir ocupă toate locurile; `wait(n)` nepermis],
  [contor `in` cu `while (in >= 3);`], [busy-waiting (și cursă pe `in` fără mutex)],
  [o barieră de 3], [obligă firele să intre câte 3 deodată: un fir singur nu mai intră niciodată],
  [mutex + contor + semafor de așteptare], [corect dacă e făcut bine, dar complicat; multiplexul e exact asta, într-un singur semafor],
)

== Problema 2: H#sub[2]O

Enunțul și soluția oficială sunt în secțiunea 4.4. Pe scurt, la test scrii:

#probleme(
  [contoarele de atomi care așteaptă sunt partajate (excludere mutuală);],
  [un atom așteaptă până există ceilalți doi atomi ai moleculei (H așteaptă 1 H + 1 O; O așteaptă 2 H);],
  [molecula următoare se formează abia după ce cele 3 fire ale moleculei curente au apelat `bound()`: niciun atom dintr-o moleculă nouă nu are voie să se amestece printre ei.],
)

#idee[*Atenție la enunț.* Textul spune „toate cele 3 fire au ajuns la barieră înainte ca oricare să apeleze `bound`”, dar soluția oficială (din carte) apelează `bound()` *înainte* de `bariera.wait()`. Garanția reală a soluției: cele 3 fire *au fost alese împreună* (sub mutex) înainte ca vreunul să apeleze `bound()`, iar bariera de după `bound()` asigură că molecula următoare nu începe înainte ca cele 3 să termine `bound()`. Dacă vrei să respecți textul literal, pui o a doua barieră (sau un rendezvous de 3) *înainte* de `bound()`. E corect și nu strică nimic. Scrie un comentariu care spune ce garantează fiecare barieră.]

*Puncte cheie pe care corectorul le caută:*
+ contoarele modificate doar sub mutex;
+ firul care completează molecula trezește exact 2 H și 1 O și scade contoarele *pentru ei*;
+ mutex-ul *nu* se eliberează când se formează molecula, ci după barieră, de către un singur fir (oxigenul);
+ bariera de 3 după `bound()`;
+ în ramura `else`, `V(mutex)` înainte de a aștepta în coadă (altfel blocaj: aștepți ținând mutex-ul și nimeni nu mai poate completa molecula).

#barem(
  ([P2: problemele de sincronizare identificate], 15),
  ([contoare + mutex], 15),
  ([cozile `semH`/`semO`, cu trezirea a exact 2 H + 1 O], 30),
  ([mutex-ul ținut până după barieră și eliberat o singură dată pe moleculă], 25),
  ([barieră corect folosită, comentarii], 15),
)

#capcana[Nota finală e *produsul*. P1 e un multiplex de 3 rânduri: scrie-l primul, complet și comentat. Cu P1 = 100% și P2 = 60%, iei 60%. Cu P1 = 0%, iei 0, oricât de bun ar fi P2.]
