//# Pentru $N <= 1000$: ținem pentru fiecare loc ora la care se eliberează și, la fiecare sosire, căutăm un loc liber parcurgându-le pe toate: $O(N M)$.
#include <cstdio>
#include <vector>
using namespace std;

int main() {
    FILE *in = fopen("parcare.in", "r"), *out = fopen("parcare.out", "w");
    int N, M, T;
    fscanf(in, "%d %d %d", &N, &M, &T);
    vector<int> pleaca(N + 1, 0), sosire(N + 1, -1);  //> `pleaca[k]` = ora plecării mașinii de pe locul $k$ (0 = loc liber de la început).
    for (int i = 0; i < M; i++) {
        int s, p;
        fscanf(in, "%d %d", &s, &p);
        int loc = -1;
        for (int k = 1; k <= N && loc == -1; k++)
            if (pleaca[k] < s) loc = k;  //> Mașina de aici a plecat deja (orele sunt distincte, deci nu poate pleca exact la $s$).
        if (loc != -1) { pleaca[loc] = p; sosire[loc] = s; }
        fprintf(out, "%d\n", loc);
    }
    for (int k = 1; k <= N; k++) fprintf(out, "%d%c", pleaca[k] > T ? sosire[k] : -1, k == N ? '\n' : ' ');  //> Rămâne doar dacă pleacă după închidere.
    return 0;
}
