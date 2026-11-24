//# Formula din descrierea oficială a soluțiilor. $A$ = grupurile unei copii, $B$ = grupurile a două copii lipite. Se presupune că la fiecare lipitură se pierd $2A - B$ grupuri, deci răspunsul ar fi $A dot K - (2A - B)(K - 1)$. Funcția `numara()` e cea din sursa de 88 de puncte.
#include <fstream>
#include <algorithm>
using namespace std;

ifstream fin("unuzero.in");
ofstream fout("unuzero.out");

const int MAXP = 200005;
long long M, N, K;
int Q;
long long P[MAXP];
int grup[MAXP];
int coada[MAXP];

int gaseste(long long p) {
    int i = lower_bound(P, P + Q, p) - P;
    if (i < Q && P[i] == p) return i;
    return -1;
}

int numara() {  //> Fill pe poziții, identic cu sursa de 88 de puncte.
    for (int i = 0; i < Q; i++) grup[i] = -1;
    int A = 0;
    for (int s = 0; s < Q; s++) {
        if (grup[s] != -1) continue;
        int prim = 0, ultim = 0;
        coada[ultim++] = s;
        grup[s] = A;
        while (prim < ultim) {
            int x = coada[prim++];
            long long p = P[x], col = (p - 1) % N + 1;
            long long vec[4];
            int nv = 0;
            if (col > 1) vec[nv++] = p - 1;
            if (col < N) vec[nv++] = p + 1;
            if (p > N) vec[nv++] = p - N;
            if (p + N <= M * N) vec[nv++] = p + N;
            for (int d = 0; d < nv; d++) {
                int y = gaseste(vec[d]);
                if (y != -1 && grup[y] == -1) { grup[y] = A; coada[ultim++] = y; }
            }
        }
        A++;
    }
    return A;
}

int main() {
    fin >> M >> N >> K >> Q;
    for (int i = 0; i < Q; i++) fin >> P[i];
    long long A = numara();  //> O copie.
    for (int i = 0; i < Q; i++) P[Q + i] = P[i] + M * N;  //> A doua copie, sub prima.
    Q = 2 * Q;
    M = 2 * M;
    long long B = numara();  //> Două copii.
    fout << A * K - (2 * A - B) * (K - 1);  //> Formula: corectă de cele mai multe ori, dar nu mereu (vezi ghidul).
    return 0;
}
