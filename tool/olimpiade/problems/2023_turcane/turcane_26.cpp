//# $C = 1$ și $M = 1$: o formulă.
#include <cstdio>
#include <vector>
#include <deque>
using namespace std;

const long long MOD = 1000000007;
int C, M, N, P, Q, R;

int main() {
    FILE *in = fopen("turcane.in", "r"), *out = fopen("turcane.out", "w");
    fscanf(in, "%d %d %d %d %d %d", &C, &M, &N, &P, &Q, &R);
    if (C == 1 && M == 1) {  //> O singură linie: doar sărituri la dreapta, de cel mult $P$. Trebuie $ceil((N - 1) / P)$ sărituri.
        fprintf(out, "%d", N == 1 ? 0 : (N - 1 + P - 1) / P);  //> Pentru $N = 1$ suntem deja la destinație (și $P = 0$).
        return 0;
    }
    return 0;
}
