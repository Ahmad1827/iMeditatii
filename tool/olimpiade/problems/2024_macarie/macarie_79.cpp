//# Numărăm divizorii tuturor elementelor deodată, prin multipli (ca la ciur), apoi scriem $D$ până la poziția 2 000 000.
#include <cstdio>
#include <vector>
using namespace std;

const int V = 1000000;
int N, Q;
vector<int> A;
int f[V + 1];  //> `f[v]` = de câte ori apare valoarea $v$ în $A$.

//# Intrarea are până la un milion de numere, deci o citim cu `fread` și extragem numerele de mână.
static char buf[1 << 16];
int lung, poz;
FILE *in;
long long citeste() {
    long long x = 0;
    int c;
    do { if (poz == lung) { lung = fread(buf, 1, sizeof(buf), in); poz = 0; } c = buf[poz++]; } while (c < '0' || c > '9');
    while (c >= '0' && c <= '9') {
        x = x * 10 + (c - '0');
        if (poz == lung) { lung = fread(buf, 1, sizeof(buf), in); poz = 0; if (lung <= 0) break; }
        c = buf[poz++];
    }
    return x;
}

int main() {
    in = fopen("macarie.in", "r");
    FILE *out = fopen("macarie.out", "w");
    N = citeste(); Q = citeste();
    A.resize(N);
    int mx = 0;
    for (auto &a : A) { a = citeste(); f[a]++; if (a > mx) mx = a; }
//# `cnt[d]` = câte elemente din $A$ sunt multipli ai lui $d$ = suma frecvențelor $f[d] + f[2d] + f[3d] + dots$. Pentru toți $d$, asta înseamnă $V / 1 + V / 2 + dots + V / V approx V ln V approx 1","4 dot 10^7$ pași, ca la ciurul lui Eratostene.
    vector<long long> cnt(mx + 1, 0);
    for (int d = 1; d <= mx; d++)
        for (int m = d; m <= mx; m += d) cnt[d] += f[m];
    vector<int> D;
    for (int x = 1; x <= mx && D.size() < 2000000; x++)
        for (long long k = 0; k < cnt[x] && D.size() < 2000000; k++) D.push_back(x);  //> $x$ apare în $D$ de `cnt[x]` ori.
    for (int q = 0; q < Q; q++) {
        long long p = citeste();
        fprintf(out, "%d ", p <= 2000000 ? D[p - 1] : 0);  //> Mai departe nu am scris $D$: această sursă nu știe.
    }
    return 0;
}
