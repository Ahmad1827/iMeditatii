Dominic este un alchimist renumit pentru experimentele sale cu pietre preţioase. De-a lungul carierei sale a reușit să strângă o colecție de $N$ nestemate pe care le-a numerotat de la $1$ la $N$. Conform studiilor sale, aspectul fiecărei nestemate este caracterizat prin trei întregi $X$, $Y$ și $Z$ reprezentând culoarea, claritatea şi strălucirea acesteia.

Dominic a descoperit o metodă secretă prin care poate face o nestemată din colecția sa să capete aspectul unei alte nestemate din colecţie. Metoda are însă o slăbiciune, reuşind dacă şi numai dacă cel puţin una din valorile primei nestemate este egală cu cel puţin una dintre valorile celeilalte nestemate, dar este irelevant dacă proprietatea pe care o reprezintă cele două valori coincide. De exemplu, nestemata $(1, 3, 4)$ poate fi transformată în nestemata $(3, 2, 2)$ deoarece ambele au una din proprietăţi egală cu $3$.

Curioasă să-i testeze abilităţile de alchimist, Regina a ales două pietre din colecţie numerotate cu $A$ şi $B$ şi i-a ordonat să facă piatra $A$ să capete aspectul pietrei $B$. Dominic trebuie să îndeplinească sarcina aplicând transformări succesive asupra pietrei $A$, căreia îi va schimba proprietățile de fiecare dată. Deoarece regina pare un pic nerăbdătoare, el speră să reuşească folosind un număr cât mai mic de transformări. Dominic vă roagă pe voi să aflaţi dacă porunca reginei poate fi realizată, iar în caz afirmativ, care este numărul minim de transformări necesare în acest sens.

**Atenţie!** În cazul în care procesul este posibil, aspectele intermediare ale pietrei $A$ până când ajunge să arate ca $B$ vor corespunde altor pietre din colecţie.


# Cerință

Se dau numărul de teste $T$ şi pentru fiecare test $N$, $A$ şi $B$ şi proprietăţilor celor $N$ nestemate din colecţia lui Dominic. Se cere să se afle numărul minim de transformări necesare (dacă este posibil).

# Date de intrare

Prima linie a fişierului de intrare `nestemate.in` conţine $T$, numărul de teste. Pentru fiecare test regăsim pe prima linie numărul întreg $N$, pe a doua linie numerele întregi $A$ şi $B$, iar pe următoarele $N$ linii câte trei valori întregi $X$, $Y$ și $Z$ descriind nestematele.


# Date de ieșire

Fișierul de ieșire `nestemate.out` trebuie să conțină $T$ linii, câte una pentru fiecare test dat, conţinând numărul minim de transformări necesare sau `−1` dacă procesul nu poate fi realizat.


# Restricții și precizări

* $1 \leq T \leq 5$;
* $2 \leq N \leq 100 \ 000$;
* $1 \leq A, B \leq N$ și $A \neq B$;
* $1 \leq X, Y, Z, \leq 500 \ 000$;
* $1 \leq$ Suma valorilor $N$ din toate cele $T$ teste $\leq 300 \ 000$;
* Se garantează că este necesară cel puțin o transformare (pietrele $A$ și $B$ nu au același aspect).


|# | Punctaj | Restricții|
| - | - | ------------|
|1|11|Se garantează că, dacă există soluție, se poate ajunge la rezultat prin exact o transformare și $N \leq 10$.|
|2|13|Se garantează că, dacă există soluție, se poate ajunge la rezultat prin maxim două transformări și $N \leq 10$.|
|3|16|Se garantează că, dacă există soluție, se poate ajunge la rezultat prin maxim trei transformări și $N \leq 10$.|
|4|10|$N \leq 10$|
|5|10|$N \leq 1 \ 000$|
|6|13|Se garantează că o valoare apare în configuraţia a maxim $3$ nestemate distincte.|
|7|27|Fără restricții suplimentare.|

# Exemplu

`nestemate.in`
```
2
4
1 2
2 1 1
5 3 6
4 3 5
3 2 7
4
1 3
2 1 1
2 2 2
4 3 5
2 2 7
```

`nestemate.out`
```
2
-1
```

## Explicație

Pentru primul test se foloseşte nestemata $4$ aşa cum este reprezentat în desenul de mai jos pentru a transforma piatra $1$ în piatra $2$.

Pentru al doilea test procesul de transformare nu poate fi realizat, deci se afişează `−1`.

~[nestemate_ex.png|width=45em]

Transformarea $(2, 1, 1) \rightarrow (3, 2, 7)$ este validă deoarece $2 \in \{2, 1, 1\} \cap \{3, 2, 7\}$.
Transformarea $(3, 2, 7) \rightarrow (5, 3, 6)$ este validă deoarece $3 \in \{3, 2, 7\} \cap \{5, 3, 6\}$.

