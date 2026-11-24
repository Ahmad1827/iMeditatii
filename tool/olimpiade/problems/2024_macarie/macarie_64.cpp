//# Plus subtaskul 3: divizorii fiecărui element, găsiți în $O(sqrt(a))$.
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
    if (mx <= 1000 && N <= 1000) {  //> Subtaskul 1: construim $D$ ca în sursa de 23 de puncte.
        vector<int> D;
        for (int x = 1; x <= mx; x++)
            for (int a : A) if (a % x == 0) D.push_back(x);
        for (int q = 0; q < Q; q++) fprintf(out, "%d ", D[citeste() - 1]);
        return 0;
    }
//# Subtaskul 2: un număr prim $p$ are doar divizorii 1 și $p$. Deci $D$ are întâi $N$ de 1, apoi valorile din $A$, sortate. Sortarea o facem cu vectorul de frecvență `f`.
    {
        vector<char> compus(mx + 1, 0);  //> Ciurul lui Eratostene, ca să verificăm că toate sunt prime.
        for (int i = 2; (long long)i * i <= mx; i++)
            if (!compus[i]) for (int j = i * i; j <= mx; j += i) compus[j] = 1;
        bool toatePrime = true;
        for (int a : A) if (a < 2 || compus[a]) toatePrime = false;
        if (toatePrime) {
            vector<int> D(N, 1);  //> Cei $N$ de 1.
            for (int v = 2; v <= mx; v++)
                for (int k = 0; k < f[v]; k++) D.push_back(v);  //> Apoi valorile, crescător.
            for (int q = 0; q < Q; q++) fprintf(out, "%d ", D[citeste() - 1]);
            return 0;
        }
    }
//# Subtaskul 3 ($N <= 10 thin 000$): divizorii fiecărui element, găsiți până la $sqrt(a)$ (perechi $d$ și $a / d$), numărați în `cnt`. Apoi $D$ se scrie din `cnt`, doar până la poziția 2 000 000 (mai departe nu se întreabă).
    if (N <= 10000) {
        vector<int> cnt(mx + 1, 0);
        for (int a : A)
            for (int d = 1; d * d <= a; d++)
                if (a % d == 0) { cnt[d]++; if (d != a / d) cnt[a / d]++; }  //> Perechea $(d, a / d)$; un pătrat perfect nu se numără de două ori.
        vector<int> D;
        for (int x = 1; x <= mx && D.size() < 2000000; x++)
            for (int k = 0; k < cnt[x] && D.size() < 2000000; k++) D.push_back(x);
        for (int q = 0; q < Q; q++) fprintf(out, "%d ", D[citeste() - 1]);
        return 0;
    }
    return 0;
}
