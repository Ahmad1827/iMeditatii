//# Parcurgere în lățime pe graful nestematelor, cu vecinii găsiți prin verificarea tuturor perechilor.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("nestemate.in");
ofstream fout("nestemate.out");

int N, A, B;
vector<int> X, Y, Z;

bool comun(int a, int b) {  //> Au cele două nestemate o valoare în comun (oricare cu oricare)?
    int u[3] = {X[a], Y[a], Z[a]}, v[3] = {X[b], Y[b], Z[b]};
    for (int p = 0; p < 3; p++)
        for (int q = 0; q < 3; q++)
            if (u[p] == v[q]) return true;
    return false;
}

int main() {
    int T;
    fin >> T;
    for (int t = 0; t < T; t++) {
        fin >> N >> A >> B;
        X.resize(N + 1); Y.resize(N + 1); Z.resize(N + 1);
        for (int i = 1; i <= N; i++) fin >> X[i] >> Y[i] >> Z[i];
//# Graful: nestematele sunt noduri, iar două sunt legate dacă au o valoare comună. Numărul minim de transformări e distanța de la $A$ la $B$, găsită cu o parcurgere în lățime (BFS). Vecinii îi aflăm verificând toate perechile: $O(N^2)$.
        vector<int> dist(N + 1, -1), coada = {A};
        dist[A] = 0;
        for (size_t k = 0; k < coada.size(); k++) {
            int x = coada[k];
            for (int y = 1; y <= N; y++)
                if (dist[y] == -1 && comun(x, y)) { dist[y] = dist[x] + 1; coada.push_back(y); }
        }
        fout << dist[B] << '\n';  //> $-1$ dacă $B$ nu a fost atins.
    }
    return 0;
}
