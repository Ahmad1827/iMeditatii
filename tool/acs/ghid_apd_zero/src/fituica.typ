#import "tpl.typ": *

#set heading(numbering: none)
#show raw.line: it => it.body
#set text(size: 9pt)
#set par(spacing: 0.5em)

= Fițuica: cele patru tipare pe o pagină

#v(-4pt)
`P(s)`: dacă `s > 0`, scade și treci; altfel dormi până face cineva `V`. #h(1fr) `V(s)`: crește `s`; trezește un fir care dormea. \
Valoarea de start = câte `P` trec înainte de primul `V`: *1* = mutex, *K* = cel mult K, *0* = „aștept un eveniment”.

#grid(columns: (1fr, 1fr), gutter: 9pt,
  [
    *1. Bariera* (N fire; nimeni nu trece până nu ajung toate)
    ```c
    int count = 0;
    sem mutex = 1, bariera = 0;     // închisă

    process T[i = 1 to N] {
      inainte();
      P(mutex);
      count = count + 1;
      if (count == N) V(bariera); // ultimul
      V(mutex);     // ÎNAINTE de P(bariera)
      P(bariera);   // turnichet: trec
      V(bariera);   // unul câte unul
      dupa();
    }
    ```
    În buclă: două faze (`turnichet1`, apoi `turnichet2`); ultimul face `V` de N ori; faza 2 numără înapoi până la 0.

    *2. Lightswitch* (oricâți dintr-un tip, exclud alt tip)
    ```c
    int c = 0;
    sem mutexC = 1, camera = 1; // 1 = goală

    process Cititor {
      P(mutexC);
      c = c + 1;
      if (c == 1) P(camera); // primul ocupă
      V(mutexC);
      citeste();
      P(mutexC);
      c = c - 1;
      if (c == 0) V(camera); // ultimul pleacă
      V(mutexC);
    }
    process Scriitor {
      P(camera); scrie(); V(camera);
    }
    ```
  ],
  [
    *3. Turnichetul* (fără înfometare: cine așteaptă îi oprește pe noii veniți)
    ```c
    sem turnichet = 1;

    process Cititor {
      P(turnichet); V(turnichet); // trec
      // apoi lightswitch-ul de la 2
    }
    process Scriitor {
      P(turnichet); // opresc cititorii noi
      P(camera);    // aștept să plece cei vechi
      V(turnichet);
      scrie();
      V(camera);
    }
    ```
    Pe un semafor pornit de la *0*, `P(s); V(s)` = „aștept un eveniment care rămâne valabil pentru toți” (de exemplu, nodul p există).

    *4. Producător–consumator* (buffer cu k locuri)
    ```c
    typeT buf[k];
    int prim = 0, ultim = 0;
    sem gol = k, plin = 0;      // locuri / elemente
    sem mutexP = 1, mutexC = 1; // unul pe capăt

    process Producator {
      v = produce();      // în afara SC
      P(gol); P(mutexP);  // întâi gol!
      buf[ultim] = v; ultim = (ultim + 1) % k;
      V(mutexP); V(plin);
    }
    process Consumator {
      P(plin); P(mutexC);
      w = buf[prim]; prim = (prim + 1) % k;
      V(mutexC); V(gol);
      consuma(w);         // în afara SC
    }
    ```
  ],
)

#v(2pt)
#block(width: 100%, inset: (x: 7pt, y: 5pt), radius: 3pt, fill: rosu.lighten(93%), stroke: (left: 3pt + rosu))[
  #set text(size: 8.6pt)
  *Ce costă la test:* mutex global / serializare = *0*; fiecare busy-waiting (`while (!gata);`) = *−25%*; barieră necerută = *−25%*; `wait(n)` / `signal(n)` nepermis (scrie `for` cu `P` / `V`). *Scrie întâi lista S1, S2, …*, declară și inițializează tot sus, comentează fiecare `P` / `V`. Nu dormi (`P` pe o coadă) ținând mutex-ul de care are nevoie cel care te trezește. Două mutex-uri: mereu în aceeași ordine.
]
