//# Cerința 1 completă, plus cerința 2 cu programare dinamică directă ($M, N <= 200$).
#include <cstdio>
#include <vector>
#include <deque>
using namespace std;

const long long MOD = 1000000007;
int C, M, N, P, Q, R;

int main() {
    FILE *in = fopen("turcane.in", "r"), *out = fopen("turcane.out", "w");
    fscanf(in, "%d %d %d %d %d %d", &C, &M, &N, &P, &Q, &R);
//# Cerința 1 în $O(M N)$. Calculăm `d[i][j]` „trăgând” din celulele din care se ajunge aici: minimul pe ultimele $P$ celule din stânga, pe ultimele $Q$ de deasupra, pe ultimele $R$ de pe diagonală și pe cele două celule de cal. Minimul pe o fereastră care alunecă îl ține o coadă monotonă (deque): fiecare celulă intră și iese o singură dată.
    if (C == 1) {
        const int INF = 1 << 29;
        vector<vector<int>> d(M + 1, vector<int>(N + 1, INF));
        vector<deque<pair<int, int>>> col(N + 1), dia(M + N + 2);  //> Cozi pe coloane și pe diagonale (diagonala $j - i + M$), cu perechi (indice, valoare).
        for (int i = 1; i <= M; i++) {
            deque<pair<int, int>> lin;  //> Coada liniei curente.
            for (int j = 1; j <= N; j++) {
                auto curata = [](deque<pair<int, int>> &q, int primul) { while (!q.empty() && q.front().first < primul) q.pop_front(); };  //> Scoate din față celulele ieșite din fereastră.
                curata(lin, j - P); curata(col[j], i - Q); curata(dia[j - i + M], i - R);
                int best = INF;
                if (i == 1 && j == 1) best = -1;  //> Startul: $d = 0$.
                if (!lin.empty()) best = min(best, lin.front().second);  //> Cel mai mic din stânga, în fereastra de $P$.
                if (!col[j].empty()) best = min(best, col[j].front().second);
                if (!dia[j - i + M].empty()) best = min(best, dia[j - i + M].front().second);
                if (i >= 2 && j >= 3) best = min(best, d[i - 1][j - 2]);  //> Din săritura calului.
                if (i >= 3 && j >= 2) best = min(best, d[i - 2][j - 1]);
                d[i][j] = (best >= INF) ? INF : best + 1;
                auto pune = [](deque<pair<int, int>> &q, int idx, int v) { while (!q.empty() && q.back().second >= v) q.pop_back(); q.push_back({idx, v}); };  //> Coada rămâne crescătoare: cele mai mari din spate nu mai pot fi minimul.
                if (P > 0) pune(lin, j, d[i][j]);
                if (Q > 0) pune(col[j], i, d[i][j]);
                if (R > 0) pune(dia[j - i + M], i, d[i][j]);
            }
        }
        fprintf(out, "%d", d[M][N]);
        return 0;
    }
//# Cerința 2, programare dinamică: `w[i][j]` = numărul de moduri de a ajunge în $(i, j)$. Fiecare celulă își împinge valoarea în toate celulele în care poate sări: $O(M N (P + Q + R))$.
    if (M <= 200 && N <= 200) {
        vector<vector<long long>> w(M + 3, vector<long long>(N + 3, 0));
        w[1][1] = 1;
        for (int i = 1; i <= M; i++)
            for (int j = 1; j <= N; j++) {
                long long v = w[i][j];
                if (!v) continue;
                for (int k = 1; k <= P && j + k <= N; k++) w[i][j + k] = (w[i][j + k] + v) % MOD;
                for (int k = 1; k <= Q && i + k <= M; k++) w[i + k][j] = (w[i + k][j] + v) % MOD;
                for (int k = 1; k <= R && i + k <= M && j + k <= N; k++) w[i + k][j + k] = (w[i + k][j + k] + v) % MOD;
                if (i + 1 <= M && j + 2 <= N) w[i + 1][j + 2] = (w[i + 1][j + 2] + v) % MOD;
                if (i + 2 <= M && j + 1 <= N) w[i + 2][j + 1] = (w[i + 2][j + 1] + v) % MOD;
            }
        fprintf(out, "%lld", w[M][N]);
        return 0;
    }
    return 0;
}
