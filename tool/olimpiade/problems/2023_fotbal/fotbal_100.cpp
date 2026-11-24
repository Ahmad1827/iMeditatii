//# Soluția completă: baleierea după capătul stâng, cu combinări din factoriale și inverse modulare.
#include <cstdio>
#include <vector>
#include <algorithm>
#include <queue>
using namespace std;

const long long MOD = 1000000009;
int N, K;
vector<long long> st, dr;
vector<int> f;
vector<long long> fct, inv;  //> Factoriale și inversele lor, modulo $10^9 + 9$ (prim).
long long putere(long long b, long long e) {
    long long r = 1; b %= MOD;
    while (e > 0) { if (e & 1) r = r * b % MOD; b = b * b % MOD; e >>= 1; }
    return r;
}
long long C(long long n, long long k) { return (k < 0 || k > n) ? 0 : fct[n] * inv[k] % MOD * inv[n - k] % MOD; }

int main() {
    FILE *in = fopen("fotbal.in", "r"), *out = fopen("fotbal.out", "w");
    fscanf(in, "%d %d", &N, &K);
    st.resize(N); dr.resize(N); f.resize(N);
    for (int i = 0; i < N; i++) fscanf(in, "%lld %lld %d", &st[i], &dr[i], &f[i]);
    fct.assign(N + 1, 1); inv.assign(N + 1, 1);
    for (int i = 1; i <= N; i++) fct[i] = fct[i - 1] * i % MOD;
    inv[N] = putere(fct[N], MOD - 2);  //> Mica teoremă a lui Fermat.
    for (int i = N; i >= 1; i--) inv[i - 1] = inv[i] * i % MOD;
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
