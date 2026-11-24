//# Cerința 1 (cu aceeași reprezentare ca soluția completă, ca să încapă în memorie). Matricea are până la $2","25 dot 10^6$ elemente, iar 6 MB nu ajung pentru ele ca `int`. Ținem pentru fiecare element doar un `char`: indicele $k$ al numărului Fibonacci $"fib"[k]$, pozitiv dacă elementul e chiar Fibonacci, negativ (cu indicele celui mai apropiat) dacă nu.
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
    return 0;
}
