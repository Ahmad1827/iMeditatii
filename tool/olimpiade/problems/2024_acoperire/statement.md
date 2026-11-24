Floricel vrea să facă cât mai mulți bani. Ca să aibă suficienţi bani să-şi poată cumpăra un apartament, are de rezolvat o problemă care se poate modela astfel: El are $N$ intervale inițiale, date prin capetele lor. Floricel mai trebuie să creeze intervale noi, denumite intervale de acoperire. 

Un interval inițial se consideră acoperit dacă există cel puțin un interval de acoperire cu intersecția dintre intervalul de acoperire și cel inițial de lungime cel puțin jumătate din lungimea intervalului inițial. De exemplu, intervalul $[0, 4]$ este acoperit de mulțimea de intervale $\{[2, 5], [−1, 1]\}$, dar nu este acoperit de mulțimea de intervale $\{[0, 1], [2, 3], [3, 4]\}$.

# Cerință

Prietenul său, Ted, îi spune că are nevoie de mai multe provocări în viață să fie mai fericit, și îi pune $Q$ întrebări de forma: “*Dacă ai voie să creezi cel mult $K$ intervale de acoperire, care ar fi lungimea minimă a celui mai lung interval de acoperire astfel încât toate intervalele inițiale să fie acoperite? Și dacă poți, care este soluția minimă lexicografic? O soluție este minimă lexicografic dacă este minimă întâi după numărul intervalelor de acoperire, iar după aceea comparând intervalele după capetele de stânga și de dreapta, ordonând intervalele după capetele din stânga.*”


# Date de intrare

Prima linie a fișierului de intrare `acoperire.in` conține numărul $N$. Următoarele $N$ linii conțin câte două numere naturale $S_i$ și $D_i$, unde numerele de pe linia $i + 1$ reprezintă capetele stânga și dreapta ale celui de-al $i$-lea interval. Urmează o linie cu numărul $Q$, iar pe următoarele $Q$ linii se află câte un număr $K$, care reprezintă câte o întrebare a lui Ted, unde vrem să aflăm lungimea minimă a celui mai lung interval de acoperire, dacă putem crea cel mult $K$ intervale de acoperire.


# Date de ieșire

Fișierul de ieșire `acoperire.out` trebuie să conțină $Q$ răspunsuri în ordine. Pentru o întrebare cu $K$ dat, pe prima linie trebuie afișată lungimea celui mai lung interval de acoperire în condițiile cerute, pe următoarea linie trebuie să fie numărul de intervale de acoperire folosite (cel mult $K$), iar pe următoarele linii capetele stânga și dreapta ale intervalelor, ordonate după capătul stânga.

Dacă o valoare este număr întreg, trebuie afișată ca număr întreg, altfel trebuie afișată ca număr real cu fix o zecimală.

# Restricții și precizări

* $1 \leq N \leq 10^5$;
* $0 \leq S_i \lt D_i \leq 10^8$;
* $1 \leq Q \leq 20$;
* $1 \leq K \leq N$ și suma tuturor $K$ este cel mult $10^5$;
* Se acordă puncte pentru un test doar dacă toate lungimile minime ale celui mai lung interval de acoperire sunt aflate corect. Dacă o soluție nu este corectă sau minimă lexicografic se va acorda totuși $75\%$ din punctajul unei întrebări. Toate întrebările unui test au aceeași valoare ca punctaj.
* Dacă vreți să afișați doar lungimea, puteți afișa $0$ ca numărul intervalelor din soluție.

|# | Punctaj | Restricții|
| - | - | ------------|
|1|10|$N = 1$|
|2|10|$N = 2$ și intervalele inițiale sunt disjuncte.|
|3|20|$Q = K = 1$|
|4|20|Intervalele inițiale sunt disjuncte, oricare două.|
|5|40|Fără restricții suplimentare.|


# Exemplu

`acoperire.in`
```
5
0 2
1 4
1 2
3 5
3 6
3
1
2
3
```

`acoperire.out`
```
3.5
1
1 4.5
1.5
2
1 2.5
4 5.5
1.5
2
1 2.5
3 4.5
```

## Explicație

Fișierul de intrare conține $5$ intervale inițiale, ilustrate cu roșu mai jos.

~[acoperire_ex.png]

Pentru $K=1$ avem un singur interval de acoperire, de lungime $3.5$, adică $[1, 4.5]$, și soluţia este minimă lexicografic.

Pentru $K=2$, răspunsul din exemplul de mai sus reprezintă o soluție cu cel mai lung interval de acoperire de lungime $1.5$. Soluția primește doar $75\%$ din punctajul celei de-a doua întrebări, pentru că nu este minimă lexicografic: înlocuirea intervalului $[4, 5.5]$ cu $[3, 4.5]$ reprezintă o soluție mai mică lexicografic.

Pentru $K=3$ soluția este minimă lexicografic, deoarece sunt necesare doar două intervale de acoperire.

Soluția obține $(100+75+100)/3 = 91.66\%$ din punctajul testului.


# Epilog

“În final, Floricel și-a dat seama că lucrurile materiale sunt necesare dar nu suficiente pentru împlinire în viață. Acum că nu se mai ia după ce vede la alții, nu mai urmărește fake lifestyle, cringe și propagandă pe social media, iar scopurile spre care tinde sunt alese de el însuşi, pentru împlinirea sa și a celor din jur. Acum e cu adevărat fericit.”
