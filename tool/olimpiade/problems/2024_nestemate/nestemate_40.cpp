//# Subtaskurile 1–3: încercăm 1, 2 și 3 transformări, cu toate nestematele intermediare posibile ($N <= 10$).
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
        int r = -1;
        if (comun(A, B)) r = 1;  //> Direct.
        for (int i = 1; i <= N && r == -1; i++)  //> Prin o nestemată intermediară.
            if (comun(A, i) && comun(i, B)) r = 2;
        for (int i = 1; i <= N && r == -1; i++)  //> Prin două intermediare, $A -> i -> j -> B$.
            for (int j = 1; j <= N && r == -1; j++)
                if (comun(A, i) && comun(i, j) && comun(j, B)) r = 3;
        fout << r << '\n';
    }
    return 0;
}
