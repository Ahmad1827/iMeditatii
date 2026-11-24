//# Grupurile pentru orice valori, cu stiva de lcm-uri (explicată pe larg la sursa de 100 de puncte). Fără factoriale: pentru $N$ mic folosim triunghiul lui Pascal, iar pentru $N$ mare știm doar patru valori ale lui $v_i(k)$, cele de la subtaskurile 6 și 7.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("inghetata.in");
ofstream fout("inghetata.out");

const long long MOD = 1000000007;
const long long CAP = 1000000001;  //> Orice lcm mai mare de $10^9$ îl înlocuim cu acest număr: oricum nu mai divide niciun $A_i$.
int N;
long long A[200005];
int G[200005], L[200005], R[200005];
int comb[2001][2001];  //> Triunghiul lui Pascal, ca în sursa de 68 de puncte.

long long cmmdc(long long a, long long b) {
    while (b) { long long r = a % b; a = b; b = r; }
    return a;
}

long long cmmmc(long long a, long long b) {  //> lcm-ul, plafonat la `CAP`.
    if (a >= CAP || b >= CAP) return CAP;
    long long v = a / cmmdc(a, b) * b;  //> Întâi împărțim, apoi înmulțim: $a / d <= 10^9$, $b <= 10^9$, deci produsul încape în `long long`.
    return v > CAP ? CAP : v;
}

void stanga(int *capat, int start, int pas) {  //> Identică cu cea din sursa de 100 de puncte.
    vector<pair<long long, int>> st;
    for (int i = start; i >= 1 && i <= N; i += pas) {
        st.push_back({A[i], i});
        for (auto &e : st) e.first = cmmmc(e.first, A[i]);
        vector<pair<long long, int>> nou;
        for (auto &e : st)
            if (nou.empty() || nou.back().first != e.first) nou.push_back(e);
        st = nou;
        capat[i] = i;
        for (int k = (int)st.size() - 1; k >= 0; k--) {
            if (A[i] % st[k].first != 0) break;
            capat[i] = st[k].second;
        }
    }
}

//# $v(k)$ pentru grupul de mărime $g$, fără combinări: o aromă înseamnă un singur mod; două arome, $g - 1$ moduri (câte înghețate de prima aromă: $1, dots, g - 1$); $g$ arome, un singur mod (câte una din fiecare); $g - 1$ arome, $g - 1$ moduri (o aromă primește două înghețate). Întoarce $-1$ dacă $k$ nu e unul din aceste cazuri.
long long vSimplu(long long g, long long k) {
    if (k == 1 || k == g) return 1;  //> Când $g = 1$, cele două cazuri coincid.
    if (k == 2 || k == g - 1) return g - 1;
    return -1;
}

int main() {
    int C;
    fin >> C >> N;
    for (int i = 1; i <= N; i++) fin >> A[i];
    stanga(L, 1, +1);
    stanga(R, N, -1);
    for (int i = 1; i <= N; i++) G[i] = R[i] - L[i] + 1;
    if (C == 1) {
        int best = 1;
        for (int i = 2; i <= N; i++) if (G[i] > G[best]) best = i;
        fout << best;
        return 0;
    }
    if (N <= 2000)
        for (int n = 0; n <= N; n++) {
            comb[n][0] = 1;
            for (int k = 1; k <= n; k++) comb[n][k] = (comb[n - 1][k - 1] + comb[n - 1][k]) % MOD;
        }
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        int i, st, dr;
        fin >> i >> st >> dr;
        long long s = 0;
        for (int k = st; k <= dr; k++) {
            long long v = (N <= 2000) ? comb[G[i] - 1][k - 1] : vSimplu(G[i], k);  //> Pascal dacă îl avem, altfel formula simplă.
            if (v < 0) v = 0;  //> Un caz pe care nu-l știm: răspunsul va fi greșit.
            s = (s + v) % MOD;
        }
        fout << s << '\n';
    }
    return 0;
}
