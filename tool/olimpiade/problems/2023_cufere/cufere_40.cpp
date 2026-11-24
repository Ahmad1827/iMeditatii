//# Doar cerința 1. Cu doar 2 MB de memorie, nu păstrăm cuferele: citim compartimentele unul câte unul și adunăm într-un vector de frecvență câte obiecte are fiecare etichetă.
#include <cstdio>

long long tot[100];  //> `tot[e]` = câte obiecte au eticheta $e$ ($10 <= e <= 99$).

int main() {
    FILE *in = fopen("cufere.in", "r"), *out = fopen("cufere.out", "w");
    int c, n;
    fscanf(in, "%d %d", &c, &n);
    for (int k = 0; k < 27 * n; k++) {  //> Toate compartimentele, în ordine.
        int x;
        fscanf(in, "%d", &x);
        if (x == 0) continue;  //> Compartiment gol.
        tot[x % 100] += x / 100;  //> Ultimele două cifre: eticheta obiectelor; restul: câte sunt.
    }
    if (c == 1) {
        for (int e = 10; e <= 99; e++)
            if (tot[e] > 0) fprintf(out, "%d %lld\n", e, tot[e]);
        return 0;
    }
    return 0;
}
