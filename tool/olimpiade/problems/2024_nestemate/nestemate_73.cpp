//# Aceeași parcurgere, dar muchiile se construiesc din listele valorilor, nu din toate perechile.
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
//# Muchiile din valori: pentru fiecare valoare, lista nestematelor care o conțin; nestematele dintr-o listă sunt legate două câte două. Când o valoare apare la cel mult 3 nestemate, muchiile sunt puține.
        const int V = 500000;
        vector<vector<int>> cu(V + 1);
        for (int i = 1; i <= N; i++) {
            int v[3] = {X[i], Y[i], Z[i]};
            for (int p = 0; p < 3; p++)
                if (cu[v[p]].empty() || cu[v[p]].back() != i) cu[v[p]].push_back(i);  //> Fără dubluri dacă o nestemată are aceeași valoare de mai multe ori.
        }
        vector<vector<int>> vec(N + 1);
        for (int val = 1; val <= V; val++)
            for (size_t a = 0; a < cu[val].size(); a++)
                for (size_t b = a + 1; b < cu[val].size(); b++) {  //> Toate perechile din listă: $O(k^2)$ pentru $k$ nestemate.
                    vec[cu[val][a]].push_back(cu[val][b]);
                    vec[cu[val][b]].push_back(cu[val][a]);
                }
        vector<int> dist(N + 1, -1), coada = {A};
        dist[A] = 0;
        for (size_t k = 0; k < coada.size(); k++) {
            int x = coada[k];
            for (int y : vec[x])
                if (dist[y] == -1) { dist[y] = dist[x] + 1; coada.push_back(y); }
        }
        fout << dist[B] << '\n';
    }
    return 0;
}
