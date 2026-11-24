//# Soluția completă: grupurile cu stiva de lcm-uri (pentru orice valori), iar combinările cu factoriale, ca în sursa de 80 de puncte.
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
long long fact[200005], inv[200005];

long long cmmdc(long long a, long long b) {
    while (b) { long long r = a % b; a = b; b = r; }
    return a;
}

long long cmmmc(long long a, long long b) {  //> lcm-ul, plafonat la `CAP`.
    if (a >= CAP || b >= CAP) return CAP;
    long long v = a / cmmdc(a, b) * b;  //> Întâi împărțim, apoi înmulțim: $a / d <= 10^9$, $b <= 10^9$, deci produsul încape în `long long`.
    return v > CAP ? CAP : v;
}

//# Capetele din stânga. Stiva ține perechi (valoare, poziție): valorile distincte ale lui $"lcm"(A_j, dots, A_i)$ când $j$ merge de la $i$ spre stânga, fiecare cu cea mai din stânga poziție $j$ la care apare. Valorile cresc spre baza stivei și fiecare o divide pe următoarea, deci sunt cel mult 31 (fiecare e cel puțin dublul celei de deasupra).
void stanga(int *capat, int start, int pas) {
    vector<pair<long long, int>> st;  //> `st[0]` = baza (cel mai mare lcm), `st.back()` = vârful.
    for (int i = start; i >= 1 && i <= N; i += pas) {
        st.push_back({A[i], i});  //> Secvența formată doar din elevul $i$.
        for (auto &e : st) e.first = cmmmc(e.first, A[i]);  //> Toate secvențele care se termină acum la $i$ îl conțin și pe $A_i$.
        vector<pair<long long, int>> nou;
        for (auto &e : st)  //> De la bază spre vârf: pozițiile se apropie de $i$.
            if (nou.empty() || nou.back().first != e.first) nou.push_back(e);  //> Valoare egală cu cea de dedesubt: o păstrăm pe cea de dedesubt, care are poziția mai departe de $i$.
        st = nou;
        capat[i] = i;
        for (int k = (int)st.size() - 1; k >= 0; k--) {  //> De la vârf în jos, cât timp lcm-ul divide $A_i$.
            if (A[i] % st[k].first != 0) break;  //> Un lcm care nu divide $A_i$: niciunul de dedesubt nu-l mai divide (sunt multipli ai lui).
            capat[i] = st[k].second;  //> Grupul poate merge până la această poziție.
        }
    }
}

long long putere(long long b, long long e) {
    long long r = 1;
    b %= MOD;
    while (e > 0) {
        if (e & 1) r = r * b % MOD;
        b = b * b % MOD;
        e >>= 1;
    }
    return r;
}

long long comb(int n, int k) {
    if (k < 0 || k > n) return 0;
    return fact[n] * inv[k] % MOD * inv[n - k] % MOD;
}

int main() {
    int C;
    fin >> C >> N;
    for (int i = 1; i <= N; i++) fin >> A[i];
    stanga(L, 1, +1);  //> Parcurgere de la stânga la dreapta: capetele din stânga.
    stanga(R, N, -1);  //> Aceeași funcție, de la dreapta la stânga: capetele din dreapta.
    for (int i = 1; i <= N; i++) G[i] = R[i] - L[i] + 1;
    if (C == 1) {
        int best = 1;
        for (int i = 2; i <= N; i++) if (G[i] > G[best]) best = i;
        fout << best;
        return 0;
    }
    fact[0] = 1;  //> Factoriale și inverse, ca în sursa de 80 de puncte.
    for (int n = 1; n <= N; n++) fact[n] = fact[n - 1] * n % MOD;
    inv[N] = putere(fact[N], MOD - 2);
    for (int n = N; n >= 1; n--) inv[n - 1] = inv[n] * n % MOD;
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        int i, st, dr;
        fin >> i >> st >> dr;
        long long s = 0;
        for (int k = st; k <= dr; k++)
            s = (s + comb(G[i] - 1, k - 1)) % MOD;
        fout << s << '\n';
    }
    return 0;
}
