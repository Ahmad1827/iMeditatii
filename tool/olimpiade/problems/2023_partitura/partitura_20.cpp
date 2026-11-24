//# $n <= 4$ și toate notele de $1 / 2$: grupurile sunt perechi. Încercăm toate împerecherile.
#include <cstdio>

int main() {
    FILE *in = fopen("partitura.in", "r"), *out = fopen("partitura.out", "w");
    int n, x;
    long long y[5];
    fscanf(in, "%d", &n);
    for (int i = 0; i < n; i++) fscanf(in, "%d %lld", &x, &y[i]);
    long long best;
    if (n == 2) best = (y[0] + y[1]) * (y[0] + y[1]);  //> O singură pereche.
    else {  //> Patru note: trei moduri de a le împărți în două perechi.
        long long a = (y[0] + y[1]) * (y[0] + y[1]) + (y[2] + y[3]) * (y[2] + y[3]);
        long long b = (y[0] + y[2]) * (y[0] + y[2]) + (y[1] + y[3]) * (y[1] + y[3]);
        long long c = (y[0] + y[3]) * (y[0] + y[3]) + (y[1] + y[2]) * (y[1] + y[2]);
        best = a;
        if (b > best) best = b;
        if (c > best) best = c;
    }
    fprintf(out, "%lld", best);
    return 0;
}
