//# Recalculăm după fiecare transformare, dar dintr-o singură trecere prin matrice: pentru fiecare cameră ne uităm la vecini și bifăm valorile $x$ care au o ușă spre $x + 1$.
#include <fstream>
using namespace std;

ifstream fin("teleportor.in");
ofstream fout("teleportor.out");

int N, K;
int A[1005][1005];
bool bifat[1000005];  //> `bifat[x]` = există o pereche vecină $(x, x + 1)$.
int dl[4] = {-1, 1, 0, 0}, dc[4] = {0, 0, -1, 1};

int raspuns() {
    for (int x = 1; x <= K; x++) bifat[x] = false;  //> Ștergem bifele de la configurația trecută.
    int P = 0;
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= N; j++)
            for (int d = 0; d < 4; d++) {
                int a = i + dl[d], b = j + dc[d];
                if (a < 1 || a > N || b < 1 || b > N) continue;  //> Vecin în afara castelului.
                int x = A[i][j];
                if (A[a][b] == x + 1 && !bifat[x]) {  //> O ușă de la $x$ la $x + 1$, nebifată încă.
                    bifat[x] = true;
                    P++;
                }
            }
    return K - 1 - P;  //> Trecerile fără ușă.
}

int main() {
    fin >> N >> K;
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= N; j++) fin >> A[i][j];
    fout << raspuns() << '\n';
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        int i, j, c;
        fin >> i >> j >> c;
        A[i][j] = c;
        fout << raspuns() << '\n';
    }
    return 0;
}
