//# Pentru fiecare configurație și pentru fiecare valoare $x$, căutăm în toată matricea două camere vecine cu $x$ și $x + 1$.
#include <fstream>
using namespace std;

ifstream fin("teleportor.in");
ofstream fout("teleportor.out");

int N, K;
int A[1005][1005];

int dl[4] = {-1, 1, 0, 0}, dc[4] = {0, 0, -1, 1};  //> Cei patru vecini: sus, jos, stânga, dreapta.

bool legat(int x) {  //> Există o cameră cu $x$ vecină cu o cameră cu $x + 1$?
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= N; j++) {
            if (A[i][j] != x) continue;
            for (int d = 0; d < 4; d++) {
                int a = i + dl[d], b = j + dc[d];
                if (a >= 1 && a <= N && b >= 1 && b <= N && A[a][b] == x + 1) return true;
            }
        }
    return false;
}

int raspuns() {  //> $K - 1$ treceri de la o valoare la următoarea, minus cele făcute pe ușă.
    int t = 0;
    for (int x = 1; x < K; x++)
        if (!legat(x)) t++;  //> Nicio ușă de la $x$ la $x + 1$: trebuie teleportorul.
    return t;
}

int main() {
    fin >> N >> K;
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= N; j++) fin >> A[i][j];
    fout << raspuns() << '\n';  //> Configurația inițială.
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        int i, j, c;
        fin >> i >> j >> c;
        A[i][j] = c;  //> Transformarea.
        fout << raspuns() << '\n';  //> Și din nou de la zero.
    }
    return 0;
}
