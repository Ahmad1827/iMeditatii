//# Cerința 2 prin încercări. Matricea are până la $2","25 dot 10^6$ elemente, iar 6 MB nu ajung pentru ele ca `int`. Ținem pentru fiecare element doar un `char`: indicele $k$ al numărului Fibonacci $"fib"[k]$, pozitiv dacă elementul e chiar Fibonacci, negativ (cu indicele celui mai apropiat) dacă nu.
#include <cstdio>
#include <vector>
using namespace std;

long long fib[50];  //> $"fib"[1] = "fib"[2] = 1$, …, $"fib"[47] > 2^31$.

signed char cod(long long x) {  //> Indicele lui $x$ (pozitiv) sau al celui mai apropiat Fibonacci (negativ).
    int st = 2, dr = 47;  //> Căutare binară: primul $k$ cu $"fib"[k] >= x$ (de la 2, ca 1 să fie un singur indice).
    while (st < dr) {
        int m = (st + dr) / 2;
        if (fib[m] >= x) dr = m; else st = m + 1;
    }
    if (fib[st] == x) return st;
    int k = (x - fib[st - 1] <= fib[st] - x) ? st - 1 : st;  //> Mai aproape de cel de jos sau de cel de sus; la egalitate, cel mic.
    return -k;
}

int main() {
    FILE *in = fopen("fibosnek.in", "r"), *out = fopen("fibosnek.out", "w");
    fib[1] = fib[2] = 1;
    for (int k = 3; k < 50; k++) fib[k] = fib[k - 1] + fib[k - 2];
    int c, n, m;
    fscanf(in, "%d %d %d", &c, &n, &m);
    vector<signed char> a((size_t)n * m);  //> Liniarizat în ordinea snek: elementul $(i, j)$ pe poziția $j dot n + i$.
    long long fibo = 0;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++) {
            long long x;
            fscanf(in, "%lld", &x);
            a[(size_t)j * n + i] = cod(x);
            if (a[(size_t)j * n + i] > 0) fibo++;
        }
    if (c == 1) { fprintf(out, "%lld", fibo); return 0; }
//# O primă idee, fără observația despre vecini: încercăm, pe rând, să transformăm fiecare secvență N întreagă și căutăm cea mai lungă secvență F din șirul rezultat, parcurgându-l tot. $O(L)$ pentru fiecare secvență N: $O(L^2)$ în cel mai rău caz.
    size_t L = (size_t)n * m;
    long long bestL = -1, bestS = 0, bestStart = 0;
    bool areN = false;
    for (size_t p = 0; p <= L; p++) {
        bool startN = p < L && a[p] < 0 && (p == 0 || a[p - 1] > 0);  //> Aici începe o secvență N.
        if (!startN && !(p == L && !areN)) continue;
        size_t q = p;
        while (q < L && a[q] < 0) q++;  //> Secvența N e $[p, q)$; o considerăm transformată.
        if (p < L) areN = true;
        long long l = 0, s = 0, start = 0;
        for (size_t t = 0; t <= L; t++) {  //> Cea mai lungă secvență F, cu $[p, q)$ socotită F.
            bool f = t < L && (a[t] > 0 || (t >= p && t < q));
            if (f) { if (l == 0) start = t; l++; s += fib[a[t] > 0 ? a[t] : -a[t]]; }
            else {
                if (l > bestL || (l == bestL && start < bestStart)) { bestL = l; bestS = s; bestStart = start; }
                l = 0; s = 0;
            }
        }
        if (p == L) break;
    }
    fprintf(out, "%lld", bestS);
    return 0;
}
