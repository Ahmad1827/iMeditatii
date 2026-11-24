//# Aceeași idee cu sumele parțiale, dar calculăm $"ops"(x)$ în $O(1)$ din valori deja calculate. Așa, $10^7$ numere se calculează rapid.
#include <fstream>
using namespace std;

ifstream fin("collatz.in");
ofstream fout("collatz.out");

const int LIM = 10000000;  //> Cel mai mare $D$ la subtaskul 3.
long long S[1005], D[1005];
unsigned char op[LIM + 2];  //> `op[x]` = $"ops"(x)$. Valorile sunt mici (sub 100), așa că un octet ajunge și economisim memorie.
long long P[LIM + 1];  //> Sumele parțiale, ca înainte ($8 dot 10^7$ octeți, sub limita de 256 MB).

int main() {
    int T;
    fin >> T;
    long long maxD = 1;
    for (int t = 0; t < T; t++) {
        fin >> S[t] >> D[t];
        if (D[t] > maxD) maxD = D[t];
    }
    if (maxD > LIM) maxD = LIM;
//# Recurențele: pentru $x$ par, $"ops"(x) = 1 + "ops"(x / 2)$. Pentru $x$ impar mai mare decât 1, $x -> 2x + 2 -> x + 1$, deci $"ops"(x) = 2 + "ops"(x + 1)$. Problema e că $x + 1 > x$: nu îl putem calcula pe $x$ înaintea lui $x + 1$. Rezolvarea: calculăm perechile în ordinea $(4, 3), (6, 5), (8, 7), dots$, adică întâi numărul par, apoi impar-ul dinaintea lui.
    op[1] = 0;  //> $1$ e deja gata.
    op[2] = 1;  //> $2 -> 1$.
    for (long long p = 4; p <= maxD + 1; p += 2) {  //> $p$ = numărul par al perechii. Mergem până la $"maxD" + 1$, ca să avem și perechea lui $"maxD"$ dacă e impar.
        op[p] = 1 + op[p / 2];  //> $p / 2 < p$, deci e deja calculat (la o pereche anterioară).
        op[p - 1] = 2 + op[p];  //> Impar-ul $p - 1$: devine $p$ în două operații.
    }
    for (long long x = 1; x <= maxD; x++)
        P[x] = P[x - 1] + op[x];  //> Sumele parțiale, ca în sursa de 79 de puncte.
    for (int t = 0; t < T; t++) {
        if (D[t] > LIM) { fout << 0 << '\n'; continue; }  //> Prea mare pentru vectori: această sursă nu știe răspunsul.
        fout << P[D[t]] - P[S[t] - 1] << '\n';
    }
    return 0;
}
