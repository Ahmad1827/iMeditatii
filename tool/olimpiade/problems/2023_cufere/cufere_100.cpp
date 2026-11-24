//# Cu doar 2 MB de memorie, nu păstrăm cuferele: citim compartimentele unul câte unul și adunăm într-un vector de frecvență câte obiecte are fiecare etichetă.
#include <cstdio>

long long tot[100];  //> `tot[e]` = câte obiecte au eticheta $e$ ($10 <= e <= 99$).

bool prim(int x) {  //> Obiectele cu eticheta primă sunt fragile.
    for (int d = 2; d * d <= x; d++)
        if (x % d == 0) return false;
    return true;
}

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
//# Cerința 2: scriem compartimentele pe măsură ce le formăm. Pentru fiecare etichetă, în ordine crescătoare, grupuri pline (16 obiecte fragile sau 64 dure), iar ultimul grup cu restul. Apoi 0 până la sfârșitul celor $n$ cufere. După fiecare 9 numere, rând nou.
    long long scrise = 0;
    for (int e = 10; e <= 99; e++) {
        int maxim = prim(e) ? 16 : 64;
        long long rest = tot[e];
        while (rest > 0) {
            long long g = rest < maxim ? rest : maxim;  //> Un grup: plin, sau ce a rămas.
            fprintf(out, "%lld%c", g * 100 + e, (++scrise % 9 == 0) ? '\n' : ' ');  //> Eticheta compartimentului: numărul obiectelor alipit cu eticheta lor.
            rest -= g;
        }
    }
    while (scrise < 27LL * n)
        fprintf(out, "0%c", (++scrise % 9 == 0) ? '\n' : ' ');  //> Compartimentele rămase sunt goale.
    return 0;
}
