//# Simulăm, pentru fiecare număr din fiecare vector, drumul lui până la $1$.
#include <fstream>
using namespace std;

ifstream fin("collatz.in");
ofstream fout("collatz.out");

//# Câte operații îi trebuie lui $x$ ca să ajungă $1$. Nu avem de ales nimic: un număr par se poate doar înjumătăți, iar unul impar se poate doar transforma în $2x + 2$.
long long ops(long long x) {
    long long pasi = 0;  //> Câte operații am făcut până acum.
    while (x != 1) {  //> Ne oprim la $1$. Dacă am continua, $1 -> 4 -> 2 -> 1$ ar fi un ciclu fără rost.
        if (x % 2 == 0)  //> Număr par…
            x = x / 2;  //> …se înjumătățește.
        else
            x = 2 * x + 2;  //> Număr impar (mai mare decât 1): devine $2x + 2$, care e par.
        pasi++;  //> Încă o operație.
    }
    return pasi;
}

int main() {
    int T;
    fin >> T;  //> Câți vectori sunt.
    for (int t = 0; t < T; t++) {  //> Fiecare vector, separat.
        long long S, D;
        fin >> S >> D;  //> Vectorul conține numerele $S, S + 1, dots, D$.
        long long total = 0;  //> Operațiile pentru tot vectorul: elementele se transformă independent, deci adunăm.
        for (long long x = S; x <= D; x++)  //> Fiecare element al vectorului.
            total += ops(x);
        fout << total << '\n';  //> Un răspuns pe linie.
    }
    return 0;
}
