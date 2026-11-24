//# Grupurile tot cu forța brută, iar $v_i(k)$ din triunghiul lui Pascal. Merge pentru $N <= 2000$.
#include <fstream>
using namespace std;

ifstream fin("inghetata.in");
ofstream fout("inghetata.out");

const int MOD = 1000000007;
int N;
long long A[200005];
int G[200005];  //> `G[i]` = $|G_i|$, mărimea grupului elevului $i$.
int comb[2001][2001];  //> `comb[n][k]` = $C_n^k mod (10^9 + 7)$.

int main() {
    int C;
    fin >> C >> N;
    for (int i = 1; i <= N; i++) fin >> A[i];
    int best = 0;
    for (int i = 1; i <= N; i++) {  //> Exact ca în sursa de 60 de puncte.
        int st = i, dr = i;
        while (st > 1 && A[i] % A[st - 1] == 0) st--;
        while (dr < N && A[i] % A[dr + 1] == 0) dr++;
        G[i] = dr - st + 1;
        if (best == 0 || G[i] > G[best]) best = i;
    }
    if (C == 1) { fout << best; return 0; }
//# Triunghiul lui Pascal: $C_n^0 = C_n^n = 1$ și $C_n^k = C_(n-1)^(k-1) + C_(n-1)^k$. Îl calculăm până la $N$ (cel mult 2000), modulo $10^9 + 7$.
    for (int n = 0; n <= N && n <= 2000; n++) {
        comb[n][0] = 1;
        for (int k = 1; k <= n; k++)
            comb[n][k] = (comb[n - 1][k - 1] + comb[n - 1][k]) % MOD;  //> Suma a două valori sub $10^9 + 7$ încape în `int` (sub $2^31$).
    }
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        int i, st, dr;
        fin >> i >> st >> dr;
        long long s = 0;
        for (int k = st; k <= dr; k++)  //> Cel mult 61 de termeni.
            s = (s + comb[G[i] - 1][k - 1]) % MOD;  //> $v_i(k) = C_(|G_i| - 1)^(k - 1)$.
        fout << s << '\n';
    }
    return 0;
}
