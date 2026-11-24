//# Fiecare mașină stă o secundă: $p_i = s_i + 1$. Orele sunt distincte, deci nicio mașină nu sosește exact când pleacă alta ($s_j != p_i$). Când sosește o mașină, cea dinainte a plecat deja: parcarea e mereu goală și locul 1 e mereu liber.
#include <cstdio>

int main() {
    FILE *in = fopen("parcare.in", "r"), *out = fopen("parcare.out", "w");
    int N, M, T, s, p, ultima = -1, ultimaP = 0;
    fscanf(in, "%d %d %d", &N, &M, &T);
    for (int i = 0; i < M; i++) {
        fscanf(in, "%d %d", &s, &p);
        fprintf(out, "1\n");
        ultima = s; ultimaP = p;
    }
    for (int k = 1; k <= N; k++)  //> La închidere poate rămâne doar ultima mașină, dacă pleacă după $T$.
        fprintf(out, "%d%c", (k == 1 && ultimaP > T) ? ultima : -1, k == N ? '\n' : ' ');
    return 0;
}
