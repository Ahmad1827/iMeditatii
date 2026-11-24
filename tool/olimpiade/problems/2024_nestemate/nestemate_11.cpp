//# Subtaskul 1: dacă se poate, se poate dintr-o transformare. Verificăm doar dacă $A$ și $B$ au o valoare comună.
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
        fout << (comun(A, B) ? 1 : -1) << '\n';  //> O transformare dacă au o valoare comună; altfel subtaskul garantează că nu se poate deloc.
    }
    return 0;
}
