//# Graful e un singur ciclu $1 -> 2 -> dots -> n -> 1$. Pornind din $S$, verii trec pe la toate nodurile și primul nod repetat e chiar $S$, după $n$ minute. De acolo, fiecare merge înainte pe ciclu până la nodul lui: $(A - S) mod n$ pași, respectiv $(B - S) mod n$.
#include <cstdio>

int main() {
    FILE *in = fopen("veri.in", "r"), *out = fopen("veri.out", "w");
    int c, n, m, S, A, B;
    fscanf(in, "%d %d %d %d %d %d", &c, &n, &m, &S, &A, &B);
    int a = ((A - S) % n + n) % n, b = ((B - S) % n + n) % n;  //> Pașii de la $S$ la $A$ și la $B$, înainte pe ciclu.
    if (c == 1) { fprintf(out, "%d\n", n + (a > b ? a : b)); return 0; }
    fprintf(out, "%d\n", n);  //> Drumul comun: tot ciclul, de la $S$ înapoi la $S$.
    for (int k = 0; k <= n; k++) fprintf(out, "%d%c", (S - 1 + k) % n + 1, k == n ? '\n' : ' ');
    fprintf(out, "%d\n", a);
    for (int k = 0; k <= a; k++) fprintf(out, "%d%c", (S - 1 + k) % n + 1, k == a ? '\n' : ' ');
    fprintf(out, "%d\n", b);
    for (int k = 0; k <= b; k++) fprintf(out, "%d%c", (S - 1 + k) % n + 1, k == b ? '\n' : ' ');
    return 0;
}
