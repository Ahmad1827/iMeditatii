//# $K = 2$: perechile pentru $N$ mic, iar pentru $N$ mare, cu puțini stângaci, perechile stângaci–dreptaci.
#include <cstdio>
#include <vector>
#include <algorithm>
#include <queue>
using namespace std;

const long long MOD = 1000000009;
int N, K;
vector<long long> st, dr;
vector<int> f;

int main() {
    FILE *in = fopen("fotbal.in", "r"), *out = fopen("fotbal.out", "w");
    fscanf(in, "%d %d", &N, &K);
    st.resize(N); dr.resize(N); f.resize(N);
    for (int i = 0; i < N; i++) fscanf(in, "%lld %lld %d", &st[i], &dr[i], &f[i]);
    if (K == 2 && N <= 1000) {  //> Toate perechile: culori diferite și intervale care se ating.
        long long r = 0;
        for (int i = 0; i < N; i++)
            for (int j = i + 1; j < N; j++)
                if (f[i] != f[j] && max(st[i], st[j]) <= min(dr[i], dr[j])) r++;  //> Două intervale se suprapun $<=>$ cel mai mare început $<=$ cel mai mic sfârșit.
        fprintf(out, "%lld", r % MOD);
        return 0;
    }
    if (K == 2) {  //> Subtaskul 2: fiecare echipă are exact un stângaci. Pentru fiecare stângaci, numărăm dreptacii compatibili: $O(N dot "stângaci")$.
        long long r = 0;
        for (int i = 0; i < N; i++) {
            if (f[i] != 0) continue;
            for (int j = 0; j < N; j++)
                if (f[j] == 1 && max(st[i], st[j]) <= min(dr[i], dr[j])) r++;
        }
        fprintf(out, "%lld", r % MOD);
        return 0;
    }
    return 0;
}
