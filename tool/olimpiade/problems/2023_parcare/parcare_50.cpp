//# Plus subtaskul 2: nimeni nu pleacă până nu sosesc toți, deci primele $N$ mașini primesc locurile $1, 2, dots, N$, iar celelalte $-1$. Pentru subtaskul 1, ca în sursa de 24 de puncte.
#include <cstdio>
#include <vector>
using namespace std;

int main() {
    FILE *in = fopen("parcare.in", "r"), *out = fopen("parcare.out", "w");
    int N, M, T;
    fscanf(in, "%d %d %d", &N, &M, &T);
    vector<int> s(M), p(M);
    bool oSecunda = true;
    for (int i = 0; i < M; i++) { fscanf(in, "%d %d", &s[i], &p[i]); if (p[i] != s[i] + 1) oSecunda = false; }
    vector<int> sosire(N + 1, -1);
    for (int i = 0; i < M; i++) {
        int loc;
        if (oSecunda) loc = 1;  //> Subtaskul 1.
        else loc = (i < N) ? i + 1 : -1;  //> Subtaskul 2: locuri pe rând, până se umple.
        fprintf(out, "%d\n", loc);
        if (loc != -1 && p[i] > T) sosire[loc] = s[i];  //> Rămâne la închidere doar dacă pleacă după $T$.
        else if (loc != -1) sosire[loc] = -1;
    }
    for (int k = 1; k <= N; k++) fprintf(out, "%d%c", sosire[k], k == N ? '\n' : ' ');
    return 0;
}
