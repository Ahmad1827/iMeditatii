//# Fără vectori: lucrăm cu tot intervalul $[S, D]$ deodată. După câteva operații, un interval de numere consecutive devine tot un interval de numere consecutive (de două ori mai „gros”), de jumătate din lungime.
#include <fstream>
using namespace std;

ifstream fin("collatz.in");
ofstream fout("collatz.out");

long long ops(long long x) {  //> Simularea pentru un singur număr, ca în sursa de 63 de puncte: $O(log x)$ pași.
    long long pasi = 0;
    while (x != 1) {
        if (x % 2 == 0) x = x / 2;
        else x = 2 * x + 2;
        pasi++;
    }
    return pasi;
}

//# `total(st, dr, m)` = numărul de operații pentru un vector care conține fiecare număr din $[s t, d r]$ de câte $m$ ori.
long long total(long long st, long long dr, long long m) {
    long long rez = 0;
    while (st <= dr) {  //> Cât timp intervalul nu e gol.
        if (st == 1) st = 2;  //> Elementele egale cu $1$ nu mai au nevoie de nimic.
        if (st > dr) break;
        if (st % 2 == 0) {  //> Vrem ca intervalul să înceapă cu un impar…
            rez += m * ops(st);  //> …deci rezolvăm separat primul număr (cele $m$ copii ale lui)…
            st++;  //> …și îl scoatem din interval.
        }
        if (st > dr) break;
        if (dr % 2 == 1) {  //> Și vrem să se termine cu un par.
            rez += m * ops(dr);
            dr--;
        }
        if (st > dr) break;
//# Acum $s t$ e impar, $d r$ e par, deci intervalul se împarte în perechi $(s t, s t + 1), (s t + 2, s t + 3), dots$ Fiecare impar $x$ devine $x + 1$, perechea lui, în 2 operații. Apoi toate numerele sunt pare și se înjumătățesc o dată.
        long long lung = dr - st + 1;  //> Câte numere distincte sunt (un număr par).
        rez += m * (lung / 2) * 2;  //> Impare: $"lung" / 2$ numere, câte 2 operații, fiecare de $m$ ori.
        rez += m * lung;  //> Apoi fiecare din cele $"lung"$ numere (acum pare) se înjumătățește o dată.
        st = (st + 1) / 2;  //> Primul număr devine $(s t + 1) / 2$…
        dr = dr / 2;  //> …ultimul devine $d r / 2$, iar fiecare număr apare acum de $2m$ ori.
        m = 2 * m;
    }
    return rez;
}

int main() {
    int T;
    fin >> T;
    for (int t = 0; t < T; t++) {
        long long S, D;
        fin >> S >> D;
        fout << total(S, D, 1) << '\n';  //> La început, fiecare număr apare o dată.
    }
    return 0;
}
