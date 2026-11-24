//# Segmentele sunt doar orizontale, verticale sau la $45°$. O rotație aliniază fie toate orizontalele și verticalele (rotația 0), fie toate diagonalele (rotația de $45°$). Răspunsul e maximul dintre cele două grupe.
#include <cstdio>

int main() {
    FILE *in = fopen("arhitect.in", "r"), *out = fopen("arhitect.out", "w");
    int N;
    fscanf(in, "%d", &N);
    int axe = 0, diag = 0;
    for (int i = 0; i < N; i++) {
        long long x1, y1, x2, y2;
        fscanf(in, "%lld %lld %lld %lld", &x1, &y1, &x2, &y2);
        if (x1 == x2 || y1 == y2) axe++;  //> Deja aliniat.
        else diag++;  //> Paralel cu o bisectoare.
    }
    fprintf(out, "%d", axe > diag ? axe : diag);
    return 0;
}
