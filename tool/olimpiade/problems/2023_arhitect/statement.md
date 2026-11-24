~[arhitect.jpg|align=right|width=20em]

Construcția unei noi clădiri a fost finalizată! Frank, celebrul arhitect a  făcut o poză cu fațada. Nu este chiar mulțumit de poză deoarece a observat o înclinație a pozei relativ la orizontală. Asta se poate repara printr-o rotație, iar Frank se întreabă dacă procesul de îndreptare nu ar putea fi automatizat.

Cu acest scop, imaginea este transformată într-o mulțime de segmente din plan, detectate automat cu algoritmi speciali, ca în imaginea din dreapta. Segmentele care se obțin sunt identificate prin cele două extremități, puncte având coordonate numere naturale, în sistemul *xOy*: ($x_1$, $y_1$), ($x_2$, $y_2$). Un segment este numit *aliniat* cu axele dacă este orizontal (paralel cu axa *Ox*, deci $y_1=y_2$) sau vertical (paralel cu axa *Oy*, deci $x_1=x_2$).
Prin rotația imaginii în ansamblu, o parte dintre segmente devin *aliniate* cu cele două axe.

# Cerință

Scrieți un program care pentru o mulțime de segmente determină numărul maxim de segmente care se pot *alinia*, prin rotirea cu un același unghi a tuturor segmentelor. Unghiul de rotație poate fi orice număr real.

# Date de intrare

Fişierul de intrare `arhitect.in` conţine pe prima linie numărul de segmente $N$ și pe următoarele $N$ linii câte patru numere întregi separate prin câte un spațiu $x_1$, $y_1$, $x_2$, $y_2$, în această ordine, cu semnificația din enunț, coordonatele ce definesc extremitățile segmentelor.

# Date de ieșire

Fișierul de ieșire `arhitect.out` conține pe prima linie numărul maxim de segmente determinat.

# Restricții și precizări

* $1 \leq N \leq 100 \ 000$ și $1 \leq x_1, y_1, x_2, y_2 \leq 1 \ 000 \ 000 \ 000$;
* Toate segmentele au lungime nenulă;

| # | Punctaj | Restricții |
|---|---|---|
| 1 | 40 | segmentele sunt paralele cu *Ox*, *Oy* sau cu bisectoarele axelor |
| 2 | 60 | fără restricții suplimentare |

# Exemplul 1

`arhitect.in`
```
3
1 1 1 3
4 1 1 4
5 2 7 4
```

`arhitect.out`
```
2
```

## Explicație

Segmentele inițiale sunt paralele cu axele sau bisectoarele. 
Dacă rotim imaginea cu 45° de grade, al doilea segment devine vertical iar ultimul orizontal. Putem alinia maximum 2 segmente.

~[ex1_v2.jpg]

# Exemplul 2

`arhitect.in`
```
6
1 7 9 9
4 5 8 6
9 3 4 2
2 7 3 2
9 2 8 6
5 2 4 6
```

`arhitect.out`
```
4
```

## Explicație

Pot fi aliniate maximum 4 segmente, și anume:
```
1 7 9 9
4 5 8 6
9 2 8 6
5 2 4 6
```
