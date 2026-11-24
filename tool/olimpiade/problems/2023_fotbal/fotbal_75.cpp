//# Baleiere după capătul stâng (explicată în ghid), cu combinările din triunghiul lui Pascal ($N <= 1000$). Pentru $K = 2$ cu $N$ mare, perechile prin stângaci din sursa de 42 de puncte.
#include <cstdio>
#include <vector>
#include <algorithm>
#include <queue>
using namespace std;

const long long MOD = 1000000009;
int N, K;
vector<long long> st, dr;
vector<int> f;
vector<vector<long long>> P;  //> Triunghiul lui Pascal, pentru $N <= 1000$.
long long C(long long n, long long k) { return (k < 0 || k > n) ? 0 : P[n][k]; }

int main() {
    FILE *in = fopen("fotbal.in", "r"), *out = fopen("fotbal.out", "w");
    fscanf(in, "%d %d", &N, &K);
    st.resize(N); dr.resize(N); f.resize(N);
    for (int i = 0; i < N; i++) fscanf(in, "%lld %lld %d", &st[i], &dr[i], &f[i]);
    if (K == 2 && N > 1000) {  //> Subtaskul 2: fiecare echipă are exact un stângaci. Pentru fiecare stângaci, numărăm dreptacii compatibili: $O(N dot "stângaci")$.
        long long r = 0;
        for (int i = 0; i < N; i++) {
            if (f[i] != 0) continue;
            for (int j = 0; j < N; j++)
                if (f[j] == 1 && max(st[i], st[j]) <= min(dr[i], dr[j])) r++;
        }
        fprintf(out, "%lld", r % MOD);
        return 0;
    }
    if (N > 1000) return 0;  //> Triunghiul ar fi prea mare.
    P.assign(N + 1, vector<long long>(N + 1, 0));
    for (int n = 0; n <= N; n++) {
        P[n][0] = 1;
        for (int k = 1; k <= n; k++) P[n][k] = (P[n - 1][k - 1] + P[n - 1][k]) % MOD;
    }
//# Baleiere după capătul stâng. Fiecare echipă o numărăm o singură dată: la membrul ei care vine ultimul în ordinea sortată. Când ajungem la intervalul $i$, „active” sunt intervalele dinaintea lui care încă se întind până la $s t_i$ (au $d r >= s t_i$). Ele, împreună cu $i$, au un punct comun: $s t_i$.
    vector<int> ord(N);
    for (int i = 0; i < N; i++) ord[i] = i;
    sort(ord.begin(), ord.end(), [&](int a, int b) { return st[a] < st[b]; });
    priority_queue<pair<long long, int>, vector<pair<long long, int>>, greater<pair<long long, int>>> activ;  //> (capăt drept, culoare), cel mai mic capăt drept în vârf.
    long long cnt[2] = {0, 0};  //> Câte intervale active de fiecare culoare.
    long long r = 0;
    for (int i : ord) {
        while (!activ.empty() && activ.top().first < st[i]) {  //> Intervalele care s-au terminat înainte de $s t_i$ nu mai pot fi în echipă cu $i$ (nici cu cele de după).
            cnt[activ.top().second]--;
            activ.pop();
        }
        long long toate = C(cnt[0] + cnt[1], K - 1), aceeasi = C(cnt[f[i]], K - 1);  //> Restul de $K - 1$ dintre cele active, minus cazurile în care toți au culoarea lui $i$.
        r = (r + toate - aceeasi + MOD) % MOD;
        cnt[f[i]]++;
        activ.push({dr[i], f[i]});
    }
    fprintf(out, "%lld", r);
    return 0;
}
