//# Cerința 1 cu programare dinamică directă (merge până la $M, N <= 200$, și pentru 2–3 linii).
#include <cstdio>
#include <vector>
#include <deque>
using namespace std;

const long long MOD = 1000000007;
int C, M, N, P, Q, R;

int main() {
    FILE *in = fopen("turcane.in", "r"), *out = fopen("turcane.out", "w");
    fscanf(in, "%d %d %d %d %d %d", &C, &M, &N, &P, &Q, &R);
//# Cerința 1, programare dinamică: `d[i][j]` = numărul minim de sărituri până în $(i, j)$. Parcurgem celulele în ordine; dintr-o celulă $(i, j)$ încercăm toate săriturile și îmbunătățim celulele în care ajunge. Fiecare celulă face $O(P + Q + R)$ pași.
    if (C == 1) {
        const int INF = 1 << 29;
        vector<vector<int>> d(M + 3, vector<int>(N + 3, INF));
        d[1][1] = 0;
        for (int i = 1; i <= M; i++)
            for (int j = 1; j <= N; j++) {
                if (d[i][j] == INF) continue;
                int v = d[i][j] + 1;
                for (int k = 1; k <= P && j + k <= N; k++) if (v < d[i][j + k]) d[i][j + k] = v;  //> La dreapta.
                for (int k = 1; k <= Q && i + k <= M; k++) if (v < d[i + k][j]) d[i + k][j] = v;  //> În jos.
                for (int k = 1; k <= R && i + k <= M && j + k <= N; k++) if (v < d[i + k][j + k]) d[i + k][j + k] = v;  //> Pe diagonală.
                if (i + 1 <= M && j + 2 <= N && v < d[i + 1][j + 2]) d[i + 1][j + 2] = v;  //> Calul: dreapta 2, jos 1.
                if (i + 2 <= M && j + 1 <= N && v < d[i + 2][j + 1]) d[i + 2][j + 1] = v;  //> Calul: jos 2, dreapta 1.
            }
        fprintf(out, "%d", d[M][N]);
        return 0;
    }
    return 0;
}
